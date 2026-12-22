import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/shared/widgets/app_text_input_widget.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

/// Same VN phone rule the checkout form and the server enforce.
final _vnPhoneRegex = RegExp(r'^(0|\+84)(3|5|7|8|9)\d{8}$');

class AddressFormSheet extends ConsumerStatefulWidget {
  const AddressFormSheet({super.key, this.existing});

  final Address? existing;

  @override
  ConsumerState<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<AddressFormSheet> {
  static const _maxFieldLength = 200;

  final _formKey = GlobalKey<FormState>();
  late final _fullNameCtrl = TextEditingController(
    text: widget.existing?.fullName ?? '',
  );
  late final _phoneCtrl = TextEditingController(
    text: widget.existing?.phone ?? '',
  );
  late final _streetCtrl = TextEditingController(
    text: widget.existing?.street ?? '',
  );
  late final _wardCtrl = TextEditingController(
    text: widget.existing?.ward ?? '',
  );
  late final _districtCtrl = TextEditingController(
    text: widget.existing?.district ?? '',
  );
  late final _provinceCtrl = TextEditingController(
    text: widget.existing?.province ?? '',
  );
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _wardCtrl.dispose();
    _districtCtrl.dispose();
    _provinceCtrl.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String label) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Vui lòng nhập $label';
    if (text.length > _maxFieldLength) {
      return '$label tối đa $_maxFieldLength ký tự';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Vui lòng nhập số điện thoại';
    final normalized = text.replaceAll(RegExp(r'[\s.-]'), '');
    if (normalized.length > _maxFieldLength) {
      return 'Số điện thoại tối đa $_maxFieldLength ký tự';
    }
    if (!_vnPhoneRegex.hasMatch(normalized)) {
      return 'Số điện thoại chưa hợp lệ';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final vm = ref.read(addressesViewModelProvider.notifier);
    final existing = widget.existing;
    bool ok;
    if (existing == null) {
      final created = await vm.add(
        fullName: _fullNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        street: _streetCtrl.text.trim(),
        ward: _wardCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
      );
      ok = created != null;
    } else {
      ok = await vm.update(
        existing.id,
        fullName: _fullNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        street: _streetCtrl.text.trim(),
        ward: _wardCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        province: _provinceCtrl.text.trim(),
      );
    }

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSaving = false;
      _errorMessage = ref.read(addressesViewModelProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Thêm địa chỉ mới' : 'Sửa địa chỉ',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(AppSpacing.lg),
              AppTextInputWidget(
                controller: _fullNameCtrl,
                labelText: 'Họ và tên',
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.person_outline),
                validator: (value) => _validateRequired(value, 'họ và tên'),
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: _phoneCtrl,
                labelText: 'Số điện thoại',
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.phone_outlined),
                validator: _validatePhone,
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: _streetCtrl,
                labelText: 'Số nhà, tên đường',
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.home_outlined),
                validator: (value) =>
                    _validateRequired(value, 'số nhà, tên đường'),
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: _wardCtrl,
                labelText: 'Phường / Xã',
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.location_city_outlined),
                validator: (value) => _validateRequired(value, 'phường / xã'),
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: _districtCtrl,
                labelText: 'Quận / Huyện',
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.map_outlined),
                validator: (value) => _validateRequired(value, 'quận / huyện'),
              ),
              const Gap(AppSpacing.md),
              AppTextInputWidget(
                controller: _provinceCtrl,
                labelText: 'Tỉnh / Thành phố',
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(Icons.public_outlined),
                validator: (value) =>
                    _validateRequired(value, 'tỉnh / thành phố'),
              ),
              if (_errorMessage != null) ...[
                const Gap(AppSpacing.md),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const Gap(AppSpacing.lg),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu địa chỉ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
