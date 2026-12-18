import 'package:bta3_physia/features/live/presentation/cubit/live_cubit.dart';
import 'package:bta3_physia/features/live/presentation/cubit/live_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_available_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_empty_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_failure_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_loading_state.dart';
import 'package:bta3_physia/features/live/presentation/widgets/live_states/live_opening_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LiveBodyForMode extends StatelessWidget {
  const LiveBodyForMode({super.key, required this.state});

  final LiveState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LiveCubit>();

    switch (state.viewMode) {
      case LiveViewMode.loading:
        return const LiveLoadingState();

      case LiveViewMode.failure:
        return LiveFailureState(
          subtitle: state.error?.message ?? 'حدث خطأ أثناء جلب بيانات البث.',
          onRetryPressed: cubit.refresh,
        );

      case LiveViewMode.success:
        final session = state.session;

        if (session == null) {
          return const LiveEmptyState();
        }

        if (state.isOpening) {
          return LiveOpeningState(onReturnPressed: cubit.returnToStream);
        }

        return LiveAvailableState(
          liveTitle: session.title ?? 'بث مباشر',
          teacher: 'مستر جمال',
          platformType: session.platformType,
          onJoinPressed: cubit.joinLive,
        );
    }
  }
}
