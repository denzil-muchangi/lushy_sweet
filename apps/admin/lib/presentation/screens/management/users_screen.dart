import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:admin_app/core/theme/admin_theme.dart';

class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({super.key});

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen> {
  List<Map<String, dynamic>> _allUsers = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedRoleFilter = 'All';

  @override
  void initState() {
    super.initState();
    _allUsers = [
      {'id': '1', 'name': 'John Doe', 'email': 'john@example.com', 'role': UserRole.client, 'status': 'Active', 'joined': '2023-10-01'},
      {'id': '2', 'name': 'Jane Smith', 'email': 'jane@example.com', 'role': UserRole.escort, 'status': 'Active', 'joined': '2023-10-05'},
      {'id': '3', 'name': 'Bob Wilson', 'email': 'bob@example.com', 'role': UserRole.client, 'status': 'Banned', 'joined': '2023-09-20'},
      {'id': '4', 'name': 'Alice Brown', 'email': 'alice@example.com', 'role': UserRole.escort, 'status': 'Pending Verification', 'joined': '2023-10-10'},
      {'id': '5', 'name': 'Charlie Davis', 'email': 'charlie@example.com', 'role': UserRole.client, 'status': 'Active', 'joined': '2023-11-12'},
      {'id': '6', 'name': 'Eva Green', 'email': 'eva@example.com', 'role': UserRole.escort, 'status': 'Active', 'joined': '2023-11-15'},
    ];
    _filteredUsers = List.from(_allUsers);
    _searchController.addListener(_applyFilters);
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _allUsers.where((user) {
        final matchesQuery = user['name'].toLowerCase().contains(query) || 
                             user['email'].toLowerCase().contains(query);
        final matchesRole = _selectedRoleFilter == 'All' || 
                            user['role'].toString().split('.').last.toLowerCase() == _selectedRoleFilter.toLowerCase();
        return matchesQuery && matchesRole;
      }).toList();
    });
  }

  void _showEditDialog(Map<String, dynamic> user) {
    final nameController = TextEditingController(text: user['name']);
    final emailController = TextEditingController(text: user['email']);
    UserRole selectedRole = user['role'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 16),
              DropdownButtonFormField<UserRole>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: 'Role'),
                items: UserRole.values.map((role) {
                  return DropdownMenuItem(value: role, child: Text(role.toString().split('.').last));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedRole = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  user['name'] = nameController.text;
                  user['email'] = emailController.text;
                  user['role'] = selectedRole;
                });
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user['name']}? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() {
                _allUsers.removeWhere((u) => u['id'] == user['id']);
                _applyFilters();
              });
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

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
              Text('Users Management', style: Theme.of(context).textTheme.headlineSmall),
              ElevatedButton.icon(
                onPressed: () {
                  // Logic to add a new user could go here
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New User'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search by name or email...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: _selectedRoleFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Role',
                        border: OutlineInputBorder(),
                      ),
                      items: ['All', 'Client', 'Escort'].map((role) {
                        return DropdownMenuItem(value: role, child: Text(role));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          _selectedRoleFilter = val;
                          _applyFilters();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Role')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Joined')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: _filteredUsers.map((user) {
                      return DataRow(cells: [
                        DataCell(Text(user['name'])),
                        DataCell(Text(user['email'])),
                        DataCell(Text(user['role'].toString().split('.').last.toUpperCase())),
                        DataCell(_buildStatusChip(user['status'])),
                        DataCell(Text(user['joined'])),
                        DataCell(Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AdminTheme.primaryBlue, size: 20),
                              tooltip: 'Edit User',
                              onPressed: () => _showEditDialog(user),
                            ),
                            IconButton(
                              icon: Icon(
                                user['status'] == 'Banned' ? Icons.check_circle_outline : Icons.block,
                                color: user['status'] == 'Banned' ? Colors.green : Colors.red,
                                size: 20,
                              ),
                              tooltip: user['status'] == 'Banned' ? 'Unban User' : 'Ban User',
                              onPressed: () {
                                setState(() {
                                  user['status'] = user['status'] == 'Banned' ? 'Active' : 'Banned';
                                });
                                _applyFilters();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                              tooltip: 'Delete User',
                              onPressed: () => _confirmDelete(user),
                            ),
                          ],
                        )),
                      ]);
                    }).toList(),
                  ),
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
      case 'Active':
        color = Colors.green;
        break;
      case 'Banned':
        color = Colors.red;
        break;
      case 'Pending Verification':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 11)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
