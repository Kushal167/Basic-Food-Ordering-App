import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../tables/providers/tables_provider.dart';
import '../providers/order_provider.dart';

void showAttendantSheet({
  required BuildContext context,
  required VoidCallback onSelected,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _AttendantSheetBody(onSelected: onSelected),
  );
}

class _AttendantSheetBody extends ConsumerStatefulWidget {
  final VoidCallback onSelected;

  const _AttendantSheetBody({required this.onSelected});

  @override
  ConsumerState<_AttendantSheetBody> createState() =>
      _AttendantSheetBodyState();
}

class _AttendantSheetBodyState extends ConsumerState<_AttendantSheetBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;
      ref.read(orderProvider.notifier).clearSelectedAttendant();
      ref.read(orderProvider.notifier).loadBaseData(outletId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderProvider);
    final attendants = state.baseData?.attendants ?? [];

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.55,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Attendant',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : attendants.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('No attendants found.'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onSelected();
                            },
                            child: const Text('Continue'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: attendants.length,
                      itemBuilder: (context, index) {
                        final attendant = attendants[index];
                        final isSelected =
                            state.selectedAttendant?.id == attendant.id;

                        return Card(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.08)
                              : AppColors.surface,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.12,
                              ),
                              child: const Icon(
                                Icons.person,
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              attendant.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                  )
                                : const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              ref
                                  .read(orderProvider.notifier)
                                  .selectAttendant(attendant);
                              Navigator.pop(context);
                              widget.onSelected();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
