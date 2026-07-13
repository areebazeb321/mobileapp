import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Controllers for search fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  DateTime? _selectedDate;

  // Recent searches
  List<String> _recentSearches = ['Wallet', 'iPhone', 'Keys'];

  // Dummy data for lost items
  final List<Map<String, dynamic>> _lostItems = [
    {
      'id': 1,
      'name': 'Wallet',
      'description': 'Black leather wallet',
      'location': 'Central Park',
      'date': DateTime(2026, 6, 28),
      'color': Colors.green.shade50,
      'image': Icons.wallet,
    },
    {
      'id': 2,
      'name': 'Phone',
      'description': 'iPhone 15 Pro Max',
      'location': 'Library',
      'date': DateTime(2026, 6, 25),
      'color': Colors.green.shade50,
      'image': Icons.phone_android,
    },
    {
      'id': 3,
      'name': 'Keys',
      'description': 'Car keys with blue fob',
      'location': 'Gym',
      'date': DateTime(2026, 6, 22),
      'color': Colors.green.shade50,
      'image': Icons.key,
    },
    {
      'id': 4,
      'name': 'Backpack',
      'description': 'Nike black backpack',
      'location': 'Bus Station',
      'date': DateTime(2026, 6, 20),
      'color': Colors.green.shade50,
      'image': Icons.backpack,
    },
    {
      'id': 5,
      'name': 'Laptop',
      'description': 'Dell XPS 13',
      'location': 'Coffee Shop',
      'date': DateTime(2026, 6, 18),
      'color': Colors.green.shade50,
      'image': Icons.laptop,
    },
  ];

  // Recently found items (only 3)
  final List<Map<String, dynamic>> _recentlyFoundItems = [
    {
      'id': 1,
      'name': 'Student ID Card',
      'description': 'University ID card',
      'location': 'Library',
      'date': DateTime(2026, 7, 2),
      'color': Colors.green.shade50,
      'image': Icons.credit_card,
      'foundBy': 'Ahmed Raza',
      'time': '2 hours ago',
    },
    {
      'id': 2,
      'name': 'Water Bottle',
      'description': 'Blue Hydro Flask',
      'location': 'Gym',
      'date': DateTime(2026, 7, 1),
      'color': Colors.green.shade50,
      'image': Icons.water_drop,
      'foundBy': 'Sara Khan',
      'time': '1 day ago',
    },
    {
      'id': 3,
      'name': 'Notebook',
      'description': 'Math notebook with blue cover',
      'location': 'Room 301',
      'date': DateTime(2026, 6, 30),
      'color': Colors.green.shade50,
      'image': Icons.note,
      'foundBy': 'Ali Hassan',
      'time': '2 days ago',
    },
  ];

  List<Map<String, dynamic>> _filteredItems = [];
  bool _isFilterExpanded = false;
  bool _showRecentSearches = true;
  bool _showRecentlyFound = true;

  @override
  void initState() {
    super.initState();
    _filteredItems = _lostItems;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // Filter logic
  void _filterItems() {
    setState(() {
      _filteredItems = _lostItems.where((item) {
        final nameMatch =
            _nameController.text.isEmpty ||
            item['name']!.toLowerCase().contains(
              _nameController.text.toLowerCase(),
            );
        final descMatch =
            _descriptionController.text.isEmpty ||
            item['description']!.toLowerCase().contains(
              _descriptionController.text.toLowerCase(),
            );
        final locationMatch =
            _locationController.text.isEmpty ||
            item['location']!.toLowerCase().contains(
              _locationController.text.toLowerCase(),
            );
        final dateMatch =
            _selectedDate == null ||
            (item['date'] as DateTime).isAtSameMomentAs(_selectedDate!);
        return nameMatch && descMatch && locationMatch && dateMatch;
      }).toList();

      // Hide recent sections when searching
      _showRecentSearches =
          _nameController.text.isEmpty &&
          _descriptionController.text.isEmpty &&
          _locationController.text.isEmpty &&
          _selectedDate == null;
      _showRecentlyFound = _showRecentSearches;
    });
  }

  void _clearFilters() {
    setState(() {
      _nameController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _selectedDate = null;
      _filteredItems = _lostItems;
      _showRecentSearches = true;
      _showRecentlyFound = true;
    });
  }

  void _addRecentSearch(String query) {
    if (query.isNotEmpty && !_recentSearches.contains(query)) {
      setState(() {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  void _performSearch(String query) {
    _nameController.text = query;
    _addRecentSearch(query);
    _filterItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: const Text(
          'Search Items',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search Bar with Expand/Collapse Toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Main Search Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.green.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _nameController,
                          onChanged: (value) {
                            _filterItems();
                            if (value.isNotEmpty) {
                              _showRecentSearches = false;
                            }
                          },
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              _performSearch(value);
                            }
                          },
                          decoration: const InputDecoration(
                            hintText: 'Search by name...',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: InputBorder.none,
                            icon: Icon(Icons.search, color: Colors.green),
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isFilterExpanded ? Icons.expand_less : Icons.tune,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _isFilterExpanded = !_isFilterExpanded;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                // Expandable Filter Section
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    children: [
                      const SizedBox(height: 16),
                      const Divider(color: Colors.green, thickness: 1),
                      const SizedBox(height: 16),

                      // Description Filter
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.green.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _descriptionController,
                          onChanged: (value) => _filterItems(),
                          decoration: const InputDecoration(
                            hintText: 'Search by description...',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: InputBorder.none,
                            icon: Icon(
                              Icons.description_outlined,
                              color: Colors.green,
                            ),
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Location Filter
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.green.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _locationController,
                          onChanged: (value) => _filterItems(),
                          decoration: const InputDecoration(
                            hintText: 'Search by location...',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: InputBorder.none,
                            icon: Icon(
                              Icons.location_on_outlined,
                              color: Colors.green,
                            ),
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date Picker
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.green.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, color: Colors.green),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        _selectedDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                    builder: (context, child) {
                                      return Theme(
                                        data: ThemeData.light().copyWith(
                                          colorScheme: ColorScheme.light(
                                            primary: Colors.green,
                                            onPrimary: Colors.white,
                                            surface: Colors.green.shade50,
                                            onSurface: Colors.green.shade900,
                                          ),
                                          dialogBackgroundColor: Colors.white,
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _selectedDate = picked;
                                      _filterItems();
                                    });
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _selectedDate == null
                                          ? 'Select Date'
                                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                                      style: TextStyle(
                                        color: _selectedDate == null
                                            ? Colors.grey.shade600
                                            : Colors.green.shade800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (_selectedDate != null)
                                      IconButton(
                                        icon: Icon(
                                          Icons.clear,
                                          size: 18,
                                          color: Colors.green.shade700,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _selectedDate = null;
                                            _filterItems();
                                          });
                                        },
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                _filterItems();
                                setState(() {
                                  _isFilterExpanded = false;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 2,
                              ),
                              child: const Text(
                                'Apply Filters',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _clearFilters,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green,
                                side: BorderSide(
                                  color: Colors.green.shade300,
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Clear All',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                  crossFadeState: _isFilterExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
              ],
            ),
          ),

          // Results count / Clear filters button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _nameController.text.isNotEmpty ||
                          _descriptionController.text.isNotEmpty ||
                          _locationController.text.isNotEmpty ||
                          _selectedDate != null
                      ? '${_filteredItems.length} items found'
                      : 'Recent Activity',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                if (_nameController.text.isNotEmpty ||
                    _descriptionController.text.isNotEmpty ||
                    _locationController.text.isNotEmpty ||
                    _selectedDate != null)
                  TextButton(
                    onPressed: _clearFilters,
                    style: TextButton.styleFrom(foregroundColor: Colors.green),
                    child: const Text('Clear'),
                  ),
              ],
            ),
          ),

          // Main Content (Recent Searches + Recently Found + Results)
          Expanded(
            child:
                _nameController.text.isNotEmpty ||
                    _descriptionController.text.isNotEmpty ||
                    _locationController.text.isNotEmpty ||
                    _selectedDate != null
                ? _buildResultsList()
                : _buildRecentContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Searches Section
          if (_recentSearches.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                // Use Wrap with proper constraints
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _recentSearches.map((search) {
                        return GestureDetector(
                          onTap: () => _performSearch(search),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.05),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 16,
                                  color: Colors.green.shade600,
                                ),
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth * 0.5,
                                  ),
                                  child: Text(
                                    search,
                                    style: TextStyle(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _recentSearches.remove(search);
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),

          // Recently Found Items Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recently Found Items',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('View all found items'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.green),
                    child: const Text('See All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._recentlyFoundItems.map((item) => _buildRecentFoundCard(item)),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildRecentFoundCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade100.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item['image'] as IconData,
              color: Colors.green.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['description']!,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Colors.green.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item['location']!,
                          style: TextStyle(
                            color: Colors.green.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 12,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Found by ${item['foundBy']}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item['time']!,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Found',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.green.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    return _filteredItems.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: Colors.green.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No items found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.green.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            physics: const BouncingScrollPhysics(),
            itemCount: _filteredItems.length,
            itemBuilder: (context, index) {
              final item = _filteredItems[index];
              return _buildItemCard(item);
            },
          );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade100.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(
            _getIconForItem(item['name']),
            color: Colors.green.shade700,
            size: 28,
          ),
        ),
        title: Text(
          item['name']!,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.green.shade900,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              item['description']!,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.green.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item['location']!,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.green.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${item['date'].day}/${item['date'].month}/${item['date'].year}',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.chevron_right_rounded,
            color: Colors.green.shade700,
          ),
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Selected: ${item['name']}'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForItem(String name) {
    switch (name.toLowerCase()) {
      case 'wallet':
        return Icons.wallet;
      case 'phone':
        return Icons.phone_android;
      case 'keys':
        return Icons.key;
      case 'backpack':
        return Icons.backpack;
      case 'laptop':
        return Icons.laptop;
      default:
        return Icons.search;
    }
  }
}
