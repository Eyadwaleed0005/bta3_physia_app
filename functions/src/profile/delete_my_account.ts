
import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import * as logger from "firebase-functions/logger";
import {HttpsError, onCall} from "firebase-functions/v2/https";

const recentLoginSeconds = 300;
const batchSize = 200;

export const deleteMyAccount = onCall(
  {
    region: "us-central1",
    timeoutSeconds: 300,
    maxInstances: 10,
  },
  async (request) => {
    const uid = request.auth?.uid;
    const authorization = request.rawRequest.headers.authorization;

    if (!uid || !authorization?.startsWith("Bearer ")) {
      throw new HttpsError("unauthenticated", "يجب تسجيل الدخول أولًا.");
    }

    const auth = getAuth();
    const token = await auth
      .verifyIdToken(authorization.slice(7), true)
      .catch(() => {
        throw new HttpsError("unauthenticated", "سجّل الدخول مرة أخرى.");
      });

    if (token.uid !== uid) {
      throw new HttpsError("permission-denied", "غير مسموح بتنفيذ العملية.");
    }

    const authenticationAge = Math.floor(Date.now() / 1000) - token.auth_time;

    if (
      !Number.isFinite(authenticationAge) ||
            authenticationAge < -30 ||
            authenticationAge > recentLoginSeconds ||
            token.firebase.sign_in_provider !== "password"
    ) {
      throw new HttpsError(
        "failed-precondition",
        "أكد كلمة المرور الحالية ثم حاول مرة أخرى.",
        {reason: "requires-recent-login"},
      );
    }

    const db = getFirestore();
    const studentRef = db.collection("student").doc(uid);

    try {
      await db.runTransaction(async (transaction) => {
        const student = await transaction.get(studentRef);

        if (student.exists) {
          transaction.update(studentRef, {
            isDeleting: true,
            updatedAt: FieldValue.serverTimestamp(),
          });
        }
      });

      await removeStudentFromCourses(uid);
      await deleteStudentDocuments("examResults", uid);
      await deleteStudentDocuments("examAttemptAnswers", uid);
      await db.recursiveDelete(studentRef);

      await auth.deleteUser(uid).catch((error: unknown) => {
        if (getErrorCode(error) !== "auth/user-not-found") {
          throw error;
        }
      });

      return {success: true};
    } catch (error) {
      logger.error("Student account deletion failed.", {
        studentId: uid,
        errorCode: getErrorCode(error),
      });

      throw new HttpsError(
        "internal",
        "تعذّر إكمال حذف الحساب. حاول مرة أخرى.",
      );
    }
  },
);

/**
 * Removes the student from every course enrollment array.
 * @param {string} studentId Student UID.
 */
async function removeStudentFromCourses(studentId: string): Promise<void> {
  const db = getFirestore();
  const snapshot = await db.collection("courses")
    .where("studentId", "array-contains", studentId)
    .get();

  for (let offset = 0; offset < snapshot.docs.length; offset += batchSize) {
    const batch = db.batch();

    for (const document of snapshot.docs.slice(offset, offset + batchSize)) {
      batch.update(document.ref, {
        studentId: FieldValue.arrayRemove(studentId),
        updatedAt: FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }
}

/**
 * Deletes documents that belong to the authenticated student.
 * @param {string} collectionName Firestore collection to clean up.
 * @param {string} studentId Student UID.
 */
async function deleteStudentDocuments(
  collectionName: string,
  studentId: string,
): Promise<void> {
  const db = getFirestore();
  const query = db.collection(collectionName)
    .where("studentId", "==", studentId)
    .limit(batchSize);

  let snapshot = await query.get();

  while (!snapshot.empty) {
    const batch = db.batch();

    for (const document of snapshot.docs) {
      batch.delete(document.ref);
    }

    await batch.commit();

    if (snapshot.size < batchSize) return;

    snapshot = await query.get();
  }
}

/**
 * Reads a Firebase error code without assuming the shape of the error.
 * @param {unknown} error Caught error.
 * @return {string} Error code when available.
 */
function getErrorCode(error: unknown): string {
  if (typeof error === "object" && error !== null && "code" in error) {
    return String(error.code);
  }

  return "";
}
