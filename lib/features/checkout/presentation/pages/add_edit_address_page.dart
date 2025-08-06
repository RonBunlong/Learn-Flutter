import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_state.dart';

class AddEditAddressPage extends StatefulWidget {
  final AddressEntity? address;
  const AddEditAddressPage({super.key, this.address});

  @override
  State<AddEditAddressPage> createState() => _AddEditAddressPageState();
}

class _AddEditAddressPageState extends State<AddEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _addressLine1Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryController;
  late final TextEditingController _phoneController;

  bool get isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.address?.fullName);
    _addressLine1Controller = TextEditingController(text: widget.address?.addressLine1);
    _cityController = TextEditingController(text: widget.address?.city);
    _stateController = TextEditingController(text: widget.address?.state);
    _postalCodeController = TextEditingController(text: widget.address?.postalCode);
    _countryController = TextEditingController(text: widget.address?.country);
    _phoneController = TextEditingController(text: widget.address?.phoneNumber);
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
        id: widget.address?.id ?? '',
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
            context.pop(true);
          }
          if (state is AddressError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final addressBloc = context.read<AddressBloc>();
          return Scaffold(
            appBar: AppBar(title: Text(isEditing ? 'Edit Address' : 'Add Address')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(controller: _fullNameController, decoration: const InputDecoration(labelText: 'Full Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _addressLine1Controller, decoration: const InputDecoration(labelText: 'Address Line 1'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _cityController, decoration: const InputDecoration(labelText: 'City'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _stateController, decoration: const InputDecoration(labelText: 'State / Province'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _postalCodeController, decoration: const InputDecoration(labelText: 'Postal Code'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _countryController, decoration: const InputDecoration(labelText: 'Country'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number'), validator: (v) => v!.isEmpty ? 'Required' : null),
                    AppDimensions.verticalSpaceLarge,
                    ElevatedButton(
                      onPressed: state is AddressLoading ? null : () => _submit(addressBloc),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      child: state is AddressLoading ? const CircularProgressIndicator() : Text(isEditing ? 'Update Address' : 'Save Address'),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}