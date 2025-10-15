
class Report {
  final String id;
  final String reporterId;
  final String reportedId;
  final String reason;
  final DateTime timestamp;

  Report({
    required this.id,
    required this.reporterId,
    required this.reportedId,
    required this.reason,
    required this.timestamp,
  });
}
