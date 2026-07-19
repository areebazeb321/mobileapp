import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../constant.dart';
import 'dashboard.dart';
import 'SearchScreen.dart';
import 'profile_screen.dart';
import 'Lost_item_screen.dart';
import 'found_item.dart';
import 'login_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedFilter = 'All';

  Future<void> _markAllRead(
    FirestoreService firestoreService,
    String userId,
  ) async {
    try {
      final notifications = await firestoreService
          .getNotifications(userId)
          .first;
      for (var doc in notifications.docs) {
        if (doc['isRead'] == false) {
          await firestoreService.markNotificationAsRead(doc.id);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All notifications marked as read'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _openReportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: kCreamBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReportLostItemScreen(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kPrimaryOrange,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Text(
                    "I lost something",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReportFoundItemScreen(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kTeal,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Text(
                    "I found something",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: active ? kPrimaryOrange : Colors.grey.shade500,
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: active ? kPrimaryOrange : Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kDarkOrange, kPrimaryOrange],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Text(
                  'Findora',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Lost & Found Campus',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded, color: kPrimaryOrange),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.search_rounded, color: kPrimaryOrange),
            title: const Text('Search'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.notifications_none_rounded,
              color: kPrimaryOrange,
            ),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.person_outline_rounded,
              color: kPrimaryOrange,
            ),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.report_problem_rounded,
              color: Colors.red,
            ),
            title: const Text('Report Lost Item'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReportLostItemScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.green,
            ),
            title: const Text('Report Found Item'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReportFoundItemScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: kCreamBg,
      drawer: _buildDrawer(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openReportSheet(context),
        backgroundColor: kPrimaryOrange,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: kCreamBg,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(
              icon: Icons.home_rounded,
              label: 'HOME',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(),
                  ),
                );
              },
            ),
            _navItem(
              icon: Icons.search_rounded,
              label: 'SEARCH',
              active: false,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              ),
            ),
            const SizedBox(width: 40),
            _navItem(
              icon: Icons.notifications_none_rounded,
              label: 'ALERTS',
              active: true,
              onTap: () {},
            ),
            _navItem(
              icon: Icons.person_outline_rounded,
              label: 'ME',
              active: false,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getNotifications(userId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              // Show a more helpful error with the index link
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading notifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[300],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Firestore index needed. Click the link in the error message or check the console.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          // Show the error details
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Error: ${snapshot.error}',
                                maxLines: 3,
                              ),
                              backgroundColor: Colors.red,
                              duration: const Duration(seconds: 5),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryOrange,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Show Error Details'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimaryOrange),
              );
            }

            final unreadCount = snapshot.hasData
                ? snapshot.data!.docs
                      .where((doc) => doc['isRead'] == false)
                      .length
                : 0;

            // Sort notifications manually if needed
            List<QueryDocumentSnapshot> sortedDocs = [];
            if (snapshot.hasData) {
              sortedDocs = List.from(snapshot.data!.docs);
              // Sort by createdAt descending (newest first)
              sortedDocs.sort((a, b) {
                final aData = a.data() as Map<String, dynamic>;
                final bData = b.data() as Map<String, dynamic>;
                final aTime = aData['createdAt'] != null
                    ? (aData['createdAt'] as Timestamp).toDate()
                    : DateTime.now();
                final bTime = bData['createdAt'] != null
                    ? (bData['createdAt'] as Timestamp).toDate()
                    : DateTime.now();
                return bTime.compareTo(aTime);
              });
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Builder(
                        builder: (context) => GestureDetector(
                          onTap: () => Scaffold.of(context).openDrawer(),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.menu_rounded,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            children: [
                              Text(
                                unreadCount > 0
                                    ? "$unreadCount UNREAD"
                                    : "ALL CAUGHT UP",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                "Notifications",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'serif',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: unreadCount > 0
                            ? () => _markAllRead(firestoreService, userId)
                            : null,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: Colors.black87,
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 4,
                                top: 4,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: kPrimaryOrange,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: kCreamBg,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Filter chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _filterChip(
                        label: 'All',
                        selected: _selectedFilter == 'All',
                        onTap: () => setState(() => _selectedFilter = 'All'),
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        label: 'Unread',
                        selected: _selectedFilter == 'Unread',
                        onTap: () => setState(() => _selectedFilter = 'Unread'),
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        label: 'Found',
                        selected: _selectedFilter == 'Found',
                        onTap: () => setState(() => _selectedFilter = 'Found'),
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        label: 'Lost',
                        selected: _selectedFilter == 'Lost',
                        onTap: () => setState(() => _selectedFilter = 'Lost'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(child: _buildList(snapshot, sortedDocs)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black87 : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey.shade800,
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    AsyncSnapshot<QuerySnapshot> snapshot,
    List<QueryDocumentSnapshot> sortedDocs,
  ) {
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Error loading notifications',
              style: TextStyle(color: Colors.red[300]),
            ),
            const SizedBox(height: 8),
            Text(
              'Please create the required Firestore index',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimaryOrange),
      );
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              "You'll see notifications here when you get them",
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    var notifications = sortedDocs;
    if (_selectedFilter == 'Unread') {
      notifications = notifications
          .where((doc) => doc['isRead'] == false)
          .toList();
    } else if (_selectedFilter == 'Found') {
      notifications = notifications
          .where((doc) => doc['type'] == 'found')
          .toList();
    } else if (_selectedFilter == 'Lost') {
      notifications = notifications
          .where((doc) => doc['type'] == 'lost')
          .toList();
    }

    if (notifications.isEmpty) {
      return Center(
        child: Text(
          'No ${_selectedFilter == 'All' ? '' : _selectedFilter} notifications',
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      );
    }

    final today = <QueryDocumentSnapshot>[];
    final earlier = <QueryDocumentSnapshot>[];
    final now = DateTime.now();

    for (var doc in notifications) {
      final data = doc.data() as Map<String, dynamic>;
      final createdAt = data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now();
      if (createdAt.year == now.year &&
          createdAt.month == now.month &&
          createdAt.day == now.day) {
        today.add(doc);
      } else {
        earlier.add(doc);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      physics: const BouncingScrollPhysics(),
      children: [
        if (today.isNotEmpty) ...[
          _sectionLabel("TODAY"),
          const SizedBox(height: 10),
          ...today.map((doc) => _buildNotificationCard(doc)),
          const SizedBox(height: 12),
        ],
        if (earlier.isNotEmpty) ...[
          _sectionLabel("EARLIER"),
          const SizedBox(height: 10),
          ...earlier.map((doc) => _buildNotificationCard(doc)),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
        color: Colors.grey.shade600,
      ),
    );
  }

  Widget _buildNotificationCard(QueryDocumentSnapshot doc) {
    final firestoreService = Provider.of<FirestoreService>(
      context,
      listen: false,
    );
    final data = doc.data() as Map<String, dynamic>;
    final isRead = data['isRead'] ?? false;
    final type = data['type'] ?? 'general';
    final title = data['title'] ?? 'Notification';
    final message = data['message'] ?? '';
    final createdAt = data['createdAt'] != null
        ? (data['createdAt'] as Timestamp).toDate()
        : DateTime.now();

    IconData icon;
    Color color;
    switch (type) {
      case 'lost':
        icon = Icons.report_rounded;
        color = kPrimaryOrange;
        break;
      case 'found':
        icon = Icons.check_circle_rounded;
        color = kTeal;
        break;
      case 'matched':
        icon = Icons.auto_awesome;
        color = kPrimaryOrange;
        break;
      case 'claimed':
        icon = Icons.inventory_2_rounded;
        color = kYellow;
        break;
      case 'returned':
        icon = Icons.verified_rounded;
        color = kTeal;
        break;
      case 'approved':
        icon = Icons.verified_rounded;
        color = kPurple;
        break;
      case 'reminder':
        icon = Icons.alarm_rounded;
        color = kPurple;
        break;
      case 'rejected':
        icon = Icons.cancel_rounded;
        color = Colors.grey;
        break;
      default:
        icon = Icons.notifications_rounded;
        color = Colors.grey;
    }

    return GestureDetector(
      onTap: () async {
        if (!isRead) {
          await firestoreService.markNotificationAsRead(doc.id);
        }
        if (type == 'lost' || type == 'found') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Opening: $title'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isRead
              ? null
              : Border.all(color: kPrimaryOrange.withOpacity(0.3), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _timeAgoShort(createdAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: kPrimaryOrange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgoShort(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) return '${(difference.inDays / 365).floor()}Y';
    if (difference.inDays > 30) return '${(difference.inDays / 30).floor()}MO';
    if (difference.inDays > 0) return '${difference.inDays}D';
    if (difference.inHours > 0) return '${difference.inHours}H';
    if (difference.inMinutes > 0) return '${difference.inMinutes}M';
    return 'Now';
  }
}
