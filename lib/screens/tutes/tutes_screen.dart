import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../models/tute_model.dart';
import '../../models/class_api_model.dart';
import '../../providers/tute_provider.dart';
import '../../providers/class_provider.dart';
import 'new_tute_screen.dart';
import 'distribute_tab.dart';
import 'history_tab.dart';
import 'pending_tab.dart';
import 'reissue_tab.dart';
import 'tute_details_screen.dart';
import '../../providers/selected_institute_provider.dart';

class TutesScreen extends StatefulWidget {
  const TutesScreen({super.key});

  @override
  State<TutesScreen> createState() => _TutesScreenState();
}

class _TutesScreenState extends State<TutesScreen> {
  int _selectedTab = 0;
  bool _showActive = true;

  final TextEditingController _searchController = TextEditingController();

  final List<String> _tabs = [
    'Tutes',
    'Distribute',
    'History',
    'Pending',
    'Reissue',
  ];

  final GlobalKey<DistributeTabState> _distributeTabKey =
      GlobalKey<DistributeTabState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final instituteId = context
          .read<SelectedInstituteProvider>()
          .selectedInstituteId;

      context.read<TuteProvider>().loadTutes(instituteId);
      context.read<ClassProvider>().loadApiClasses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ClassApiModel? _getClassForTute(TuteModel tute, List<ClassApiModel> classes) {
    final classApiId = tute.classApiId.trim();

    if (classApiId.isEmpty) return null;

    for (final classItem in classes) {
      if (classItem.id.trim() == classApiId) {
        return classItem;
      }
    }

    return null;
  }

  String _formatReleaseDate(DateTime date) {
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

  @override
  Widget build(BuildContext context) {
    final canCreateTute = context
        .watch<SelectedInstituteProvider>()
        .canCreateModule('Materials');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Tutes & Materials',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTabs(),
          const Divider(height: 1, color: AppColors.profileDivider),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildTutesTab(),
                DistributeTab(key: _distributeTabKey),
                const HistoryTab(),
                const PendingTab(),
                const ReissueTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedTab == 0 && canCreateTute
          ? FloatingActionButton.extended(
              onPressed: () {
                final classProvider = context.read<ClassProvider>();
                final tuteProvider = context.read<TuteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<ClassProvider>.value(
                          value: classProvider,
                        ),
                        ChangeNotifierProvider<TuteProvider>.value(
                          value: tuteProvider,
                        ),
                      ],
                      child: const NewTuteScreen(),
                    ),
                  ),
                );
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text(
                'New tute',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedTab == index;

          return InkWell(
            onTap: () {
              final shouldRefresh = index == 1 && _selectedTab != 1;

              setState(() {
                _selectedTab = index;
              });

              if (shouldRefresh) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  _distributeTabKey.currentState?.refreshStudentMaterials();
                });
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _tabs[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.authIcon,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 2,
                    width: 30,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTutesTab() {
    return Column(
      children: [
        const SizedBox(height: 12),
        _buildStatusFilter(),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            onChanged: (_) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search tute, unit or class',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.authHint,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.authIcon,
                size: 20,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.profileDivider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Consumer2<TuteProvider, ClassProvider>(
            builder: (context, tuteProvider, classProvider, child) {
              if (tuteProvider.isLoading || classProvider.isApiLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (tuteProvider.errorMessage != null) {
                return Center(child: Text(tuteProvider.errorMessage!));
              }

              if (classProvider.apiErrorMessage != null) {
                return Center(child: Text(classProvider.apiErrorMessage!));
              }

              final query = _searchController.text.trim().toLowerCase();

              final filteredTutes = tuteProvider.tutes.where((tute) {
                final classItem = _getClassForTute(
                  tute,
                  classProvider.apiClasses,
                );

                final className = (classItem?.name ?? tute.className)
                    .toLowerCase();

                final matchesStatus = _showActive
                    ? tute.status == TuteStatus.active
                    : tute.status == TuteStatus.archived;

                final matchesSearch =
                    tute.name.toLowerCase().contains(query) ||
                    tute.unitName.toLowerCase().contains(query) ||
                    className.contains(query);

                return matchesStatus && matchesSearch;
              }).toList();

              filteredTutes.sort(
                (a, b) => b.releaseDate.compareTo(a.releaseDate),
              );

              if (filteredTutes.isEmpty) {
                return const Center(
                  child: Text(
                    'No matching tutes found.',
                    style: TextStyle(fontSize: 13, color: AppColors.authIcon),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: filteredTutes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tute = filteredTutes[index];

                  final classItem = _getClassForTute(
                    tute,
                    classProvider.apiClasses,
                  );

                  final eligible = tute.eligible;
                  final received = tute.received;
                  final pending = tute.pending;

                  return Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final selectedInstituteProvider = this.context
                            .read<SelectedInstituteProvider>();

                        final currentTuteProvider = this.context
                            .read<TuteProvider>();

                        final currentClassProvider = this.context
                            .read<ClassProvider>();

                        final result =
                            await Navigator.push<Map<String, dynamic>>(
                              this.context,
                              MaterialPageRoute(
                                builder: (_) => MultiProvider(
                                  providers: [
                                    ChangeNotifierProvider<
                                      SelectedInstituteProvider
                                    >.value(value: selectedInstituteProvider),
                                    ChangeNotifierProvider<TuteProvider>.value(
                                      value: currentTuteProvider,
                                    ),
                                    ChangeNotifierProvider<ClassProvider>.value(
                                      value: currentClassProvider,
                                    ),
                                  ],
                                  child: TuteDetailsScreen(tute: tute),
                                ),
                              ),
                            );

                        if (!mounted || result == null) return;

                        final instituteId =
                            selectedInstituteProvider.selectedInstituteId;

                        await currentTuteProvider.loadTutes(instituteId);

                        if (!mounted) return;

                        // Delete and edit already display their own messages.
                        if (result['action'] == 'deleted' ||
                            result['action'] == 'edited') {
                          return;
                        }

                        // Keep the existing bulk distribution result handling.
                        final success = result['success'] == true;
                        final message =
                            result['message']?.toString() ??
                            'Distribution completed.';

                        await AppMessageDialog.show(
                          this.context,
                          title: success ? 'Success' : 'Distribution Failed',
                          message: message,
                          type: success
                              ? AppMessageType.success
                              : AppMessageType.error,
                        );
                      },

                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 19,
                              backgroundColor: Color(0xFFE8ECFF),
                              child: Icon(
                                Icons.menu_book,
                                color: AppColors.primary,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tute.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.authHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    classItem?.name ?? tute.className,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.authIcon,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Released ${_formatReleaseDate(tute.releaseDate)}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.authIcon,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$received/$eligible',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.authHeading,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (pending == 0 && eligible > 0)
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 13,
                                      ),
                                    if (pending == 0 && eligible > 0)
                                      const SizedBox(width: 4),
                                    Text(
                                      eligible == 0
                                          ? 'No students'
                                          : pending == 0
                                          ? 'Fully Distributed'
                                          : '$pending pending',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: eligible == 0
                                            ? Colors.grey
                                            : pending == 0
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.profileDivider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterButton(
              title: 'Active',
              isSelected: _showActive,
              onTap: () {
                setState(() {
                  _showActive = true;
                });
              },
            ),
            _buildFilterButton(
              title: 'Archived',
              isSelected: !_showActive,
              onTap: () {
                setState(() {
                  _showActive = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.authIcon,
          ),
        ),
      ),
    );
  }
}
