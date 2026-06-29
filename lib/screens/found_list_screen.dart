import 'package:flutter/material.dart';
import 'dashboard.dart';

class FoundItemsListScreen extends StatelessWidget {
  const FoundItemsListScreen({super.key});

  final List<Map<String, dynamic>> dummyItems = const [
    {
      "name": "Black Wallet",
      "description": "Leather wallet found near library",
      "location": "Main Gate",
      "date": "10/06/2026",
      "category": "Wallet",
      "image":
          "https://images.unsplash.com/photo-1601597111158-2fceff292cdc?auto=format&fit=crop&w=800&q=60",
    },
    {
      "name": "Silver Keys",
      "description": "Set of 3 keys with keychain",
      "location": "Parking Area",
      "date": "09/06/2026",
      "category": "Keys",
      "image":
          "https://images.unsplash.com/photo-1586864387967-d02ef85d93e8?auto=format&fit=crop&w=800&q=60",
    },
    {
      "name": "iPhone",
      "description": "iPhone 13 found on bench",
      "location": "Cafeteria",
      "date": "08/06/2026",
      "category": "Phone",
      "image":
          "https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=800&q=60",
    },
    {
      "name": "Student ID Card",
      "description": "ID card of computer science student",
      "location": "Hall Entrance",
      "date": "07/06/2026",
      "category": "ID Card",
      "image":
          "https://images.unsplash.com/photo-1587825140708-dfaf72ae4b04?auto=format&fit=crop&w=800&q=60",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Found Items"),
        backgroundColor: const Color(0xFF7BC47F),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: dummyItems.length,
        itemBuilder: (context, index) {
          final item = dummyItems[index];
          return _buildItemCard(item);
        },
      ),
    );
  }

  Widget _buildItemCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.green),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item["image"],
              height: 80,
              width: 80,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 12),

          // RIGHT TEXT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["name"],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  item["description"],
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Expanded(child: Text(item["location"])),
                  ],
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(item["date"]),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
