import 'package:equatable/equatable.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';

abstract class AdDetailsState extends Equatable {
  const AdDetailsState();

  @override
  List<Object?> get props => [];
}

class AdDetailsInitial extends AdDetailsState {}

class AdDetailsLoading extends AdDetailsState {}

class AdDetailsLoaded extends AdDetailsState {
  final AdDetailsModel data;

  const AdDetailsLoaded({required this.data});

  @override
  List<Object?> get props => [data];
}

class AdDetailsFailure extends AdDetailsState {
  final String message;

  const AdDetailsFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
