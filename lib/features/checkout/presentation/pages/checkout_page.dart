import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
import 'package:vibebuy/l10n/app_localizations.dart';

class CheckoutPage extends StatelessWidget {
  final List<CartItemEntity> items;
  const CheckoutPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => sl<CheckoutBloc>()..add(CheckoutStarted(items: items)),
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
                padding: const EdgeInsets.all(AppDimensions.p8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShippingSection(context, state, l10n),
                    AppDimensions.verticalSpaceLarge,
                    _buildPaymentSection(context, l10n),
                    AppDimensions.verticalSpaceLarge,
                    Text(l10n.orderSummary, style: Theme.of(context).textTheme.headlineMedium),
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
              return Padding(
                padding: const EdgeInsets.all(AppDimensions.p8),
                child: ElevatedButton(
                  onPressed: state.selectedAddress != null
                      ? () {
                          context.read<CheckoutBloc>().add(OrderPlaced());
                        }
                      : null, // Button is disabled if no address is selected.
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(l10n.placeOrder),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildShippingSection(BuildContext context, CheckoutInProgress state, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.shippingAddress, style: Theme.of(context).textTheme.headlineMedium),
        AppDimensions.verticalSpaceMedium,
        Card(
          child: ListTile(
            title: Text(state.selectedAddress?.fullName ?? 'No Address Selected'),
            subtitle: Text(state.selectedAddress != null
                ? '${state.selectedAddress!.addressLine1}, ${state.selectedAddress!.city}'
                : 'Please select a shipping address'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selectedAddress = await context.push<AddressEntity>(AppRoutes.shippingAddress);
              if (selectedAddress != null && context.mounted) {
                context.read<CheckoutBloc>().add(ShippingAddressSelected(address: selectedAddress));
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
        Text(l10n.paymentMethod, style: Theme.of(context).textTheme.headlineMedium),
        AppDimensions.verticalSpaceMedium,
        const Card(
          child: ListTile(
            leading: Icon(Icons.credit_card),
            title: Text('Credit Card'),
            subtitle: Text('**** **** **** 1234'),
            trailing: Icon(Icons.chevron_right),
            onTap: null, 
          ),
        ),
      ],
    );
  }
}
