// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/outlet_model.dart';
import '../models/table_model.dart';
import '../repository/tables_repository.dart';

// info about the outlet and tables at a particular moment
class TableState {
  final bool isLoading;
  final List<OutletModel> outlets;
  final OutletModel? selectedOutlet;
  final List<TableModel> tables;
  final String? errorMessage;

  TableState({
    this.isLoading = false,
    this.outlets = const [],
    this.selectedOutlet,
    this.tables = const [],
    this.errorMessage,
  });

  TableState copyWith({
    bool? isLoading,
    List<OutletModel>? outlets,
    OutletModel? selectedOutlet,
    List<TableModel>? tables,
    String? errorMessage,
  }) {
    return TableState(
      isLoading: isLoading ?? this.isLoading,
      outlets: outlets ?? this.outlets,
      selectedOutlet: selectedOutlet ?? this.selectedOutlet,
      tables: tables ?? this.tables,
      errorMessage: errorMessage,
    );
  }
}

class TablesNotifier extends StateNotifier<TableState> {
  final TablesRepository _tablesRepository;

  TablesNotifier(this._tablesRepository) : super(TableState());

  // Load Outlets list first,
  // 1. Load only the list of outlets for OutletsScreen
  Future<void> loadOutlets() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final outlets = await _tablesRepository.getOutlets();
      state = state.copyWith(isLoading: false, outlets: outlets);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // when user picks a different outlet from the dropdown, showing tables from that outlet
  Future<void> selectOutlet(OutletModel outlet) async {
    state = state.copyWith(
      isLoading: true,
      selectedOutlet: outlet,
      errorMessage: null,
    );
    try {
      final tables = await _tablesRepository.getTables(
        outletIdentifier: outlet.identifier,
      );
      state = state.copyWith(isLoading: false, tables: tables);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // Reloading tables for current outlet (PULL TO REFRESH)
  Future<void> refreshTables() async {
    final currentOutlet = state.selectedOutlet;
    if (currentOutlet == null) {
      await loadOutlets();
      return;
    }
    await (selectOutlet(currentOutlet));
  }
}

final tablesProvider = StateNotifierProvider<TablesNotifier, TableState>((ref) {
  final repository = ref.watch(tablesRepositoryProvider);
  return TablesNotifier(repository);
});
