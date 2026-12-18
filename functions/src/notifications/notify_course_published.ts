import {createHash} from "node:crypto";
import {FieldPath, FieldValue, getFirestore} from "firebase-admin/firestore";
import {warn} from "firebase-functions/logger";
import {onDocumentWritten} from "firebase-functions/v2/firestore";

import {sendGradeNotification} from "./notification_sender";
import {AppNotificationType, GradeNotification} from "./notification_type";

export const notifyStudentsWhenCoursePublished = onDocumentWritten(
  {
    document: "courses/{courseId}",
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
      before?.isPublished === true ||
      after.isPublished !== true ||
      after.isDeleting === true
    ) {
      return;
    }

    const {courseId} = event.params;
    const gradeId = typeof after.courseGrade === "string" ?
      after.courseGrade.trim() :
      "";
    const courseName = typeof after.name === "string" ?
      after.name.trim() :
      "";

    if (
      !courseName ||
      !/^[A-Za-z0-9_.~%-]+$/.test(gradeId) ||
      gradeId === "." ||
      gradeId === ".."
    ) {
      warn("Invalid course notification data.", {
        courseId,
        eventId: event.id,
      });
      return;
    }

    const eventId = createHash("sha256").update(event.id).digest("hex");
    const firestore = getFirestore();
    const courseRef = afterSnapshot.ref;
    const inboxDocument = firestore
      .collection("grades")
      .doc(gradeId)
      .collection("notifications")
      .doc(eventId);

    const publicationHistory = firestore
      .collectionGroup("notifications")
      .where("type", "==", AppNotificationType.course)
      .where("resourceId", "==", courseId)
      .orderBy(FieldPath.documentId())
      .limit(1);

    const notification = await firestore.runTransaction(
      async (transaction): Promise<GradeNotification | null> => {
        const currentCourse = await transaction.get(courseRef);
        const current = currentCourse.data();

        if (
          !current ||
          current.isPublished !== true ||
          current.isDeleting === true ||
          current.courseGrade !== after.courseGrade
        ) {
          return null;
        }

        const existingDocument = await transaction.get(inboxDocument);

        if (existingDocument.exists) return null;

        const hasPublicationDate = current.firstPublishedAt != null;
        let isRepublished = hasPublicationDate;

        if (!hasPublicationDate) {
          const previous = await transaction.get(publicationHistory);
          isRepublished = !previous.empty;
        }

        const message: GradeNotification = {
          eventId,
          type: AppNotificationType.course,
          resourceId: courseId,
          gradeId,
          title: isRepublished ? "الكورس متاح تاني" : "كورس جديد",
          body: isRepublished ?
            `كورس "${courseName}" بقى متاح من جديد` :
            `تم نشر كورس جديد: ${courseName}`,
        };

        if (!isRepublished) {
          transaction.update(courseRef, {
            firstPublishedAt: FieldValue.serverTimestamp(),
          });
        }

        transaction.create(inboxDocument, {
          ...message,
          createdAt: FieldValue.serverTimestamp(),
        });

        return message;
      },
    );

    if (notification) {
      await sendGradeNotification(notification);
    }
  },
);
