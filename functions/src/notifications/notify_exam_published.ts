import {createHash} from "node:crypto";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {warn} from "firebase-functions/logger";
import {onDocumentWritten} from "firebase-functions/v2/firestore";

import {sendGradeNotification} from "./notification_sender";
import {AppNotificationType, GradeNotification} from "./notification_type";

export const notifyStudentsWhenExamPublished = onDocumentWritten(
  {
    document: "exams/{examId}",
    region: "us-central1",
    retry: false,
  },
  async (event): Promise<void> => {
    const afterSnapshot = event.data?.after;
    const before = event.data?.before.data();
    const after = afterSnapshot?.data();

    if (
      !afterSnapshot ||
            !after ||
            before?.examStatus === "published" ||
            after.examStatus !== "published"
    ) {
      return;
    }

    const {examId} = event.params;
    const gradeId = typeof after.gradeId === "string" ?
      after.gradeId.trim() :
      "";
    const examName = typeof after.examName === "string" ?
      after.examName.trim() :
      "";

    if (
      !examName ||
            !/^[A-Za-z0-9_.~%-]+$/.test(gradeId) ||
            gradeId === "." ||
            gradeId === ".."
    ) {
      warn("Invalid exam notification data.", {
        examId,
        eventId: event.id,
      });
      return;
    }

    const eventId = createHash("sha256").update(event.id).digest("hex");

    const notification: GradeNotification = {
      eventId,
      type: AppNotificationType.exam,
      resourceId: examId,
      gradeId,
      title: "امتحان جديد",
      body: `تم نشر امتحان جديد: ${examName}`,
    };

    const firestore = getFirestore();
    const inboxDocument = firestore
      .collection("grades")
      .doc(gradeId)
      .collection("notifications")
      .doc(eventId);

    const created = await firestore.runTransaction(async (transaction) => {
      const current = (await transaction.get(afterSnapshot.ref)).data();

      if (
        !current ||
                current.examStatus !== "published" ||
                current.gradeId !== after.gradeId
      ) {
        return false;
      }

      const existing = await transaction.get(inboxDocument);
      if (existing.exists) return false;

      transaction.create(inboxDocument, {
        ...notification,
        createdAt: FieldValue.serverTimestamp(),
      });

      return true;
    });

    if (created) {
      await sendGradeNotification(notification);
    }
  },
);
