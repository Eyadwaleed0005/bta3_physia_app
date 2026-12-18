import {createHash} from "node:crypto";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {onDocumentWritten} from "firebase-functions/v2/firestore";

import {sendGradeNotification} from "./notification_sender";
import {AppNotificationType, GradeNotification} from "./notification_type";

export const notifyStudentsWhenLiveSessionPublished = onDocumentWritten(
  {
    document: "liveSessions/{sessionId}",
    region: "us-central1",
    retry: false,
  },
  async (event): Promise<void> => {
    const afterSnapshot = event.data?.after;
    const after = afterSnapshot?.data();
    const before = event.data?.before.data();

    if (!afterSnapshot || !after) return;

    const gradeId = typeof after.gradeId === "string" ?
      after.gradeId.trim() :
      "";
    const meetingUrl = typeof after.meetingUrl === "string" ?
      after.meetingUrl.trim() :
      "";
    const previousUrl = typeof before?.meetingUrl === "string" ?
      before.meetingUrl.trim() :
      "";
    const previousGradeId = typeof before?.gradeId === "string" ?
      before.gradeId.trim() :
      "";

    if (
      !/^[A-Za-z0-9_.~%-]+$/.test(gradeId) ||
            gradeId === "." ||
            gradeId === ".." ||
            (previousUrl === meetingUrl && previousGradeId === gradeId)
    ) {
      return;
    }

    try {
      const url = new URL(meetingUrl);

      if (url.protocol !== "https:" && url.protocol !== "http:") {
        return;
      }
    } catch {
      return;
    }

    const title = typeof after.title === "string" ? after.title.trim() : "";
    const eventId = createHash("sha256").update(event.id).digest("hex");

    const notification: GradeNotification = {
      eventId,
      type: AppNotificationType.liveSession,
      resourceId: event.params.sessionId,
      gradeId,
      title: "بث مباشر جديد",
      body: title ? `بث مباشر متاح: ${title}` : "في بث مباشر جديد لصفك.",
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
                current.gradeId !== after.gradeId ||
                current.meetingUrl !== after.meetingUrl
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
