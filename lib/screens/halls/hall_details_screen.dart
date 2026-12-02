import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/hall_model.dart';
import '../../providers/hall_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class HallDetailsScreen extends StatefulWidget {
  final int instituteId;
  final String hallId;

  const HallDetailsScreen({
    super.key,
    required this.instituteId,
    required this.hallId,
  });

  @override
  State<HallDetailsScreen> createState() => _HallDetailsScreenState();
}

class _HallDetailsScreenState extends State<HallDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _capacityController = TextEditingController();
  final _buildingController = TextEditingController();
  final _floorController = TextEditingController();

  final List<String> _availableFacilities = [
    'Whiteboard',
    'Black board',
    'Projector',
    'Audio system',
    'Air conditioner',
    'Computers',
    'Internet',
    'Smart board',
    'Accessibility',
  ];

  final Set<String> _selectedFacilities = {};
  final Set<String> _customFacilities = {};

  HallModel? _original;

  String _status = 'Active';

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  String _facilityLabel(HallFacilityModel facility) {
    if (facility.facilityType == 'Other' &&
        facility.customName != null &&
        facility.customName!.isNotEmpty) {
      return facility.customName!;
    }

    const labels = {
      'AudioSystem': 'Audio system',
      'AirConditioner': 'Air conditioner',
      'Blackboard': 'Black board',
      'SmartBoard': 'Smart board',
    };

    return labels[facility.facilityType] ?? facility.facilityType;
  }

  String _facilityType(String label) {
    const types = {
      'Audio system': 'AudioSystem',
      'Air conditioner': 'AirConditioner',
      'Black board': 'Blackboard',
      'Smart board': 'SmartBoard',
    };

    return types[label] ?? label;
  }

  Future<void> _loadDetails() async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Halls')) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }
    try {
      final hall = await context.read<HallProvider>().getHallById(
        widget.hallId,
      );

      if (!mounted) return;

      setState(() {
        _original = hall;

        _nameController.text = hall.name;
        _numberController.text = hall.number;
        _capacityController.text = hall.capacity.toString();
        _buildingController.text = hall.building;
        _floorController.text = hall.floor;

        _status = hall.status;

        for (final facility in hall.facilities) {
          final label = _facilityLabel(facility);

          if (!_availableFacilities.any(
            (item) => item.toLowerCase() == label.toLowerCase(),
          )) {
            _availableFacilities.add(label);
            if (facility.facilityType == 'Other') {
              _customFacilities.add(label);
            }
          }

          _selectedFacilities.add(label);
        }

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      await AppMessageDialog.show(
        context,
        title: 'Unable to Load Hall',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _addCustomFacility() async {
    if (!context.read<SelectedInstituteProvider>().canEditModule('Halls')) {
      return;
    }
    final controller = TextEditingController();

    final facility = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add facility'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Facility name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (facility == null || facility.isEmpty || !mounted) return;

    setState(() {
      final existing = _availableFacilities.any(
        (item) => item.toLowerCase() == facility.toLowerCase(),
      );

      if (!existing) {
        _availableFacilities.add(facility);
        _customFacilities.add(facility);
      }

      _selectedFacilities.add(facility);
    });
  }

  List<HallFacilityModel> _buildFacilities() {
    return _selectedFacilities.map((facility) {
      if (_customFacilities.contains(facility)) {
        return HallFacilityModel(
          facilityType: 'Other',
          customName: facility,
          quantity: 1,
          isWorking: true,
        );
      }

      return HallFacilityModel(
        facilityType: _facilityType(facility),
        quantity: 1,
        isWorking: true,
      );
    }).toList();
  }

  Widget _field({
    bool readOnly = false,
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      readOnly: readOnly,
      controller: controller,
      keyboardType: keyboardType,
      cursorColor: AppColors.primary,
      style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.profileDivider),
        ),
      ),
      validator:
          validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter $label';
            }
            return null;
          },
    );
  }

  Future<void> _saveHall() async {
    if (!context.read<SelectedInstituteProvider>().canEditModule('Halls')) {
      return;
    }
    if (_isSaving || !_formKey.currentState!.validate()) return;

    if (_original == null) return;

    final capacity = int.tryParse(_capacityController.text.trim());

    if (capacity == null || capacity <= 0) return;

    final hall = HallModel(
      id: _original!.id,
      instituteId: widget.instituteId,
      name: _nameController.text.trim(),
      number: _numberController.text.trim(),
      capacity: capacity,
      building: _buildingController.text.trim(),
      floor: _floorController.text.trim(),
      status: _status,
      facilities: _buildFacilities(),
      activeScheduleCount: _original!.activeScheduleCount,
      upcomingSessionCount: _original!.upcomingSessionCount,
    );

    setState(() => _isSaving = true);

    try {
      await context.read<HallProvider>().updateHall(hall);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Hall Updated',
        message: 'The hall details have been updated successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Update Hall',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteHall() async {
    if (!context.read<SelectedInstituteProvider>().canDeleteModule('Halls')) {
      return;
    }
    if (_original == null || _isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete hall?'),
        content: const Text('Are you sure you want to delete this hall?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      await context.read<HallProvider>().deleteHall(_original!.id);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Hall Deleted',
        message: 'The hall has been deleted successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Delete Hall',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _capacityController.dispose();
    _buildingController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewHalls = permissions.canViewModule('Halls');
    final canEditHalls = permissions.canEditModule('Halls');
    final canDeleteHalls = permissions.canDeleteModule('Halls');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          _original?.name ?? 'Hall details',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (_original != null && canDeleteHalls)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isDeleting ? null : _deleteHall,
            ),
        ],
      ),
      body: !canViewHalls
          ? const Center(
              child: Text('You do not have permission to view halls.'),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _original == null
          ? const Center(child: Text('Hall not found'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 35),
                children: [
                  _field(
                    label: 'Hall name',
                    controller: _nameController,
                    readOnly: !canEditHalls,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          label: 'Hall number',
                          controller: _numberController,
                          readOnly: !canEditHalls,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          label: 'Seating capacity',
                          controller: _capacityController,
                          readOnly: !canEditHalls,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final capacity = int.tryParse(value?.trim() ?? '');

                            if (capacity == null || capacity <= 0) {
                              return 'Enter valid capacity';
                            }

                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          label: 'Building',
                          controller: _buildingController,
                          readOnly: !canEditHalls,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          label: 'Floor',
                          controller: _floorController,
                          readOnly: !canEditHalls,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Active', child: Text('Active')),
                      DropdownMenuItem(
                        value: 'UnderMaintenance',
                        child: Text('Under maintenance'),
                      ),
                      DropdownMenuItem(value: 'Closed', child: Text('Closed')),
                    ],
                    onChanged: canEditHalls
                        ? (value) {
                            if (value != null) {
                              setState(() => _status = value);
                            }
                          }
                        : null,
                  ),

                  const SizedBox(height: 22),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Facilities',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.authHeading,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: canEditHalls ? _addCustomFacility : null,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add facility'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final facility in _availableFacilities)
                        FilterChip(
                          label: Text(
                            facility,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: _selectedFacilities.contains(facility),
                          selectedColor: AppColors.moduleIconBackground,
                          checkmarkColor: AppColors.primary,
                          onSelected: canEditHalls
                              ? (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedFacilities.add(facility);
                                    } else {
                                      _selectedFacilities.remove(facility);
                                    }
                                  });
                                }
                              : null,
                        ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  if (canEditHalls)
                    PrimaryButton(
                      text: 'Save changes',
                      isLoading: _isSaving,
                      onPressed: _saveHall,
                    ),
                ],
              ),
            ),
    );
  }
}
