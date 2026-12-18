import {FieldPath, getFirestore} from "firebase-admin/firestore";
import {onDocumentDeleted} from "firebase-functions/v2/firestore";

import {AppNotificationType} from "./notification_type";

const pageSize = 400;

export const cleanupCourseNotifications = onDocumentDeleted(
  {
    document: "courses/{courseId}",
    region: "us-central1",
    retry: true,
  },
  async (event): Promise<void> => {
    const firestore = getFirestore();
    const {courseId} = event.params;

    const query = firestore
      .collectionGroup("notifications")
      .where("type", "==", AppNotificationType.course)
      .where("resourceId", "==", courseId)
      .orderBy(FieldPath.documentId())
      .limit(pageSize);

    let page = await query.get();

    while (!page.empty) {
      const inboxDocuments = page.docs.filter((document) => {
        const path = document.ref.path.split("/");
        return path.length === 4 && path[0] === "grades";
      });

      if (inboxDocuments.length > 0) {
        const batch = firestore.batch();

        for (const document of inboxDocuments) {
          batch.delete(document.ref);
        }

        await batch.commit();
      }

      if (page.size < pageSize) return;

      const lastDocument = page.docs[page.size - 1];
      page = await query.startAfter(lastDocument).get();
    }
  },
);
