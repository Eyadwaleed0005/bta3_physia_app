import 'package:bta3_physia/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_pdf_viewer_screen_content_widgets/lesson_pdf_body.dart';
import 'package:bta3_physia/features/lessons/presentation/widgets/lesson_pdf_viewer_screen_content_widgets/lesson_pdf_reader_header.dart';
import 'package:flutter/material.dart';

class LessonPdfReaderContent extends StatelessWidget {
  const LessonPdfReaderContent({super.key, required this.lessonTitle});

  final String lessonTitle;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: LessonPdfReaderHeader(
        lessonTitle: lessonTitle,
        lessonSubTitle: 'ملف الدرس',
        isLandscape: isLandscape,
      ),
      body: const AppScreenBackdrop(child: LessonPdfBody()),
    );
  }
}
