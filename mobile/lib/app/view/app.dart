import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sola_ui/sola_ui.dart';
import 'package:solacliq/access/data/company_registration_repository.dart';
import 'package:solacliq/app/config/app_config.dart';
import 'package:solacliq/app/dev/demo_local_api.dart';
import 'package:solacliq/app/dev/mock_persona.dart';
import 'package:solacliq/app/dev/quick_forms.dart';
import 'package:solacliq/app/router.dart';
import 'package:solacliq/attendance/data/attendance_repository.dart';
import 'package:solacliq/auth/auth.dart';
import 'package:solacliq/customers/data/customer_repository.dart';
import 'package:solacliq/customers/data/registration_repository.dart';
import 'package:solacliq/expenses/data/expense_repository.dart';
import 'package:solacliq/health/data/health_repository.dart';
import 'package:solacliq/home/data/home_repository.dart';
import 'package:solacliq/install/data/install_repository.dart';
import 'package:solacliq/l10n/l10n.dart';
import 'package:solacliq/leads/data/lead_repository.dart';
import 'package:solacliq/notifications/data/notification_repository.dart';
import 'package:solacliq/profile/data/profile_repository.dart';
import 'package:solacliq/push/push_controller.dart';
import 'package:solacliq/quotes/data/quote_repository.dart';
import 'package:solacliq/tasks/data/task_repository.dart';
import 'package:solacliq/tasks/stamp/photo_stamper.dart';
import 'package:solacliq/tasks/stamp/site_place.dart';
import 'package:solacliq/uploads/data/upload_repository.dart';
import 'package:solacliq/workspace/cubit/workspace_cubit.dart';
import 'package:solacliq/workspace/data/workspace_store.dart';

class App extends StatefulWidget {
  const new({
    required this.config,
    this.dio,
    this.tokenStore,
    this.workspaceStore,
    this.attendanceStore,
    this.push = const NoPushMessaging(),
    super.key,
  });

  final AppConfig config;

  /// For tests: a Dio with a fake adapter. Otherwise one is made for
  /// [config] and closed with the app.
  final Dio? dio;

  /// For tests. Otherwise the phone's secure storage.
  final TokenStore? tokenStore;

  /// For tests. Otherwise the phone's secure storage.
  final WorkspaceStore? workspaceStore;

  /// For tests. Otherwise the phone's secure storage.
  final AttendanceStore? attendanceStore;

  /// Push notifications (F12): Firebase in the real app (the `main_*`
  /// files), none in tests.
  final PushMessaging push;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final Dio _dio;

  /// Sends upload bytes to storage: no base URL, no auth header.
  late final Dio _transfer;
  late final ApiClient _api;
  late final AuthRepository _auth;
  late final HealthRepository _health;
  late final WorkspaceCubit _workspace;
  late final AppRouter _router;
  late final MockPersonaInterceptor _persona;
  late final AppLifecycleListener _lifecycle;
  late final NotificationRepository _notifications;
  late final PushController _push;
  final _pendingSignup = PendingSignup();
  late final QuickForms _quickForms = QuickForms(
    available: widget.config.showDevTools || widget.config.showDemoControls,
  );

  @override
  void initState() {
    super.initState();
    _persona = MockPersonaInterceptor(
      MockPersona.initialFor(
        demo: widget.config.showDemoControls,
        configured: MockPersona.fromDefine(),
      ),
    );
    _dio =
        widget.dio ??
        Dio(
          BaseOptions(
            baseUrl: widget.config.apiBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );
    _transfer = Dio(BaseOptions(connectTimeout: const Duration(seconds: 10)));
    if (widget.config.showDemoControls) {
      _dio.httpClientAdapter = DemoLocalApiAdapter(persona: _persona);
      _transfer.httpClientAdapter = DemoTransferAdapter();
    }
    _api = ApiClient(dio: _dio, interceptors: []);
    _auth = AuthRepository(
      authApi: _api.getAuthApi(),
      profileApi: _api.getProfileApi(),
      store: widget.tokenStore ?? SecureTokenStore(),
    );
    _dio.interceptors.add(AuthInterceptor(repository: _auth, dio: _dio));
    if (widget.config.showDevTools || widget.config.showDemoControls) {
      _dio.interceptors.add(_persona);
    }
    _health = HealthRepository(_api.getSystemApi());
    _workspace = WorkspaceCubit(
      auth: _auth,
      store: widget.workspaceStore ?? SecureWorkspaceStore(),
    );
    _router = AppRouter(widget.config, _workspace);
    _notifications = NotificationRepository(_api.getNotificationsApi());
    _push = PushController(
      messaging: widget.push,
      auth: _auth,
      notifications: _notifications,
      workspace: _workspace,
      router: _router.router,
    );
    unawaited(_push.start());
    // Back in the app: pick up new companies, removals and suspensions.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_auth.refreshAccount()),
    );
    unawaited(_auth.restore());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_push.dispose());
    _router.dispose();
    unawaited(_workspace.close());
    _persona.dispose();
    _quickForms.dispose();
    unawaited(_auth.dispose());
    if (widget.dio == null) _dio.close();
    _transfer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.config),
        RepositoryProvider.value(value: _auth),
        RepositoryProvider.value(value: _health),
        RepositoryProvider.value(value: _persona),
        RepositoryProvider.value(value: _pendingSignup),
        RepositoryProvider.value(value: _quickForms),
        RepositoryProvider(
          create: (_) => CompanyRegistrationRepository(_api.getOnboardingApi()),
        ),
        RepositoryProvider(create: (_) => HomeRepository(_api.getHomeApi())),
        RepositoryProvider(create: (_) => QuoteRepository(_api.getQuotesApi())),
        RepositoryProvider(
          create: (_) => UploadRepository(_api.getUploadsApi(), _transfer),
        ),
        RepositoryProvider(
          create: (_) => ExpenseRepository(_api.getExpensesApi()),
        ),
        RepositoryProvider(
          create: (_) => RegistrationRepository(_api.getCustomersApi()),
        ),
        RepositoryProvider(create: (_) => TaskRepository(_api.getTasksApi())),
        RepositoryProvider(
          create: (_) => PhotoStamper(
            // The demo never goes online.
            SiteLookup(enabled: !widget.config.showDemoControls),
          ),
        ),
        RepositoryProvider(
          create: (_) => AttendanceRepository(
            _api.getAttendanceApi(),
            widget.attendanceStore ?? SecureAttendanceStore(),
          ),
        ),
        RepositoryProvider(
          create: (_) => CustomerRepository(_api.getCustomersApi()),
        ),
        RepositoryProvider(
          create: (_) => ProfileRepository(_api.getProfileApi()),
        ),
        RepositoryProvider(create: (_) => LeadRepository(_api.getLeadsApi())),
        RepositoryProvider(
          create: (_) => InstallRepository(_api.getInstallApi()),
        ),
        RepositoryProvider.value(value: _notifications),
        RepositoryProvider.value(value: _push),
      ],
      child: BlocProvider.value(
        value: _workspace,
        child: MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appName,
          theme: SolaTheme.light(),
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router.router,
          builder: (context, child) {
            final app = child ?? const SizedBox.shrink();
            if (!widget.config.showDemoControls) return app;
            return ColoredBox(
              color: SolaColors.cream,
              child: Column(
                children: [
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.dark,
                    child: ColoredBox(
                      color: SolaColors.tan,
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.paddingOf(context).top,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: SolaSpace.space4,
                            ),
                            child: Center(
                              child: SolaText(
                                'DEMO · Illustrative data',
                                style: SolaTextStyle.eyebrow,
                                color: SolaColors.tanText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: app,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
