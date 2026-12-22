import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';
import 'package:bakery_mobile/src/shared/widgets/loading_widget.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/widgets/address_card.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/widgets/address_form_sheet.dart';

/// Bottom space so the last address clears the floating add button.
const double _fabClearance = 88;

class AddressesScreen extends ConsumerStatefulWidget {
  const AddressesScreen({super.key});

  @override
  ConsumerState<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends ConsumerState<AddressesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(addressesViewModelProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(addressesViewModelProvider);
    final notifier = ref.read(addressesViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text('Sổ địa chỉ (${vm.items.length})')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddressForm(),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Thêm địa chỉ'),
      ),
      body: RefreshIndicator(
        onRefresh: notifier.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            _fabClearance,
          ),
          children: [
            if (vm.isLoading && vm.items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.x3l),
                child: LoadingWidget(),
              ),
            if (vm.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  vm.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (!vm.isLoading && vm.items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4l),
                child: Column(
                  children: [
                    const Icon(Icons.location_off_outlined, size: 42),
                    const Gap(AppSpacing.md),
                    const Text('Bạn chưa có địa chỉ nào.'),
                    const Gap(AppSpacing.xs),
                    Text(
                      'Thêm địa chỉ để chọn nhanh khi đặt hàng giao tận nơi.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ...vm.items.map(
              (address) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AddressCard(
                  address: address,
                  isPending: vm.pendingId == address.id,
                  onEdit: () => _openAddressForm(existing: address),
                  onSetDefault: () =>
                      _setDefault(address, isPending: vm.pendingId != null),
                  onDelete: () =>
                      _confirmDelete(address, isPending: vm.pendingId != null),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setDefault(Address address, {required bool isPending}) async {
    if (isPending) return;
    final ok = await ref
        .read(addressesViewModelProvider.notifier)
        .setDefault(address.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Đã đặt làm địa chỉ mặc định.'
              : 'Không thể đặt địa chỉ mặc định.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    Address address, {
    required bool isPending,
  }) async {
    if (isPending) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa địa chỉ?'),
          content: Text('Địa chỉ của ${address.fullName} sẽ bị xóa.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final ok = await ref
        .read(addressesViewModelProvider.notifier)
        .delete(address.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Đã xóa địa chỉ.' : 'Không thể xóa địa chỉ.'),
      ),
    );
  }

  Future<void> _openAddressForm({Address? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddressFormSheet(existing: existing),
    );
    if (saved != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null ? 'Đã thêm địa chỉ mới.' : 'Đã cập nhật địa chỉ.',
        ),
      ),
    );
  }
}
