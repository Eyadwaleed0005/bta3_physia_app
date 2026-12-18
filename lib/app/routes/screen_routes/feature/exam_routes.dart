import 'dart:async';

import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/core/transition/app_transition.dart';
import 'package:bta3_physia/core/widgets/background/app_screen_backdrop.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_session_entity.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/exams_screen_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/start_exam_screen_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/screens/exam_solve_screen.dart';
import 'package:bta3_physia/features/exams/presentation/screens/exams_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class ExamRoutes {
  const ExamRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.examsScreen:
        final arguments = settings.arguments;
        final gradeId = arguments is String ? arguments.trim() : '';

        return AppTransition.simpleTransition(
          settings: settings,
          screen: BlocProvider<ExamsScreenCubit>(
            create: (_) => getIt<ExamsScreenCubit>(),
            child: _StudentExamsEntry(gradeId: gradeId),
          ),
        );

      case RouteNames.examSolveScreen:
        final session = settings.arguments;

        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) {
            if (session is! StudentExamSessionEntity) {
              return const _ExamRouteFeedback(
                message: 'تعذّر فتح جلسة الامتحان. افتحه من قائمة الامتحانات.',
              );
            }

            return BlocProvider<StartExamScreenCubit>(
              create: (_) {
                final cubit = getIt<StartExamScreenCubit>();
                unawaited(cubit.initialize(session: session));
                return cubit;
              },
              child: const ExamSolveScreen(),
            );
          },
        );

      default:
        return null;
    }
  }
}

class _StudentExamsEntry extends StatefulWidget {
  const _StudentExamsEntry({required this.gradeId});

  final String gradeId;

  @override
  State<_StudentExamsEntry> createState() => _StudentExamsEntryState();
}

class _StudentExamsEntryState extends State<_StudentExamsEntry> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadExams();
  }

  Future<void> _loadExams() async {
    final cubit = context.read<ExamsScreenCubit>();

    final gradeId = widget.gradeId.isNotEmpty
        ? widget.gradeId
        : await _readStudentGradeId();

    if (!mounted || cubit.isClosed) return;

    await cubit.loadExams(gradeId: gradeId);
  }

  Future<String> _readStudentGradeId() async {
    final auth = FirebaseAuth.instance;
    final studentId = auth.currentUser?.uid;

    if (studentId == null) {
      throw StateError('A signed-in student is required.');
    }

    final student = await FirebaseFirestore.instance
        .collection(FirestoreCollections.student)
        .doc(studentId)
        .get();

    if (auth.currentUser?.uid != studentId) {
      throw StateError('The signed-in student changed.');
    }

    final gradeId = student.data()?[FirestoreFields.gradeId];

    if (gradeId is! String || gradeId.trim().isEmpty) {
      throw StateError('The student grade is missing.');
    }

    return gradeId.trim();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ExamRouteFeedback(
            message: 'تعذّر تجهيز قائمة الامتحانات. حاول مرة أخرى.',
            onRetry: () {
              setState(() => _loadFuture = _loadExams());
            },
          );
        }

        return const ExamsScreen();
      },
    );
  }
}

class _ExamRouteFeedback extends StatelessWidget {
  const _ExamRouteFeedback({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppScreenBackdrop(
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  if (onRetry != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: onRetry,
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('رجوع'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
