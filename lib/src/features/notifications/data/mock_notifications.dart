import '../domain/entities/notification_record.dart';

final mockNotifications = <NotificationRecord>[
  NotificationRecord(
    id: 'noti_1005',
    title: 'Reload completed',
    description:
        'Your wallet reload has been completed. 50.00 pts is now available in your credit balance.',
    createdAt: DateTime(2026, 7, 27, 10, 21),
    isRead: false,
  ),
  NotificationRecord(
    id: 'noti_1004',
    title: 'RFID card reload failed',
    description:
        'We could not reload your RFID card ending 1194 because the card reader timed out. Please try again at the kiosk.',
    createdAt: DateTime(2026, 7, 26, 18, 8),
    isRead: false,
  ),
  NotificationRecord(
    id: 'noti_1003',
    title: 'Laundry cycle finished',
    description:
        'Washer A03 has finished its cycle. Please collect your laundry when you are ready.',
    createdAt: DateTime(2026, 7, 26, 12, 44),
    isRead: true,
  ),
  NotificationRecord(
    id: 'noti_1002',
    title: 'New RFID card linked',
    description:
        'Your Laundry RFID card ending 8421 is now linked to this demo wallet.',
    createdAt: DateTime(2026, 7, 25, 9, 16),
    isRead: true,
  ),
];

NotificationRecord? findMockNotification(String id) {
  for (final notification in mockNotifications) {
    if (notification.id == id) {
      return notification;
    }
  }

  return null;
}
