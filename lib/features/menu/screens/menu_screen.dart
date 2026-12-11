import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:basic/features/menu/providers/menu_provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../tables/models/table_model.dart';
import '../../tables/providers/tables_provider.dart';
import '../models/menu_item_model.dart';

import '../../orders/screens/order_screen.dart';

class MenuScreen extends ConsumerStatefulWidget {
  final TableModel table;

  const MenuScreen({super.key, required this.table});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  // Controller for the menu search field.
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Reset the cart and search, then load the menu for the selected outlet.
    Future.microtask(() {
      ref.read(menuProvider.notifier).resetCartAndSearch();

      final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;

      ref.read(menuProvider.notifier).loadMenu(outletId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(menuProvider);

    // Show an error message whenever the provider reports a new error.
    ref.listen<MenuState>(menuProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: '${widget.table.tableName} Menu',
        elevation: 0,
      ),
      body: _buildBody(state),
      bottomNavigationBar: _buildCartBar(state),
    );
  }

  // ---------------------------------------------------------------------------
  // Main menu body
  // ---------------------------------------------------------------------------
  Widget _buildBody(MenuState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state.menuItems.isEmpty) {
      return const Center(child: Text('No menu items found.'));
    }

    // Get the unique categories to display in the TabBar.
    final categories = state.menuItems
        .map((item) => item.menuCategory.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();

    final tabs = ['All', ...categories];

    // Filter the menu using the search text.
    final query = (state.searchQuery ?? '').trim().toLowerCase();
    final searchedItems = state.menuItems.where((item) {
      return item.menuName.toLowerCase().contains(query) ||
          item.menuCode.toLowerCase().contains(query) ||
          item.menuCategory.toLowerCase().contains(query);
    }).toList();

    return DefaultTabController(
      key: ValueKey(tabs.join('|')),
      length: tabs.length,
      child: Column(
        children: [
          // Show which table the order is being placed for.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.table_restaurant_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ordering for ${widget.table.tableName}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search menu items by name, code or category.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                ref.read(menuProvider.notifier).setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: 'Search menu items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(menuProvider.notifier).setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear),
                      ),
                filled: true,
                fillColor: AppColors.surface,

                // Remove border when not selected
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),

                // Border when user taps the field
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          ),

          // Category TabBar, styled the same way as the Tables Screen.
          Material(
            color: AppColors.background,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelPadding: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              tabs: tabs.map((category) {
                return Tab(
                  height: 38,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    child: Text(category),
                  ),
                );
              }).toList(),
            ),
          ),

          // Display the menu items belonging to the selected category.
          Expanded(
            child: TabBarView(
              children: tabs.map((category) {
                final items = category == 'All'
                    ? searchedItems
                    : searchedItems
                          .where((item) => item.menuCategory.trim() == category)
                          .toList();

                return _buildMenuList(state, items);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu item list
  // ---------------------------------------------------------------------------
  Widget _buildMenuList(MenuState state, List<MenuItemModel> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No matching items.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final quantity = state.getItemQuantity(item.menuId);

        return Card(
          elevation: 3,
          color: AppColors.surface,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),

            // Tapping the item adds one to its cart quantity.
            onTap: () {
              ref.read(menuProvider.notifier).addToCart(item);
            },
            leading: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.restaurant, color: AppColors.primary),
            ),
            title: Text(
              item.menuName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                '${item.menuCategory} • Rs. ${item.rate.toStringAsFixed(2)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),

            // Show Add when quantity is zero; otherwise show +/- controls.
            trailing: quantity == 0
                ? OutlinedButton(
                    onPressed: () {
                      ref.read(menuProvider.notifier).addToCart(item);
                    },
                    child: const Text('Add'),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: AppColors.error,
                        ),
                        onPressed: () {
                          ref
                              .read(menuProvider.notifier)
                              .decrementFromCart(item.menuId);
                        },
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: AppColors.sucess,
                        ),
                        onPressed: () {
                          ref.read(menuProvider.notifier).addToCart(item);
                        },
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom cart summary
  // ---------------------------------------------------------------------------
  Widget? _buildCartBar(MenuState state) {
    // Only show the cart bar when the cart contains items.
    if (state.cart.isEmpty) return null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.totalCartCount} item(s) selected',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Your order is ready',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                //Navigate to the Order & Pay screen.
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderScreen(table: widget.table),
                  ),
                );
              },
              child: const Text(
                'View Order',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
