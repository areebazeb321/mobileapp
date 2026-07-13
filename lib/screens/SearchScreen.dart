import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/lost_item.dart';
import '../models/found_item.dart';

const Color kBrandGreen = Color(0xFF7BC47F);
const Color kBrandGreenDark = Color(0xFF4CAF50);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  String _query = '';
  DateTime? _selectedDate;
  String? _lostStatusFilter; // null = All
  String? _foundStatusFilter; // null = All

  final List<String> _recentSearches = [];

  static const List<String> _lostStatuses = [
    'Lost',
    'Found',
    'Claimed',
    'Returned',
  ];
  static const List<String> _foundStatuses = ['Found', 'Claimed', 'Returned'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _query = _searchController.text.trim());
    });
  }

  void _commitSearch(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _searchController.text = trimmed;
      _query = trimmed;
      _recentSearches.remove(trimmed);
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 6) _recentSearches.removeLast();
    });
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _selectedDate = null;
      _lostStatusFilter = null;
      _foundStatusFilter = null;
    });
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _selectedDate != null ||
      _lostStatusFilter != null ||
      _foundStatusFilter != null;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _matchesText(String title, String description, String location) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return title.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        location.toLowerCase().contains(q);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: kBrandGreenDark,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        title: const Text(
          'Search Items',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
        centerTitle: true,
        backgroundColor: kBrandGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: kBrandGreen,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              tabs: const [
                Tab(
                  text: 'Lost Items',
                  icon: Icon(Icons.search_rounded, size: 18),
                ),
                Tab(
                  text: 'Found Items',
                  icon: Icon(Icons.inventory_2_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterRow(),
          if (_recentSearches.isNotEmpty && _query.isEmpty)
            _buildRecentSearches(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildLostTab(), _buildFoundTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F8F1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.green.shade100, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: kBrandGreenDark, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                onSubmitted: _commitSearch,
                decoration: const InputDecoration(
                  hintText: 'Search by name, description, location…',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                },
                child: const Icon(Icons.close, size: 18, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    final isLostTab = _tabController.index == 0;
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final statuses = isLostTab ? _lostStatuses : _foundStatuses;
        final currentFilter = isLostTab
            ? _lostStatusFilter
            : _foundStatusFilter;
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.only(bottom: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _statusChip(
                  label: 'All',
                  selected: currentFilter == null,
                  onTap: () => setState(() {
                    if (isLostTab) {
                      _lostStatusFilter = null;
                    } else {
                      _foundStatusFilter = null;
                    }
                  }),
                ),
                const SizedBox(width: 8),
                ...statuses.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _statusChip(
                      label: s,
                      selected: currentFilter == s,
                      onTap: () => setState(() {
                        if (isLostTab) {
                          _lostStatusFilter = _lostStatusFilter == s ? null : s;
                        } else {
                          _foundStatusFilter = _foundStatusFilter == s
                              ? null
                              : s;
                        }
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedDate != null
                          ? kBrandGreenDark.withOpacity(0.12)
                          : const Color(0xFFF1F8F1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _selectedDate != null
                            ? kBrandGreenDark
                            : Colors.green.shade100,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: kBrandGreenDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _selectedDate == null
                              ? 'Date'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: kBrandGreenDark,
                          ),
                        ),
                        if (_selectedDate != null) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => setState(() => _selectedDate = null),
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: kBrandGreenDark,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_hasActiveFilters) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _clearAllFilters,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade400,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: const Text(
                      'Clear all',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kBrandGreenDark : const Color(0xFFF1F8F1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? kBrandGreenDark : Colors.green.shade100,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : kBrandGreenDark,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _recentSearches.map((s) {
          return GestureDetector(
            onTap: () => _commitSearch(s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8F1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 14, color: Colors.green.shade600),
                  const SizedBox(width: 6),
                  Text(
                    s,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() => _recentSearches.remove(s)),
                    child: Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ============ LOST TAB ============

  Widget _buildLostTab() {
    return Consumer<FirestoreService>(
      builder: (context, service, _) {
        return StreamBuilder<List<LostItem>>(
          stream: service.getLostItems(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildError(snapshot.error.toString());
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: kBrandGreenDark),
              );
            }
            final all = snapshot.data ?? [];
            final filtered = all.where((item) {
              final textOk = _matchesText(
                item.title,
                item.description,
                item.location,
              );
              final statusOk =
                  _lostStatusFilter == null || item.status == _lostStatusFilter;
              final dateOk =
                  _selectedDate == null || _sameDay(item.date, _selectedDate!);
              return textOk && statusOk && dateOk;
            }).toList();

            if (all.isEmpty) {
              return _buildEmpty(
                icon: Icons.inbox_outlined,
                title: 'No lost items reported yet',
                subtitle: 'Reported lost items will show up here',
              );
            }
            if (filtered.isEmpty) {
              return _buildEmpty(
                icon: Icons.search_off_rounded,
                title: 'No matches found',
                subtitle: 'Try adjusting your search or filters',
              );
            }

            return Column(
              children: [
                _buildResultsHeader(filtered.length),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildItemCard(
                      title: filtered[index].title,
                      description: filtered[index].description,
                      location: filtered[index].location,
                      date: filtered[index].date,
                      status: filtered[index].status,
                      imageUrl: filtered[index].imageUrl,
                      imageBase64: filtered[index].imageBase64,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============ FOUND TAB ============

  Widget _buildFoundTab() {
    return Consumer<FirestoreService>(
      builder: (context, service, _) {
        return StreamBuilder<List<FoundItem>>(
          stream: service.getFoundItems(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildError(snapshot.error.toString());
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: kBrandGreenDark),
              );
            }
            final all = snapshot.data ?? [];
            final filtered = all.where((item) {
              final textOk = _matchesText(
                item.title,
                item.description,
                item.location,
              );
              final statusOk =
                  _foundStatusFilter == null ||
                  item.status == _foundStatusFilter;
              final dateOk =
                  _selectedDate == null || _sameDay(item.date, _selectedDate!);
              return textOk && statusOk && dateOk;
            }).toList();

            if (all.isEmpty) {
              return _buildEmpty(
                icon: Icons.inbox_outlined,
                title: 'No found items yet',
                subtitle: 'Reported found items will show up here',
              );
            }
            if (filtered.isEmpty) {
              return _buildEmpty(
                icon: Icons.search_off_rounded,
                title: 'No matches found',
                subtitle: 'Try adjusting your search or filters',
              );
            }

            return Column(
              children: [
                _buildResultsHeader(filtered.length),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildItemCard(
                      title: filtered[index].title,
                      description: filtered[index].description,
                      location: filtered[index].location,
                      date: filtered[index].date,
                      status: filtered[index].status,
                      imageUrl: filtered[index].imageUrl,
                      imageBase64: filtered[index].imageBase64,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildResultsHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$count item${count == 1 ? '' : 's'} found',
            style: TextStyle(
              color: Colors.green.shade800,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56, color: Colors.red.shade300),
            const SizedBox(height: 12),
            Text(
              'Something went wrong: $message',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red.shade300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: Colors.green.shade200),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard({
    required String title,
    required String description,
    required String location,
    required DateTime date,
    required String status,
    required String imageUrl,
    required String? imageBase64,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.green.shade100, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade100.withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showItemDetails(
          title: title,
          description: description,
          location: location,
          date: date,
          status: status,
          imageUrl: imageUrl,
          imageBase64: imageBase64,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildThumbnail(imageUrl, imageBase64, 68, 68),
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
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _getStatusColor(status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: kBrandGreenDark,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              color: kBrandGreenDark,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.calendar_today,
                          size: 11,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${date.day}/${date.month}/${date.year}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11.5,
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
    );
  }

  Widget _buildThumbnail(
    String imageUrl,
    String? imageBase64,
    double w,
    double h,
  ) {
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(imageBase64),
          width: w,
          height: h,
          fit: BoxFit.cover,
        );
      } catch (_) {
        // fall through to placeholder
      }
    }
    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholderThumb(w, h),
      );
    }
    return _placeholderThumb(w, h);
  }

  Widget _placeholderThumb(double w, double h) {
    return Container(
      width: w,
      height: h,
      color: const Color(0xFFF1F8F1),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.green.shade300,
      ),
    );
  }

  void _showItemDetails({
    required String title,
    required String description,
    required String location,
    required DateTime date,
    required String status,
    required String imageUrl,
    required String? imageBase64,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildThumbnail(
                      imageUrl,
                      imageBase64,
                      double.infinity,
                      180,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: _getStatusColor(status),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: kBrandGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Text(location, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 15,
                        color: kBrandGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${date.day}/${date.month}/${date.year}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Lost':
        return Colors.orange;
      case 'Found':
        return kBrandGreenDark;
      case 'Claimed':
        return Colors.blue;
      case 'Returned':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
