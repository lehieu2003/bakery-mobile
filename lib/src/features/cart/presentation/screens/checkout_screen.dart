import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bakery_mobile/src/features/membership/presentation/member_discount_label.dart';
import 'package:bakery_mobile/src/core/di/app_providers.dart';
import 'package:bakery_mobile/src/core/di/data_providers.dart';
import 'package:bakery_mobile/src/core/network/connectivity.dart';
import 'package:bakery_mobile/src/features/addresses/domain/models/address.dart';
import 'package:bakery_mobile/src/features/addresses/presentation/controllers/addresses_view_model.dart';
import 'package:bakery_mobile/src/features/cart/domain/models/cart_item.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_bottom_bar.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_customer_card.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_incentives_card.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_order_result_dialog.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_order_summary_card.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_payment_method_card.dart';
import 'package:bakery_mobile/src/features/cart/presentation/widgets/checkout/checkout_pickup_date_card.dart';
import 'package:bakery_mobile/src/features/orders/domain/models/order.dart';
import 'package:bakery_mobile/src/shared/utils/format_utils.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';
import 'package:bakery_mobile/src/shared/utils/error_message.dart';
import 'package:go_router/go_router.dart';
import 'package:bakery_mobile/src/features/navigation/presentation/router/app_routes.dart';

