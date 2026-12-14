import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/hall_model.dart';
import '../../providers/hall_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/cards/hall_list_tile.dart';
import '../../widgets/buttons/register_fab.dart';
import 'hall_form_screen.dart';
import 'hall_details_screen.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class HallsScreen extends StatefulWidget {
  const HallsScreen({super.key});

  @override
  State<HallsScreen> createState() => _HallsScreenState();
}

class _HallsScreenState extends State<HallsScreen> {
  final _searchController = TextEditingController();
  int? _loadedInstituteId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final selectedProvider = context.read<SelectedInstituteProvider>();
    final instituteId = selectedProvider.selectedInstituteId;

    if (!selectedProvider.canViewModule('Halls')) {
      _loadedInstituteId = instituteId;
      return;
    }

    if (_loadedInstituteId != instituteId) {
      _loadedInstituteId = instituteId;
      _searchController.clear();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (context.read<SelectedInstituteProvider>().canViewModule('Halls')) {
          context.read<HallProvider>().loadHalls(instituteId);
        }
      });
    }
  }

  Future<void> _changeStatus(HallModel hall, String status) async {
    if (!context.read<SelectedInstituteProvider>().canEditModule('Halls')) {
      return;
    }

    try {
      await context.read<HallProvider>().changeStatus(hall, status);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Hall status updated successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Error',
        message: 'Unable to update hall status: $error',
        type: AppMessageType.error,
      );

      // Reload the hall list after the error dialog is closed.
      if (!mounted) return;

      final instituteId = context
          .read<SelectedInstituteProvider>()
          .selectedInstituteId;

      await context.read<HallProvider>().loadHalls(instituteId);
    }
  }

  Future<void> _openHallDetails(HallModel hall) async {
    final selectedProvider = context.read<SelectedInstituteProvider>();

    if (!selectedProvider.canViewModule('Halls')) {
      return;
    }

    final instituteId = selectedProvider.selectedInstituteId;
    final hallProvider = context.read<HallProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<HallProvider>.value(value: hallProvider),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedProvider,
            ),
          ],
          child: HallDetailsScreen(instituteId: instituteId, hallId: hall.id),
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await hallProvider.loadHalls(instituteId);
    }
  }

  Future<void> _openAddHall() async {
    final selectedProvider = context.read<SelectedInstituteProvider>();

    if (!selectedProvider.canCreateModule('Halls')) {
      return;
    }

    final instituteId = selectedProvider.selectedInstituteId;
    final hallProvider = context.read<HallProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<HallProvider>.value(value: hallProvider),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedProvider,
            ),
          ],
          child: HallFormScreen(instituteId: instituteId),
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await hallProvider.loadHalls(instituteId);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewHalls = permissions.canViewModule('Halls');
    final canCreateHalls = permissions.canCreateModule('Halls');
    final canEditHalls = permissions.canEditModule('Halls');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Halls',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: !canViewHalls
          ? const Center(
              child: Text('You do not have permission to view halls.'),
            )
          : Consumer<HallProvider>(
              builder: (context, provider, _) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: provider.searchHalls,
                        textInputAction: TextInputAction.search,
                        cursorColor: AppColors.primary,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.authHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search name, number, building',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: AppColors.authIcon,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.authIcon,
                            size: 19,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.profileDivider,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null
                          ? Center(child: Text(provider.errorMessage!))
                          : provider.halls.isEmpty
                          ? const Center(child: Text('No halls found'))
                          : RefreshIndicator(
                              onRefresh: () {
                                final instituteId = context
                                    .read<SelectedInstituteProvider>()
                                    .selectedInstituteId;

                                return provider.loadHalls(instituteId);
                              },
                              child: ListView.separated(
                                padding: const EdgeInsets.only(bottom: 90),
                                itemCount: provider.halls.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 1,
                                  color: AppColors.profileDivider,
                                ),
                                itemBuilder: (context, index) {
                                  final hall = provider.halls[index];

                                  return HallListTile(
                                    hall: hall,
                                    isUpdating: provider.isUpdating(hall.id),
                                    onStatusChanged: (status) {
                                      if (canEditHalls) {
                                        _changeStatus(hall, status);
                                      }
                                    },
                                    onTap: () {
                                      _openHallDetails(hall);
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
      floatingActionButton: canViewHalls && canCreateHalls
          ? RegisterFab(label: 'Add hall', onPressed: _openAddHall)
          : null,
    );
  }
}
