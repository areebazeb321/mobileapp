import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/lost_item.dart';
import '../models/found_item.dart';
import 'dashboard.dart';
import 'SearchScreen.dart';
import 'notificationScreen.dart';
import 'Lost_item_screen.dart';
import 'found_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<User?> _userFuture;
  late Future<Map<String, dynamic>> _userDataFuture;
  late Future<Map<String, dynamic>> _userStatsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    _userFuture = Future.value(user);

    if (user != null) {
      _userDataFuture = _getUserData(user.uid);
      _userStatsFuture = _getUserStats(user.uid);
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _userDataFuture = _getUserData(user.uid);
        _userStatsFuture = _getUserStats(user.uid);
      }
    });
    await Future.wait([_userDataFuture, _userStatsFuture]);
  }

  Future<Map<String, dynamic>> _getUserData(String userId) async {
    try {
      final firestoreService = FirestoreService();
      final doc = await firestoreService.getUserData(userId);
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return {
        'displayName': FirebaseAuth.instance.currentUser?.displayName ?? 'User',
        'email': FirebaseAuth.instance.currentUser?.email ?? '',
        'phone': '',
        'location': '',
        'memberSince': DateTime.now().toString(),
        'registrationNumber': '',
      };
    } catch (e) {
      return {
        'displayName': FirebaseAuth.instance.currentUser?.displayName ?? 'User',
        'email': FirebaseAuth.instance.currentUser?.email ?? '',
        'phone': '',
        'location': '',
        'memberSince': DateTime.now().toString(),
        'registrationNumber': '',
      };
    }
  }

  Future<Map<String, dynamic>> _getUserStats(String userId) async {
    try {
      final firestoreService = FirestoreService();

      final lostItems = await firestoreService.getLostItemsByUser(userId).first;
      final foundItems = await firestoreService
          .getFoundItemsByUser(userId)
          .first;

      List<Map<String, dynamic>> allPosts = [];

      for (var item in lostItems) {
        allPosts.add({
          'type': 'lost',
          'id': item.id,
          'title': item.title,
          'description': item.description,
          'location': item.location,
          'status': item.status,
          'date': item.createdAt,
          'imageUrl': item.imageUrl,
          'imageBase64': item.imageBase64,
          'category': item.category,
        });
      }

      for (var item in foundItems) {
        allPosts.add({
          'type': 'found',
          'id': item.id,
          'title': item.title,
          'description': item.description,
          'location': item.location,
          'status': item.status,
          'date': item.createdAt,
          'imageUrl': item.imageUrl,
          'imageBase64': item.imageBase64,
          'category': item.category,
        });
      }

      allPosts.sort((a, b) => b['date'].compareTo(a['date']));

      final resolvedCount = allPosts.where((post) {
        final status = (post['status'] ?? '').toString().toLowerCase();
        return status.contains('reunit') ||
            status.contains('resolv') ||
            status.contains('return') ||
            status.contains('claim');
      }).length;

      return {
        'foundCount': foundItems.length,
        'lostCount': lostItems.length,
        'totalPosts': lostItems.length + foundItems.length,
        'resolvedCount': resolvedCount,
        'allPosts': allPosts,
      };
    } catch (e) {
      return {
        'foundCount': 0,
        'lostCount': 0,
        'totalPosts': 0,
        'resolvedCount': 0,
        'allPosts': [],
      };
    }
  }

  Future<void> _deletePost(
    BuildContext context,
    Map<String, dynamic> post,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Post',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this post?'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                post['title'],
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'This action cannot be undone.',
              style: TextStyle(fontSize: 12, color: Colors.red[400]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: kPrimaryOrange)),
    );

    try {
      final firestoreService = FirestoreService();
      final postId = post['id'];
      final postType = post['type'];

      if (postType == 'lost') {
        await firestoreService.deleteLostItem(postId);
      } else {
        await firestoreService.deleteFoundItem(postId);
      }

      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      _refreshData();
    } catch (e) {
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting post: $e'),
            backgroundColor: Colors.red,
          ),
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

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: kCreamBg,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Please login to view profile',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: kCreamBg,
      drawer: const AppNavigationDrawer(),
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
              context: context,
              icon: Icons.home_rounded,
              label: 'HOME',
              active: false,
              onTap: () => Navigator.pop(context),
            ),
            _navItem(
              context: context,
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
              context: context,
              icon: Icons.notifications_none_rounded,
              label: 'ALERTS',
              active: false,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              ),
            ),
            _navItem(
              context: context,
              icon: Icons.person_outline_rounded,
              label: 'ME',
              active: true,
              onTap: () {},
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: kPrimaryOrange,
          onRefresh: _refreshData,
          child: FutureBuilder<Map<String, dynamic>>(
            future: _userDataFuture,
            builder: (context, userDataSnapshot) {
              if (userDataSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: kPrimaryOrange),
                );
              }

              final userData = userDataSnapshot.data ?? {};

              return FutureBuilder<Map<String, dynamic>>(
                future: _userStatsFuture,
                builder: (context, statsSnapshot) {
                  if (statsSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: kPrimaryOrange),
                    );
                  }

                  final stats = statsSnapshot.data ?? {};
                  final allPosts = (stats['allPosts'] ?? []) as List;
                  final name =
                      userData['displayName'] ?? user.displayName ?? 'User';
                  final initials = name.trim().isNotEmpty
                      ? name
                            .trim()
                            .split(RegExp(r'\s+'))
                            .map((w) => w[0])
                            .take(2)
                            .join()
                            .toUpperCase()
                      : 'U';

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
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
                            const Text(
                              "Profile",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'serif',
                                color: Colors.black87,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const NotificationScreen(),
                                ),
                              ),
                              child: Container(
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
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Profile card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [kDarkOrange, kPrimaryOrange],
                            ),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Update Profile Picture - Coming Soon!',
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: user.photoURL != null
                                          ? ClipOval(
                                              child: Image.network(
                                                user.photoURL!,
                                                width: 56,
                                                height: 56,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : Text(
                                              initials,
                                              style: const TextStyle(
                                                color: kPrimaryOrange,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20,
                                                fontFamily: 'serif',
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 19,
                                            fontFamily: 'serif',
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          userData['email'] ?? user.email ?? '',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.85,
                                            ),
                                            fontSize: 13,
                                          ),
                                        ),
                                        if ((userData['registrationNumber'] ??
                                                '')
                                            .toString()
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(
                                                0.2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              userData['registrationNumber'],
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Edit Profile - Coming Soon!',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: _statPill(
                                      '${stats['foundCount'] ?? 0}',
                                      'FOUND',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _statPill(
                                      '${stats['lostCount'] ?? 0}',
                                      'LOST',
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _statPill(
                                      '${stats['totalPosts'] ?? 0}',
                                      'POSTS',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Activity section
                        _sectionLabel("ACTIVITY"),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.auto_awesome,
                          iconBg: kYellow,
                          title: "My posts",
                          subtitle: "${stats['totalPosts'] ?? 0} total",
                          onTap: () => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.workspace_premium_outlined,
                          iconBg: kTeal,
                          title: "Reunions",
                          subtitle: "${stats['resolvedCount'] ?? 0} total",
                          onTap: () {},
                        ),

                        const SizedBox(height: 12),
                        if (allPosts.isNotEmpty)
                          ...allPosts.map(
                            (post) => _buildPostItemWithDelete(
                              post: post as Map<String, dynamic>,
                              onDelete: () => _deletePost(context, post),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inbox,
                                    size: 44,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No posts yet',
                                    style: TextStyle(color: Colors.grey[500]),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Settings section
                        _sectionLabel("SETTINGS"),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.notifications_none_rounded,
                          iconBg: kPurple,
                          title: "Notifications",
                          subtitle: "Push, email",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.shield_outlined,
                          iconBg: kPrimaryOrange,
                          title: "Privacy",
                          subtitle: "Contact preferences",
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Privacy settings - Coming Soon!',
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.help_outline_rounded,
                          iconBg: Colors.grey.shade400,
                          title: "Help & feedback",
                          subtitle: null,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Help & feedback - Coming Soon!'),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        _menuTile(
                          icon: Icons.logout_rounded,
                          iconBg: kPrimaryOrange.withOpacity(0.15),
                          iconColor: kPrimaryOrange,
                          titleColor: kPrimaryOrange,
                          title: "Sign out",
                          subtitle: "See you soon",
                          onTap: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const LogoutDialog(),
                            );
                          },
                        ),

                        const SizedBox(height: 90),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required BuildContext context,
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

  Widget _statPill(String count, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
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

  Widget _menuTile({
    required IconData icon,
    required Color iconBg,
    required String title,
    String? subtitle,
    Color? iconColor,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor ?? Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                      color: titleColor ?? Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildPostItemWithDelete({
    required Map<String, dynamic> post,
    required VoidCallback onDelete,
  }) {
    final isLost = post['type'] == 'lost';
    final statusColor = isLost ? kPrimaryOrange : kTeal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildImage(post),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          post['title'],
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          post['status'] ?? (isLost ? 'Lost' : 'Found'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    post['location'] ?? post['description'] ?? '',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _timeAgo(post['date']),
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red.shade400,
                size: 20,
              ),
              onPressed: onDelete,
              tooltip: 'Delete post',
              splashRadius: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(Map<String, dynamic> post) {
    if (post['imageBase64'] != null && post['imageBase64'].isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(post['imageBase64']),
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildPlaceholderImage(),
        );
      } catch (e) {
        return _buildPlaceholderImage();
      }
    }

    if (post['imageUrl'] != null && post['imageUrl'].isNotEmpty) {
      final url = post['imageUrl'];
      if (url.startsWith('data:image')) {
        try {
          final base64String = url.split(',').last;
          return Image.memory(
            base64Decode(base64String),
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholderImage(),
          );
        } catch (e) {
          return _buildPlaceholderImage();
        }
      }

      return Image.network(
        url,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: 50,
            height: 50,
            color: Colors.grey[200],
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      );
    }

    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 50,
      height: 50,
      color: Colors.grey[200],
      child: Icon(Icons.image_not_supported, size: 30, color: Colors.grey[400]),
    );
  }

  String _timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
