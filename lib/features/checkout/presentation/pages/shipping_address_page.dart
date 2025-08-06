import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_state.dart';
import 'package:vibebuy/l10n/app_localizations.dart';
import 'package:vibebuy/shared/widgets/loading_indicator.dart';

class ShippingAddressPage extends StatefulWidget {
  const ShippingAddressPage({super.key});

  @override
  State<ShippingAddressPage> createState() => _ShippingAddressPageState();
}

class _ShippingAddressPageState extends State<ShippingAddressPage> {
  @override
  Widget build(BuildContext context) {
    // Get the current user's ID to load their addresses.
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Shipping Address')),
        body: const Center(child: Text('Please log in to manage addresses.')),
      );
    }
    final userId = authState.user.id;

    return BlocProvider(
      // Create the AddressBloc and dispatch the correct LoadAddresses event.
      create: (context) => sl<AddressBloc>()..add(LoadAddresses(userId: userId)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.shippingAddress),
          actions: [
            // Use a Builder to get the correct context for the BlocProvider
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _navigateAndRefresh(context, userId, null),
              ),
            ),
          ],
        ),
        // Use BlocConsumer to listen for state changes (like success) and rebuild the UI
        body: BlocConsumer<AddressBloc, AddressState>(
          listener: (context, state) {
            // If an add, update, or delete operation was successful, reload the list.
            if (state is AddressOperationSuccess) {
              context.read<AddressBloc>().add(LoadAddresses(userId: userId));
            }
          },
          builder: (context, state) {
            if (state is AddressLoading) {
              return const Center(child: LoadingIndicator());
            }
            if (state is AddressFailure) {
              return Center(child: Text(state.message));
            }
            if (state is AddressLoaded) {
              if (state.addresses.isEmpty) {
                return const Center(child: Text('No saved addresses.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: state.addresses.length,
                itemBuilder: (context, index) {
                  final address = state.addresses[index];
                  return Card(
                    child: ListTile(
                      title: Text(address.fullName),
                      subtitle: Text('${address.addressLine1}, ${address.city}'),
                      onTap: () => context.pop(address), // Return selected address
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _navigateAndRefresh(context, userId, address),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                            onPressed: () => _showDeleteDialog(context, userId, address.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  /// Helper method to navigate to the Add/Edit page and refresh the list on return.
  void _navigateAndRefresh(BuildContext context, String userId, AddressEntity? address) async {
    final result = await context.push<bool>(AppRoutes.addEditAddress, extra: address);
    // If the page returns true, it means an address was saved.
    if (result == true && context.mounted) {
      context.read<AddressBloc>().add(LoadAddresses(userId: userId));
    }
  }

  /// Helper method to show a confirmation dialog before deleting an address.
  void _showDeleteDialog(BuildContext context, String userId, String addressId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<AddressBloc>().add(DeleteAddress(userId: userId, addressId: addressId));
              context.pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
