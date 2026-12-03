import '../../features/auth/presentation/pages/auth_stub_page.dart';
import '../../features/guest_save/presentation/guest_save_page.dart';
import '../../features/guest_save/presentation/guest_account_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/app_dependencies.dart';
import '../../features/ai_permission/presentation/ai_permission_gate.dart';
import '../../features/continuation/domain/continuation_repository.dart';
import '../../features/continuation/presentation/continuation_page.dart';
import '../../features/foundation/presentation/pages/foundation_home_page.dart';
import '../../features/onboarding/domain/entities/started_music_session.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_stub_page.dart';
import '../../features/session/presentation/cubit/session_cubit.dart';
import '../../features/session/presentation/pages/session_stub_page.dart';
import '../../features/readings/presentation/reading_library_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';

GoRouter buildAppRouter(AppDependencies dependencies) {
  return GoRouter(
    refreshListenable: dependencies.authRouterNotifier,
    redirect: (context, state) {
      final hasSession = dependencies.authRouterNotifier.isAuthenticated;
      final isProtectedRoute =
          state.matchedLocation == '/readings' ||
          state.matchedLocation == '/session' ||
          state.matchedLocation.startsWith('/session/');

      if (!hasSession && isProtectedRoute) {
        return '/auth';
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => FoundationHomePage(
          config: dependencies.config,
          createLibraryCubit: dependencies.createReadingLibraryCubit,
          guestSaveRepository: dependencies.guestSaveRepository,
        ),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) =>
            state.uri.queryParameters['mode'] == 'sign-in-only'
            ? const AuthStubPage(signInOnly: true)
            : GuestAccountGate(
                key: ValueKey(dependencies.authRepository.currentUser?.id),
                repository: dependencies.guestSaveRepository,
              ),
      ),
      GoRoute(
        path: '/save-reading',
        builder: (context, state) {
          final sessionId = state.uri.queryParameters['session'];
          final version = int.tryParse(
            state.uri.queryParameters['version'] ?? '',
          );
          if (sessionId == null || version == null || version < 1) {
            return GuestAccountGate(
              repository: dependencies.guestSaveRepository,
            );
          }
          return GuestSavePage(
            repository: dependencies.guestSaveRepository,
            sessionId: sessionId,
            version: version,
          );
        },
      ),
      GoRoute(
        path: '/ai-permission',
        builder: (context, state) =>
            AiPermissionGate(createCubit: dependencies.createAiPermissionCubit),
      ),
      GoRoute(
        path: '/readings',
        builder: (context, state) => BlocBuilder<AuthCubit, AuthState>(
          builder: (context, auth) {
            if (auth.user == null) {
              return GuestAccountGate(
                repository: dependencies.guestSaveRepository,
              );
            }
            return BlocProvider(
              key: ValueKey(auth.user!.id),
              create: (_) => dependencies.createReadingLibraryCubit()..load(),
              child: ReadingLibraryPage(
                guestSaveRepository: dependencies.guestSaveRepository,
              ),
            );
          },
        ),
      ),

      GoRoute(
        path: '/onboarding',
        builder: (context, state) => AiPermissionGate(
          createCubit: dependencies.createAiPermissionCubit,
          childBuilder: (context) => BlocProvider<OnboardingCubit>(
            create: (_) => dependencies.createOnboardingCubit(),
            child: OnboardingStubPage(
              songSearchRepository: dependencies.songSearchRepository,
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/session/:sessionId/continuation',
        builder: (context, state) => AiPermissionGate(
          createCubit: dependencies.createAiPermissionCubit,
          childBuilder: (context) => AnimatedBuilder(
            animation: dependencies.authRouterNotifier,
            builder: (context, _) {
              final saved = state.extra;
              if (!dependencies.config.experienceV1 ||
                  saved is! ContinuationContext ||
                  saved.ownerId !=
                      dependencies.authRepository.currentUser?.id ||
                  saved.sessionId != state.pathParameters['sessionId']) {
                return Scaffold(
                  appBar: AppBar(title: const Text('Conversation unavailable')),
                  body: const SafeArea(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Open your saved reading to continue.'),
                    ),
                  ),
                );
              }
              return BlocProvider.value(
                value: dependencies.continuationFor(saved),
                child: const ContinuationPage(),
              );
            },
          ),
        ),
      ),
      GoRoute(
        path: '/session/:sessionId',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          final requested = state.uri.queryParameters['version'];
          final version = requested == null ? null : int.tryParse(requested);
          if (requested != null && (version == null || version < 1)) {
            return const Scaffold(
              body: SafeArea(
                child: Center(
                  child: Text('Choose a valid saved reading version.'),
                ),
              ),
            );
          }
          return AiPermissionGate(
            key: ValueKey((
              'saved-report-permission',
              dependencies.authRepository.currentUser?.id,
              sessionId,
              version,
            )),
            createCubit: () => dependencies.createSavedReadingPermissionCubit(
              sessionId,
              resultVersion: version,
            ),
            childBuilder: (_) => _sessionPage(
              dependencies,
              sessionId,
              resultVersion: version,
              hint: state.extra is StartedMusicSession
                  ? state.extra as StartedMusicSession
                  : null,
            ),
            readOnlyBuilder: (_) => _sessionPage(
              dependencies,
              sessionId,
              savedOnly: true,
              resultVersion: version,
            ),
          );
        },
      ),
      GoRoute(
        path: '/session',
        builder: (context, state) => AiPermissionGate(
          createCubit: dependencies.createAiPermissionCubit,
          childBuilder: (context) => BlocProvider<SessionCubit>(
            create: (_) => dependencies.createSessionCubit(
              startedSession: state.extra is StartedMusicSession
                  ? state.extra as StartedMusicSession
                  : null,
            )..initialize(),
            child: SessionStubPage(
              ownerId: dependencies.authRepository.currentUser?.id,
              guestSaveRepository: dependencies.guestSaveRepository,
              createShareCardCubit: dependencies.createShareCardCubit,

              createArchetypeFeedbackCubit: dependencies.hasResultFeedback
                  ? dependencies.createArchetypeFeedbackCubit
                  : null,
              createFeedbackCubit: dependencies.hasResultFeedback
                  ? dependencies.createResultFeedbackCubit
                  : null,
              createRefineCubit: dependencies.config.experienceV1
                  ? dependencies.createRefineCubit
                  : null,
              createExploreCubit: dependencies.config.experienceV1
                  ? dependencies.createExploreCubit
                  : null,
              shareBaseUrl: dependencies.config.shareBaseUrl,
              startedSession: state.extra is StartedMusicSession
                  ? state.extra as StartedMusicSession
                  : null,
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _sessionPage(
  AppDependencies dependencies,
  String sessionId, {
  bool savedOnly = false,
  int? resultVersion,
  StartedMusicSession? hint,
}) {
  final reference = hint?.sessionId == sessionId
      ? hint!
      : StartedMusicSession.reference(sessionId);
  return BlocProvider<SessionCubit>(
    key: ValueKey((
      dependencies.authRepository.currentUser?.id,
      sessionId,
      savedOnly,
      resultVersion,
    )),
    create: (_) =>
        dependencies.createSessionCubit(startedSession: reference)
          ..initialize(savedOnly: savedOnly, resultVersion: resultVersion),
    child: SessionStubPage(
      ownerId: dependencies.authRepository.currentUser?.id,
      guestSaveRepository: dependencies.guestSaveRepository,
      createShareCardCubit: dependencies.createShareCardCubit,
      createArchetypeFeedbackCubit: dependencies.hasResultFeedback
          ? dependencies.createArchetypeFeedbackCubit
          : null,
      createFeedbackCubit: dependencies.hasResultFeedback
          ? dependencies.createResultFeedbackCubit
          : null,
      createRefineCubit: dependencies.config.experienceV1 && !savedOnly
          ? dependencies.createRefineCubit
          : null,
      createExploreCubit: dependencies.config.experienceV1
          ? dependencies.createExploreCubit
          : null,
      shareBaseUrl: dependencies.config.shareBaseUrl,
      startedSession: reference,
    ),
  );
}
