import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bakery_mobile/src/core/theme/app_durations.dart';
import 'package:bakery_mobile/src/features/admin/products/domain/models/admin_product.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/controllers/products_admin_view_model.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/screens/product_form_screen.dart';
import 'package:bakery_mobile/src/features/admin/shared/presentation/widgets/admin_paged_list.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/widgets/product_selection_bar.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/widgets/product_category_dropdown.dart';
import 'package:bakery_mobile/src/features/admin/products/presentation/widgets/admin_product_card.dart';

/// Status filter chips: 'Tất cả' plus on-sale / paused.
final List<AdminFilterChip> _statusFilters = [
  const AdminFilterChip(label: 'Tất cả', value: allStatusesFilter),
  const AdminFilterChip(label: 'Đang bán', value: activeStatusFilter),
  const AdminFilterChip(label: 'Tạm ngừng', value: inactiveStatusFilter),
];

/// Admin products list (section "Sản phẩm"): server-side search, client-side
/// status + category filters and infinite scroll. Long-pressing a card
/// enters multi-select mode for bulk delete; the FAB announces the product
/// form coming in phase 4b.
class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  /// Raw text of the search field. Kept here (not read back from the VM's
  /// trimmed, debounced `search`) so rebuilds never overwrite what the admin
  /// is still typing.
  String _searchText = '';
  Timer? _debounce;

  ProductsAdminViewModel get _vm =>
      ref.read(productsAdminViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    _searchText = ref.read(productsAdminViewModelProvider).search;
    Future.microtask(() {
      _vm.load();
      _vm.loadCategories();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchText = value);
    _debounce?.cancel();
    _debounce = Timer(AppDurations.searchDebounce, () => _vm.setSearch(value));
  }

  Future<void> _confirmBulkDelete() async {
    final count = ref.read(productsAdminViewModelProvider).selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Xóa $count sản phẩm?'),
          content: const Text(
            'Các sản phẩm được chọn sẽ bị xóa vĩnh viễn. Sản phẩm đã bị xóa ở '
            'nơi khác sẽ được bỏ qua.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Huỷ'),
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
    // The outcome surfaces as the report snackbar via ref.listen below.
    await _vm.bulkDelete();
  }

  Future<void> _openEditForm(String productId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductFormScreen(productId: productId),
      ),
    );
    _vm.load();
  }

  Future<void> _openCreateForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ProductFormScreen(productId: null),
      ),
    );
    _vm.load();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsAdminViewModelProvider);

    // Errors and bulk-delete outcomes surface as snackbars whenever the
    // paged list itself does not render them (see its footer logic).
    ref.listen<ProductsAdminState>(productsAdminViewModelProvider, (
      prev,
      next,
    ) {
      final report = next.report;
      if (report != null && report != prev?.report) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(report)));
        return;
      }
      final error = next.error;
      if (error == null || error == prev?.error) return;
      if (next.visibleItems.isEmpty || next.hasMore) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    });

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('Thêm sản phẩm'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isSelecting)
            ProductSelectionBar(
              count: state.selectedIds.length,
              isDeleting: state.isDeleting,
              onCancel: _vm.clearSelection,
              onDelete: _confirmBulkDelete,
            ),
          ProductCategoryDropdown(
            categories: state.categories,
            value: state.categoryFilter,
            onChanged: _vm.setCategory,
          ),
          Expanded(
            child: AdminPagedList<AdminProductListItem>(
              items: state.visibleItems,
              isLoading: state.isLoading,
              error: state.error,
              onRetry: _vm.retry,
              isLoadingMore: state.isLoadingMore,
              hasMore: state.hasMore,
              onLoadMore: _vm.loadMore,
              onRefresh: _vm.load,
              itemBuilder: (context, product) => AdminProductCard(
                product: product,
                isSelecting: state.isSelecting,
                isSelected: state.selectedIds.contains(product.id),
                onToggleSelect: () => _vm.toggleSelect(product.id),
                onOpen: () => _openEditForm(product.id),
              ),
              searchHint: 'Tìm sản phẩm…',
              searchText: _searchText,
              onSearchChanged: _onSearchChanged,
              filters: _statusFilters,
              selectedFilter: state.statusFilter ?? allStatusesFilter,
              onFilterSelected: (value) =>
                  _vm.setStatusFilter(value ?? allStatusesFilter),
              emptyText: 'Chưa có sản phẩm',
            ),
          ),
        ],
      ),
    );
  }
}
