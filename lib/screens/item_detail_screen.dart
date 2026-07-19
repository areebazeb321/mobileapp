import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../models/lost_item.dart';
import '../models/found_item.dart';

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

      // ✅ Get title first (no await inside string)
      final itemTitle = await _getItemTitle();

      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Claim Item',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Are you sure you want to claim this item?'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Item: $itemTitle', // ✅ Use variable
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'The owner will be notified of your claim.',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Claim'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() {
        _isClaiming = true;
      });

      await _updateStatus('Claimed');

      final item = await _itemFuture;
      final ownerId = widget.itemType == 'lost'
          ? (item as LostItem).userId
          : (item as FoundItem).userId;

      // ✅ Use itemTitle variable (no await in string)
      await _firestoreService.sendNotification(
        userId: ownerId,
        title: '📌 New Claim on Your Item',
        message:
            'Someone has claimed your item: $itemTitle. Please review the claim.',
        itemId: widget.itemId,
        type: 'claimed',
      );

      if (mounted) {
        _showSnackBar(
          'Item claimed successfully! Owner notified.',
          Colors.green,
        );
        _loadItem();
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error claiming item: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isClaiming = false;
        });
      }
    }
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // ✅ Fixed
        ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.itemType == 'lost'
              ? 'Lost Item Details'
              : 'Found Item Details',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteItem,
            tooltip: 'Delete item',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : FutureBuilder(
              future: _itemFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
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
                            backgroundColor: Colors.green,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final item = snapshot.data;

                final String title = widget.itemType == 'lost'
                    ? (item as LostItem).title
                    : (item as FoundItem).title;
                final String description = widget.itemType == 'lost'
                    ? (item as LostItem).description
                    : (item as FoundItem).description;
                final String category = widget.itemType == 'lost'
                    ? (item as LostItem).category
                    : (item as FoundItem).category;
                final String location = widget.itemType == 'lost'
                    ? (item as LostItem).location
                    : (item as FoundItem).location;
                final DateTime date = widget.itemType == 'lost'
                    ? (item as LostItem).date
                    : (item as FoundItem).date;
                final String status = widget.itemType == 'lost'
                    ? (item as LostItem).status
                    : (item as FoundItem).status;
                final String imageUrl = widget.itemType == 'lost'
                    ? (item as LostItem).imageUrl
                    : (item as FoundItem).imageUrl;
                final String? imageBase64 = widget.itemType == 'lost'
                    ? (item as LostItem).imageBase64
                    : (item as FoundItem).imageBase64;
                final String userId = widget.itemType == 'lost'
                    ? (item as LostItem).userId
                    : (item as FoundItem).userId;
                final String userEmail = widget.itemType == 'lost'
                    ? (item as LostItem).userEmail
                    : (item as FoundItem).userEmail;
                final DateTime createdAt = widget.itemType == 'lost'
                    ? (item as LostItem).createdAt
                    : (item as FoundItem).createdAt;

                final bool isOwner = user?.uid == userId;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full size image
                      _buildImage(imageUrl, imageBase64),
                      const SizedBox(height: 16),

                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(status),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              color: _getStatusColor(status),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(status),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Category
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '📂 $category',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description Card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16), // ✅ Fixed
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey[800],
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Details Grid
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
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

                      // Owner Actions
                      if (isOwner) ...[
                        const Text(
                          'Update Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getStatusOptions(widget.itemType, status)
                              .map((statusOption) {
                                return ElevatedButton(
                                  onPressed: statusOption == status
                                      ? null
                                      : () => _updateStatus(statusOption),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: statusOption == status
                                        ? Colors.green
                                        : Colors.grey[300],
                                    foregroundColor: statusOption == status
                                        ? Colors.white
                                        : Colors.black87,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        20,
                                      ), // ✅ Fixed
                                    ),
                                  ),
                                  child: Text(statusOption),
                                );
                              })
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Claim Button
                      if (!isOwner &&
                          status != 'Claimed' &&
                          status != 'Returned') ...[
                        SizedBox(
                          width: double.infinity,
                          height: 50,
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
                              _isClaiming ? 'Processing...' : 'Claim This Item',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  12,
                                ), // ✅ Fixed
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Contact button
                      if (!isOwner && status != 'Returned') ...[
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              _showSnackBar(
                                'Contact: ${userEmail.isNotEmpty ? userEmail : 'Email not available'}',
                                Colors.green,
                              );
                            },
                            icon: const Icon(Icons.email),
                            label: const Text(
                              'Contact Reporter',
                              style: TextStyle(fontSize: 16),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.green,
                              side: const BorderSide(color: Colors.green),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  12,
                                ), // ✅ Fixed
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Delete button
                      if (isOwner) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _deleteItem,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text(
                              'Delete Item',
                              style: TextStyle(fontSize: 16),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  12,
                                ), // ✅ Fixed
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
    );
  }

  Widget _buildImage(String imageUrl, String? imageBase64) {
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(
            base64Decode(imageBase64),
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholderImage();
            },
          ),
        );
      } catch (e) {
        return _buildPlaceholderImage();
      }
    }

    if (imageUrl.isNotEmpty) {
      if (imageUrl.startsWith('data:image')) {
        try {
          final base64String = imageUrl.split(',').last;
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              base64Decode(base64String),
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholderImage();
              },
            ),
          );
        } catch (e) {
          return _buildPlaceholderImage();
        }
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          imageUrl,
          height: 250,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholderImage();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 250,
              width: double.infinity,
              color: Colors.grey[200],
              child: const Center(
                child: CircularProgressIndicator(color: Colors.green),
              ),
            );
          },
        ),
      );
    }

    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'No Image Available',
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
    return Card(
      elevation: 0,
      color: Colors.grey[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getStatusOptions(String type, String currentStatus) {
    if (type == 'lost') {
      const allStatuses = ['Lost', 'Found', 'Claimed', 'Returned'];
      final index = allStatuses.indexOf(currentStatus);
      return allStatuses.sublist(index);
    } else {
      const allStatuses = ['Found', 'Claimed', 'Returned'];
      final index = allStatuses.indexOf(currentStatus);
      return allStatuses.sublist(index);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Lost':
        return Colors.orange;
      case 'Found':
        return Colors.green;
      case 'Claimed':
        return Colors.blue;
      case 'Returned':
        return Colors.purple;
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
