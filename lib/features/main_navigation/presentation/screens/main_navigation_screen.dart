import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/core/constant/main_navigation_tabs.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/widgets/app_toast.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/screens/courses_screen.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_cubit.dart';
import 'package:bta3_physia/features/home/presentation/screens/home_screen.dart';
import 'package:bta3_physia/features/live/presentation/cubit/live_cubit.dart';
import 'package:bta3_physia/features/live/presentation/screens/live_screen.dart';
import 'package:bta3_physia/features/main_navigation/presentation/cubit/bottom_navigation_cubit.dart';
import 'package:bta3_physia/features/main_navigation/presentation/widgets/custom_bottom_nav_bar.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/services/notification_navigation_handler.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/screens/profile_screen.dart';
import 'package:bta3_physia/features/results/presentation/cubit/results_cubit.dart';
import 'package:bta3_physia/features/results/presentation/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    this.initialIndex = MainNavigationTabs.home,
  });

  final int initialIndex;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const _exitWindow = Duration(seconds: 2);

  late final BottomNavigationCubit _bottomNavigationCubit;
  final Map<int, Widget> _openedTabs = {};
  final Stopwatch _exitStopwatch = Stopwatch();

  bool _isExiting = false;

  @override
  void initState() {
    super.initState();

    _bottomNavigationCubit = getIt<BottomNavigationCubit>()
      ..changeIndex(widget.initialIndex.clamp(0, MainNavigationTabs.count - 1));
  }

  Future<void> _handleBack() async {
    if (_isExiting) return;

    if (_bottomNavigationCubit.state != MainNavigationTabs.home) {
      _exitStopwatch.stop();
      _bottomNavigationCubit.changeIndex(MainNavigationTabs.home);
      return;
    }

    if (_exitStopwatch.isRunning && _exitStopwatch.elapsed < _exitWindow) {
      _exitStopwatch.stop();
      _isExiting = true;

      try {
        await SystemNavigator.pop();
      } finally {
        _isExiting = false;
      }

      return;
    }

    _exitStopwatch
      ..reset()
      ..start();

    showAppToast(
      context,
      message: 'اضغط رجوع مرة تانية للخروج من التطبيق',
      icon: null,
      alignment: Alignment.bottomCenter,
      padding: EdgeInsets.only(bottom: 112.h),
      duration: _exitWindow,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BottomNavigationCubit>.value(
          value: _bottomNavigationCubit,
        ),
        BlocProvider<NotificationsCubit>.value(
          value: getIt<NotificationsCubit>(),
        ),
      ],
      child: NotificationNavigationHandler(
        child: BlocListener<BottomNavigationCubit, int>(
          listener: (_, _) => _exitStopwatch.stop(),
          child: PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (!didPop) await _handleBack();
            },
            child: SafeArea(
              child: Scaffold(
                backgroundColor: ColorPalette.screenBackground,
                extendBody: true,
                body: BlocBuilder<BottomNavigationCubit, int>(
                  builder: (context, selectedIndex) {
                    final currentIndex = selectedIndex.clamp(
                      0,
                      MainNavigationTabs.count - 1,
                    );

                    _openedTabs.putIfAbsent(
                      currentIndex,
                      () => _buildScreen(currentIndex),
                    );

                    return IndexedStack(
                      index: currentIndex,
                      sizing: StackFit.expand,
                      children: List.generate(
                        MainNavigationTabs.count,
                        (tabIndex) => TickerMode(
                          enabled: tabIndex == currentIndex,
                          child:
                              _openedTabs[tabIndex] ?? const SizedBox.shrink(),
                        ),
                      ),
                    );
                  },
                ),
                bottomNavigationBar: const CustomBottomNavBar(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(int index) {
    switch (index) {
      case MainNavigationTabs.courses:
        return BlocProvider(
          create: (_) => getIt<CourseCubit>()..load(),
          child: const CoursesScreen(),
        );

      case MainNavigationTabs.live:
        return BlocProvider(
          create: (_) => getIt<LiveCubit>(),
          child: const LiveScreen(),
        );

      case MainNavigationTabs.results:
        return BlocProvider<ResultsCubit>(
          create: (_) => getIt<ResultsCubit>()..refresh(),
          child: const ResultsScreen(),
        );

      case MainNavigationTabs.profile:
        return BlocProvider<ProfileCubit>.value(
          value: getIt<ProfileCubit>(),
          child: const ProfileScreen(),
        );

      case MainNavigationTabs.home:
      default:
        return BlocProvider(
          create: (_) => getIt<HomeCubit>(),
          child: const HomeScreen(),
        );
    }
  }
}
