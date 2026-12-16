import 'package:built_collection/built_collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_authentication_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_resource_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_node_overview_state.dart';
import 'package:pve_flutter_frontend/states/pve_resource_state.dart';

void main() {
  group('PveResourceState', () {
    final node1 = PveClusterResourcesModel(
      (b) => b
        ..id = 'node/pve1'
        ..type = 'node'
        ..node = 'pve1'
        ..status = 'online',
    );
    final node2 = PveClusterResourcesModel(
      (b) => b
        ..id = 'node/pve2'
        ..type = 'node'
        ..node = 'pve2'
        ..status = 'online',
    );
    final vm100 = PveClusterResourcesModel(
      (b) => b
        ..id = 'qemu/100'
        ..type = 'qemu'
        ..node = 'pve1'
        ..name = 'web-server'
        ..vmid = 100
        ..status = 'running',
    );

    test('resourceByID returns null when resource does not exist', () {
      final state = PveResourceState.init();
      expect(state.resourceByID('qemu/999'), isNull);
    });

    test('resourceByID finds existing resource and computes isStandalone', () {
      final singleNodeState = PveResourceState.init().rebuild(
        (b) => b..resources.replace([node1, vm100]),
      );
      expect(singleNodeState.resourceByID('qemu/100'), vm100);
      expect(singleNodeState.isStandalone, isTrue);

      final clusterState = singleNodeState.rebuild(
        (b) => b..resources.add(node2),
      );
      expect(clusterState.isStandalone, isFalse);
    });

    test('filterResources filters by type and name', () {
      final state = PveResourceState.init().rebuild(
        (b) => b
          ..resources.replace([node1, vm100])
          ..typeFilter.replace({'qemu'})
          ..nameFilter = 'web',
      );
      expect(state.filterResources.toList(), [vm100]);
    });
  });

  group('PveNodeOverviewState', () {
    test(
      'allServicesRunning exempts corosync on standalone and masked units',
      () {
        final corosyncStopped = PveNodeServicesModel(
          (b) => b
            ..name = 'corosync'
            ..service = 'corosync'
            ..desc = 'Corosync'
            ..state = 'dead'
            ..unitState = 'disabled',
        );
        final maskedService = PveNodeServicesModel(
          (b) => b
            ..name = 'systemd-timesyncd'
            ..service = 'systemd-timesyncd'
            ..desc = 'NTP'
            ..state = 'dead'
            ..unitState = 'masked',
        );

        final standaloneState = PveNodeOverviewState.init(
          true,
        ).rebuild((b) => b..services.replace([corosyncStopped, maskedService]));
        expect(standaloneState.allServicesRunning, isTrue);

        final clusterState = PveNodeOverviewState.init(false)
            .rebuild((b) => b..services.replace([corosyncStopped]));
        expect(clusterState.allServicesRunning, isFalse);
      },
    );

    test('allDisksHealthy checks OK/PASSED status', () {
      final healthyDisk = PveNodesDisksListModel(
        (b) => b
          ..devPath = '/dev/sda'
          ..health = 'PASSED',
      );
      final failingDisk = PveNodesDisksListModel(
        (b) => b
          ..devPath = '/dev/sdb'
          ..health = 'FAILED',
      );

      final okState = PveNodeOverviewState.init(true)
          .rebuild((b) => b..disks.replace([healthyDisk]));
      expect(okState.allDisksHealthy, isTrue);

      final badState = okState.rebuild((b) => b..disks.add(failingDisk));
      expect(badState.allDisksHealthy, isFalse);
    });
  });

  group('BLoCs', () {
    test(
      'PveAuthenticationBloc supports initialState and transitions',
      () async {
        final bloc = PveAuthenticationBloc(initialState: Uninitialized());
        expect(bloc.latestState, isA<Uninitialized>());

        bloc.events.add(LoggedOut());
        final next = await bloc.state.firstWhere(
          (state) => state is Unauthenticated,
        );
        expect(next, isA<Unauthenticated>());

        bloc.dispose();
        expect(bloc.isClosed, isTrue);
      },
    );

    test(
      'PveResourceBloc applies and resets filters and disposes cleanly',
      () async {
        final bloc = PveResourceBloc(
          init: PveResourceState.init().rebuild(
            (b) => b..typeFilter.replace({'qemu', 'lxc', 'storage'}),
          ),
        );
        expect(bloc.isFiltered, isFalse);

        bloc.events.add(
          FilterResources(
            typeFilter: BuiltSet.from(['qemu']),
            nameFilter: 'db',
          ),
        );
        await bloc.state.firstWhere((s) => s.nameFilter == 'db');
        expect(bloc.isFiltered, isTrue);

        bloc.events.add(ResetFilter());
        await bloc.state.firstWhere((s) => s.nameFilter.isEmpty);
        expect(bloc.isFiltered, isFalse);

        bloc.dispose();
        expect(bloc.isClosed, isTrue);
        expect(bloc.updateTimer, isNull);
      },
    );
  });
}
