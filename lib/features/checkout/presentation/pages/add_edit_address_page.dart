import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart'; // Import geocoding
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_state.dart';
// Assuming you have this

class AddEditAddressPage extends StatefulWidget {
  final AddressEntity? address;
  final LatLng? initialLocation; // Coordinates passed from Map

  const AddEditAddressPage({
    super.key,
    this.address,
    this.initialLocation,
  });

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  late final TextEditingController _fullNameController;
  late final TextEditingController _addressLine1Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryController;
  late final TextEditingController _phoneController;

  // Loading state for reverse geocoding
  bool _isFetchingAddress = false;

  bool get isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with empty strings or existing address data
    _fullNameController = TextEditingController(text: widget.address?.fullName);
    _addressLine1Controller = TextEditingController(text: widget.address?.addressLine1);
    _cityController = TextEditingController(text: widget.address?.city);
    _stateController = TextEditingController(text: widget.address?.state);
    _postalCodeController = TextEditingController(text: widget.address?.postalCode);
    _countryController = TextEditingController(text: widget.address?.country);
    _phoneController = TextEditingController(text: widget.address?.phoneNumber);

    // If we have coordinates from the map, fetch the address details
    if (widget.initialLocation != null) {
      _fillAddressFromCoordinates(widget.initialLocation!);
    }
  }

  /// Converts LatLng to readable address text
  Future<void> _fillAddressFromCoordinates(LatLng location) async {
    setState(() => _isFetchingAddress = true);

    try {
      // 1. Get placemarks from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        if (mounted) {
          setState(() {
            // 2. Auto-fill the controllers
            // Street + SubLocality usually gives a decent address line
            String street = place.street ?? '';
            String subLocality = place.subLocality ?? '';
            
            _addressLine1Controller.text = "$street $subLocality".trim();
            _cityController.text = place.locality ?? '';
            _stateController.text = place.administrativeArea ?? '';
            _postalCodeController.text = place.postalCode ?? '';
            _countryController.text = place.country ?? '';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not auto-fill address: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingAddress = false);
      }
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressLine1Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit(AddressBloc addressBloc) {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated) {
        return;
      }
      final userId = authState.user.id;

      final addressEntity = AddressEntity(
        id: widget.address?.id ?? '', // If editing, keep ID. If new, empty (repo handles it)
        fullName: _fullNameController.text,
        addressLine1: _addressLine1Controller.text,
        city: _cityController.text,
        state: _stateController.text,
        postalCode: _postalCodeController.text,
        country: _countryController.text,
        phoneNumber: _phoneController.text,
      );

      if (isEditing) {
        addressBloc.add(UpdateAddress(userId: userId, address: addressEntity));
      } else {
        addressBloc.add(AddAddress(userId: userId, address: addressEntity));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AddressBloc>(),
      child: BlocConsumer<AddressBloc, AddressState>(
        listener: (context, state) {
          if (state is AddressOperationSuccess) {
            // Return 'true' to indicate success to the previous screen
            context.pop(true);
          }
          if (state is AddressError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final addressBloc = context.read<AddressBloc>();
          
          return Scaffold(
            appBar: AppBar(
              title: Text(isEditing ? 'Edit Address' : 'Add Address'),
            ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.p16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (widget.initialLocation != null) ...[
                          Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.info_outline, color: Colors.blue),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Address details auto-filled from map location.",
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        TextFormField(
                            controller: _fullNameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => v!.isEmpty ? 'Required' : null),
                        const SizedBox(height: 10),
                        
                        TextFormField(
                            controller: _addressLine1Controller,
                            decoration: const InputDecoration(
                              labelText: 'Address Line 1',
                              prefixIcon: Icon(Icons.home_outlined),
                            ),
                            maxLines: 2,
                            validator: (v) => v!.isEmpty ? 'Required' : null),
                        const SizedBox(height: 10),
                        
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                  controller: _cityController,
                                  decoration: const InputDecoration(labelText: 'City'),
                                  validator: (v) => v!.isEmpty ? 'Required' : null),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                  controller: _stateController,
                                  decoration: const InputDecoration(labelText: 'State / Province'),
                                  validator: (v) => v!.isEmpty ? 'Required' : null),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                  controller: _postalCodeController,
                                  decoration: const InputDecoration(labelText: 'Postal Code'),
                                  validator: (v) => v!.isEmpty ? 'Required' : null),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                  controller: _countryController,
                                  decoration: const InputDecoration(labelText: 'Country'),
                                  validator: (v) => v!.isEmpty ? 'Required' : null),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (v) => v!.isEmpty ? 'Required' : null),
                            
                        AppDimensions.verticalSpaceLarge,
                        
                        ElevatedButton(
                          onPressed: (state is AddressLoading || _isFetchingAddress)
                              ? null
                              : () => _submit(addressBloc),
                          style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50)),
                          child: (state is AddressLoading)
                              ? const SizedBox(
                                  height: 20, 
                                  width: 20, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
                                )
                              : Text(isEditing ? 'Update Address' : 'Save Address'),
                        )
                      ],
                    ),
                  ),
                ),
                
                // Show loading overlay if fetching address from coordinates
                if (_isFetchingAddress)
                  Container(
                    color: Colors.white.withOpacity(0.7),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text("Getting address details..."),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}