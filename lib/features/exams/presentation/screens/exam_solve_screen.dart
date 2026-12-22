import 'package:bta3_physia/core/helper/app_system_ui.dart';
import 'package:bta3_physia/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia/features/exams/presentation/widgets/exam_solve_screen_content_widgets/exam_solve_screen_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExamSolveScreen extends StatelessWidget {
  const ExamSolveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.light(),
      child: AppScreenBackdrop(
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: const ExamSolveScreenContent(),
          ),
        ),
      ),
    );
  }
}
