import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/report/data/repository/report_repository.dart';

part 'report_event.dart';
part 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository _repository;

  ReportBloc({required ReportRepository repository})
    : _repository = repository,
      super(const ReportState()) {
    on<SubmitReport>(_onSubmit);
  }

  Future<void> _onSubmit(SubmitReport event, Emitter<ReportState> emit) async {
    emit(state.copyWith(status: ReportStatus.loading));
    try {
      await _repository.reportUser(
        reportedUserId: event.reportedUserId,
        reason: event.reason,
        comment: event.comment,
      );
      emit(state.copyWith(status: ReportStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ReportStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
