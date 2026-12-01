import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_task_log_viewer_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_task_log_viewer_state.dart';
import 'package:pve_flutter_frontend/widgets/pve_console_menu_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_task_log_widget.dart';

Future<T?> showTaskLogBottomSheet<T>(BuildContext context,
    ProxmoxApiClient apiClient, String targetNode, String upid,
    {Widget icon = const Icon(Icons.work),
    Widget jobTitle = const Text('Job')}) async {
  return showModalBottomSheet(
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
    context: context,
    builder: (context) => Provider<PveTaskLogViewerBloc>(
      create: (context) => PveTaskLogViewerBloc(
        apiClient: apiClient,
        init: PveTaskLogViewerState.init(
          targetNode,
          upid: upid,
        ),
      ),
      dispose: (context, bloc) => bloc.dispose(),
      child: PveTaskLogScrollView(
        icon: icon,
        jobTitle: jobTitle,
      ),
    ),
  );
}

Future<T?> showConsoleMenuBottomSheet<T>(BuildContext context,
    ProxmoxApiClient apiClient, String? guestID, String node, String type,
    {bool? allowSpice}) async {
  return showModalBottomSheet(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    context: context,
    builder: (context) => PveConsoleMenu(
      apiClient: apiClient,
      guestID: guestID,
      node: node,
      type: type,
      allowSpice: allowSpice,
    ),
  );
}

class PVEScrollBehavior extends MaterialScrollBehavior {
  // Override behavior methods and getters like dragDevices
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        // what else?
      };
}
