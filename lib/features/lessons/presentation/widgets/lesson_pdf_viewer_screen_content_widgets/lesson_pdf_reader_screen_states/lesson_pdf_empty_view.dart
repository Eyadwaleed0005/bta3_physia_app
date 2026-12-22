import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/widgets/app_notice_card.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_pdf_viewer_screen_content_widgets/lesson_pdf_state_layout.dart';
import 'package:flutter/material.dart';

class LessonPdfEmptyView extends StatelessWidget {
  const LessonPdfEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return LessonPdfStateLayout(
      child: AppNoticeCard(
        svgPath: AppImage().emptyBookOpen,
        title: 'لا يوجد ملف للدرس حاليًا',
        message: 'سيظهر ملف الدرس هنا بمجرد إضافته.',
      ),
    );
  }
}
