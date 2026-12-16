import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pve_flutter_frontend/pages/pve_settings_page.dart';
import 'package:pve_flutter_frontend/widgets/pve_first_welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:proxmox_login_manager/proxmox_login_manager.dart';
import 'package:pve_flutter_frontend/bloc/pve_authentication_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_cluster_status_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_lxc_overview_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_node_overview_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_qemu_overview_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_resource_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_task_log_bloc.dart';
import 'package:pve_flutter_frontend/pages/page_not_found.dart';
import 'package:pve_flutter_frontend/pages/main_layout_slim.dart';
import 'package:pve_flutter_frontend/states/pve_cluster_status_state.dart';
import 'package:pve_flutter_frontend/states/pve_lxc_overview_state.dart';
import 'package:pve_flutter_frontend/states/pve_node_overview_state.dart';
import 'package:pve_flutter_frontend/states/pve_qemu_overview_state.dart';
import 'package:pve_flutter_frontend/states/pve_resource_state.dart';
import 'package:pve_flutter_frontend/states/pve_task_log_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_listener.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart'
    as proxclient;

import 'package:pve_flutter_frontend/bloc/proxmox_global_error_bloc.dart';
import 'package:pve_flutter_frontend/widgets/pve_lxc_overview.dart';
import 'package:pve_flutter_frontend/widgets/pve_node_overview.dart';
import 'package:pve_flutter_frontend/widgets/pve_qemu_overview.dart';
import 'package:pve_flutter_frontend/widgets/pve_splash_screen.dart';
import 'package:pve_flutter_frontend/utils/proxmox_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PveAuthenticationState initialAuthState = Unauthenticated();
  try {
    final loginStorage = await ProxmoxLoginStorage.fromLocalStorage();
    final apiClient = await loginStorage!.recoverLatestSession();
    initialAuthState = Authenticated(apiClient);
  } catch (e) {
    if (kDebugMode) {
      debugPrint('$e');
    }
    initialAuthState = Unauthenticated();
  }
  final authBloc = PveAuthenticationBloc(initialState: initialAuthState);

  ProxmoxGlobalErrorBloc();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    if (kReleaseMode) ProxmoxGlobalErrorBloc().addError(details.exception);
  };
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  Provider.debugCheckInvalidValueType = null;

  runApp(
    MultiProvider(
      providers: [
        Provider<PveAuthenticationBloc>(
          create: (context) => authBloc,
          dispose: (context, bloc) => bloc.dispose(),
        ),
        Provider<PveResourceBloc>(
          create: (context) => PveResourceBloc(
            init: PveResourceState.init().rebuild(
              (b) => b
                ..typeFilter.replace({'qemu', 'lxc', 'storage'})
                ..statusFilter.replace(proxclient.PveResourceStatusType.values),
            ),
          ),
          dispose: (context, bloc) => bloc.dispose(),
        ),
      ],
      child: MyApp(authbloc: authBloc, sharedPreferences: sharedPreferences),
    ),
  );
}

class MyApp extends StatefulWidget {
  final PveAuthenticationBloc? authbloc;
  final SharedPreferences sharedPreferences;

