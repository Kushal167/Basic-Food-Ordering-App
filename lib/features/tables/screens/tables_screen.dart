import 'package:basic/core/widgets/custom_app_bar.dart';
import 'package:basic/features/orders/widgets/attendant_sheet.dart';
// import 'package:basic/features/auth/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../models/table_model.dart';
import '../providers/tables_provider.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../../menu/screens/menu_screen.dart';

import '../../orders/screens/order_screen.dart';

class TablesScreen extends ConsumerWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tablesProvider);
    final outletName = state.selectedOutlet?.outletName ?? 'Tables';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: outletName,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.logout),
          //   onPressed: () => ref.read(authProvider.notifier).logout(),
          // ),
        ],
      ),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, TableState state) {
    // if loading show progress indicator
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // if tables = empty
    if (state.tables.isEmpty) {
      return const Center(child: Text('No tables found.'));
    }

    // Build dynamic tabs: ['All', 'Coffee Shop', 'Restaurant', 'General', 'Garden']
    final uniqueAreas = state.tables
        .map((t) => t.areaName.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    final tabs = ['All', ...uniqueAreas];

    return DefaultTabController(
      key: ValueKey(tabs.length),
      length: tabs.length,
      child: Column(
        children: [
          Material(
            color: AppColors.primary,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              tabs: tabs.map((area) => Tab(text: area)).toList(),
            ),
          ),
          Expanded(
            // Filtering the tables according to area
            child: TabBarView(
              children: tabs.map((area) {
                final filtered = area == 'All'
                    ? state.tables
                    : state.tables
                          .where((t) => t.areaName.trim() == area)
                          .toList();
                return _buildTableGrid(context, ref, filtered);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableGrid(
    BuildContext context,
    WidgetRef ref,
    List<TableModel> tables,
  ) {
    // adding a pull to refresh
    // displaying all the tables in grid view
    return RefreshIndicator(
      onRefresh: () => ref.read(tablesProvider.notifier).refreshTables(),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.95,
        ),
        itemCount: tables.length,
        itemBuilder: (context, index) {
          final table = tables[index];
          final isOccupied = table.isOrderProcessing;

          // busy tables are shown yellow and free tables are shown green
          final color = isOccupied ? AppColors.warning : AppColors.sucess;

          return Card(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: color, width: 1.5),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                showAttendantSheet(
                  context: context,
                  onSelected: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => table.isOrderProcessing
                            ? OrderScreen(table: table)
                            : MenuScreen(table: table),
                      ),
                    );
                  },
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            table.tableName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          height: 50,
                          width: 45,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset(
                            isOccupied
                                ? 'assets/icons/table-occupied.svg'
                                : 'assets/icons/table-empty.svg',
                            height: 25,
                            width: 25,
                            colorFilter: ColorFilter.mode(
                              color,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      table.areaName,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      isOccupied
                          ? 'Occupied (Cover: ${table.cover})'
                          : 'Free (${table.optimumPax} seats)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
