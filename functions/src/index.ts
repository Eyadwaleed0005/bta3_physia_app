import {initializeApp} from "firebase-admin/app";

initializeApp();

export {createStudentProfile} from "./auth/create_student_profile";
export {deleteMyAccount} from "./profile/delete_my_account";
export {updateMyEmail} from "./profile/update_my_email";

export {
  notifyStudentsWhenCoursePublished,
} from "./notifications/notify_course_published";

export {
  cleanupCourseNotifications,
} from "./notifications/cleanup_course_notifications";

export {
  notifyStudentsWhenLiveSessionPublished,
} from "./notifications/notify_live_session_published";

export {
  notifyStudentsWhenExamPublished,
} from "./notifications/notify_exam_published";

export {startExamAttempt} from "./exams/start_exam_attempt";
export {getStudentExam} from "./exams/get_student_exam";
export {submitExamAttempt} from "./exams/submit_exam_attempt";
