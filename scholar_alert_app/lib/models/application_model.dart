import 'package:scholar_alert_app/models/scholarship_model.dart';

enum ApplicationStatus { Pending, Approved, Rejected }

class Application {
  final String? id;
  final Scholarship scholarship;
  final DateTime applicationDate;
  final ApplicationStatus status;

  Application({
    this.id,
    required this.scholarship,
    required this.applicationDate,
    this.status = ApplicationStatus.Pending,
  });
}
