class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final bool isRead;
}
