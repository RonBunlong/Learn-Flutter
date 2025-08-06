
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibebuy/features/checkout/domain/usecases/address_usecases.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_state.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final GetAddressesUseCase _getAddressesUseCase;
  final AddAddressUseCase _addAddressUseCase;
  final UpdateAddressUseCase _updateAddressUseCase;
  final DeleteAddressUseCase _deleteAddressUseCase;

  AddressBloc({
    required GetAddressesUseCase getAddressesUseCase,
    required AddAddressUseCase addAddressUseCase,
    required UpdateAddressUseCase updateAddressUseCase,
    required DeleteAddressUseCase deleteAddressUseCase,
  })  : _getAddressesUseCase = getAddressesUseCase,
        _addAddressUseCase = addAddressUseCase,
        _updateAddressUseCase = updateAddressUseCase,
        _deleteAddressUseCase = deleteAddressUseCase,
        super(AddressInitial()) {
    on<LoadAddresses>(_onLoadAddresses);
    on<AddAddress>(_onAddAddress);
    on<UpdateAddress>(_onUpdateAddress);
    on<DeleteAddress>(_onDeleteAddress);
  }

  Future<void> _onLoadAddresses(
      LoadAddresses event, Emitter<AddressState> emit) async {
    emit(AddressLoading());
    final result = await _getAddressesUseCase(event.userId);
    result.fold(
      (failure) => emit(AddressFailure(message: failure.message) as AddressState),
      (addresses) => emit(AddressLoaded(addresses: addresses)),
    );
  }

  Future<void> _onAddAddress(
      AddAddress event, Emitter<AddressState> emit) async {
    emit(AddressLoading());
    final result = await _addAddressUseCase(
        AddAddressParams(userId: event.userId, address: event.address));
    result.fold(
      (failure) => emit(AddressFailure(message: failure.message) as AddressState),
      (_) {
        // After success, we can emit a success state and then trigger a reload
        emit(AddressOperationSuccess() as AddressState);
        add(LoadAddresses(userId: event.userId));
      },
    );
  }

  Future<void> _onUpdateAddress(
      UpdateAddress event, Emitter<AddressState> emit) async {
    emit(AddressLoading());
    final result = await _updateAddressUseCase(
        UpdateAddressParams(userId: event.userId, address: event.address));
    result.fold(
      (failure) => emit(AddressFailure(message: failure.message) as AddressState),
      (_) {
        emit(AddressOperationSuccess() as AddressState);
        add(LoadAddresses(userId: event.userId));
      },
    );
  }

  Future<void> _onDeleteAddress(
      DeleteAddress event, Emitter<AddressState> emit) async {
    emit(AddressLoading());
    final result = await _deleteAddressUseCase(
        DeleteAddressParams(userId: event.userId, addressId: event.addressId));
    result.fold(
      (failure) => emit(AddressFailure(message: failure.message) as AddressState),
      (_) {
        emit(AddressOperationSuccess() as AddressState);
        add(LoadAddresses(userId: event.userId));
      },
    );
  }
}