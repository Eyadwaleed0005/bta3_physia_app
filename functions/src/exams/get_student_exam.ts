import {
  DocumentData,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import {
  HttpsError,
  onCall,
} from "firebase-functions/v2/https";
import {
  createExamResultId,
  createSafeQuestionData,
  examAttemptStatuses,
  examCallableFunctionOptions,
  examCollections,
  getAuthenticatedStudent,
  getAuthenticatedStudentId,
  getRequestData,
  getRequiredString,
  handleExamFunctionError,
} from "./exam_functions_helper";

interface ValidatedExamData {
    examId: string;
    gradeId: string;
    examName: string;
    questionCount: number;
    durationMinutes: number;
    totalScore: number;
    examStatus: string;
    createdAt: Timestamp;
    updatedAt: Timestamp;
}

interface ValidatedAttemptData {
    resultId: string;
    examId: string;
    studentId: string;
    status: string;
    totalScore: number;
    startedAt: Timestamp;
    expiresAt: Timestamp;
    score: number | null;
    submittedAt: Timestamp | null;
}

interface ValidatedQuestionCandidate {
    questionId: string;
    data: DocumentData;
    preferredOrder: number | null;
    createdAtMillis: number;
}

interface ValidatedQuestion {
    questionId: string;
    data: DocumentData;
    questionOrder: number;
}

export const getStudentExam = onCall(
  examCallableFunctionOptions,
  async (request) => {
    try {
      const studentId = getAuthenticatedStudentId(
        request.auth,
      );

      const requestData = getRequestData(
        request.data,
      );

      const examId = getRequiredString(
        requestData,
        "examId",
      );

      const resultId = getRequiredString(
        requestData,
        "resultId",
      );

      const expectedResultId = createExamResultId(
        examId,
        studentId,
      );

      if (resultId !== expectedResultId) {
        throw new HttpsError(
          "permission-denied",
          "The exam attempt identifier is invalid.",
        );
      }

      const firestore = getFirestore();

      const student = await getAuthenticatedStudent(
        firestore,
        studentId,
      );

      const resultReference = firestore
        .collection(examCollections.examResults)
        .doc(resultId);

      const examReference = firestore
        .collection(examCollections.exams)
        .doc(examId);

      const [
        resultSnapshot,
        examSnapshot,
        questionsSnapshot,
      ] = await Promise.all([
        resultReference.get(),
        examReference.get(),
        firestore
          .collection(examCollections.examQuestions)
          .where("examId", "==", examId)
          .get(),
      ]);

      if (!resultSnapshot.exists) {
        throw new HttpsError(
          "not-found",
          "The exam attempt does not exist.",
        );
      }

      if (!examSnapshot.exists) {
        throw new HttpsError(
          "not-found",
          "The requested exam does not exist.",
          {code: "exam-deleted"},
        );
      }

      const attempt = validateAttemptData(
        resultId,
        resultSnapshot.data(),
      );

      validateAttemptOwnership(
        attempt,
        examId,
        studentId,
      );

      if (attempt.status !== examAttemptStatuses.inProgress) {
        throw new HttpsError(
          "failed-precondition",
          "Only an exam attempt in progress can be resumed.",
        );
      }

      if (attempt.score !== null || attempt.submittedAt !== null) {
        throw new HttpsError(
          "data-loss",
          "An exam attempt in progress cannot have a submission result.",
        );
      }

      const exam = validateExamData(
        examId,
        examSnapshot.data(),
      );

      if (exam.gradeId !== student.gradeId) {
        throw new HttpsError(
          "permission-denied",
          "This exam is not assigned to the student grade.",
        );
      }

      if (attempt.totalScore !== exam.totalScore) {
        throw new HttpsError(
          "data-loss",
          "The exam attempt score data is inconsistent.",
        );
      }

      const questionCandidates = questionsSnapshot.docs
        .map((questionDocument) => {
          return validateQuestion(
            questionDocument.id,
            questionDocument.data(),
            examId,
          );
        });

      const questions = normalizeQuestionOrders(
        questionCandidates,
      );

      validateExamQuestions(
        exam,
        questions,
      );

      return {
        exam: createSafeExamResponse(exam),
        attempt: createSafeAttemptResponse(attempt),
        questions: questions.map((question) => {
          return createSafeQuestionData(
            question.questionId,
            {
              ...question.data,
              questionOrder: question.questionOrder,
            },
          );
        }),
      };
    } catch (error) {
      handleExamFunctionError(
        error,
        "getStudentExam",
      );
    }
  },
);

/**
 * Validates the stored attempt record.
 * @param {string} resultId Attempt document ID.
 * @param {DocumentData|undefined} data Source fields.
 * @return {ValidatedAttemptData} Validated attempt.
 */
function validateAttemptData(
  resultId: string,
  data: DocumentData | undefined,
): ValidatedAttemptData {
  if (data === undefined) {
    throw new HttpsError(
      "data-loss",
      "The exam attempt data is unavailable.",
    );
  }

  const storedResultId = readRequiredString(
    data,
    "resultId",
  );

  if (storedResultId !== resultId) {
    throw new HttpsError(
      "data-loss",
      "The exam attempt identifier is inconsistent.",
    );
  }

  const examId = readRequiredString(
    data,
    "examId",
  );

  const studentId = readRequiredString(
    data,
    "studentId",
  );

  const status = readRequiredString(
    data,
    "status",
  );

  const totalScore = readPositiveInteger(
    data,
    "totalScore",
  );

  const startedAt = readRequiredTimestamp(
    data,
    "startedAt",
  );

  const expiresAt = readRequiredTimestamp(
    data,
    "expiresAt",
  );

  if (expiresAt.toMillis() <= startedAt.toMillis()) {
    throw new HttpsError(
      "data-loss",
      "The exam attempt time data is invalid.",
    );
  }

  return {
    resultId,
    examId,
    studentId,
    status,
    totalScore,
    startedAt,
    expiresAt,
    score: readNullableInteger(
      data,
      "score",
    ),
    submittedAt: readNullableTimestamp(
      data,
      "submittedAt",
    ),
  };
}

/**
 * Checks the attempt against the requested exam and student.
 * @param {ValidatedAttemptData} attempt Stored attempt.
 * @param {string} requestedExamId Requested exam ID.
 * @param {string} authenticatedStudentId Authenticated UID.
 */
function validateAttemptOwnership(
  attempt: ValidatedAttemptData,
  requestedExamId: string,
  authenticatedStudentId: string,
): void {
  if (attempt.examId !== requestedExamId) {
    throw new HttpsError(
      "permission-denied",
      "The exam attempt does not belong to this exam.",
    );
  }

  if (attempt.studentId !== authenticatedStudentId) {
    throw new HttpsError(
      "permission-denied",
      "The exam attempt does not belong to this student.",
    );
  }
}

/**
 * Validates the stored exam metadata.
 * @param {string} examId Exam document ID.
 * @param {DocumentData|undefined} data Source fields.
 * @return {ValidatedExamData} Validated exam metadata.
 */
function validateExamData(
  examId: string,
  data: DocumentData | undefined,
): ValidatedExamData {
  if (data === undefined) {
    throw new HttpsError(
      "data-loss",
      "The exam data is unavailable.",
    );
  }

  const createdAt = readRequiredTimestamp(
    data,
    "createdAt",
  );

  const updatedAt = data.updatedAt instanceof Timestamp ?
    data.updatedAt :
    createdAt;

  return {
    examId,
    gradeId: readRequiredString(
      data,
      "gradeId",
    ),
    examName: readRequiredString(
      data,
      "examName",
    ),
    questionCount: readPositiveInteger(
      data,
      "questionCount",
    ),
    durationMinutes: readPositiveInteger(
      data,
      "durationMinutes",
    ),
    totalScore: readPositiveInteger(
      data,
      "totalScore",
    ),
    examStatus: readRequiredString(
      data,
      "examStatus",
    ),
    createdAt,
    updatedAt,
  };
}

/**
 * Validates a stored question against its exam.
 * @param {string} questionId Question document ID.
 * @param {DocumentData} data Source fields.
 * @param {string} examId Exam document ID.
 * @return {ValidatedQuestionCandidate} Validated question.
 */
function validateQuestion(
  questionId: string,
  data: DocumentData,
  examId: string,
): ValidatedQuestionCandidate {
  const questionExamId = readRequiredString(
    data,
    "examId",
  );

  if (questionExamId !== examId) {
    throw new HttpsError(
      "data-loss",
      "An exam question belongs to another exam.",
    );
  }

  readRequiredString(
    data,
    "questionText",
  );

  readRequiredString(
    data,
    "option1",
  );

  readRequiredString(
    data,
    "option2",
  );

  readRequiredString(
    data,
    "option3",
  );

  readRequiredString(
    data,
    "option4",
  );

  readPositiveInteger(
    data,
    "questionScore",
  );

  const preferredOrder = readPreferredQuestionOrder(
    questionId,
    data,
  );

  const correctOption = readNonNegativeInteger(
    data,
    "correctOption",
  );

  if (correctOption > 3) {
    throw new HttpsError(
      "data-loss",
      "An exam question has an invalid correct option.",
    );
  }

  return {
    questionId,
    data,
    preferredOrder,
    createdAtMillis: readQuestionCreatedAtMillis(data),
  };
}

/**
 * Sorts questions and assigns contiguous display indexes.
 * @param {ValidatedQuestionCandidate[]} questions Exam questions.
 * @return {ValidatedQuestion[]} Questions in display order.
 */
function normalizeQuestionOrders(
  questions: ValidatedQuestionCandidate[],
): ValidatedQuestion[] {
  const sortedQuestions = [...questions].sort(
    compareQuestionCandidates,
  );

  return sortedQuestions.map((question, index) => {
    return {
      questionId: question.questionId,
      data: question.data,
      questionOrder: index,
    };
  });
}

/**
 * Compares questions by order, timestamp, and document ID.
 * @param {ValidatedQuestionCandidate} first First question.
 * @param {ValidatedQuestionCandidate} second Second question.
 * @return {number} Sort comparison.
 */
function compareQuestionCandidates(
  first: ValidatedQuestionCandidate,
  second: ValidatedQuestionCandidate,
): number {
  const firstOrder = first.preferredOrder;
  const secondOrder = second.preferredOrder;

  if (firstOrder !== null && secondOrder !== null) {
    const orderComparison = firstOrder - secondOrder;

    if (orderComparison !== 0) {
      return orderComparison;
    }
  } else if (firstOrder !== null) {
    return -1;
  } else if (secondOrder !== null) {
    return 1;
  }

  const dateComparison =
        first.createdAtMillis - second.createdAtMillis;

  if (dateComparison !== 0) {
    return dateComparison;
  }

  return first.questionId.localeCompare(second.questionId);
}

/**
 * Checks question count, ordering, and total score.
 * @param {ValidatedExamData} exam Validated exam metadata.
 * @param {ValidatedQuestion[]} questions Exam questions.
 */
function validateExamQuestions(
  exam: ValidatedExamData,
  questions: ValidatedQuestion[],
): void {
  if (questions.length !== exam.questionCount) {
    throw new HttpsError(
      "failed-precondition",
      "The exam questions are incomplete.",
    );
  }

  const questionIds = new Set<string>();
  const questionOrders = new Set<number>();
  let calculatedTotalScore = 0;

  for (const question of questions) {
    if (questionIds.has(question.questionId)) {
      throw new HttpsError(
        "data-loss",
        "The exam contains duplicate questions.",
      );
    }

    questionIds.add(question.questionId);

    if (questionOrders.has(question.questionOrder)) {
      throw new HttpsError(
        "data-loss",
        "The exam contains duplicate question orders.",
      );
    }

    questionOrders.add(question.questionOrder);

    calculatedTotalScore += readPositiveInteger(
      question.data,
      "questionScore",
    );
  }

  if (calculatedTotalScore !== exam.totalScore) {
    throw new HttpsError(
      "failed-precondition",
      "The exam total score does not match its questions.",
    );
  }
}

/**
 * Selects exam metadata for the callable response.
 * @param {ValidatedExamData} exam Validated exam metadata.
 * @return {Object} Public exam metadata.
 */
function createSafeExamResponse(
  exam: ValidatedExamData,
): Record<string, unknown> {
  return {
    examId: exam.examId,
    gradeId: exam.gradeId,
    examName: exam.examName,
    questionCount: exam.questionCount,
    durationMinutes: exam.durationMinutes,
    totalScore: exam.totalScore,
    examStatus: exam.examStatus,
    createdAt: exam.createdAt,
    updatedAt: exam.updatedAt,
  };
}

/**
 * Selects attempt fields for the callable response.
 * @param {ValidatedAttemptData} attempt Stored attempt.
 * @return {Object} Student attempt metadata.
 */
function createSafeAttemptResponse(
  attempt: ValidatedAttemptData,
): Record<string, unknown> {
  return {
    resultId: attempt.resultId,
    examId: attempt.examId,
    studentId: attempt.studentId,
    status: attempt.status,
    score: attempt.score,
    totalScore: attempt.totalScore,
    startedAt: attempt.startedAt,
    expiresAt: attempt.expiresAt,
    submittedAt: attempt.submittedAt,
  };
}

/**
 * Reads the explicit order or derives it from the document ID.
 * @param {string} questionId Question document ID.
 * @param {DocumentData} data Source fields.
 * @return {number|null} Preferred order or null.
 */
function readPreferredQuestionOrder(
  questionId: string,
  data: DocumentData,
): number | null {
  const storedQuestionOrder = data.questionOrder;

  if (
    typeof storedQuestionOrder === "number" &&
        Number.isSafeInteger(storedQuestionOrder) &&
        storedQuestionOrder >= 0
  ) {
    return storedQuestionOrder;
  }

  const questionIdMatch = /_(\d+)$/.exec(questionId);

  if (questionIdMatch === null) {
    return null;
  }

  const parsedQuestionOrder = Number.parseInt(
    questionIdMatch[1],
    10,
  );

  if (!Number.isSafeInteger(parsedQuestionOrder)) {
    return null;
  }

  return parsedQuestionOrder;
}

/**
 * Reads the timestamp used as a question sorting fallback.
 * @param {DocumentData} data Source fields.
 * @return {number} Timestamp in milliseconds.
 */
function readQuestionCreatedAtMillis(
  data: DocumentData,
): number {
  if (data.createdAt instanceof Timestamp) {
    return data.createdAt.toMillis();
  }

  if (data.updatedAt instanceof Timestamp) {
    return data.updatedAt.toMillis();
  }

  return Number.MAX_SAFE_INTEGER;
}

/**
 * Reads a nonempty string from the given field.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {string} Trimmed string.
 */
function readRequiredString(
  data: DocumentData,
  key: string,
): string {
  const value = data[key];

  if (
    typeof value !== "string" ||
        value.trim().length === 0
  ) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value.trim();
}

/**
 * Reads an integer greater than zero.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {number} Positive integer.
 */
function readPositiveInteger(
  data: DocumentData,
  key: string,
): number {
  const value = data[key];

  if (
    typeof value !== "number" ||
        !Number.isInteger(value) ||
        value <= 0
  ) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value;
}

/**
 * Reads an integer greater than or equal to zero.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {number} Nonnegative integer.
 */
function readNonNegativeInteger(
  data: DocumentData,
  key: string,
): number {
  const value = data[key];

  if (
    typeof value !== "number" ||
        !Number.isInteger(value) ||
        value < 0
  ) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value;
}

/**
 * Reads an optional nonnegative integer.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {number|null} Integer or null.
 */
function readNullableInteger(
  data: DocumentData,
  key: string,
): number | null {
  const value = data[key];

  if (value === null || value === undefined) {
    return null;
  }

  if (
    typeof value !== "number" ||
        !Number.isInteger(value) ||
        value < 0
  ) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value;
}

/**
 * Reads a required Firestore timestamp.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {Timestamp} Stored timestamp.
 */
function readRequiredTimestamp(
  data: DocumentData,
  key: string,
): Timestamp {
  const value = data[key];

  if (!(value instanceof Timestamp)) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value;
}

/**
 * Reads an optional Firestore timestamp.
 * @param {DocumentData} data Source fields.
 * @param {string} key Field name.
 * @return {Timestamp|null} Timestamp or null.
 */
function readNullableTimestamp(
  data: DocumentData,
  key: string,
): Timestamp | null {
  const value = data[key];

  if (value === null || value === undefined) {
    return null;
  }

  if (!(value instanceof Timestamp)) {
    throw new HttpsError(
      "data-loss",
      `The ${key} field is invalid.`,
    );
  }

  return value;
}
