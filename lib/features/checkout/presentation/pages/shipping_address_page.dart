import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart'; // Import this
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_state.dart';
import 'package:vibebuy/features/checkout/presentation/pages/location_pick_page.dart';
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
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Shipping Address')),
        body: const Center(child: Text('Please log in to manage addresses.')),
      );
    }
    final userId = authState.user.id;

    return BlocProvider(
      create: (context) =>
          sl<AddressBloc>()..add(LoadAddresses(userId: userId)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.shippingAddress),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.add),
                // UPDATED: Now calls the bottom sheet options instead of navigating directly
                onPressed: () => _showAddOptions(context, userId),
              ),
            ),
          ],
        ),
        body: BlocConsumer<AddressBloc, AddressState>(
          listener: (context, state) {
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
                      subtitle:
                          Text('${address.addressLine1}, ${address.city}'),
                      onTap: () =>
                          context.pop(address), // Return selected address
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            // Editing passes the AddressEntity
                            onPressed: () =>
                                _navigateAndRefresh(context, userId, address),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error),
                            onPressed: () =>
                                _showDeleteDialog(context, userId, address.id),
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

  /// NEW: Shows the bottom sheet to choose between Manual or Map
  void _showAddOptions(BuildContext context, String userId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),

              // Option 1: Manual Entry
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.edit_note, color: Colors.white),
                ),
                title: const Text('Enter Address Manually'),
                onTap: () {
                  Navigator.pop(sheetContext); // Close sheet
                  // Navigate passing NULL (Manual entry)
                  _navigateAndRefresh(context, userId, null);
                },
              ),

              // Option 2: Select on Map
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: Icon(Icons.map, color: Colors.white),
                ),
                title: const Text('Select on Map'),
                onTap: () async {
                  Navigator.pop(sheetContext); // Close sheet

                  // Open the Map Picker
                  final LatLng? result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LocationPickerPage(),
                    ),
                  );

                  // If user picked a location, navigate to Add Form with LatLng
                  if (result != null && context.mounted) {
                    _navigateAndRefresh(context, userId, result);
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  /// UPDATED: Helper method to navigate to Add/Edit page.
  /// The [extraData] can be an [AddressEntity] (for editing),
  /// a [LatLng] (for map selection), or null (for manual add).
  void _navigateAndRefresh(
      BuildContext context, String userId, Object? extraData) async {
    final result =
        await context.push<bool>(AppRoutes.addEditAddress, extra: extraData);

    // If the page returns true, it means an address was saved.
    if (result == true && context.mounted) {
      context.read<AddressBloc>().add(LoadAddresses(userId: userId));
    }
  }

  /// Helper method to show a confirmation dialog before deleting an address.
  void _showDeleteDialog(
      BuildContext context, String userId, String addressId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
              onPressed: () => context.pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context
                  .read<AddressBloc>()
                  .add(DeleteAddress(userId: userId, addressId: addressId));
              context.pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
