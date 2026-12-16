import 'dart:async';

import 'package:pve_flutter_frontend/bloc/proxmox_base_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_cluster_status_state.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';

class PveClusterStatusBloc
    extends ProxmoxBaseBloc<PveClusterStatusEvent, PveClusterStatusState> {
  final ProxmoxApiClient apiClient;
  final PveClusterStatusState init;
  @override
  PveClusterStatusState get initialState => init;
  Timer? updateTimer;
  bool _isUpdating = false;

  @override
  void doOnListen() {
    updateTimer?.cancel();
    updateTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (!isClosed && !_isUpdating) {
        events.add(UpdateClusterStatus());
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

  PveClusterStatusBloc({required this.apiClient, required this.init});

  @override
  Stream<PveClusterStatusState> processEvents(
    PveClusterStatusEvent event,
  ) async* {
    if (event is UpdateClusterStatus) {
      _isUpdating = true;
      try {
        final status = await apiClient.getClusterStatus();
        status.sort((a, b) => a.name.compareTo(b.name));
        yield latestState.rebuild((b) => b..model.replace(status));
      } finally {
        _isUpdating = false;
      }
    }
  }

  @override
  void dispose() {
    updateTimer?.cancel();
    updateTimer = null;
    super.dispose();
  }
}

abstract class PveClusterStatusEvent {}

class UpdateClusterStatus extends PveClusterStatusEvent {}
