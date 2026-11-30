import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/tute_provider.dart';

class PendingTab extends StatefulWidget {
  const PendingTab({super.key});

  @override
  State<PendingTab> createState() => _PendingTabState();
}

class _PendingTabState extends State<PendingTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadPending();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPending() async {
    final canView = context.read<SelectedInstituteProvider>().canViewModule(
      'Materials',
    );

    if (!canView) return;

    try {
      await context.read<TuteProvider>().loadPendingMaterials();
    } catch (_) {}
  }

  List<Map<String, dynamic>> _filterPending(List<Map<String, dynamic>> items) {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return items;

    return items.where((item) {
      final studentName = (item['studentName'] ?? '').toString();
      final studentNo = (item['studentNo'] ?? '').toString();
      final materialTitle = (item['materialTitle'] ?? '').toString();
      final unitNo = (item['unitNo'] ?? '').toString();
      final className = (item['className'] ?? '').toString();

      return studentName.toLowerCase().contains(query) ||
          studentNo.toLowerCase().contains(query) ||
          materialTitle.toLowerCase().contains(query) ||
          unitNo.toLowerCase().contains(query) ||
          className.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildPendingCard(Map<String, dynamic> item) {
    final studentName = (item['studentName'] ?? '').toString();
    final studentNo = (item['studentNo'] ?? '').toString();
    final materialTitle = (item['materialTitle'] ?? '').toString();
    final unitNo = (item['unitNo'] ?? '').toString();
    final className = (item['className'] ?? '').toString();

    final daysPending =
        int.tryParse((item['daysPending'] ?? 0).toString()) ?? 0;

    final releaseDate = (item['releaseDate'] ?? '').toString();

    final isOverdue = daysPending > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$studentName · $materialTitle'
                  '${unitNo.isNotEmpty ? ' — $unitNo' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (className.isNotEmpty) className,
                    if (releaseDate.isNotEmpty) 'Released $releaseDate',
                    if (studentNo.isNotEmpty) studentNo,
                  ].join(' · '),
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.35,
                    color: AppColors.authIcon,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '$daysPending d',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isOverdue ? Colors.red : AppColors.authIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canView = context.watch<SelectedInstituteProvider>().canViewModule(
      'Materials',
    );

    if (!canView) {
      return const Center(
        child: Text('You do not have permission to view pending materials.'),
      );
    }
    return Consumer<TuteProvider>(
      builder: (context, provider, child) {
        final pendingItems = _filterPending(provider.pendingMaterials);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Filter by student, tute or class',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authHint,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: AppColors.authIcon,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.profileDivider,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (provider.isPendingLoading &&
                      provider.pendingMaterials.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (provider.pendingErrorMessage != null &&
                      provider.pendingMaterials.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              provider.pendingErrorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _loadPending,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (pendingItems.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _loadPending,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          Center(
                            child: Text(
                              _searchQuery.isEmpty
                                  ? 'No pending materials found.'
                                  : 'No matching pending materials found.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.authIcon,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _loadPending,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 2, bottom: 16),
                      itemCount: pendingItems.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.profileDivider,
                      ),
                      itemBuilder: (context, index) {
                        return _buildPendingCard(pendingItems[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
