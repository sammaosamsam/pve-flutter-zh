import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:pve_flutter_frontend/bloc/pve_file_selector_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_migrate_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_node_selector_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_qemu_overview_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_resource_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_storage_selector_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_task_log_bloc.dart';
import 'package:pve_flutter_frontend/bloc/pve_task_log_viewer_bloc.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/states/pve_file_selector_state.dart';
import 'package:pve_flutter_frontend/states/pve_migrate_state.dart';
import 'package:pve_flutter_frontend/states/pve_node_selector_state.dart';
import 'package:pve_flutter_frontend/states/pve_qemu_overview_state.dart';
import 'package:pve_flutter_frontend/states/pve_resource_state.dart';
import 'package:pve_flutter_frontend/states/pve_storage_selector_state.dart';
import 'package:pve_flutter_frontend/states/pve_task_log_state.dart';
import 'package:pve_flutter_frontend/states/pve_task_log_viewer_state.dart';
import 'package:pve_flutter_frontend/utils/utils.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_listener.dart';
import 'package:pve_flutter_frontend/widgets/pve_action_card_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_app_bar.dart';
import 'package:pve_flutter_frontend/widgets/pve_guest_backup_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_guest_overview_header.dart';
import 'package:pve_flutter_frontend/widgets/pve_guest_migrate_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_qemu_options_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_qemu_power_settings_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_resource_data_card_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_task_log_expansiontile_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_task_log_widget.dart';

class PveQemuOverview extends StatelessWidget {
  static final routeName = RegExp(r"\/nodes\/(\S+)\/qemu\/(\d+)");
  final String guestID;

  const PveQemuOverview({super.key, required this.guestID});

