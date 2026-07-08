import 'package:cell_it/features/profile/data/models/address_model.dart';

abstract class AddressEvent {}

class LoadAddresses extends AddressEvent {
  final String? query;
  LoadAddresses({this.query});
}

class CreateAddress extends AddressEvent {
  final AddressModel address;
  CreateAddress(this.address);
}

class UpdateAddress extends AddressEvent {
  final AddressModel address;
  UpdateAddress(this.address);
}

class DeleteAddress extends AddressEvent {
  final String id;
  DeleteAddress(this.id);
}

class ClearAddresses extends AddressEvent {}
