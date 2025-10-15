
class Session {
  final String id;
  final List<String> participants;
  final DateTime startTime;
  DateTime? endTime;

  Session({
    required this.id,
    required this.participants,
    required this.startTime,
    this.endTime,
  });
}
