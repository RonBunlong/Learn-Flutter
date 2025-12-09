import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_event.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:vibebuy/features/checkout/presentation/pages/order_summary_card.dart';
import 'package:vibebuy/features/checkout/presentation/widgets/khqr_payment_sheet.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/services/payway_service.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItemEntity> items;
  const CheckoutPage({super.key, required this.items});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _selectedPaymentMethod = 'COD';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) =>
          sl<CheckoutBloc>()..add(CheckoutStarted(items: widget.items)),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.checkout)),
        body: BlocConsumer<CheckoutBloc, CheckoutState>(
          listener: (context, state) {
            if (state is CheckoutFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
            if (state is CheckoutSuccess) {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<CartBloc>().add(
                      RemovePurchasedItems(
                        userId: authState.user.id,
                        purchasedItems: state.order.items,
                      ),
                    );
              }
              context.go(AppRoutes.orderConfirmation, extra: state.order);
            }
          },
          builder: (context, state) {
            if (state is CheckoutLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CheckoutInProgress) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.p16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shipping Section
                    _buildShippingSection(context, state, l10n),
                    AppDimensions.verticalSpaceLarge,

                    // Payment Section
                    _buildPaymentSection(context, l10n),
                    AppDimensions.verticalSpaceLarge,

                    Text(l10n.orderSummary,
                        style: Theme.of(context).textTheme.headlineMedium),
                    AppDimensions.verticalSpaceMedium,
                    OrderSummaryCard(state: state),
                  ],
                ),
              );
            }
            return const Center(child: Text('Starting checkout...'));
          },
        ),
        bottomNavigationBar: BlocBuilder<CheckoutBloc, CheckoutState>(
          builder: (context, state) {
            if (state is CheckoutInProgress) {
              final totalAmount = _calculateTotal(state.items);

              return Padding(
                padding: const EdgeInsets.all(AppDimensions.p16),
                child: SafeArea(
                  child: ElevatedButton(
                    onPressed: state.selectedAddress != null
                        ? () => _handlePlaceOrder(context, totalAmount)
                        : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: _selectedPaymentMethod == 'KHQR'
                          ? const Color(0xFFE61D2B)
                          : null,
                    ),
                    child: Text(_selectedPaymentMethod == 'KHQR'
                        ? "Pay with KHQR"
                        : l10n.placeOrder),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildShippingSection(
      BuildContext context, CheckoutInProgress state, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.shippingAddress,
            style: Theme.of(context).textTheme.headlineMedium),
        AppDimensions.verticalSpaceMedium,
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: const Icon(Icons.location_on_outlined, color: Colors.blue),
            title: Text(
              state.selectedAddress?.fullName ?? 'No Address Selected',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(state.selectedAddress != null
                ? '${state.selectedAddress!.addressLine1}, ${state.selectedAddress!.city}'
                : 'Please select a shipping address'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selectedAddress =
                  await context.push<AddressEntity>(AppRoutes.shippingAddress);
              if (selectedAddress != null && context.mounted) {
                context
                    .read<CheckoutBloc>()
                    .add(ShippingAddressSelected(address: selectedAddress));
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.paymentMethod,
            style: Theme.of(context).textTheme.headlineMedium),
        AppDimensions.verticalSpaceMedium,
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              RadioListTile<String>(
                title: const Text("Cash on Delivery"),
                subtitle: const Text("Pay when you receive the item"),
                secondary: const Icon(Icons.money, color: Colors.green),
                value: 'COD',
                groupValue: _selectedPaymentMethod,
                onChanged: (value) =>
                    setState(() => _selectedPaymentMethod = value!),
              ),
              const Divider(height: 1),
              RadioListTile<String>(
                title: const Text("KHQR Payment"),
                subtitle: const Text("Scan with ABA, ACLEDA, etc."),
                secondary:
                    const Icon(Icons.qr_code_scanner, color: Color(0xFFE61D2B)),
                value: 'KHQR',
                groupValue: _selectedPaymentMethod,
                onChanged: (value) =>
                    setState(() => _selectedPaymentMethod = value!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handlePlaceOrder(BuildContext context, double totalAmountUSD) async {
    if (_selectedPaymentMethod == 'KHQR') {
      // 1. Show Loading
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()));

      final payWayService = PayWayService();
      final String tranId = "ORD${DateTime.now().millisecondsSinceEpoch}";

      // Convert USD to KHR (Sandbox usually requires this)
      final double amountInKHR = totalAmountUSD * 4100;

      final String? result = await payWayService.createTransaction(
          tranId: tranId, amount: amountInKHR);

      if (context.mounted) Navigator.pop(context); // Close loading

      if (result != null) {
        // Logic: Try to launch App -> If fail, Extract QR -> Show Sheet

        String? qrToDisplay;
        final Uri deepLinkUri = Uri.parse(result);

        // Check if we can launch the ABA App
        if (await canLaunchUrl(deepLinkUri)) {
          await launchUrl(deepLinkUri, mode: LaunchMode.externalApplication);
          return; // App opened, we are done (user waits there)
        }

        // ⚠️ FALLBACK: App not installed (or Emulator)
        // Extract the 'qrcode' parameter from the link
        // Link format: abamobilebank://...?qrcode=THE_STRING_WE_WANT
        if (deepLinkUri.queryParameters.containsKey('qrcode')) {
          qrToDisplay = deepLinkUri.queryParameters['qrcode'];
        }
        // Handle "QR:" prefix case (from previous service logic)
        else if (result.startsWith("QR:")) {
          qrToDisplay = result.substring(3);
        }

        if (qrToDisplay != null && context.mounted) {
          final isPaid = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => KhqrProfessionalSheet(
              amount: totalAmountUSD,
              qrString: qrToDisplay!,
            ),
          );

          if (isPaid == true && context.mounted) {
            context
                .read<CheckoutBloc>()
                .add(const OrderPlaced(paymentMethod: 'KHQR'));
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Could not generate QR Code.")));
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Connection to PayWay failed.")));
        }
      }
    } else {
      context.read<CheckoutBloc>().add(const OrderPlaced(paymentMethod: 'COD'));
    }
  }

  double _calculateTotal(List<CartItemEntity> items) {
    final subtotal = items.fold(
        0.0, (sum, item) => sum + (item.product.price * item.quantity));

    return subtotal + 2.00;
  }
}
