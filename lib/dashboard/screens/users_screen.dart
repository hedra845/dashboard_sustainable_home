
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    try {
      final response = await _supabase.from('profiles').select();
      setState(() {
        _users = response;
        _isLoading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch users: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('App Users (Profiles)', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Name')),
                        DataColumn(label: Text('Locale')),
                        DataColumn(label: Text('CO2 Saved')),
                        DataColumn(label: Text('Waste Reduced')),
                        DataColumn(label: Text('Created At')),
                      ],
                      rows: _users.map<DataRow>((u) => DataRow(cells: [
                        DataCell(Text(u['full_name'] ?? 'N/A')),
                        DataCell(Text(u['locale'] ?? 'ar')),
                        DataCell(Text(u['co2_saved_kg'].toString())),
                        DataCell(Text(u['waste_reduced_kg'].toString())),
                        DataCell(Text(u['created_at'].toString().substring(0, 10))),
                      ])).toList(),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
