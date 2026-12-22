import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/widgets/app_text_input_widget.dart';

const _deliveryMethodLabels = <DeliveryMethod, String>{
  DeliveryMethod.pickup: 'Nhận tại tiệm',
  DeliveryMethod.delivery: 'Giao tận nơi',
};

/// Checkout contact details: name, phone, delivery method and — for
/// delivery — the saved-address picker and the address field.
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
            if (isDelivery && isSignedIn && savedAddresses.isNotEmpty) ...[
              Text(
                'Địa chỉ đã lưu',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              ...savedAddresses.map(
                (address) => RadioListTile<String>(
                  value: address.id,
                  groupValue: selectedAddressId,
                  onChanged: isCreatingOrder
                      ? null
                      : (_) => onSelectAddress(address),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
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
                ),
              ),
              const Gap(AppSpacing.sm),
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