  @override
  Widget build(BuildContext context) {
    final bloc = Provider.of<PveQemuOverviewBloc>(context);
    final rBloc = Provider.of<PveResourceBloc>(context);
    final taskBloc = Provider.of<PveTaskLogBloc>(context);
    final width = MediaQuery.of(context).size.width;
    return StreamListener<PveResourceState>(
      stream: rBloc.state,
      onStateChange: (globalResourceState) {
        final guest = globalResourceState.resourceByID('qemu/$guestID');
        if (guest != null && guest.node != bloc.latestState.nodeID) {
          bloc.events.add(Migration(false, guest.node));
        }
      },
      child: ProxmoxStreamBuilder<PveQemuOverviewBloc, PveQemuOverviewState>(
        bloc: bloc,
        builder: (context, state) {
          final status = state.currentStatus;
          final config = state.config;
          final rrdData = state.rrdData;

          return Scaffold(
            appBar: PveAppBar(title: Text(config?.name ?? '虚拟机 $guestID')),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  PveGuestOverviewHeader(
                    background: !(status?.template ?? false)
                        ? PveGuestHeaderRRDPageView(rrdData: rrdData)
                        : const Center(
                            child: Text(
                              "模板",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                    width: width,
                    guestID: guestID,
                    guestStatus: status?.getQemuStatus(),
                    guestName: config?.name ?? '虚拟机 $guestID',
                    guestNodeID: state.nodeID,
                    guestType: 'qemu',
                    ha: status?.ha,
                    template: status?.template ?? false,
                  ),
                  ProxmoxStreamBuilder<PveTaskLogBloc, PveTaskLogState>(
                    bloc: taskBloc,
                    builder: (context, taskState) {
                      if (taskState.tasks.isNotEmpty) {
                        return PveTaskExpansionTile(
                          headerColor: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                          task: taskState.tasks.first,
                          showMorePage: Provider<PveTaskLogBloc>(
                            create: (context) =>
                                PveTaskLogBloc(
                                    apiClient: taskBloc.apiClient,
                                    init: PveTaskLogState.init(state.nodeID),
                                  )
                                  ..events.add(
                                    FilterTasksByGuestID(guestID: guestID),
                                  )
                                  ..events.add(LoadTasks()),
                            dispose: (context, bloc) => bloc.dispose(),
                            child: const PveTaskLog(),
                          ),
                        );
                      }
                      return Container();
                    },
                  ),
                  SizedBox(
                    height: 130,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          if (!(status?.template ?? false))
                            ActionCard.withIcon(
                              '电源设置',
                              Icons.power_settings_new,
                              () => showPowerMenuBottomSheet(context, bloc),
                            ),
                          if (!(status?.template ?? false))
                            ActionCard.withIcon(
                              '控制台',
                              Icons.queue_play_next,
                              () => showConsoleMenuBottomSheet(
                                context,
                                bloc.apiClient,
                                guestID,
                                state.nodeID,
                                'qemu',
                                allowSpice: status?.spice ?? false,
                              ),
                            ),
                          ActionCard.withIcon(
                            '选项',
                            Icons.settings,
                            () =>
                                Navigator.of(context)
                                    .push(_createOptionsRoute(bloc)),
                          ),
                          if (!rBloc.latestState.isStandalone)
                            ActionCard.withFaIcon(
                              '迁移',
                              FontAwesomeIcons.paperPlane,
                              () => Navigator.of(context).push(
                                _createMigrationRoute(
                                  guestID,
                                  state.nodeID,
                                  bloc.apiClient,
                                ),
                              ),
                            ),
                          ActionCard.withFaIcon(
                            '备份',
                            FontAwesomeIcons.floppyDisk,
                            () => Navigator.of(context).push(
                              _createBackupRoute(
                                guestID,
                                state.nodeID,
                                bloc.apiClient,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (config != null)
                    PveResourceDataCardWidget(
                      expandable: false,
                      title: const Text(
                        '硬件',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      children: [
                        ListTile(
                          leading: const FaIcon(FontAwesomeIcons.memory),
                          title: Text('${config.memory}'),
                          subtitle: const Text('内存'),
                          dense: true,
                        ),
                        ListTile(
                          leading: const Icon(Icons.memory),
                          title: Text('${config.cores} 核 ${config.sockets} 插槽'),
                          subtitle: const Text('处理器'),
                          dense: true,
                        ),
                        ListTile(
                          leading: const FaIcon(FontAwesomeIcons.microchip),
                          title: Text(config.bios?.name ?? '默认（SeaBIOS）'),
                          subtitle: const Text('BIOS'),
                          dense: true,
                        ),
                        ListTile(
                          leading: const FaIcon(FontAwesomeIcons.gears),
                          dense: true,
                          title: Text(config.machine ?? '默认（i440fx）'),
                          subtitle: const Text('机器类型'),
                        ),
                        ListTile(
                          leading: const FaIcon(FontAwesomeIcons.database),
                          title: Text(config.scsihw?.name ?? '默认（LSI 53C895A）'),
                          subtitle: const Text('SCSI 控制器'),
                          dense: true,
                        ),
                        if (config.ide != null)
                          for (var ide in config.ide!)
                            ListTile(
                              leading: const FaIcon(
                                FontAwesomeIcons.compactDisc,
                              ),
                              title: Text(ide),
                              subtitle: const Text('CD/DVD 光驱'),
                              dense: true,
                            ),
                        if (config.scsi != null)
                          for (var scsi in config.scsi!)
                            ListTile(
                              leading: const FaIcon(FontAwesomeIcons.hardDrive),
                              title: Text(scsi),
                              subtitle: const Text('硬盘'),
                              dense: true,
                            ),
                        if (config.net != null)
                          for (var net in config.net!)
                            ListTile(
                              leading: const FaIcon(FontAwesomeIcons.ethernet),
                              dense: true,
                              subtitle: const Text('网络设备'),
                              title: Text(net),
                            ),
                      ],
                    ),
                  SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Route _createOptionsRoute(PveQemuOverviewBloc bloc) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => Provider.value(
        value: bloc,
        child: PveQemuOptions(guestID: guestID),
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.fastOutSlowIn),
          ),
          child: child,
        );
      },
    );
  }

  Route _createMigrationRoute(
    String guestID,
    String nodeID,
    ProxmoxApiClient client,
  ) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => MultiProvider(
        providers: [
          Provider<PveMigrateBloc>(
            create: (context) => PveMigrateBloc(
              guestID: guestID,
              apiClient: client,
              init: PveMigrateState.init(nodeID, 'qemu'),
            )..events.add(CheckMigratePreconditions()),
            dispose: (context, bloc) => bloc.dispose(),
          ),
          Provider(
            create: (context) => PveNodeSelectorBloc(
              apiClient: client,
              init: PveNodeSelectorState.init(onlineValidator: true)
                  .rebuild((b) => b..disallowedNodes.replace([nodeID])),
            )..events.add(LoadNodesEvent()),
            dispose: (context, PveNodeSelectorBloc bloc) => bloc.dispose(),
          ),
          Provider(
            create: (context) => PveTaskLogViewerBloc(
              apiClient: client,
              init: PveTaskLogViewerState.init(nodeID),
            ),
            dispose: (context, PveTaskLogViewerBloc bloc) => bloc.dispose(),
          ),
        ],
        child: const PveGuestMigrate(),
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.fastOutSlowIn),
          ),
          child: child,
        );
      },
    );
  }

  Route _createBackupRoute(
    String guestID,
    String nodeID,
    ProxmoxApiClient client,
  ) {
    return MaterialPageRoute(
      builder: (context) => MultiProvider(
        providers: [
          Provider(
            create: (context) => PveStorageSelectorBloc(
              apiClient: client,
              init: PveStorageSelectorState.init(nodeID: nodeID).rebuild(
                (b) => b
                  ..content = PveStorageContentType.backup
                  ..filterActive = true,
              ),
            )..events.add(LoadStoragesEvent()),
            dispose: (context, PveStorageSelectorBloc bloc) => bloc.dispose(),
          ),
          Provider(
            create: (context) => PveFileSelectorBloc(
              apiClient: client,
              init: PveFileSelectorState.init(nodeID: nodeID).rebuild(
                (b) => b
                  ..guestID = int.parse(guestID)
                  ..fileType = PveStorageContentType.backup,
              ),
            )..events.add(LoadStorageContent()),
            dispose: (context, PveFileSelectorBloc bloc) => bloc.dispose(),
          ),
        ],
        child: PveGuestBackupWidget(guestID: guestID),
      ),
    );
  }

  Future<T?> showPowerMenuBottomSheet<T>(
    BuildContext context,
    PveQemuOverviewBloc qemuBloc,
  ) async {
    return showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      context: context,
      builder: (context) =>
          Provider.value(value: qemuBloc, child: const PveQemuPowerSettings()),
    );
  }
}
