import 'dart:async';

import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/proxmox_base_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_lxc_overview_state.dart';

class PveLxcOverviewBloc
    extends ProxmoxBaseBloc<PveLxcOverviewEvent, PveLxcOverviewState> {
  final ProxmoxApiClient apiClient;
  final String guestID;
  final PveLxcOverviewState init;
  Timer? updateTimer;
  bool _isUpdating = false;

  @override
  PveLxcOverviewState get initialState => init;

  PveLxcOverviewBloc({
    required this.guestID,
    required this.apiClient,
    required this.init,
  });

  @override
  void doOnListen() {
    updateTimer?.cancel();
    updateTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!isClosed && !_isUpdating) {
        events.add(UpdateLxcStatus());
      }
    });
  }

  @override
  void doOnCancel() {
    if (!hasListener) {
      updateTimer?.cancel();
      updateTimer = null;
    }
  }

  @override
  void dispose() {
    updateTimer?.cancel();
    updateTimer = null;
    super.dispose();
  }

  @override
  Stream<PveLxcOverviewState> processEvents(PveLxcOverviewEvent event) async* {
    if (event is UpdateLxcStatus) {
      _isUpdating = true;
      try {
        final status = await apiClient.getLxcStatusCurrent(
          latestState.nodeID,
          guestID,
        );
        if (status != null) {
          yield latestState.rebuild((b) => b..currentStatus.replace(status));
        }

        final config = await apiClient.getLxcConfig(
          latestState.nodeID,
          guestID,
          current: true,
        );
        if (config != null) {
          yield latestState.rebuild((b) => b..config.replace(config));
        }

        final rrdData = await _preProcessRRDdata();
        yield latestState.rebuild((b) => b..rrdData.replace(rrdData));
      } finally {
        _isUpdating = false;
      }
    }
    if (event is PerformLxcAction) {
      var param = <String, String>{};

      await apiClient.doResourceAction(
        latestState.nodeID,
        guestID,
        'lxc',
        event.action,
        parameters: param,
      );

      yield latestState;
    }
    if (event is Migration) {
      if (!event.inProgress) {
        yield latestState.rebuild((b) => b..nodeID = event.newNodeID);
      }
    }
    if (event is UpdateLxcConfigBool) {
      final node = latestState.nodeID;
      final digest = latestState.config!.digest!;

      try {
        (await apiClient.putRequest('/nodes/$node/lxc/$guestID/config', {
          event.cField: event.paraValue,
          'digest': digest,
        })).validate(false);
        events.add(UpdateLxcStatus());
      } on ProxmoxApiException catch (e) {
        yield latestState.rebuild((b) => b..errorMessage = e.message);
        yield latestState.rebuild((b) => b..errorMessage = '');
      }
    }

    if (event is RevertPendingLxcConfig) {
      final node = latestState.nodeID;
      final digest = latestState.config!.digest!;
      try {
        (await apiClient.putRequest('/nodes/$node/lxc/$guestID/config', {
          'revert': event.cField,
          'digest': digest,
        })).validate(false);
        events.add(UpdateLxcStatus());
      } on ProxmoxApiException catch (e) {
        yield latestState.rebuild((b) => b..errorMessage = e.message);
        yield latestState.rebuild((b) => b..errorMessage = '');
      }
    }
  }

  Future<List<PveGuestRRDdataModel>> _preProcessRRDdata() async {
    final rrddata =
        (await apiClient.getNodeQemuRRDdata(
              latestState.nodeID,
              guestID,
              PveRRDTimeframeType.hour,
            ))
            .map(
              (element) => element.cpu != null
                  ? element.rebuild((e) => e..cpu = e.cpu! * 100)
                  : element,
            )
            .toList();
    return rrddata;
  }
}

abstract class PveLxcOverviewEvent {}

class UpdateLxcStatus extends PveLxcOverviewEvent {}

class PerformLxcAction extends PveLxcOverviewEvent {
  final PveClusterResourceAction action;

  PerformLxcAction(this.action);
}

class Migration extends PveLxcOverviewEvent {
  final bool inProgress;
  final String? newNodeID;

  Migration(this.inProgress, this.newNodeID);
}

class UpdateLxcConfigBool extends PveLxcOverviewEvent {
  final String cField;
  final bool value;
  String get paraValue => value ? '1' : '0';
  UpdateLxcConfigBool(this.cField, this.value);
}

class RevertPendingLxcConfig extends PveLxcOverviewEvent {
  final String cField;

  RevertPendingLxcConfig(this.cField);
}
