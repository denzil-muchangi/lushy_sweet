import 'package:flutter/material.dart';
import 'package:admin_app/core/theme/admin_theme.dart';

class AdsManagementScreen extends StatefulWidget {
  const AdsManagementScreen({super.key});

  @override
  State<AdsManagementScreen> createState() => _AdsManagementScreenState();
}

class _AdsManagementScreenState extends State<AdsManagementScreen> {
  // Mock data for ads
  final List<Map<String, dynamic>> _ads = [
    {'id': '1', 'title': 'Luxury Stay in Paris', 'user': 'Jane Smith', 'type': 'Premium', 'status': 'Approved', 'views': 1250},
    {'id': '2', 'title': 'Professional Photography', 'user': 'Alice Brown', 'type': 'Basic', 'status': 'Pending', 'views': 45},
    {'id': '3', 'title': 'VIP Escort Services', 'user': 'Mia Khalifa', 'type': 'Elite', 'status': 'Approved', 'views': 5400},
    {'id': '4', 'title': 'Evening Date Night', 'user': 'Jane Smith', 'type': 'Basic', 'status': 'Flagged', 'views': 12},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Ads Management', style: Theme.of(context).textTheme.headlineSmall),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list),
                label: const Text('Filter Ads'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Title')),
                    DataColumn(label: Text('User')),
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Views')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: _ads.map((ad) {
                    return DataRow(cells: [
                      DataCell(Text(ad['title'])),
                      DataCell(Text(ad['user'])),
                      DataCell(Text(ad['type'])),
                      DataCell(_buildStatusChip(ad['status'])),
                      DataCell(Text(ad['views'].toString())),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility_outlined, color: AdminTheme.primaryBlue),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                            onPressed: () {
                               setState(() {
                                ad['status'] = 'Approved';
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _ads.removeWhere((item) => item['id'] == ad['id']);
                              });
                            },
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Approved':
        color = Colors.green;
        break;
      case 'Pending':
        color = Colors.orange;
        break;
      case 'Flagged':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }
}
