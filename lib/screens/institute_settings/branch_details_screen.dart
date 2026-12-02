import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../models/institute_branch_model.dart';
import '../../providers/institute_branch_provider.dart';
import '../auth/register_institute_screen.dart';

class BranchDetailsScreen extends StatefulWidget {
  final InstituteBranchModel branch;

  const BranchDetailsScreen({super.key, required this.branch});

  @override
  State<BranchDetailsScreen> createState() => _BranchDetailsScreenState();
}

class _BranchDetailsScreenState extends State<BranchDetailsScreen> {
  late InstituteBranchModel _branch;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _branch = widget.branch;
  }

  Future<void> _editBranch() async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedInstituteProvider,
            ),
          ],
          child: RegisterInstituteScreen(branchToEdit: _branch),
        ),
      ),
    );

    if (result != true || !mounted) return;

    setState(() {
      _isRefreshing = true;
    });

    final provider = context.read<InstituteBranchProvider>();
    await provider.loadBranches();

    if (!mounted) return;

    final updatedBranch = provider.branches.firstWhere(
      (branch) => branch.id == _branch.id,
      orElse: () => _branch,
    );

    setState(() {
      _branch = updatedBranch;
      _isRefreshing = false;
    });
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '—' : value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Branch Details'),
        actions: [
          IconButton(
            tooltip: 'Edit branch',
            onPressed: _isRefreshing ? null : _editBranch,
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: _isRefreshing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _branch.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Chip(label: Text(_branch.status)),
                      const Divider(height: 24),
                      _detailRow('Branch Code', _branch.code),
                      _detailRow('Organization', _branch.organizationName),
                      _detailRow('Email', _branch.email),
                      _detailRow('Contact Number', _branch.contactNo),
                      _detailRow('Address', _branch.address),
                      _detailRow('City', _branch.cityName),
                      _detailRow('District', _branch.districtName),
                      _detailRow('Created Date', _branch.createdDate),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
