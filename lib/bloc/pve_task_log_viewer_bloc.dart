import 'dart:async';

import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/proxmox_base_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_task_log_viewer_state.dart';

class PveTaskLogViewerBloc
    extends ProxmoxBaseBloc<PveTaskLogViewerEvent, PveTaskLogViewerState> {
  final ProxmoxApiClient apiClient;
  final PveTaskLogViewerState init;
  @override
  PveTaskLogViewerState get initialState => init;

  PveTaskLogViewerBloc({required this.apiClient, required this.init});

  Timer? updateStatus;
  Timer? updateLog;
  bool _isUpdatingStatus = false;
  bool _isUpdatingLog = false;

  @override
  void doOnListen() {
    updateStatus?.cancel();
    updateStatus = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (latestState.upid != null && !_isUpdatingStatus) {
        events.add(UpdateStatus());
        if (latestState.status?.status == PveTaskLogStatusType.stopped) {
          timer.cancel();
        }
      }
    });

    updateLog?.cancel();
    updateLog = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (latestState.upid != null && !_isUpdatingLog) {
        events.add(UpdateLog());
        if (latestState.status?.status == PveTaskLogStatusType.stopped) {
          timer.cancel();
        }
      }
    });
  }

  @override
  void doOnCancel() {
    if (!hasListener) {
      updateStatus?.cancel();
      updateStatus = null;
      updateLog?.cancel();
      updateLog = null;
    }
  }

  @override
  void dispose() {
    updateStatus?.cancel();
    updateStatus = null;
    updateLog?.cancel();
    updateLog = null;
    super.dispose();
  }

  @override
  Stream<PveTaskLogViewerState> processEvents(
    PveTaskLogViewerEvent event,
  ) async* {
    yield latestState.rebuild((b) => b..isBlank = false);
    if (event is SetTaskUPID) {
      yield latestState.rebuild((b) => b..upid = event.upid);
    }
    if (event is UpdateStatus && latestState.upid != null) {
      _isUpdatingStatus = true;
      yield latestState.rebuild((b) => b..isLoading = true);
      try {
        final taskStatus = await apiClient.getNodeTaskStatus(
          latestState.nodeID,
          latestState.upid!,
        );
        yield latestState.rebuild((b) {
          if (taskStatus != null) {
            b.status.replace(taskStatus);
          }
          b.isLoading = false;
        });
      } catch (_) {
        yield latestState.rebuild((b) => b..isLoading = false);
        rethrow;
      } finally {
        _isUpdatingStatus = false;
      }
    }
    if (event is UpdateLog && latestState.upid != null) {
      _isUpdatingLog = true;
      yield latestState.rebuild((b) => b..isLoading = true);
      try {
        final taskLog = await apiClient.getNodeTaskLog(
          latestState.nodeID,
          latestState.upid!,
          limit: '1000',
        );
        yield latestState.rebuild((b) {
          if (taskLog != null) {
            b.log.replace(taskLog);
          }
          b.isLoading = false;
        });
      } catch (_) {
        yield latestState.rebuild((b) => b..isLoading = false);
        rethrow;
      } finally {
        _isUpdatingLog = false;
      }
    }
  }
}

class PveTaskLogViewerEvent {}

class SetTaskUPID extends PveTaskLogViewerEvent {
  final String? upid;

  SetTaskUPID(this.upid);
}

class UpdateStatus extends PveTaskLogViewerEvent {}

class UpdateLog extends PveTaskLogViewerEvent {}
