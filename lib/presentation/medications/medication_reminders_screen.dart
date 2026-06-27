// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/medication_reminder.dart';
import '../../data/local/local_storage_service.dart';
import '../../services/medication_reminder_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_list_item.dart';

class MedicationRemindersScreen extends StatefulWidget {
  final bool autoOpenAddForm;

  const MedicationRemindersScreen({
    super.key,
    this.autoOpenAddForm = false,
  });

  @override
  State<MedicationRemindersScreen> createState() => _MedicationRemindersScreenState();
}

class _MedicationRemindersScreenState extends State<MedicationRemindersScreen> {
  List<MedicationReminder> _reminders = [];
  bool _isLoading = true;
  bool _notificationPermissionGranted = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
    _checkNotificationPermission();
  }

  Future<void> _checkNotificationPermission() async {
    // Attempt to silently request or check permission
    final granted = await MedicationReminderService.instance.requestNotificationPermission();
    if (mounted) {
      setState(() {
        _notificationPermissionGranted = granted;
      });
    }
  }

  Future<void> _loadReminders() async {
    final list = await LocalStorageService.instance.getMedicationReminders();
    if (mounted) {
      setState(() {
        _reminders = list;
        _isLoading = false;
      });
      
      // Auto open add sheet if requested (e.g. from home action card)
      if (widget.autoOpenAddForm) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showAddEditBottomSheet();
        });
      }
    }
  }

  Future<void> _toggleActive(MedicationReminder reminder, bool val) async {
    final updated = reminder.copyWith(
      isActive: val,
      updatedAt: DateTime.now(),
    );
    await LocalStorageService.instance.updateMedicationReminder(updated);
    
    if (val) {
      await MedicationReminderService.instance.scheduleReminder(updated);
    } else {
      await MedicationReminderService.instance.cancelReminder(reminder);
    }

    _loadReminders();
  }

  Future<void> _deleteReminder(MedicationReminder reminder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Eslatmani o\'chirish'),
        content: Text('"${reminder.medicineName}" eslatmasini o\'chirishni xohlaysizmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.riskRed),
            child: const Text('O\'chirish'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalStorageService.instance.deleteMedicationReminder(reminder.id);
      await MedicationReminderService.instance.cancelReminder(reminder);
      _loadReminders();
    }
  }

  void _showAddEditBottomSheet([MedicationReminder? reminder]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return _AddEditReminderForm(
          reminder: reminder,
          onSave: () {
            _loadReminders();
            _checkNotificationPermission();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dori Eslatmalari'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (!_notificationPermissionGranted) _buildPermissionBanner(),
                _buildDisclaimerBanner(),
                Expanded(
                  child: _reminders.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.medication_rounded,
                          title: 'Eslatmalar hali qo\'shilmagan',
                          subtitle: 'Shifokor tavsiya qilgan dori vositalaringizni kiritib, eslatmalar yarating.',
                          buttonLabel: 'Eslatma qo\'shish',
                          onButtonPressed: () => _showAddEditBottomSheet(),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 120),
                          itemCount: _reminders.length,
                          itemBuilder: (_, i) {
                            final item = _reminders[i];
                            return AnimatedListItem(
                              index: i,
                              child: _buildReminderCard(item),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: _reminders.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddEditBottomSheet(),
              backgroundColor: AppTheme.primaryBlue,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Yangi dori', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
    );
  }

  Widget _buildPermissionBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.riskYellowBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.riskYellow.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppTheme.riskYellow, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Eslatmalar ishlashi uchun bildirishnoma ruxsatini yoqing.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.riskYellow,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final granted = await MedicationReminderService.instance.requestNotificationPermission();
              setState(() {
                _notificationPermissionGranted = granted;
              });
            },
            child: const Text('Yoqish', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Muhim xavfsizlik qoidasi:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Eslatma dori ichishni unutmaslik uchun. Doza va davolash tartibini faqat shifokor belgilaydi. Dori vositalarini faqat shifokor tavsiyasi asosida qabul qiling.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(MedicationReminder reminder) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: reminder.isActive
              ? AppTheme.primaryBlue.withOpacity(0.15)
              : AppTheme.borderLight,
        ),
        boxShadow: AppTheme.premiumShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: reminder.isActive
                        ? AppTheme.primaryBlue.withOpacity(0.08)
                        : AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.medication_rounded,
                    color: reminder.isActive ? AppTheme.primaryBlue : AppTheme.textHint,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.medicineName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: reminder.isActive ? AppTheme.textPrimary : AppTheme.textHint,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${reminder.dosage}${reminder.unit != null ? " ${reminder.unit}" : ""} • ${reminder.instructions ?? "Tavsiyasiz"}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: reminder.isActive,
                  activeColor: AppTheme.primaryBlue,
                  onChanged: (val) => _toggleActive(reminder, val),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 6,
                  children: reminder.reminderTimes.map((time) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: reminder.isActive
                            ? AppTheme.accentBlue
                            : AppTheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 12,
                              color: reminder.isActive ? AppTheme.primaryBlue : AppTheme.textHint),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: reminder.isActive ? AppTheme.primaryBlue : AppTheme.textHint,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppTheme.primaryBlue),
                      onPressed: () => _showAddEditBottomSheet(reminder),
                      tooltip: 'Tahrirlash',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppTheme.riskRed),
                      onPressed: () => _deleteReminder(reminder),
                      tooltip: 'O\'chirish',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddEditReminderForm extends StatefulWidget {
  final MedicationReminder? reminder;
  final VoidCallback onSave;

  const _AddEditReminderForm({
    this.reminder,
    required this.onSave,
  });

  @override
  State<_AddEditReminderForm> createState() => _AddEditReminderFormState();
}

