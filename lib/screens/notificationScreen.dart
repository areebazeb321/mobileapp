import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.green.shade700,
              size: 24,
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          splashRadius: 24,
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Mark all as read
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications marked as read'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.green.shade700),
            child: const Text(
              'Mark All Read',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade50,
              Colors.green.shade50.withOpacity(0.5),
              Colors.white,
            ],
            stops: const [0.0, 0.3, 0.6],
          ),
        ),
        child: Column(
          children: [
            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'All',
                    isSelected: true,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Unread',
                    isSelected: false,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Found',
                    isSelected: false,
                    onTap: () {},
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Lost',
                    isSelected: false,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // Notification List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const BouncingScrollPhysics(),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationCard(
                    context,
                    notification: notification,
                    isFirst: index == 0,
                    isLast: index == notifications.length - 1,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 13,
          color: isSelected ? Colors.white : Colors.grey.shade700,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.grey.shade100,
      selectedColor: Colors.green.shade700,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? Colors.green.shade700 : Colors.grey.shade300,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context, {
    required NotificationItem notification,
    required bool isFirst,
    required bool isLast,
  }) {
    return Container(
      margin: EdgeInsets.only(top: isFirst ? 0 : 8, bottom: isLast ? 0 : 0),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : Colors.green.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: notification.isRead
              ? Colors.grey.shade200
              : Colors.green.shade200,
          width: notification.isRead ? 1 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: notification.isRead
                ? Colors.grey.shade100
                : Colors.green.shade100.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Handle notification tap
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Opening: ${notification.title}'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: notification.iconGradient,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: notification.iconGradient[0].withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(notification.icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: notification.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w700,
                                color: notification.isRead
                                    ? Colors.black87
                                    : Colors.black,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.green.shade700,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.shade700.withOpacity(
                                      0.4,
                                    ),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 13,
                          color: notification.isRead
                              ? Colors.grey.shade600
                              : Colors.grey.shade800,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            notification.time,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: notification.typeColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              notification.type,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: notification.typeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Notification Model
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final List<Color> iconGradient;
  final bool isRead;
  final String type;
  final Color typeColor;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.iconGradient,
    this.isRead = false,
    required this.type,
    required this.typeColor,
  });
}

// Dummy Data
final List<NotificationItem> notifications = [
  NotificationItem(
    id: '1',
    title: 'Item Found! 🎉',
    message:
        'Your MacBook Pro has been found at the Coffee Shop. Please visit the lost and found desk.',
    time: '2 min ago',
    icon: Icons.check_circle_rounded,
    iconGradient: [Colors.green.shade400, Colors.green.shade700],
    isRead: false,
    type: 'Found',
    typeColor: Colors.green,
  ),
  NotificationItem(
    id: '2',
    title: 'New Lost Report',
    message:
        'Someone reported a lost iPhone 14 in the Library. Check if it matches your description.',
    time: '15 min ago',
    icon: Icons.report_rounded,
    iconGradient: [Colors.orange.shade400, Colors.orange.shade700],
    isRead: false,
    type: 'Lost',
    typeColor: Colors.orange,
  ),
  NotificationItem(
    id: '3',
    title: 'Item Matched',
    message:
        'Your wallet has been matched with a found item at the Parking Lot. Contact the admin.',
    time: '1 hour ago',
    icon: Icons.people_alt_rounded,
    iconGradient: [Colors.blue.shade400, Colors.blue.shade700],
    isRead: true,
    type: 'Matched',
    typeColor: Colors.blue,
  ),
  NotificationItem(
    id: '4',
    title: 'Claim Request Approved',
    message:
        'Your claim request for the Student ID Card has been approved. Collect it from the office.',
    time: '3 hours ago',
    icon: Icons.verified_rounded,
    iconGradient: [Colors.purple.shade400, Colors.purple.shade700],
    isRead: true,
    type: 'Approved',
    typeColor: Colors.purple,
  ),
  NotificationItem(
    id: '5',
    title: 'New Item Reported',
    message:
        'A new item (Backpack) has been reported found in the Gym. Check the details.',
    time: '5 hours ago',
    icon: Icons.backpack_rounded,
    iconGradient: [Colors.teal.shade400, Colors.teal.shade700],
    isRead: true,
    type: 'Found',
    typeColor: Colors.teal,
  ),
  NotificationItem(
    id: '6',
    title: 'Reminder: Pending Claim',
    message:
        'You have a pending claim for your Laptop Charger. Please complete the process.',
    time: '1 day ago',
    icon: Icons.alarm_rounded,
    iconGradient: [Colors.red.shade400, Colors.red.shade700],
    isRead: true,
    type: 'Reminder',
    typeColor: Colors.red,
  ),
  NotificationItem(
    id: '7',
    title: 'Claim Request Rejected',
    message:
        'Your claim request for the Water Bottle was rejected. Please provide more details.',
    time: '2 days ago',
    icon: Icons.cancel_rounded,
    iconGradient: [Colors.grey.shade500, Colors.grey.shade700],
    isRead: true,
    type: 'Rejected',
    typeColor: Colors.grey,
  ),
  NotificationItem(
    id: '8',
    title: 'New Feature Available',
    message:
        'You can now track your item status in real-time. Check the dashboard for updates.',
    time: '3 days ago',
    icon: Icons.new_releases_rounded,
    iconGradient: [Colors.pink.shade400, Colors.pink.shade700],
    isRead: true,
    type: 'Update',
    typeColor: Colors.pink,
  ),
];
