import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_pickup_info.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_saved_address_sheet.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/app_text_input_widget.dart';

const _deliveryMethodLabels = <DeliveryMethod, String>{
  DeliveryMethod.pickup: 'Nhận tại tiệm',
  DeliveryMethod.delivery: 'Giao tận nơi',
};

/// Checkout contact details: name, phone, delivery method, then either the
/// shop's pick-up details or the delivery address — the chosen saved address
/// with a sheet to change it, and the address field.
class CheckoutCustomerCard extends StatelessWidget {
  const CheckoutCustomerCard({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.phoneValidator,
    required this.deliveryMethod,
    required this.isCreatingOrder,
    required this.onDeliveryMethodChanged,
    required this.isSignedIn,
    required this.savedAddresses,
    required this.selectedAddressId,
    required this.onSelectAddress,
    required this.onEnterAddressManually,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final FormFieldValidator<String> phoneValidator;
  final DeliveryMethod deliveryMethod;
  final bool isCreatingOrder;
  final ValueChanged<DeliveryMethod> onDeliveryMethodChanged;
  final bool isSignedIn;
  final List<Address> savedAddresses;
  final String? selectedAddressId;
  final ValueChanged<Address> onSelectAddress;
  final VoidCallback onEnterAddressManually;

  @override
  Widget build(BuildContext context) {
    final isDelivery = deliveryMethod == DeliveryMethod.delivery;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin khách hàng',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(AppSpacing.md),
            AppTextInputWidget(
              controller: nameController,
              textInputAction: TextInputAction.next,
              labelText: 'Họ tên',
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Vui lòng nhập họ tên';
                }
                return null;
              },
            ),
            const Gap(AppSpacing.md),
            AppTextInputWidget(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              labelText: 'Số điện thoại',
              validator: phoneValidator,
            ),
            const Gap(AppSpacing.md),
            Text(
              'Hình thức nhận hàng',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final method in DeliveryMethod.values)
                  ChoiceChip(
                    label: Text(_deliveryMethodLabels[method]!),
                    selected: deliveryMethod == method,
                    onSelected: isCreatingOrder
                        ? null
                        : (_) => onDeliveryMethodChanged(method),
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            if (!isDelivery) const CheckoutPickupInfo(),
            if (isDelivery && isSignedIn && savedAddresses.isNotEmpty) ...[
              _SavedAddressSummary(
                selected: savedAddresses
                    .where((address) => address.id == selectedAddressId)
                    .firstOrNull,
                onChange: isCreatingOrder
                    ? null
                    : () => showCheckoutSavedAddressSheet(
                        context,
                        addresses: savedAddresses,
                        selectedAddressId: selectedAddressId,
                        onSelect: onSelectAddress,
                        onEnterManually: onEnterAddressManually,
                      ),
              ),
              const Gap(AppSpacing.md),
            ],
            if (isDelivery)
              AppTextInputWidget(
                controller: addressController,
                minLines: 2,
                maxLines: 3,
                labelText: 'Địa chỉ giao hàng',
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Vui lòng nhập địa chỉ giao hàng'
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// The saved address the order goes to, or — when the customer is typing
/// one — a way back to the saved ones.
class _SavedAddressSummary extends StatelessWidget {
  const _SavedAddressSummary({required this.selected, required this.onChange});

  final Address? selected;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final address = selected;
    final textTheme = Theme.of(context).textTheme;
    if (address == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onChange,
          icon: const Icon(Icons.bookmark_border),
          label: const Text('Chọn từ địa chỉ đã lưu'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Địa chỉ đã lưu',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge,
                  ),
                  Text(address.phone, style: textTheme.bodyMedium),
                ],
              ),
            ),
            TextButton(onPressed: onChange, child: const Text('Đổi')),
          ],
        ),
      ],
    );
  }
}
