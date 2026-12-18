import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

export const updateMyEmail = onCall(
  {
    region: "us-central1",
    memory: "256MiB",
    timeoutSeconds: 60,
    maxInstances: 10,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to continue.");
    }

    const authorization = request.rawRequest.headers.authorization;
    if (!authorization?.startsWith("Bearer ")) {
      throw new HttpsError("unauthenticated", "Missing ID token.");
    }

    const auth = getAuth();
    const token = await auth.verifyIdToken(authorization.slice(7), true)
      .catch(() => {
        throw new HttpsError("unauthenticated", "Invalid ID token.");
      });

    if (token.uid !== request.auth.uid) {
      throw new HttpsError("permission-denied", "Account mismatch.");
    }

    const authAge = Math.floor(Date.now() / 1000) - token.auth_time;

    if (!Number.isFinite(authAge) || authAge < -30 || authAge > 300 ||
        token.firebase.sign_in_provider !== "password") {
      throw new HttpsError(
        "failed-precondition",
        "Confirm your current password.",
        {reason: "requires-recent-login"},
      );
    }

    const rawEmail: unknown = request.data?.newEmail;
    const newEmail = typeof rawEmail === "string" ?
      rawEmail.trim().toLowerCase() : "";

    if (newEmail.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(newEmail)) {
      throw new HttpsError("invalid-argument", "Enter a valid email address.");
    }

    const student = getFirestore().collection("student").doc(token.uid);
    const snapshot = await student.get();

    if (!snapshot.exists) {
      throw new HttpsError("not-found", "Student profile was not found.");
    }

    if (snapshot.get("isDeleting") === true) {
      throw new HttpsError("failed-precondition", "Account deletion started.");
    }

    let updatedEmail: string;

    try {
      const user = await auth.getUser(token.uid);
      if (user.disabled) {
        throw new HttpsError("permission-denied", "Account is disabled.");
      }

      if (user.email?.toLowerCase() === newEmail) {
        updatedEmail = user.email;
      } else {
        const updated = await auth.updateUser(token.uid, {
          email: newEmail,
          emailVerified: false,
        });
        updatedEmail = updated.email ?? newEmail;
      }
    } catch (error) {
      if (error instanceof HttpsError) throw error;

      switch ((error as {code?: string}).code) {
      case "auth/email-already-exists":
        throw new HttpsError("already-exists", "Email is already in use.");
      case "auth/invalid-email":
        throw new HttpsError("invalid-argument", "Invalid email address.");
      case "auth/user-not-found":
        throw new HttpsError("not-found", "Auth account was not found.");
      default:
        throw new HttpsError("internal", "Email update failed.");
      }
    }

    try {
      await student.update({
        email: updatedEmail,
        updatedAt: FieldValue.serverTimestamp(),
      });
    } catch {
      throw new HttpsError("internal", "Student profile sync failed.", {
        reason: "profile-sync-failed",
        emailUpdated: true,
        email: updatedEmail,
      });
    }

    return {success: true, email: updatedEmail};
  },
);