  const MyApp({super.key, this.authbloc, required this.sharedPreferences});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final authbloc =
        widget.authbloc ?? Provider.of<PveAuthenticationBloc>(context);
    final sharedPreferences = widget.sharedPreferences;
    return StreamListener<PveAuthenticationState>(
      stream: authbloc.state,
      onStateChange: (state) {
        if (state is Authenticated) {
          Provider.of<PveResourceBloc>(context, listen: false)
            ..apiClient = state.apiClient
            ..events.add(PollResources());
        }
        if (state is Unauthenticated) {
          Provider.of<PveResourceBloc>(context, listen: false)
            ..apiClient = null
            ..events.add(ResetFilter());
        }
      },
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Proxmox',
        //themeMode: ThemeMode.dark, // comment in/out to test
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: ProxmoxColors.supportBlue,
            brightness: Brightness.light,
            primary: ProxmoxColors.supportBlue,
            onPrimary: Colors.white,
            primaryContainer: ProxmoxColors.blue900,
            onPrimaryContainer: ProxmoxColors.blue50,
            secondary: ProxmoxColors.orange,
            secondaryContainer: ProxmoxColors.supportLightOrange,
            surface: ProxmoxColors.supportGreyTint50,
            onSurface: Colors.black,
            surfaceContainer: ProxmoxColors.supportGreyTint75,
            onSurfaceVariant: Colors.black,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: ProxmoxColors.grey),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.black),
          ),
          fontFamily: "Open Sans",
          primaryTextTheme: const TextTheme(
            titleLarge: TextStyle(
              fontFamily: "Open Sans",
              fontWeight: FontWeight.w700,
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: ProxmoxColors.supportBlue, // primary
            foregroundColor: Colors.white, // onPrimary
          ),
          textSelectionTheme: TextSelectionThemeData(
            selectionColor: ProxmoxColors.orange.withValues(alpha: 0.4),
            selectionHandleColor: ProxmoxColors.orange,
            cursorColor: ProxmoxColors.orange,
          ),
          tabBarTheme: TabBarThemeData(indicatorColor: ProxmoxColors.orange),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: ProxmoxColors.supportBlue,
            brightness: Brightness.dark,
            primary: ProxmoxColors.supportBlue,
            onPrimary: Colors.white,
            primaryContainer: ProxmoxColors.blue800,
            onPrimaryContainer: ProxmoxColors.blue50,
            surface: ProxmoxColors.greyTint20,
            onSurface: Colors.white,
            secondary: ProxmoxColors.orange,
            secondaryContainer: ProxmoxColors.supportLightOrange,
            surfaceContainer: ProxmoxColors.grey,
            onSurfaceVariant: ProxmoxColors.supportGreyTint75,
          ),
          // flutter has a weird logic where it pulls colors from different
          // scheme properties depending on light/dark mode, avoid that...
          appBarTheme: const AppBarTheme(
            backgroundColor: ProxmoxColors.supportBlue, // primary
            foregroundColor: Colors.white, // onPrimary
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: ProxmoxColors.greyTint80,
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
          ),
          fontFamily: "Open Sans",
          primaryTextTheme: const TextTheme(
            titleLarge: TextStyle(
              fontFamily: "Open Sans",
              fontWeight: FontWeight.w700,
            ),
          ),
          scaffoldBackgroundColor: ProxmoxColors.grey,
          textSelectionTheme: TextSelectionThemeData(
            selectionColor: ProxmoxColors.orange.withValues(alpha: 0.4),
            selectionHandleColor: ProxmoxColors.orange,
            cursorColor: ProxmoxColors.orange,
          ),
          tabBarTheme: TabBarThemeData(indicatorColor: ProxmoxColors.orange),
        ),
        builder: (context, child) {
          return StreamListener(
            stream: ProxmoxGlobalErrorBloc().onError.distinct(),
            onStateChange: (dynamic error) async {
              final overlayContext =
                  _navigatorKey.currentState?.overlay?.context;
              if (overlayContext == null) return;
              if (!ProxmoxGlobalErrorBloc().dialogVisible) {
                ProxmoxGlobalErrorBloc().dialogVisible = true;
                try {
                  await showDialog<String>(
                    context: overlayContext,
                    builder: (BuildContext context) {
                      return StreamBuilder<Object>(
                        stream: ProxmoxGlobalErrorBloc().onError,
                        initialData: error,
                        builder: (context, snapshot) {
                          return AlertDialog(
                            contentPadding: const EdgeInsets.fromLTRB(
                              24.0,
                              12.0,
                              24.0,
                              16.0,
                            ),
                            title: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text('Error'),
                                Icon(Icons.warning),
                              ],
                            ),
                            content: SingleChildScrollView(
                              child: Text(snapshot.data?.toString() ?? ''),
                            ),
                          );
                        },
                      );
                    },
                  );
                } finally {
                  ProxmoxGlobalErrorBloc().dialogVisible = false;
                }
              }
            },
            child: child,
          );
        },
        onGenerateRoute: (context) {
          if (authbloc.state.value is Uninitialized) {
            return MaterialPageRoute(
              builder: (context) => const PveSplashScreen(),
            );
          }
          if (sharedPreferences.getBool('showWelcomeScreen') ?? true) {
            return MaterialPageRoute(builder: (context) => const PveWelcome());
          }

          if (context.name == PveSettingsPage.routePath) {
            return MaterialPageRoute(
              settings: context,
              builder: (context) => PveSettingsPage(),
            );
          }

          if (authbloc.state.value is Unauthenticated ||
              context.name == '/login') {
            return MaterialPageRoute(
              builder: (context) {
                return StreamListener<PveAuthenticationState>(
                  stream: authbloc.state,
                  onStateChange: (state) {
                    if (state is Authenticated) {
                      Navigator.of(context).pushReplacementNamed('/');
                    }
                  },
                  child: ProxmoxLoginSelector(
                    onLogin: (client) => authbloc.events.add(LoggedIn(client)),
                  ),
                );
              },
            );
          }
          if (authbloc.state.value is Authenticated) {
            final state = authbloc.state.value as Authenticated;
            if (PveQemuOverview.routeName.hasMatch(context.name!)) {
              final match = PveQemuOverview.routeName.firstMatch(
                context.name!,
              )!;
              final String nodeID = match.group(1)!;
              final String guestID = match.group(2)!;

              return MaterialPageRoute(
                fullscreenDialog: false,
                settings: context,
                builder: (_) {
                  return MultiProvider(
                    providers: [
                      Provider<PveQemuOverviewBloc>(
                        create: (context) => PveQemuOverviewBloc(
                          guestID: guestID,
                          apiClient: state.apiClient,
                          init: PveQemuOverviewState.init(nodeID),
                        )..events.add(UpdateQemuStatus()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                      Provider<PveTaskLogBloc>(
                        create: (context) =>
                            PveTaskLogBloc(
                                apiClient: state.apiClient,
                                init: PveTaskLogState.init(nodeID),
                              )
                              ..events.add(
                                FilterTasksByGuestID(guestID: guestID),
                              )
                              ..events.add(LoadTasks()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                    ],
                    child: PveQemuOverview(guestID: guestID),
                  );
                },
              );
            }
            if (PveLxcOverview.routeName.hasMatch(context.name!)) {
              final match = PveLxcOverview.routeName.firstMatch(context.name!)!;
              final String nodeID = match.group(1)!;
              final String guestID = match.group(2)!;

              return MaterialPageRoute(
                fullscreenDialog: false,
                settings: context,
                builder: (_) {
                  return MultiProvider(
                    providers: [
                      Provider<PveLxcOverviewBloc>(
                        create: (context) => PveLxcOverviewBloc(
                          guestID: guestID,
                          apiClient: state.apiClient,
                          init: PveLxcOverviewState.init(nodeID),
                        )..events.add(UpdateLxcStatus()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                      Provider<PveTaskLogBloc>(
                        create: (context) =>
                            PveTaskLogBloc(
                                apiClient: state.apiClient,
                                init: PveTaskLogState.init(nodeID),
                              )
                              ..events.add(
                                FilterTasksByGuestID(guestID: guestID),
                              )
                              ..events.add(LoadTasks()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                    ],
                    child: PveLxcOverview(guestID: guestID),
                  );
                },
              );
            }

            if (PveNodeOverview.routeName.hasMatch(context.name!)) {
              final match = PveNodeOverview.routeName.firstMatch(
                context.name!,
              )!;
              final String nodeID = match.group(1)!;
              return MaterialPageRoute(
                fullscreenDialog: false,
                settings: context,
                builder: (context) {
                  final rbloc = Provider.of<PveResourceBloc>(context);
                  return MultiProvider(
                    providers: [
                      Provider<PveNodeOverviewBloc>(
                        create: (context) => PveNodeOverviewBloc(
                          apiClient: state.apiClient,
                          nodeID: nodeID,
                          init: PveNodeOverviewState.init(
                            rbloc.latestState.isStandalone,
                          ),
                        )..events.add(UpdateNodeStatus()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                      Provider<PveTaskLogBloc>(
                        create: (context) => PveTaskLogBloc(
                          apiClient: state.apiClient,
                          init: PveTaskLogState.init(nodeID),
                        )..events.add(LoadTasks()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                    ],
                    child: PveNodeOverview(nodeID: nodeID),
                  );
                },
              );
            }
            switch (context.name) {
              case '/':
                return MaterialPageRoute(
                  fullscreenDialog: true,
                  settings: context,
                  builder: (context) => MultiProvider(
                    providers: [
                      Provider<proxclient.ProxmoxApiClient>.value(
                        value: state.apiClient,
                      ),
                      Provider<PveClusterStatusBloc>(
                        create: (context) => PveClusterStatusBloc(
                          apiClient: state.apiClient,
                          init: PveClusterStatusState.init(),
                        )..events.add(UpdateClusterStatus()),
                        dispose: (context, bloc) => bloc.dispose(),
                      ),
                    ],
                    //TODO add a wide layout option here when it's ready
                    child: const MainLayoutSlim(),
                  ),
                );
              default:
                return MaterialPageRoute(
                  settings: context,
                  builder: (context) {
                    return const NotFoundPage();
                  },
                );
            }
          }
          return MaterialPageRoute(
            settings: context,
            builder: (context) {
              return const NotFoundPage();
            },
          );
        },
        initialRoute: '/',
      ),
    );
  }
}
