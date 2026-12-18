import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pve_flutter_frontend/bloc/pve_lxc_overview_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_lxc_overview_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_config_forms/pve_config_switch_form.dart';
import 'package:pve_flutter_frontend/widgets/pve_config_list_tile.dart';

class PveLxcOptions extends StatelessWidget {
  final PveLxcOverviewBloc? lxcBloc;

  const PveLxcOptions({super.key, this.lxcBloc});
  @override
  Widget build(BuildContext context) {
    return ProxmoxStreamBuilder<PveLxcOverviewBloc, PveLxcOverviewState>(
      bloc: lxcBloc,
      builder: (context, state) {
        final config = state.config;
        if (config != null) {
          return Scaffold(
            appBar: AppBar(),
            body: SafeArea(
              bottom: kIsWeb || !Platform.isIOS,
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      title: const Text("名称"),
                      subtitle: Text(config.hostname ?? '未定义'),
                    ),
                    PveConfigListTile<bool>(
                      title: "开机启动",
                      trailingText: config.onboot == true ? '是' : '否',
                      pending: config.getPending('onboot'),
                      onSubmit: (value) => lxcBloc!.events.add(
                        UpdateLxcConfigBool('onboot', value),
                      ),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "开机启动",
                          value: config.onboot == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          lxcBloc!.events.add(RevertPendingLxcConfig('onboot')),
                    ),
                    ListTile(
                      title: const Text("启动/关机顺序"),
                      subtitle: Text(config.startup ?? "默认（任意）"),
                    ),
                    ListTile(
                      title: const Text("操作系统类型"),
                      subtitle: Text("${config.ostype}"),
                    ),
                    ListTile(
                      title: const Text("架构"),
                      subtitle: Text("${config.arch}"),
                    ),
                    PveConfigListTile<bool>(
                      title: "/dev/console",
                      trailingText: config.console == true ? '是' : '否',
                      pending: config.getPending('console'),
                      onSubmit: (v) => lxcBloc!.events.add(
                        UpdateLxcConfigBool('console', v),
                      ),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "/dev/console",
                          value: config.console == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () => lxcBloc!.events.add(
                        RevertPendingLxcConfig('console'),
                      ),
                    ),
                    ListTile(
                      title: const Text("TTY 数量"),
                      subtitle: Text("${config.tty ?? 2}"),
                    ),
                    ListTile(
                      title: const Text("控制台模式"),
                      subtitle: Text(config.cmode?.name ?? 'tty'),
                    ),
                    PveConfigListTile<bool>(
                      title: "保护",
                      trailingText: config.protection == true ? '是' : '否',
                      pending: config.getPending('protection'),
                      onSubmit: (v) => lxcBloc!.events.add(
                        UpdateLxcConfigBool('protection', v),
                      ),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "保护",
                          value: config.protection == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () => lxcBloc!.events.add(
                        RevertPendingLxcConfig('protection'),
                      ),
                    ),
                    ListTile(
                      title: const Text("非特权"),
                      subtitle: Text(config.unprivileged ?? false ? '是' : '否'),
                    ),
                    ListTile(
                      title: const Text("功能"),
                      subtitle: Text(config.features?.toString() ?? '无'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
