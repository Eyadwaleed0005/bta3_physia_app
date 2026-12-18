import {DocumentData, Firestore} from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import {HttpsError} from "firebase-functions/v2/https";

export const examCallableFunctionOptions = {
  region: "us-central1",
  memory: "256MiB" as const,
  cpu: "gcf_gen1" as const,
  timeoutSeconds: 60,
  minInstances: 0,
  maxInstances: 10,
};

export const examCollections = {
  students: "student",
  grades: "grades",
  exams: "exams",
  examQuestions: "examQuestions",
  examResults: "examResults",
  examAttemptAnswers: "examAttemptAnswers",
} as const;

export const examStatuses = {
  published: "published",
} as const;

export const examAttemptStatuses = {
  inProgress: "inProgress",
  submitted: "submitted",
} as const;

export interface AuthenticatedStudent {
  studentId: string;
  studentName: string;
  gradeId: string;
  gradeName: string;
}

interface CallableAuth {
  uid: string;
}

/**
 * Gets the Firebase UID from the callable authentication context.
 * @param {CallableAuth | undefined} auth Authentication context.
 * @return {string} Authenticated UID.
 */
export function getAuthenticatedStudentId(
  auth: CallableAuth | undefined,
): string {
  if (!auth || !isDocumentId(auth.uid)) {
    throw new HttpsError(
      "unauthenticated",
      "You must be signed in to perform this operation.",
    );
  }

  return auth.uid;
}

/**
 * Validates the shape of the callable request.
 * @param {unknown} data Request payload.
 * @return {Record<string, unknown>} Request fields.
 */
export function getRequestData(data: unknown): Record<string, unknown> {
  if (typeof data !== "object" || data === null || Array.isArray(data)) {
    throw new HttpsError("invalid-argument", "Request data is invalid.");
  }

  return data as Record<string, unknown>;
}

/**
 * Reads an exam, result, or question ID from the request.
 * @param {Record<string, unknown>} data Request fields.
 * @param {string} key Identifier field name.
 * @return {string} Normalized document ID.
 */
export function getRequiredString(
  data: Record<string, unknown>,
  key: string,
): string {
  const value = data[key];
  const id = typeof value === "string" ? value.trim() : "";

  if (!isDocumentId(id)) {
    throw new HttpsError("invalid-argument", `${key} must be a valid ID.`);
  }

  return id;
}

/**
 * Builds the attempt document ID for an exam and student.
 * @param {string} examId Exam document ID.
 * @param {string} studentId Firebase UID.
 * @return {string} Attempt document ID.
 */
export function createExamResultId(examId: string, studentId: string): string {
  return `${examId}_${studentId}`;
}

/**
 * Builds the answer document ID for an attempt and question.
 * @param {string} resultId Attempt document ID.
 * @param {string} questionId Question document ID.
 * @return {string} Answer document ID.
 */
export function createExamAnswerId(
  resultId: string,
  questionId: string,
): string {
  return `${resultId}_${questionId}`;
}

/**
 * Loads the student profile and its grade.
 * @param {Firestore} firestore Admin Firestore instance.
 * @param {string} studentId Authenticated UID.
 * @return {Promise<AuthenticatedStudent>} Student and grade metadata.
 */
export async function getAuthenticatedStudent(
  firestore: Firestore,
  studentId: string,
): Promise<AuthenticatedStudent> {
  const studentDocument = await firestore
    .collection(examCollections.students)
    .doc(studentId)
    .get();

  const student = studentDocument.data();
  if (!student) {
    throw new HttpsError("not-found", "The student account does not exist.");
  }

  if (student.isDeleting === true) {
    throw new HttpsError(
      "failed-precondition",
      "The student account is being deleted.",
      {reason: "account-deletion-in-progress"},
    );
  }

  const studentName = typeof student.name === "string" ?
    student.name.trim() :
    "";
  if (!studentName) {
    throw new HttpsError("failed-precondition", "The student name is invalid.");
  }

  const gradeId = typeof student.gradeId === "string" ?
    student.gradeId.trim() :
    "";

  if (!isDocumentId(gradeId)) {
    throw new HttpsError(
      "failed-precondition",
      "The student grade is invalid.",
    );
  }

  const gradeDocument = await firestore
    .collection(examCollections.grades)
    .doc(gradeId)
    .get();

  const grade = gradeDocument.data();
  if (!grade || grade.isDeleting === true) {
    throw new HttpsError(
      "failed-precondition",
      "The student grade is unavailable.",
      {code: "grade-unavailable"},
    );
  }

  const gradeName = typeof grade.name === "string" ? grade.name.trim() : "";
  if (!gradeName) {
    throw new HttpsError(
      "failed-precondition",
      "The student grade name is invalid.",
    );
  }

  return {studentId, studentName, gradeId, gradeName};
}

/**
 * Selects the fields that the student can receive for a question.
 * @param {string} questionId Question document ID.
 * @param {DocumentData} questionData Stored question.
 * @return {Record<string, unknown>} Question fields for Flutter.
 */
export function createSafeQuestionData(
  questionId: string,
  questionData: DocumentData,
): Record<string, unknown> {
  return {
    questionId,
    examId: questionData.examId,
    questionText: questionData.questionText,
    questionImageUrl: questionData.questionImageUrl ?? null,
    option1: questionData.option1,
    option2: questionData.option2,
    option3: questionData.option3,
    option4: questionData.option4,
    questionScore: questionData.questionScore,
    questionOrder: questionData.questionOrder,
  };
}

/**
 * Preserves callable errors and logs unexpected failures server-side.
 * @param {unknown} error Operation error.
 * @param {string} operation Callable name.
 */
export function handleExamFunctionError(
  error: unknown,
  operation: string,
): never {
  if (error instanceof HttpsError) {
    logger.warn("Exam function request rejected.", {
      operation,
      errorCode: error.code,
      errorMessage: error.message,
      errorDetails: error.details ?? null,
    });

    throw error;
  }

  logger.error("Unhandled exam function error.", {operation, error});

  throw new HttpsError(
    "internal",
    "The exam operation could not be completed.",
  );
}

/**
 * Checks that a value is a single Firestore document ID.
 * @param {string} value Candidate ID.
 * @return {boolean} Whether the ID can be used as a document segment.
 */
function isDocumentId(value: string): boolean {
  return value.trim().length > 0 &&
    value !== "." &&
    value !== ".." &&
    !value.includes("/") &&
    !/^__.*__$/.test(value) &&
    Buffer.byteLength(value, "utf8") <= 1500;
}
