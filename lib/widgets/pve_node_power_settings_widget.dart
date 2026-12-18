import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_node_overview_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_node_overview_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';

class PveNodePowerSettings extends StatelessWidget {
  const PveNodePowerSettings({super.key});
  @override
  Widget build(BuildContext context) {
    final bloc = Provider.of<PveNodeOverviewBloc>(context);
    return ProxmoxStreamBuilder<PveNodeOverviewBloc, PveNodeOverviewState>(
      bloc: bloc,
      builder: (context, state) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height / 3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.autorenew),
                    title: const Text(
                      "重启",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("重启节点"),
                    onTap: () => confirmedAction(
                      context,
                      PveClusterResourceAction.reboot,
                      bloc,
                      "reboot",
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.power_settings_new),
                    title: const Text(
                      "关机",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("关闭节点"),
                    onTap: () => confirmedAction(
                      context,
                      PveClusterResourceAction.shutdown,
                      bloc,
                      "shutdown",
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void confirmedAction(
    BuildContext context,
    PveClusterResourceAction action,
    PveNodeOverviewBloc bloc,
    String actionText,
  ) async {
    final actionLabel = switch (actionText) {
      'shutdown' => '关机',
      'reboot' => '重启',
      _ => actionText,
    };
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              contentPadding: const EdgeInsets.fromLTRB(24.0, 12.0, 24.0, 16.0),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('$actionLabel 节点？'),
                  const Icon(Icons.warning),
                ],
              ),
              content: Text(
                '对节点「${bloc.nodeID}」执行$actionLabel可能导致该节点及其所有客户机在较长时间内不可用。',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("取消"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(actionLabel),
                ),
              ],
            );
          },
        ) ??
        false;
    if (confirmed) {
      bloc.events.add(PerformNodeAction(action));
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}