class _AddEditReminderFormState extends State<_AddEditReminderForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _selectedUnit = 'mg';
  int _timesPerDay = 1;
  List<String> _reminderTimes = ['08:00'];
  bool _isActive = true;

  final List<String> _units = ['mg', 'ml', 'tabletka', 'kapsula', 'tomchi'];

  @override
  void initState() {
    super.initState();
    if (widget.reminder != null) {
      final r = widget.reminder!;
      _nameController.text = r.medicineName;
      _dosageController.text = r.dosage;
      _instructionsController.text = r.instructions ?? '';
      if (_units.contains(r.unit)) {
        _selectedUnit = r.unit!;
      }
      _timesPerDay = r.timesPerDay;
      _reminderTimes = List.from(r.reminderTimes);
      _isActive = r.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _updateTimesPerDay(int count) {
    setState(() {
      _timesPerDay = count;
      if (_reminderTimes.length < count) {
        final List<String> defaults = ['08:00', '14:00', '20:00'];
        while (_reminderTimes.length < count) {
          final idx = _reminderTimes.length;
          _reminderTimes.add(idx < defaults.length ? defaults[idx] : '12:00');
        }
      } else if (_reminderTimes.length > count) {
        _reminderTimes = _reminderTimes.sublist(0, count);
      }
    });
  }

  Future<void> _selectTime(int index) async {
    final initial = _reminderTimes[index].split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(initial[0]),
      minute: int.parse(initial[1]),
    );

    final selected = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() {
        final hour = selected.hour.toString().padLeft(2, '0');
        final minute = selected.minute.toString().padLeft(2, '0');
        _reminderTimes[index] = '$hour:$minute';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final dosage = _dosageController.text.trim();
    final instructions = _instructionsController.text.trim();

    final reminder = MedicationReminder(
      id: widget.reminder?.id ?? const Uuid().v4(),
      patientId: 'MT-PATIENT', // default patient id in MVP
      medicineName: name,
      dosage: dosage,
      unit: _selectedUnit,
      instructions: instructions.isEmpty ? null : instructions,
      timesPerDay: _timesPerDay,
      reminderTimes: _reminderTimes,
      startDate: widget.reminder?.startDate ?? DateTime.now(),
      isActive: _isActive,
      source: widget.reminder?.source ?? 'manual',
      doctorName: widget.reminder?.doctorName,
      createdAt: widget.reminder?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.reminder != null) {
      await LocalStorageService.instance.updateMedicationReminder(reminder);
      await MedicationReminderService.instance.cancelReminder(widget.reminder!);
    } else {
      await LocalStorageService.instance.addMedicationReminder(reminder);
    }

    if (_isActive) {
      await MedicationReminderService.instance.scheduleReminder(reminder);
    }

    widget.onSave();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.borderLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.reminder != null ? 'Eslatmani tahrirlash' : 'Yangi dori eslatmasi',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Dori vositalarini faqat shifokor tavsiyasi asosida qabul qiling.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Dori nomi (masalan: Metformin)',
                  prefixIcon: Icons.medication_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Dori nomini kiriting' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        controller: _dosageController,
                        hintText: 'Miqdori (masalan: 500)',
                        prefixIcon: Icons.monitor_weight_outlined,
                        keyboardType: TextInputType.text,
                        validator: (v) => v == null || v.trim().isEmpty ? 'Miqdorini kiriting' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedUnit,
                            isExpanded: true,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                            onChanged: (v) {
                              setState(() => _selectedUnit = v!);
                            },
                            items: _units
                                .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _instructionsController,
                  hintText: 'Qabul qilish izohi (masalan: Ovqatdan keyin)',
                  prefixIcon: Icons.info_outline_rounded,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kuniga necha marta:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [1, 2, 3, 4].map((count) {
                    final isSelected = _timesPerDay == count;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$count marta'),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryBlue.withOpacity(0.12),
                        backgroundColor: AppTheme.surfaceVariant,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryBlue.withOpacity(0.3) : AppTheme.borderLight,
                          ),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            _updateTimesPerDay(count);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Qabul qilish vaqtlari (soat):',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_reminderTimes.length, (idx) {
                    return ActionChip(
                      avatar: const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.primaryBlue),
                      label: Text(_reminderTimes[idx]),
                      backgroundColor: AppTheme.accentBlue,
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: AppTheme.primaryBlue.withOpacity(0.2)),
                      ),
                      onPressed: () => _selectTime(idx),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Eslatma faol:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Switch.adaptive(
                      value: _isActive,
                      activeColor: AppTheme.primaryBlue,
                      onChanged: (v) {
                        setState(() => _isActive = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: AppPrimaryButton(
                    label: widget.reminder != null ? 'O\'zgarishlarni saqlash' : 'Eslatmani saqlash',
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
