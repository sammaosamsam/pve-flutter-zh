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
                        "Start",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Turn on QEMU virtual machine"),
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
                        "Resume",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Resume QEMU virtual machine"),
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
                        "Shutdown",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Shutdown QEMU virtual machine"),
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
                        "Reboot",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Reboot QEMU virtual machine"),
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
                        "Pause",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Pause QEMU virtual machine"),
                      onTap: () => action(
                        context,
                        PveClusterResourceAction.suspend,
                        bloc,
                      ),
                    ),
                    ListTile(
                      leading: const FaIcon(FontAwesomeIcons.download),
                      title: const Text(
                        "Hibernate",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Hibernate QEMU virtual machine"),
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
                        "Stop",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Stop QEMU virtual machine"),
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
                        "Reset",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text("Reset QEMU virtual machine"),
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
    final capitalized = actionText[0].toUpperCase() + actionText.substring(1);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('$capitalized VM ${bloc.guestID}?'),
                const Icon(Icons.warning),
              ],
            ),
            content: Text(
              "Do you really want to $actionText VM '${bloc.guestID}'?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(capitalized),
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
