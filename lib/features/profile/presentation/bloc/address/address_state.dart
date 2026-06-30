import 'package:cell_it/features/profile/data/models/address_model.dart';

enum AddressStatus { initial, loading, success, actionLoading, error }

class AddressState {
  final AddressStatus status;
  final List<AddressModel> addresses;
  final String? errorMessage;
  final bool isActionSuccess; // to navigate back on success

  const AddressState({
    this.status = AddressStatus.initial,
    this.addresses = const [],
    this.errorMessage,
    this.isActionSuccess = false,
  });

  AddressState copyWith({
    AddressStatus? status,
    List<AddressModel>? addresses,
    String? errorMessage,
    bool? isActionSuccess,
  }) {
    return AddressState(
      status: status ?? this.status,
      addresses: addresses ?? this.addresses,
      errorMessage: errorMessage ?? this.errorMessage,
      isActionSuccess: isActionSuccess ?? this.isActionSuccess,
    );
  }
}
