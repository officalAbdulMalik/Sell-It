import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/data/repository/address_repository.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'address_event.dart';
import 'address_state.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository addressRepository;

  AddressBloc({required this.addressRepository}) : super(const AddressState()) {
    on<LoadAddresses>(_onLoadAddresses);
    on<CreateAddress>(_onCreateAddress);
    on<UpdateAddress>(_onUpdateAddress);
    on<DeleteAddress>(_onDeleteAddress);
    on<ClearAddresses>((event, emit) => emit(const AddressState()));
  }

  List<AddressModel> _enforceSingleDefault(List<AddressModel> addresses) {
    if (addresses.isEmpty) return addresses;
    int defaultIndex = addresses.lastIndexWhere((a) => a.isDefault);
    if (defaultIndex == -1) {
      defaultIndex = addresses.length - 1;
    }
    return [
      for (int i = 0; i < addresses.length; i++)
        if (i == defaultIndex && !addresses[i].isDefault)
          addresses[i].copyWith(isDefault: true)
        else if (i != defaultIndex && addresses[i].isDefault)
          addresses[i].copyWith(isDefault: false)
        else
          addresses[i],
    ];
  }

  Future<void> _onLoadAddresses(
    LoadAddresses event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(status: AddressStatus.loading, isActionSuccess: false));
    try {
      final addresses = await addressRepository.getAddresses(
        query: event.query,
      );
      emit(
        state.copyWith(
          status: AddressStatus.success,
          addresses: _enforceSingleDefault(addresses),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: AddressStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onCreateAddress(
    CreateAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AddressStatus.actionLoading,
        isActionSuccess: false,
      ),
    );
    try {
      final newAddress = await addressRepository.createAddress(event.address);
      final updatedAddresses = List.of(state.addresses)..add(newAddress);
      emit(
        state.copyWith(
          status: AddressStatus.success,
          addresses: _enforceSingleDefault(updatedAddresses),
          isActionSuccess: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AddressStatus.error,
          errorMessage: e.toString(),
          isActionSuccess: false,
        ),
      );
    }
  }

  Future<void> _onUpdateAddress(
    UpdateAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AddressStatus.actionLoading,
        isActionSuccess: false,
      ),
    );
    try {
      final updatedAddress = await addressRepository.updateAddress(
        event.address,
      );
      final updatedList = state.addresses.map((a) {
        return a.id == updatedAddress.id ? updatedAddress : a;
      }).toList();
      emit(
        state.copyWith(
          status: AddressStatus.success,
          addresses: _enforceSingleDefault(updatedList),
          isActionSuccess: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AddressStatus.error,
          errorMessage: e.toString(),
          isActionSuccess: false,
        ),
      );
    }
  }

  Future<void> _onDeleteAddress(
    DeleteAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AddressStatus.actionLoading,
        isActionSuccess: false,
      ),
    );
    try {
      await addressRepository.deleteAddress(event.id);
      final updatedList = state.addresses
          .where((a) => a.id != event.id)
          .toList();
      emit(
        state.copyWith(
          status: AddressStatus.success,
          addresses: _enforceSingleDefault(updatedList),
          isActionSuccess: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AddressStatus.error,
          errorMessage: e.toString(),
          isActionSuccess: false,
        ),
      );
      // Re-emit success to not remain in error state for delete
      emit(state.copyWith(status: AddressStatus.success));
    }
  }
}
