import 'package:bta3_physia/core/helper/app_system_ui.dart';
import 'package:bta3_physia/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_pdf_viewer_screen_content_widgets/lesson_pdf_reader_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LessonPdfViewerScreen extends StatelessWidget {
  const LessonPdfViewerScreen({super.key, required this.lesson});

  final LessonEntity lesson;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light(),
      child: AppScreenBackdrop(
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: LessonPdfReaderContent(lessonTitle: lesson.title),
          ),
        ),
      ),
    );
  }
}
