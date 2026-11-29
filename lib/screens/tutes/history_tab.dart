import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/tute_distribution_model.dart';
import '../../providers/tute_provider.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TuteProvider>().loadDistributions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  IconData _distributionIcon(TuteDistributionModel item) {
    if (item.isReissue) return Icons.replay;
    if (item.distributionType.toLowerCase() == 'bulk') {
      return Icons.groups;
    }
    return Icons.person_outline;
  }

  Color _distributionColor(TuteDistributionModel item) {
    if (item.isReissue) return AppColors.primary;
    if (item.distributionType.toLowerCase() == 'bulk') {
      return Colors.blue;
    }
    return Colors.grey.shade600;
  }

  List<TuteDistributionModel> _filterHistory(
    List<TuteDistributionModel> items,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = items.where((item) {
      if (query.isEmpty) return true;

      return item.studentName.toLowerCase().contains(query) ||
          item.studentNo.toLowerCase().contains(query) ||
          item.materialTitle.toLowerCase().contains(query) ||
          item.unitNo.toLowerCase().contains(query) ||
          item.className.toLowerCase().contains(query) ||
          item.subjectName.toLowerCase().contains(query) ||
          item.distributedBy.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      final aDate = a.distributedTime ?? a.distributedDate;
      final bDate = b.distributedTime ?? b.distributedDate;

      if (aDate == null) return 1;
      if (bDate == null) return -1;

      return bDate.compareTo(aDate);
    });

    return filtered;
  }

  Future<void> _refresh() async {
    await context.read<TuteProvider>().loadDistributions();
  }

  Widget _buildHistoryCard(TuteDistributionModel item) {
    final date = item.distributedDate;
    final time = _formatTime(item.distributedTime);
    final isReissue = item.isReissue;

    final details = <String>[
      if (date != null) _formatDate(date),
      if (time.isNotEmpty) time,
      if (item.className.isNotEmpty) item.className,
      if (item.subjectName.isNotEmpty) item.subjectName,
      if (item.distributedBy.isNotEmpty) 'by ${item.distributedBy}',
      if (isReissue && item.reissueReason != null)
        'reissue: ${item.reissueReason}',
      if (isReissue && item.reissueStatus != null) item.reissueStatus!,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3, right: 12),
            child: Icon(
              _distributionIcon(item),
              size: 19,
              color: _distributionColor(item),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.studentName} · ${item.materialTitle}'
                    '${item.unitNo.isNotEmpty ? ' — ${item.unitNo}' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.authHeading,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    details.join(' · '),
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.35,
                      color: AppColors.authIcon,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TuteProvider>(
      builder: (context, provider, child) {
        final history = _filterHistory(provider.distributions);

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
                  hintText: 'Filter by student or tute',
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
                  if (provider.isDistributionLoading &&
                      provider.distributions.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (provider.distributionErrorMessage != null &&
                      provider.distributions.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              provider.distributionErrorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _refresh,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (history.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          Center(
                            child: Text(
                              _searchQuery.isEmpty
                                  ? 'No distribution history found.'
                                  : 'No matching history found.',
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
                    onRefresh: _refresh,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        return _buildHistoryCard(history[index]);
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
