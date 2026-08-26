import 'package:equatable/equatable.dart';

abstract class AllListingsEvent extends Equatable {
  const AllListingsEvent();

  @override
  List<Object> get props => [];
}

class FetchNextPage extends AllListingsEvent {}
