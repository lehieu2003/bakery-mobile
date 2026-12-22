import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';

/// Saved addresses with the same name, phone and address line are one
/// choice; the address book can hold several copies of it. The copy that is
/// already selected ([keepId]) is the one kept.
List<Address> distinctSavedAddresses(
  List<Address> addresses, {
  String? keepId,
}) {
  String keyOf(Address a) => [
    a.fullName,
    a.phone,
    a.addressLine,
  ].map((part) => part.trim().toLowerCase()).join('|');

  final byKey = <String, Address>{};
  for (final address in addresses) {
    final key = keyOf(address);
    final kept = byKey[key];
    if (kept == null || address.id == keepId) byKey[key] = address;
  }
  return byKey.values.toList();
}

/// Lets the customer switch to another saved address, or type one.
Future<void> showCheckoutSavedAddressSheet(
  BuildContext context, {
  required List<Address> addresses,
  required String? selectedAddressId,
  required ValueChanged<Address> onSelect,
  required VoidCallback onEnterManually,
}) {
  final choices = distinctSavedAddresses(addresses, keepId: selectedAddressId);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      void choose(VoidCallback action) {
        Navigator.of(sheetContext).pop();
        action();
      }

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Chọn địa chỉ giao hàng',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final address in choices)
                ListTile(
                  title: Text(
                    address.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${address.phone}\n${address.addressLine}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: address.id == selectedAddressId
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(sheetContext).colorScheme.primary,
                        )
                      : null,
                  onTap: () => choose(() => onSelect(address)),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit_location_alt_outlined),
                title: const Text('Nhập địa chỉ khác'),
                onTap: () => choose(onEnterManually),
              ),
            ],
          ),
        ),
      );
    },
  );
}
