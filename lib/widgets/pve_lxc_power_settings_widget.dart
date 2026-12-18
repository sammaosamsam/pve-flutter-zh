import 'package:material_ui/material_ui.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_lxc_overview_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_lxc_overview_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';

class PveLxcPowerSettings extends StatelessWidget {
  final PveLxcOverviewBloc? lxcBloc;

  const PveLxcPowerSettings({super.key, this.lxcBloc});
  @override
  Widget build(BuildContext context) {
    return ProxmoxStreamBuilder<PveLxcOverviewBloc, PveLxcOverviewState>(
      bloc: lxcBloc,
      builder: (context, state) {
        final status = state.currentStatus;
        final disableShutdown =
            status?.getLxcStatus() != PveResourceStatusType.running;
        return SafeArea(
          child: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height / 3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (disableShutdown && !(status?.template ?? false))
                    ListTile(
                      leading: const Icon(Icons.play_arrow),
                      title: const Text(
                        "启动",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("启动 LXC 容器"),
                      onTap: () => action(
                        context,
                        PveClusterResourceAction.start,
                        lxcBloc!,
                      ),
                    ),
                  if (!disableShutdown) ...[
                    ListTile(
                      leading: const Icon(Icons.power_settings_new),
                      title: const Text(
                        "关机",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("关闭 LXC 容器"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.shutdown,
                        lxcBloc!,
                        "shutdown",
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.loop),
                      title: const Text(
                        "重启",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("重启 LXC 容器"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.reboot,
                        lxcBloc!,
                        "reboot",
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.stop),
                      title: const Text(
                        "停止",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("停止 LXC 容器"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.stop,
                        lxcBloc!,
                        "stop",
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void action(
    BuildContext context,
    PveClusterResourceAction action,
    PveLxcOverviewBloc bloc,
  ) {
    bloc.events.add(PerformLxcAction(action));
    Navigator.of(context).pop();
  }

  Future<void> confirmedAction(
    BuildContext context,
    PveClusterResourceAction actionType,
    PveLxcOverviewBloc bloc,
    String actionText,
  ) async {
    final actionLabel = switch (actionText) {
      'shutdown' => '关机',
      'reboot' => '重启',
      'stop' => '停止',
      _ => actionText,
    };
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('$actionLabel 容器 ${bloc.guestID}？'),
                const Icon(Icons.warning),
              ],
            ),
            content: Text('确定要对容器「${bloc.guestID}」执行$actionLabel操作吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(actionLabel),
              ),
            ],
          ),
        ) ??
        false;
    if (confirmed && context.mounted) {
      action(context, actionType, bloc);
    }
  }
}
