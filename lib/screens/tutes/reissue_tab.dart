import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../models/tute_distribution_model.dart';
import '../../providers/tute_provider.dart';

class ReissueTab extends StatefulWidget {
  const ReissueTab({super.key});

  @override
  State<ReissueTab> createState() => _ReissueTabState();
}

class _ReissueTabState extends State<ReissueTab> {
  final List<String> _filters = ['Pending', 'Approved', 'Rejected', 'All'];

  int _selectedFilter = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadReissues();
    });
  }

  Future<void> _loadReissues() async {
    try {
      await context.read<TuteProvider>().loadDistributions();
    } catch (_) {
      // The provider stores the API error
    }
  }

  bool _isReissue(TuteDistributionModel item) {
    return item.isReissue ||
        (item.reissueStatus != null && item.reissueStatus!.trim().isNotEmpty);
  }

  String _normalizedStatus(TuteDistributionModel item) {
    return (item.reissueStatus ?? '').trim().toLowerCase();
  }

  List<TuteDistributionModel> _filteredReissues(
    List<TuteDistributionModel> items,
  ) {
    final reissues = items.where(_isReissue).toList();

    final filtered = switch (_filters[_selectedFilter]) {
      'Pending' =>
        reissues.where((item) => _normalizedStatus(item) == 'pending').toList(),
      'Approved' =>
        reissues
            .where((item) => _normalizedStatus(item) == 'approved')
            .toList(),
      'Rejected' =>
        reissues
            .where((item) => _normalizedStatus(item) == 'rejected')
            .toList(),
      _ => reissues,
    };

    filtered.sort((a, b) {
      final aDate = a.distributedTime ?? a.distributedDate;
      final bDate = b.distributedTime ?? b.distributedDate;

      if (aDate == null) return 1;
      if (bDate == null) return -1;

      return bDate.compareTo(aDate);
    });

    return filtered;
  }

  String _formatDateTime(DateTime? date) {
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

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '$hour:$minute $period';
  }

  Future<void> _reviewReissue(
    TuteDistributionModel item, {
    required bool approve,
  }) async {
    final canApprove = context
        .read<SelectedInstituteProvider>()
        .canApproveModule('Materials');

    if (!canApprove) return;

    final commentController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(approve ? 'Approve reissue?' : 'Reject reissue?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                approve
                    ? 'Are you sure you want to approve this reissue request?'
                    : 'Are you sure you want to reject this reissue request?',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Comment (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: approve ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text(approve ? 'Approve' : 'Reject'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      commentController.dispose();
      return;
    }

    try {
      if (!mounted) return;
      await context.read<TuteProvider>().reviewReissue(
        distributionId: item.id,
        approve: approve,
        comment: commentController.text.trim(),
      );

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: approve
            ? 'Reissue request approved.'
            : 'Reissue request rejected.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Review Request',
        message: e.toString(),
        type: AppMessageType.error,
      );
    } finally {
      commentController.dispose();
    }
  }

  Widget _buildFilterButton(String title, int index) {
    final selected = _selectedFilter == index;

    return InkWell(
      onTap: () {
        setState(() => _selectedFilter = index);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE5EAFE) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? const Color(0xFFE5EAFE)
                : AppColors.profileDivider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 13, color: AppColors.primary),
              const SizedBox(width: 5),
            ],
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: selected ? AppColors.primary : AppColors.authIcon,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReissueCard(TuteDistributionModel item) {
    final status = item.reissueStatus ?? 'Pending';
    final isPending = status.toLowerCase() == 'pending';

    final canApprove = context
        .watch<SelectedInstituteProvider>()
        .canApproveModule('Materials');

    final dateTime = item.distributedTime ?? item.distributedDate;

    final details = [
      _formatDateTime(dateTime),
      if (item.className.isNotEmpty) item.className,
      if (item.distributedBy.isNotEmpty) 'by ${item.distributedBy}',
      if (item.reissueReason != null && item.reissueReason!.isNotEmpty)
        item.reissueReason!,
      status,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3, right: 10),
            child: Icon(Icons.replay, size: 18, color: AppColors.primary),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.studentName} · ${item.materialTitle}'
                  '${item.unitNo.isNotEmpty ? ' — ${item.unitNo}' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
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
          if (isPending && canApprove) ...[
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Reject',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              padding: EdgeInsets.zero,
              onPressed: () => _reviewReissue(item, approve: false),
              icon: const Icon(Icons.close, size: 19, color: Colors.blue),
            ),
            IconButton(
              tooltip: 'Approve',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              padding: EdgeInsets.zero,
              onPressed: () => _reviewReissue(item, approve: true),
              icon: const Icon(Icons.check, size: 19, color: Colors.green),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TuteProvider>(
      builder: (context, provider, child) {
        final reissues = _filteredReissues(provider.distributions);

        return Column(
          children: [
            SizedBox(
              height: 43,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  return _buildFilterButton(_filters[index], index);
                },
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
                              onPressed: _loadReissues,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (reissues.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _loadReissues,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          Center(
                            child: Text(
                              'No ${_filters[_selectedFilter].toLowerCase()} '
                              'reissue requests found.',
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
                    onRefresh: _loadReissues,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      itemCount: reissues.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 5),
                      itemBuilder: (context, index) {
                        return _buildReissueCard(reissues[index]);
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
