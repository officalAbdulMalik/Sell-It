part of 'report_bloc.dart';

abstract class ReportEvent {
  const ReportEvent();
}

class SubmitReport extends ReportEvent {
  final String reportedUserId;
  final String reason;
  final String? comment;

  const SubmitReport({
    required this.reportedUserId,
    required this.reason,
    this.comment,
  });
}
