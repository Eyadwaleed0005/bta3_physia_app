import {getMessaging} from "firebase-admin/messaging";

import {GradeNotification} from "./notification_type";

const gradeTopicPrefix = "grade_";

/**
 * Sends a notification to the grade topic.
 * @param {GradeNotification} notification The notification to send.
 * @return {Promise<void>} Resolves when FCM accepts the message.
 */
export async function sendGradeNotification(
  notification: GradeNotification,
): Promise<void> {
  const eventId = normalizeRequiredValue(notification.eventId);
  const gradeId = normalizeRequiredValue(notification.gradeId);
  const resourceId = normalizeRequiredValue(notification.resourceId);
  const topic = createGradeTopic(gradeId);

  const data: Record<string, string> = {
    eventId,
    type: notification.type,
    resourceId,
    gradeId,
    title: notification.title,
    body: notification.body,
  };

  await getMessaging().send({
    topic,
    data,
    android: {
      priority: "high",
      notification: {
        title: data.title,
        body: data.body,
        icon: "ic_notification",
        channelId: "high_importance_channel_v2",
        tag: eventId,
      },
    },
    apns: {
      headers: {
        "apns-collapse-id": eventId,
        "apns-push-type": "alert",
        "apns-priority": "10",
      },
      payload: {
        aps: {
          alert: {
            title: notification.title,
            body: notification.body,
          },
          sound: "default",
        },
      },
    },
  });
}

/**
 * Builds the FCM topic for a grade.
 * @param {string} gradeId The grade document ID.
 * @return {string} The FCM topic name.
 */
function createGradeTopic(gradeId: string): string {
  if (!/^[a-zA-Z0-9_.~%-]+$/.test(gradeId)) {
    throw new Error("Invalid grade topic value.");
  }

  return `${gradeTopicPrefix}${gradeId}`;
}

/**
 * Trims a required notification value and rejects empty input.
 * @param {string} value The value to normalize.
 * @return {string} The trimmed value.
 */
function normalizeRequiredValue(value: string): string {
  const normalizedValue = value.trim();

  if (normalizedValue.length === 0) {
    throw new Error("Required notification value is missing.");
  }

  return normalizedValue;
}
