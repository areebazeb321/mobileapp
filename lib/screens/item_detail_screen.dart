import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../models/lost_item.dart';
import '../models/found_item.dart';
import '../constant.dart';
import 'dart:convert';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;
  final String itemType; // 'lost' or 'found'

  const ItemDetailScreen({
    super.key,
    required this.itemId,
    required this.itemType,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Future<dynamic> _itemFuture;
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  bool _isClaiming = false;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  void _loadItem() {
    setState(() {
      _isLoading = true;
    });
    if (widget.itemType == 'lost') {
      _itemFuture = _firestoreService.getLostItem(widget.itemId);
    } else {
      _itemFuture = _firestoreService.getFoundItem(widget.itemId);
    }
    _itemFuture
        .then((_) {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        })
        .catchError((e) {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        });
  }

  Future<void> _updateStatus(String newStatus) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnackBar('Please login first', Colors.red);
        return;
      }

      setState(() {
        _isLoading = true;
      });

      if (widget.itemType == 'lost') {
        await _firestoreService.updateLostItemStatus(widget.itemId, newStatus);
        await _firestoreService.sendNotification(
          userId: user.uid,
          title: _getStatusNotificationTitle(newStatus),
          message: _getStatusNotificationMessage(newStatus, widget.itemType),
          itemId: widget.itemId,
          type: newStatus.toLowerCase(),
        );
      } else {
        await _firestoreService.updateFoundItemStatus(widget.itemId, newStatus);
        await _firestoreService.sendNotification(
          userId: user.uid,
          title: _getStatusNotificationTitle(newStatus),
          message: _getStatusNotificationMessage(newStatus, widget.itemType),
          itemId: widget.itemId,
          type: newStatus.toLowerCase(),
        );
      }

      if (mounted) {
        _showSnackBar('Status updated to: $newStatus', Colors.green);
        _loadItem();
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error updating status: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _claimItem() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showSnackBar('Please login first', Colors.red);
        return;
      }

      // Get the item
      final item = await _itemFuture;
      final ownerId = widget.itemType == 'lost'
          ? (item as LostItem).userId
          : (item as FoundItem).userId;
      final itemTitle = widget.itemType == 'lost'
          ? (item as LostItem).title
          : (item as FoundItem).title;
      final ownerEmail = widget.itemType == 'lost'
          ? (item as LostItem).userEmail
          : (item as FoundItem).userEmail;

      // Get owner profile
      final ownerProfile = await _firestoreService.getUserProfile(ownerId);

      // Show claim dialog with message
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) =>
            _ClaimDialog(itemTitle: itemTitle, itemType: widget.itemType),
      );

      if (result == null) return;

      setState(() {
        _isClaiming = true;
      });

      // Update status to Claimed
      await _updateStatus('Claimed');

      // Send in-app notification to owner
      await _firestoreService.sendNotification(
        userId: ownerId,
        title: '📌 New Claim on Your Item',
        message: '${user.displayName ?? 'Someone'} has claimed: $itemTitle',
        itemId: widget.itemId,
        type: 'claimed',
      );

      // Show contact dialog with owner email
      if (mounted) {
        _showContactDialog(
          ownerEmail,
          ownerProfile?.fullName ?? 'Owner',
          itemTitle,
        );
        _showSnackBar(
          '✅ Claim submitted! Contact the owner via email.',
          Colors.green,
        );
        _loadItem();
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isClaiming = false;
        });
      }
    }
  }

  void _showContactDialog(
    String ownerEmail,
    String ownerName,
    String itemTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '📧 Contact Owner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send an email to claim this item:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kCreamBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      ownerEmail,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Email copied!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The owner will be notified in-app. You can also email them directly.',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Send Email'),
          ),
        ],
      ),
    );
  }

  Future<String> _getItemTitle() async {
    try {
      final item = await _itemFuture;
      return widget.itemType == 'lost'
          ? (item as LostItem).title
          : (item as FoundItem).title;
    } catch (e) {
      return 'Item';
    }
  }

  String _getStatusNotificationTitle(String status) {
    switch (status) {
      case 'Found':
        return '🎉 Item Found!';
      case 'Claimed':
        return '📌 Claim Submitted';
      case 'Returned':
        return '✅ Item Returned!';
      default:
        return '📌 Status Updated';
    }
  }

  String _getStatusNotificationMessage(String status, String type) {
    return 'Your ${type == 'lost' ? 'lost' : 'found'} item status has been updated to: $status';
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _deleteItem() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Item',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this item?'),
            const SizedBox(height: 8),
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

    try {
      setState(() {
        _isLoading = true;
      });

      if (widget.itemType == 'lost') {
        await _firestoreService.deleteLostItem(widget.itemId);
      } else {
        await _firestoreService.deleteFoundItem(widget.itemId);
      }

      if (mounted) {
        _showSnackBar('Item deleted successfully!', Colors.green);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error deleting item: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isLostType = widget.itemType == 'lost';
    final typeColor = isLostType ? kPrimaryOrange : kTeal;

    return Scaffold(
      backgroundColor: kCreamBg,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: kPrimaryOrange),
              )
            : FutureBuilder(
                future: _itemFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: kPrimaryOrange),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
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
                              'Error loading item',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[300],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${snapshot.error}',
                              style: TextStyle(color: Colors.grey[600]),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadItem,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryOrange,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final item = snapshot.data;

                  final String title = isLostType
                      ? (item as LostItem).title
                      : (item as FoundItem).title;
                  final String description = isLostType
                      ? (item as LostItem).description
                      : (item as FoundItem).description;
                  final String category = isLostType
                      ? (item as LostItem).category
                      : (item as FoundItem).category;
                  final String location = isLostType
                      ? (item as LostItem).location
                      : (item as FoundItem).location;
                  final DateTime date = isLostType
                      ? (item as LostItem).date
                      : (item as FoundItem).date;
                  final String status = isLostType
                      ? (item as LostItem).status
                      : (item as FoundItem).status;
                  final String imageUrl = isLostType
                      ? (item as LostItem).imageUrl
                      : (item as FoundItem).imageUrl;
                  final String? imageBase64 = isLostType
                      ? (item as LostItem).imageBase64
                      : (item as FoundItem).imageBase64;
                  final String userId = isLostType
                      ? (item as LostItem).userId
                      : (item as FoundItem).userId;
                  final String userEmail = isLostType
                      ? (item as LostItem).userEmail
                      : (item as FoundItem).userEmail;
                  final DateTime createdAt = isLostType
                      ? (item as LostItem).createdAt
                      : (item as FoundItem).createdAt;

                  final bool isOwner = user?.uid == userId;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                isLostType
                                    ? "Lost item details"
                                    : "Found item details",
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'serif',
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            if (isOwner)
                              GestureDetector(
                                onTap: _deleteItem,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Image container
                        Container(
                          height: 260,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildImage(imageUrl, imageBase64),
                              Positioned(
                                top: 14,
                                left: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.92),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _getStatusIcon(status),
                                        size: 15,
                                        color: _getStatusColor(status),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _getStatusColor(status),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            _tag(isLostType ? "LOST" : "FOUND", typeColor),
                            const SizedBox(width: 8),
                            _tag(
                              category.toUpperCase(),
                              Colors.grey.shade600,
                              bg: Colors.grey.shade200,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Description card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "DESCRIPTION",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade800,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Details grid
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 2.2,
                          children: [
                            _buildDetailCard(
                              icon: Icons.location_on,
                              title: 'Location',
                              value: location,
                            ),
                            _buildDetailCard(
                              icon: Icons.calendar_today,
                              title: 'Date',
                              value: DateFormat('MMM d, yyyy').format(date),
                            ),
                            _buildDetailCard(
                              icon: Icons.access_time,
                              title: 'Reported',
                              value: _timeAgo(createdAt),
                            ),
                            _buildDetailCard(
                              icon: Icons.person,
                              title: 'Reported By',
                              value: userEmail.isNotEmpty
                                  ? userEmail.split('@').first
                                  : 'Unknown',
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Owner: status update
                        if (isOwner) ...[
                          Text(
                            "UPDATE STATUS",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _getStatusOptions(widget.itemType, status)
                                .map((statusOption) {
                                  final active = statusOption == status;
                                  return GestureDetector(
                                    onTap: active
                                        ? null
                                        : () => _updateStatus(statusOption),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? _getStatusColor(statusOption)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        statusOption,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: active
                                              ? Colors.white
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  );
                                })
                                .toList(),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Claim button
                        if (!isOwner &&
                            status != 'Claimed' &&
                            status != 'Returned') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: _isClaiming ? null : _claimItem,
                              icon: _isClaiming
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.handshake),
                              label: Text(
                                _isClaiming
                                    ? 'Processing...'
                                    : 'Claim this item',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryOrange,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Contact button
                        if (!isOwner && status != 'Returned') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _showSnackBar(
                                  'Contact: ${userEmail.isNotEmpty ? userEmail : 'Email not available'}',
                                  kTeal,
                                );
                              },
                              icon: const Icon(Icons.email_outlined),
                              label: const Text(
                                'Contact reporter',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: kTeal,
                                side: const BorderSide(color: kTeal),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Delete button
                        if (isOwner) ...[
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: _deleteItem,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text(
                                'Delete item',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red.shade400,
                                side: BorderSide(color: Colors.red.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _tag(String text, Color color, {Color? bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg ?? color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: bg != null ? color : color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _buildImage(String imageUrl, String? imageBase64) {
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(imageBase64),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildPlaceholderImage(),
        );
      } catch (e) {
        return _buildPlaceholderImage();
      }
    }

    if (imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('data:image')) {
        try {
          final base64String = imageUrl.split(',').last;
          return Image.memory(
            base64Decode(base64String),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildPlaceholderImage(),
          );
        } catch (e) {
          return _buildPlaceholderImage();
        }
      }

      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.grey[100],
            child: const Center(
              child: CircularProgressIndicator(color: kPrimaryOrange),
            ),
          );
        },
      );
    }

    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[100],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 56, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: kPrimaryOrange),
              const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  List<String> _getStatusOptions(String type, String currentStatus) {
    if (type == 'lost') {
      const allStatuses = ['Lost', 'Found', 'Claimed', 'Returned'];
      final index = allStatuses.indexOf(currentStatus);
      return allStatuses.sublist(index < 0 ? 0 : index);
    } else {
      const allStatuses = ['Found', 'Claimed', 'Returned'];
      final index = allStatuses.indexOf(currentStatus);
      return allStatuses.sublist(index < 0 ? 0 : index);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Lost':
        return kPrimaryOrange;
      case 'Found':
        return kTeal;
      case 'Claimed':
        return Colors.blue;
      case 'Returned':
        return kPurple;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Lost':
        return Icons.search_off;
      case 'Found':
        return Icons.check_circle;
      case 'Claimed':
        return Icons.handshake;
      case 'Returned':
        return Icons.verified;
      default:
        return Icons.help;
    }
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

// ============ CLAIM DIALOG WIDGET ============
class _ClaimDialog extends StatefulWidget {
  final String itemTitle;
  final String itemType;

  const _ClaimDialog({required this.itemTitle, required this.itemType});

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLost = widget.itemType == 'lost';
    final typeColor = isLost ? kPrimaryOrange : kTeal;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(24),
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: typeColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.handshake_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Claim Item',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kCreamBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ITEM',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.itemTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.itemType.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: typeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'MESSAGE (OPTIONAL)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _messageController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Add a message to the owner...',
                hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                filled: true,
                fillColor: kCreamBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: kPrimaryOrange),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'The owner will be notified and you can contact them via email.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        'message': _messageController.text.trim(),
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Submit Claim',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
