import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_qemu_overview_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_qemu_overview_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';

class PveQemuPowerSettings extends StatelessWidget {
  const PveQemuPowerSettings({super.key});
  @override
  Widget build(BuildContext context) {
    final bloc = Provider.of<PveQemuOverviewBloc>(context);
    return ProxmoxStreamBuilder<PveQemuOverviewBloc, PveQemuOverviewState>(
      bloc: bloc,
      builder: (context, state) {
        final qemuStatus = state.currentStatus?.getQemuStatus();
        final disableShutdown = qemuStatus != PveResourceStatusType.running;
        return SafeArea(
          child: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height / 3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (qemuStatus == PveResourceStatusType.stopped &&
                      !(state.currentStatus!.template ?? false))
                    ListTile(
                      leading: const Icon(Icons.play_arrow),
                      title: const Text(
                        "启动",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("启动 QEMU 虚拟机"),
                      onTap: () =>
                          action(context, PveClusterResourceAction.start, bloc),
                    ),
                  if ([
                        PveResourceStatusType.paused,
                        PveResourceStatusType.suspended,
                        PveResourceStatusType.prelaunch,
                      ].contains(qemuStatus) &&
                      !(state.currentStatus!.template ?? false))
                    ListTile(
                      leading: const Icon(Icons.play_arrow),
                      title: const Text(
                        "恢复",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("恢复 QEMU 虚拟机"),
                      onTap: () => action(
                        context,
                        PveClusterResourceAction.resume,
                        bloc,
                      ),
                    ),
                  if (!disableShutdown) ...[
                    ListTile(
                      leading: const Icon(Icons.power_settings_new),
                      title: const Text(
                        "关机",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("关闭 QEMU 虚拟机"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.shutdown,
                        bloc,
                        "shutdown",
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.autorenew),
                      title: const Text(
                        "重启",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("重启 QEMU 虚拟机"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.reboot,
                        bloc,
                        "reboot",
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.pause),
                      title: const Text(
                        "暂停",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("暂停 QEMU 虚拟机"),
                      onTap: () => action(
                        context,
                        PveClusterResourceAction.suspend,
                        bloc,
                      ),
                    ),
                    ListTile(
                      leading: const FaIcon(FontAwesomeIcons.download),
                      title: const Text(
                        "休眠",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("休眠 QEMU 虚拟机"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.hibernate,
                        bloc,
                        "hibernate",
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.stop),
                      title: const Text(
                        "停止",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("停止 QEMU 虚拟机"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.stop,
                        bloc,
                        "stop",
                      ),
                    ),
                    ListTile(
                      leading: const FaIcon(FontAwesomeIcons.bolt),
                      title: const Text(
                        "重置",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("重置 QEMU 虚拟机"),
                      onTap: () => confirmedAction(
                        context,
                        PveClusterResourceAction.reset,
                        bloc,
                        "reset",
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
    PveQemuOverviewBloc bloc,
  ) {
    bloc.events.add(PerformQemuAction(action));
    Navigator.of(context).pop();
  }

  Future<void> confirmedAction(
    BuildContext context,
    PveClusterResourceAction actionType,
    PveQemuOverviewBloc bloc,
    String actionText,
  ) async {
    final actionLabel = switch (actionText) {
      'shutdown' => '关机',
      'reboot' => '重启',
      'stop' => '停止',
      'reset' => '重置',
      'hibernate' => '休眠',
      _ => actionText,
    };
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('$actionLabel 虚拟机 ${bloc.guestID}？'),
                const Icon(Icons.warning),
              ],
            ),
            content: Text('确定要对虚拟机「${bloc.guestID}」执行$actionLabel操作吗？'),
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
