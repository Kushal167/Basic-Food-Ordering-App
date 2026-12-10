import 'package:basic/core/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/tables_provider.dart';
import 'tables_screen.dart';

class OutletsScreen extends ConsumerStatefulWidget {
  const OutletsScreen({super.key});

  @override
  ConsumerState<OutletsScreen> createState() => _OutletsScreenState();
}

class _OutletsScreenState extends ConsumerState<OutletsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(tablesProvider.notifier).loadOutlets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tablesProvider);

    // if API call fails:
    ref.listen<TableState>(tablesProvider, (previous, next) {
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
        title: 'Select Outlet',
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(TableState state) {
    // while loading and outlets are empty show loading
    if (state.isLoading && state.outlets.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // after loading if outlets is empty
    if (state.outlets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No clocked-in outlets found.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.read(tablesProvider.notifier).loadOutlets(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // adding a pull to refresh and showing outlets as cards
    return RefreshIndicator(
      onRefresh: () => ref.read(tablesProvider.notifier).loadOutlets(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.outlets.length,
        itemBuilder: (context, index) {
          final outlet = state.outlets[index];
          return Card(
            elevation: 4,
            color: AppColors.surface,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 20,
              ),
              leading: const Icon(
                Icons.storefront,
                color: AppColors.primary,
                size: 40,
              ),
              title: Text(
                outlet.outletName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Code: ${outlet.outletCode}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                ref.read(tablesProvider.notifier).selectOutlet(outlet);
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (_) => const TablesScreen()),
                // );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: const RouteSettings(name: '/tables'),
                    builder: (_) => const TablesScreen(),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
