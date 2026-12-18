import 'package:built_collection/built_collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/bloc/pve_resource_bloc.dart';
import 'package:pve_flutter_frontend/states/pve_resource_state.dart';
import 'package:pve_flutter_frontend/widgets/proxmox_stream_builder_widget.dart';

class PveMobileResourceFilterSheet extends StatelessWidget {
  const PveMobileResourceFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final rBloc = Provider.of<PveResourceBloc>(context);
    return ProxmoxStreamBuilder<PveResourceBloc, PveResourceState>(
      bloc: rBloc,
      builder: (context, state) => Drawer(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 20.0, 8.0, 0),
                child: ListTile(
                  title: const Text('筛选结果'),
                  trailing: rBloc.isFiltered
                      ? TextButton(
                          onPressed: () => rBloc.events.add(ResetFilter()),
                          child: Text(
                            '重置',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              const Divider(indent: 0, endIndent: 0),
              _PveFilterSheetSection(
                sectionTitle: '类型',
                items: [
                  _ProxmoxResourceFilterListTile(
                    title: '节点',
                    value: state.typeFilter.contains('node'),
                    onChanged: (v) => rBloc.events.add(
                      FilterResources(
                        typeFilter: _addOrRemove(v!, 'node', state.typeFilter),
                      ),
                    ),
                  ),
                  _ProxmoxResourceFilterListTile(
                    title: '虚拟机',
                    value: state.typeFilter.contains('qemu'),
                    onChanged: (v) => rBloc.events.add(
                      FilterResources(
                        typeFilter: _addOrRemove(v!, 'qemu', state.typeFilter),
                      ),
                    ),
                  ),
                  _ProxmoxResourceFilterListTile(
                    title: 'LXC 容器',
                    value: state.typeFilter.contains('lxc'),
                    onChanged: (v) => rBloc.events.add(
                      FilterResources(
                        typeFilter: _addOrRemove(v!, 'lxc', state.typeFilter),
                      ),
                    ),
                  ),
                  _ProxmoxResourceFilterListTile(
                    title: '存储',
                    value: state.typeFilter.contains('storage'),
                    onChanged: (v) => rBloc.events.add(
                      FilterResources(
                        typeFilter: _addOrRemove(
                          v!,
                          'storage',
                          state.typeFilter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              _PveFilterSheetSection(
                sectionTitle: '状态',
                items: [
                  for (var filterItem in [
                    (title: '在线', type: PveResourceStatusType.running),
                    (title: '离线', type: PveResourceStatusType.stopped),
                    (title: '已暂停', type: PveResourceStatusType.paused),
                  ])
                    _ProxmoxResourceFilterListTile(
                      title: filterItem.title,
                      value: state.statusFilter.contains(filterItem.type),
                      onChanged: (v) => rBloc.events.add(
                        FilterResources(
                          statusFilter: _addOrRemove(
                            v!,
                            filterItem.type,
                            state.statusFilter,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  BuiltSet<S> _addOrRemove<S>(bool value, S element, BuiltSet<S> filter) {
    if (value) {
      return filter.rebuild((b) => b..add(element));
    } else {
      return filter.rebuild((b) => b..remove(element));
    }
  }
}

class _PveFilterSheetSection extends StatelessWidget {
  const _PveFilterSheetSection({
    required this.items,
    required this.sectionTitle,
  });

  final List<Widget> items;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          ListTile(
            title: Text(
              sectionTitle,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          ...items,
        ],
      ),
    );
  }
}

class _ProxmoxResourceFilterListTile extends StatelessWidget {
  const _ProxmoxResourceFilterListTile({
    required this.title,
    this.onChanged,
    this.value,
  });

  final String title;
  final ValueChanged<bool?>? onChanged;
  final bool? value;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      title: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface
              .withValues(alpha: 0.75),
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
