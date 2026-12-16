import 'package:pve_flutter_frontend/bloc/proxmox_base_bloc.dart';
import 'package:proxmox_dart_api_client/proxmox_dart_api_client.dart';
import 'package:pve_flutter_frontend/states/pve_file_selector_state.dart';

class PveFileSelectorBloc
    extends ProxmoxBaseBloc<PveFileSelectorEvent, PveFileSelectorState> {
  final ProxmoxApiClient apiClient;
  final PveFileSelectorState init;
  List<PveNodesStorageContentModel>? _cachedContent;

  @override
  PveFileSelectorState get initialState => init;

  PveFileSelectorBloc({required this.apiClient, required this.init});

  @override
  Stream<PveFileSelectorState> processEvents(event) async* {
    if (event is LoadStorageContent) {
      if (latestState.storageID != null) {
        _cachedContent = await _fetchStorageContent(latestState);
        final content = _applyFilter(_cachedContent!, latestState.volidFilter);
        yield latestState.rebuild((b) => b..content.replace(content));
      }
    }

    if (event is ChangeStorage) {
      _cachedContent = null;
      yield latestState.rebuild((b) => b..storageID = event.storageId);
      events.add(LoadStorageContent());
    }

    if (event is ToggleGridListView) {
      yield latestState.rebuild((b) => b..gridView = !b.gridView!);
    }

    if (event is ToggleSearch) {
      yield latestState.rebuild((b) => b..search = !b.search!);
      // reset search
      if (!latestState.search) {
        events.add(FilterContent(searchTerm: ''));
      }
    }

    if (event is FilterContent) {
      yield latestState.rebuild((b) => b..volidFilter = event.searchTerm);
      if (_cachedContent != null) {
        final content = _applyFilter(_cachedContent!, event.searchTerm);
        yield latestState.rebuild((b) => b..content.replace(content));
      } else {
        events.add(LoadStorageContent());
      }
    }

    if (event is DeleteFile) {
      try {
        await apiClient.deleteNodeStorageContent(
          latestState.nodeID,
          latestState.storageID!,
          event.volume!,
          delay: 5,
        );
        events.add(LoadStorageContent());
      } on ProxmoxApiException catch (e) {
        yield latestState.rebuild((b) => b..errorMessage = e.message);
        yield latestState.rebuild((b) => b..errorMessage = '');
      }
    }
  }

  Future<List<PveNodesStorageContentModel>> _fetchStorageContent(
    PveFileSelectorState state,
  ) async {
    final data = await apiClient.getNodeStorageContent(
      state.nodeID,
      state.storageID!,
      content: state.fileType,
      vmid: state.guestID,
    );
    return data.toList();
  }

  List<PveNodesStorageContentModel> _applyFilter(
    List<PveNodesStorageContentModel> data,
    String? volidFilter,
  ) {
    if (volidFilter != null && volidFilter.isNotEmpty) {
      return data
          .where((item) => item.volid?.contains(volidFilter) ?? false)
          .toList();
    }
    return data;
  }
}

abstract class PveFileSelectorEvent {}

class LoadStorageContent extends PveFileSelectorEvent {
  LoadStorageContent();
}

class ToggleGridListView extends PveFileSelectorEvent {}

class ChangeNode extends PveFileSelectorEvent {}

class ChangeStorage extends PveFileSelectorEvent {
  final String? storageId;

  ChangeStorage(this.storageId);
}

class ToggleSearch extends PveFileSelectorEvent {}

class FilterContent extends PveFileSelectorEvent {
  final String? searchTerm;

  FilterContent({this.searchTerm});
}

class DeleteFile extends PveFileSelectorEvent {
  final String? volume;

  DeleteFile(this.volume);
}