/// Mirrors the per-order limit in bakery-web app/api/incentives/preview.
const int _maxIncentiveCodes = 5;

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  static final _vnPhoneRegex = RegExp(r'^(0|\+84)(3|5|7|8|9)\d{8}$');
  static const _nameDraftKey = 'checkout_draft_name';
  static const _phoneDraftKey = 'checkout_draft_phone';
  static const _addressDraftKey = 'checkout_draft_address';

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _incentiveCtrl = TextEditingController();
  String _paymentMethod = 'COD';
  DeliveryMethod _deliveryMethod = DeliveryMethod.pickup;

  /// Day to collect the cakes baked to order; only asked when the cart has one.
  DateTime? _pickupDate;
  List<String> _selectedIncentiveCodes = const [];
  List<AvailableIncentive> _availableIncentives = const [];
  PreviewIncentiveResult? _previewPricing;
  bool _isLoadingIncentives = false;
  bool _isApplyingIncentive = false;
  String? _incentiveMessage;
  String? _incentiveError;
  SharedPreferences? _prefs;

  /// Id of the saved address picked from the radio list; null when the user
  /// types a manual address. Hand-editing the address text drops the id so
  /// the backend never snapshots a saved address for edited text.
  String? _selectedAddressId;
  String? _selectedAddressLine;

  @override
  void dispose() {
    _nameCtrl.removeListener(_saveDraft);
    _phoneCtrl.removeListener(_saveDraft);
    _addressCtrl.removeListener(_saveDraft);
    _addressCtrl.removeListener(_onAddressTextChanged);
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _incentiveCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(_saveDraft);
    _phoneCtrl.addListener(_saveDraft);
    _addressCtrl.addListener(_saveDraft);
    _addressCtrl.addListener(_onAddressTextChanged);
    _restoreDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIncentivesAndPricing();
      _loadSavedAddresses();
    });
  }

  Future<void> _loadSavedAddresses() async {
    if (ref.read(authViewModelProvider).user == null) return;
    await ref.read(addressesViewModelProvider.notifier).load();
  }

  Future<void> _restoreDraft() async {
    final auth = ref.read(authViewModelProvider);
    final prefs = await SharedPreferences.getInstance();

    final savedName = prefs.getString(_nameDraftKey) ?? '';
    final savedPhone = prefs.getString(_phoneDraftKey) ?? '';
    final savedAddress = prefs.getString(_addressDraftKey) ?? '';
    if (!mounted) return;

    _prefs = prefs;
    // Contact details start from the profile, still editable; what the user
    // already typed here (the draft) wins. Only non-empty values overwrite
    // the fields: an empty draft must not clobber a saved-address selection
    // that was auto-filled in the meantime.
    final profileName = auth.user?.name?.trim() ?? '';
    final profilePhone = auth.user?.phone?.trim() ?? '';
    final name = savedName.isNotEmpty ? savedName : profileName;
    final phone = savedPhone.isNotEmpty ? savedPhone : profilePhone;
    if (name.isNotEmpty) _nameCtrl.text = name;
    if (phone.isNotEmpty) _phoneCtrl.text = phone;
    if (savedAddress.isNotEmpty) _addressCtrl.text = savedAddress;
  }

  void _saveDraft() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString(_nameDraftKey, _nameCtrl.text.trim());
    prefs.setString(_phoneDraftKey, _phoneCtrl.text.trim());
    prefs.setString(_addressDraftKey, _addressCtrl.text.trim());
  }

  /// The draft only exists to survive leaving checkout mid-way; once the
  /// order is placed, the name, phone and address must not linger on the
  /// device.
  Future<void> _clearDraft() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_nameDraftKey),
      prefs.remove(_phoneDraftKey),
      prefs.remove(_addressDraftKey),
    ]);
  }

  /// Mirrors the web behavior: any hand edit that no longer matches the
  /// selected saved address line drops the addressId.
  void _onAddressTextChanged() {
    if (_selectedAddressId == null) return;
    final current = _addressCtrl.text.trim();
    if (current != (_selectedAddressLine ?? '').trim()) {
      setState(() {
        _selectedAddressId = null;
        _selectedAddressLine = null;
      });
    }
  }

  void _selectAddress(Address address) {
    final line = address.addressLine;
    setState(() {
      _selectedAddressId = address.id;
      _selectedAddressLine = line;
      _nameCtrl.text = address.fullName;
      _phoneCtrl.text = address.phone;
      _addressCtrl.text = line;
    });
  }

  void _enterAddressManually() {
    setState(() {
      _selectedAddressId = null;
      _selectedAddressLine = null;
      _addressCtrl.clear();
    });
  }

  void _handleAddressesChanged(AddressesState next) {
    // Drop a selection whose address disappeared (deleted in the address
    // book, or on sign-out).
    if (_selectedAddressId != null &&
        !next.items.any((item) => item.id == _selectedAddressId)) {
      setState(() {
        _selectedAddressId = null;
        _selectedAddressLine = null;
      });
      return;
    }
    // Pre-select the default (or first) saved address, but never clobber a
    // restored draft or typed text.
    if (_selectedAddressId == null &&
        _addressCtrl.text.trim().isEmpty &&
        next.items.isNotEmpty) {
      final selected = next.defaultOrFirst();
      if (selected != null) _selectAddress(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartViewModelProvider);
    final auth = ref.watch(authViewModelProvider);
    final orders = ref.watch(ordersViewModelProvider);
    final addresses = ref.watch(addressesViewModelProvider);
    final tier = ref.watch(membershipViewModelProvider).benefits?.currentTier;
    ref.listen(addressesViewModelProvider, (_, next) {
      _handleAddressesChanged(next);
    });
    final subtotal = cart.subtotal;
    final pricing = _previewPricing;
    final membershipDiscount = pricing?.membershipDiscount ?? 0;
    final couponDiscount = pricing?.couponDiscount ?? 0;
    final total = pricing?.total ?? subtotal;
    final isDelivery = _deliveryMethod == DeliveryMethod.delivery;
    // The charged total must never exceed the displayed one: a delivery order
    // waits for the fee-aware preview before it can be placed.
    final isPricingPending =
        _isLoadingIncentives ||
        _isApplyingIncentive ||
        (isDelivery && pricing == null);
    final isOnline = ref.watch(isOnlineProvider);
    final canPlaceOrder =
        !orders.isCreatingOrder && !isPricingPending && isOnline;

    if (cart.items.isEmpty) {
      return const Scaffold(body: Center(child: Text('Giỏ hàng trống')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      bottomNavigationBar: CheckoutBottomBar(
        key: const Key('checkout-bottom-bar'),
        total: total,
        canPlaceOrder: canPlaceOrder,
        isCreatingOrder: orders.isCreatingOrder,
        isOnline: isOnline,
        errorMessage: orders.errorMessage,
        onPlaceOrder: () =>
            _placeOrder(items: cart.items, email: auth.user?.email),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            CheckoutCustomerCard(
              nameController: _nameCtrl,
              phoneController: _phoneCtrl,
              addressController: _addressCtrl,
              phoneValidator: _validatePhone,
              deliveryMethod: _deliveryMethod,
              isCreatingOrder: orders.isCreatingOrder,
              onDeliveryMethodChanged: _changeDeliveryMethod,
              isSignedIn: auth.user != null,
              savedAddresses: addresses.items,
              selectedAddressId: _selectedAddressId,
              onSelectAddress: _selectAddress,
              onEnterAddressManually: _enterAddressManually,
            ),
            if (cart.hasMadeToOrderItems) ...[
              const Gap(AppSpacing.md),
              CheckoutPickupDateCard(
                pickupDate: _pickupDate,
                isCreatingOrder: orders.isCreatingOrder,
                onChanged: (date) => setState(() => _pickupDate = date),
              ),
            ],
            const Gap(AppSpacing.md),
            CheckoutIncentivesCard(
              controller: _incentiveCtrl,
              selectedCodes: _selectedIncentiveCodes,
              availableIncentives: _availableIncentives,
              isLoading: _isLoadingIncentives,
              isApplying: _isApplyingIncentive,
              message: _incentiveMessage,
              error: _incentiveError,
              onApply: () => _applyIncentive(_incentiveCtrl.text),
              onApplyCode: _applyIncentive,
              onRemoveCode: _removeIncentive,
            ),
            const Gap(AppSpacing.md),
            CheckoutPaymentMethodCard(
              paymentMethod: _paymentMethod,
              deliveryMethod: _deliveryMethod,
              isCreatingOrder: orders.isCreatingOrder,
              onChanged: (method) => setState(() => _paymentMethod = method),
            ),
            const Gap(AppSpacing.md),
            CheckoutOrderSummaryCard(
              items: cart.items,
              membershipDiscount: membershipDiscount,
              couponDiscount: couponDiscount,
              isDelivery: isDelivery,
              pricing: pricing,
              isLoadingIncentives: _isLoadingIncentives,
              isApplyingIncentive: _isApplyingIncentive,
              onRetryPricing: _loadIncentivesAndPricing,
              total: total,
              memberDiscountLabel: memberDiscountLabel(
                tierLabel: tier?.label,
                percent: tier?.discountPercent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Vui lòng nhập số điện thoại';
    final normalized = text.replaceAll(RegExp(r'[\s.-]'), '');
    if (!_vnPhoneRegex.hasMatch(normalized)) {
      return 'Số điện thoại không hợp lệ';
    }
    return null;
  }

  Future<void> _placeOrder({
    required List<CartItem> items,
    required String? email,
  }) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Only signed-in users can reference a saved address; the server resolves
    // the addressId against the current user's address book. Pick-up orders
    // carry no address at all.
    final isLoggedIn = ref.read(authViewModelProvider).user != null;
    final isDelivery = _deliveryMethod == DeliveryMethod.delivery;
    final result = await ref
        .read(ordersViewModelProvider.notifier)
        .createOrder(
          customerName: _nameCtrl.text.trim(),
          customerPhone: _phoneCtrl.text.trim().replaceAll(
            RegExp(r'[\s.-]'),
            '',
          ),
          customerEmail: email,
          customerAddress: isDelivery ? _addressCtrl.text.trim() : null,
          addressId: isDelivery && isLoggedIn ? _selectedAddressId : null,
          paymentMethod: _paymentMethod,
          deliveryMethod: _deliveryMethod,
          incentiveCodes: _selectedIncentiveCodes,
          items: items.map((item) => item.toOrderItemPayload()).toList(),
          pickupDate: items.any((item) => item.madeToOrder)
              ? _pickupDate
              : null,
        );

    if (!mounted || result == null) return;

    ref.read(cartViewModelProvider.notifier).clear();
    await _clearDraft();

    await _showOrderResultDialog(result);
    if (!mounted) return;
    // Done shopping: back to the home tab, not to the (now empty) cart.
    context.go(AppRoutes.home);
  }

  Future<void> _showOrderResultDialog(CreateOrderResult result) =>
      showCheckoutOrderResultDialog(context, result);

  Future<void> _loadIncentivesAndPricing() async {
    if (!mounted) return;
    final cart = ref.read(cartViewModelProvider);
    if (cart.items.isEmpty) return;

    setState(() {
      _isLoadingIncentives = true;
      _incentiveError = null;
    });

    try {
      final repository = ref.read(orderRepositoryProvider);
      final contextItems = _cartContextPayload(cart.items);
      final results = await Future.wait([
        repository.previewIncentives(
          deliveryMethod: _deliveryMethod,
          incentiveCodes: _selectedIncentiveCodes,
          items: contextItems,
        ),
        repository.getAvailableIncentives(
          subtotal: cart.subtotal,
          cart: contextItems,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _previewPricing = results[0] as PreviewIncentiveResult;
        _availableIncentives = results[1] as List<AvailableIncentive>;
        _isLoadingIncentives = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingIncentives = false;
        _incentiveError = userErrorMessage(error);
      });
    }
  }

  Future<void> _applyIncentive(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _incentiveError = 'Vui lòng nhập mã giảm giá.';
        _incentiveMessage = null;
      });
      return;
    }

    final nextCodes = {..._selectedIncentiveCodes, code}.toList();
    if (nextCodes.length > _maxIncentiveCodes) {
      setState(
        () => _incentiveError = 'Chỉ áp dụng tối đa $_maxIncentiveCodes mã.',
      );
      return;
    }

    await _previewCodes(nextCodes, successMessage: 'Đã áp dụng $code.');
    if (mounted) _incentiveCtrl.clear();
  }

  Future<void> _removeIncentive(String code) async {
    final nextCodes = _selectedIncentiveCodes
        .where((item) => item != code)
        .toList();
    await _previewCodes(nextCodes, successMessage: 'Đã cập nhật mã giảm giá.');
  }

  /// The fee depends on the method, so the quoted pricing is re-fetched; the
  /// stale one is dropped first so it can never be shown or ordered against.
  Future<void> _changeDeliveryMethod(DeliveryMethod method) async {
    if (method == _deliveryMethod) return;
    setState(() {
      _deliveryMethod = method;
      _previewPricing = null;
    });
    await _previewCodes(_selectedIncentiveCodes);
  }

  /// Re-prices the cart for [codes]; [successMessage] is shown only for an
  /// explicit coupon change.
  Future<void> _previewCodes(
    List<String> codes, {
    String? successMessage,
  }) async {
    final cart = ref.read(cartViewModelProvider);
    setState(() {
      _isApplyingIncentive = true;
      _incentiveError = null;
      _incentiveMessage = null;
    });

    try {
      final preview = await ref
          .read(orderRepositoryProvider)
          .previewIncentives(
            deliveryMethod: _deliveryMethod,
            incentiveCodes: codes,
            items: _cartContextPayload(cart.items),
          );
      if (!mounted) return;
      setState(() {
        _selectedIncentiveCodes = codes;
        _previewPricing = preview;
        _isApplyingIncentive = false;
        _incentiveMessage = successMessage == null
            ? null
            : codes.isEmpty
            ? 'Đã bỏ tất cả mã giảm giá.'
            : '$successMessage Giảm: -${_formatMoney(preview.couponDiscount)}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isApplyingIncentive = false;
        _incentiveError = userErrorMessage(error);
      });
    }
  }

  /// Cart lines for the price preview and the offer list. The size matters:
  /// without `variantId` bakery-web prices a cake at its base price.
  List<Map<String, dynamic>> _cartContextPayload(List<CartItem> items) {
    return items
        .map(
          (item) => {
            'productId': item.productId,
            if (item.variantId case final variantId?) 'variantId': variantId,
            'quantity': item.quantity,
          },
        )
        .toList();
  }

  String _formatMoney(double value) {
    return formatVnd(value);
  }
}
