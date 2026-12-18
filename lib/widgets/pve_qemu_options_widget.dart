import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pve_flutter_frontend/bloc/pve_qemu_overview_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_qemu_overview_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';
import 'package:pve_flutter_frontend/widgets/pve_config_forms/pve_config_switch_form.dart';
import 'package:pve_flutter_frontend/widgets/pve_config_list_tile.dart';

class PveQemuOptions extends StatelessWidget {
  final String guestID;
  const PveQemuOptions({super.key, required this.guestID});

  @override
  Widget build(BuildContext context) {
    final bloc = Provider.of<PveQemuOverviewBloc>(context);
    return ProxmoxStreamBuilder<PveQemuOverviewBloc, PveQemuOverviewState>(
      bloc: bloc,
      builder: (context, state) {
        if (state.config != null) {
          final config = state.config!;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SafeArea(
              bottom: kIsWeb || !Platform.isIOS,
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      title: const Text("名称"),
                      subtitle: Text(config.name ?? '虚拟机$guestID'),
                    ),
                    PveConfigListTile<bool>(
                      title: "开机启动",
                      trailingText: config.onboot == true ? '是' : '否',
                      pending: config.getPending('onboot'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('onboot', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "开机启动",
                          value: config.onboot == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('onboot')),
                    ),
                    ListTile(
                      title: const Text("启动/关机顺序"),
                      subtitle: Text(config.startup ?? "默认（任意）"),
                    ),
                    ListTile(
                      title: const Text("操作系统类型"),
                      subtitle: Text(
                        config.ostype != null
                            ? "${config.ostype!.type} ${config.ostype!.description}"
                            : "其他",
                      ),
                    ),
                    //TODO add better ui component e.g. collapseable
                    ListTile(
                      title: const Text("启动设备"),
                      subtitle: Text(config.boot ?? '磁盘、网络、USB'),
                    ),
                    PveConfigListTile<bool>(
                      title: "使用平板作为指针设备",
                      trailingText: config.tablet == true ? '是' : '否',
                      pending: config.getPending('tablet'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('tablet', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "使用平板作为指针设备",
                          value: config.tablet == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('tablet')),
                    ),
                    ListTile(
                      title: const Text("热插拔"),
                      subtitle: Text(config.hotplug ?? 'disk,network,usb'),
                    ),
                    PveConfigListTile<bool>(
                      title: "ACPI 支持",
                      trailingText: config.acpi == true ? '是' : '否',
                      pending: config.getPending('acpi'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('acpi', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "ACPI 支持",
                          value: config.acpi == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('acpi')),
                    ),
                    PveConfigListTile<bool>(
                      title: "KVM 硬件虚拟化",
                      trailingText: config.kvm == true ? '是' : '否',
                      pending: config.getPending('kvm'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('kvm', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "KVM 硬件虚拟化",
                          value: config.kvm == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('kvm')),
                    ),
                    PveConfigListTile<bool>(
                      title: "启动时冻结 CPU",
                      trailingText: config.freeze == true ? '是' : '否',
                      pending: config.getPending('freeze'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('freeze', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "启动时冻结 CPU",
                          value: config.freeze == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('freeze')),
                    ),
                    PveConfigListTile<bool>(
                      title: "RTC 使用本地时间",
                      trailingText: config.localtime == true ? '是' : '否',
                      pending: config.getPending('localtime'),
                      onSubmit: (v) =>
                          bloc.events.add(UpdateQemuConfigBool('localtime', v)),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "RTC 使用本地时间",
                          value: config.localtime == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () =>
                          bloc.events.add(RevertPendingQemuConfig('localtime')),
                    ),
                    ListTile(
                      title: const Text("RTC 启动日期"),
                      subtitle: Text(config.startdate ?? 'now'),
                    ),
                    ListTile(
                      title: const Text("SMBIOS 设置（type1）"),
                      subtitle: Text(config.smbios1 ?? ''),
                    ),
                    //Todo enhance UI
                    ListTile(
                      title: const Text("QEMU 客户机代理"),
                      subtitle: Text(config.agent ?? '默认（已禁用）'),
                    ),
                    PveConfigListTile<bool>(
                      title: "保护",
                      trailingText: config.protection == true ? '是' : '否',
                      pending: config.getPending('protection'),
                      onSubmit: (v) => bloc.events.add(
                        UpdateQemuConfigBool('protection', v),
                      ),
                      editorBuilder: (_, controller) {
                        return PveConfigSwitchForm(
                          title: "保护",
                          value: config.protection == true,
                          controller: controller,
                        );
                      },
                      onCancelEdit: () => bloc.events.add(
                        RevertPendingQemuConfig('protection'),
                      ),
                    ),
                    ListTile(
                      title: const Text("SPICE 增强功能"),
                      subtitle: Text(config.spiceEnhancements ?? '无增强功能'),
                    ),
                    ListTile(
                      title: const Text("虚拟机状态存储"),
                      subtitle: Text(config.vmstatestorage ?? '自动'),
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
