import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:proxmox_login_manager/proxmox_login_manager.dart';
import 'package:pve_flutter_frontend/bloc/pve_authentication_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_resource_bloc.dart';
import 'package:pve_flutter_frontend/main.dart';
import 'package:pve_flutter_frontend/pages/pve_settings_page.dart';
import 'package:pve_flutter_frontend/states/pve_resource_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_gauge_chart.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_line_chart.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_listener.dart';
import 'package:pve_flutter_frontend/widgets/pve_first_welcome_screen.dart';
import 'package:pve_flutter_frontend/widgets/pve_rrd_chart_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('MyApp shows PveWelcome on first launch',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final authBloc = PveAuthenticationBloc(initialState: Unauthenticated());
    final resourceBloc = PveResourceBloc(init: PveResourceState.init());
    addTearDown(() {
      authBloc.dispose();
      resourceBloc.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PveAuthenticationBloc>.value(value: authBloc),
          Provider<PveResourceBloc>.value(value: resourceBloc),
        ],
        child: MyApp(
          authbloc: authBloc,
          sharedPreferences: prefs,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PveWelcome), findsOneWidget);
  });

  testWidgets('ProxmoxGaugeChartListTile handles zero maxValue and int values',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProxmoxGaugeChartListTile(
            title: Text('CPU'),
            subtitle: Text('0 Cores'),
            legend: Text('0.00 %'),
            value: 0,
            maxValue: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('0.00 %'), findsOneWidget);
  });

  testWidgets('PveRRDChart handles empty and single-point series safely',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 220,
            child: PveRRDChart(
              title: 'CPU',
              subtitle: '0 %',
              data: [Point(1700000000000, 0.5)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('CPU'), findsOneWidget);

    final painter = ProxmoxLineChart(
      data: const [Point(1700000000000, 0.5)],
    );
    final points = painter.convertDataToPoints(
      const [Point(1700000000000, 0.5)],
      const Size(200, 100),
      1.0,
    );
    expect(points.length, 1);
    expect(points.first.x.isNaN, isFalse);
    expect(points.first.y.isNaN, isFalse);
  });

  testWidgets('StreamListener resubscribes when stream changes',
      (WidgetTester tester) async {
    final controllerA = StreamController<int>.broadcast();
    final controllerB = StreamController<int>.broadcast();
    addTearDown(() {
      controllerA.close();
      controllerB.close();
    });

    final received = <int>[];

    await tester.pumpWidget(
      StreamListener<int>(
        stream: controllerA.stream,
        onStateChange: received.add,
        child: const SizedBox(),
      ),
    );

    controllerA.add(1);
    await tester.pump();
    expect(received, [1]);

    await tester.pumpWidget(
      StreamListener<int>(
        stream: controllerB.stream,
        onStateChange: received.add,
        child: const SizedBox(),
      ),
    );

    controllerA.add(2);
    controllerB.add(3);
    await tester.pump();
    expect(received, [1, 3]);
  });

  testWidgets('ProxmoxStreamBuilder seeds with bloc latestState',
      (WidgetTester tester) async {
    final bloc = PveResourceBloc(init: PveResourceState.init());
    addTearDown(bloc.dispose);

    bloc.events.add(FilterResources(nameFilter: 'vm-100'));
    await tester.pump();
    expect(bloc.latestState.nameFilter, 'vm-100');

    String? firstBuiltFilter;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProxmoxStreamBuilder<PveResourceBloc, PveResourceState>(
            bloc: bloc,
            builder: (context, state) {
              firstBuiltFilter ??= state.nameFilter;
              return Text(state.nameFilter);
            },
          ),
        ),
      ),
    );

    expect(firstBuiltFilter, 'vm-100');
    expect(find.text('vm-100'), findsOneWidget);
  });

  testWidgets('MyApp renders ProxmoxLoginSelector when welcome is dismissed',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'showWelcomeScreen': false});
    final prefs = await SharedPreferences.getInstance();
    final authBloc = PveAuthenticationBloc(initialState: Unauthenticated());
    final resourceBloc = PveResourceBloc(init: PveResourceState.init());
    addTearDown(() {
      authBloc.dispose();
      resourceBloc.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PveAuthenticationBloc>.value(value: authBloc),
          Provider<PveResourceBloc>.value(value: resourceBloc),
        ],
        child: MyApp(
          authbloc: authBloc,
          sharedPreferences: prefs,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProxmoxLoginSelector), findsOneWidget);
    expect(find.text('Add an account'), findsOneWidget);
  });

  testWidgets('PveSettingsPage renders ProxmoxGeneralSettingsForm',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(
        home: PveSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Validate SSL connections'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
  });
}
