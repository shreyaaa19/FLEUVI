import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/fleuvi_button.dart';
import '../../../data/models/daily_log_entry.dart';
import '../../../data/models/menstrual_product.dart';
import '../../../data/models/period_cycle.dart';
import '../cycle_controller.dart';

/// Rounded bottom sheet to log or edit period start & end dates (with delete)
/// and select menstrual products used during this period.
Future<PeriodCycle?> showPeriodEntrySheet(
  BuildContext context, {
  required CycleController controller,
  PeriodCycle? existingCycle,
  DateTime? suggestedStartDate,
}) {
  return showModalBottomSheet<PeriodCycle>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.softWhite,
    builder: (sheetContext) => _PeriodEntrySheetContent(
      controller: controller,
      existingCycle: existingCycle,
      suggestedStartDate: suggestedStartDate,
    ),
  );
}

class _PeriodEntrySheetContent extends StatefulWidget {
  const _PeriodEntrySheetContent({
    required this.controller,
    this.existingCycle,
    this.suggestedStartDate,
  });

  final CycleController controller;
  final PeriodCycle? existingCycle;
  final DateTime? suggestedStartDate;

  @override
  State<_PeriodEntrySheetContent> createState() =>
      _PeriodEntrySheetContentState();
}

class _PeriodEntrySheetContentState extends State<_PeriodEntrySheetContent> {
  late DateTime _startDate;
  DateTime? _endDate;
  late List<MenstrualProduct> _selectedProducts;
  late final TextEditingController _noteController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    final existing = widget.existingCycle;
    final suggested = widget.suggestedStartDate != null
        ? DailyLogEntry.normalizeDate(widget.suggestedStartDate!)
        : today;

    _startDate = existing?.startDate ??
        (suggested.isAfter(today) ? today : suggested);
    _endDate = existing?.endDate;
    _selectedProducts =
        List<MenstrualProduct>.from(existing?.products ?? const []);
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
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

  Future<DateTime?> _pickDate({
    required DateTime initialDate,
    required DateTime firstDate,
    required String helpText,
  }) {
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    final safeInitial = initialDate.isAfter(today)
        ? today
        : (initialDate.isBefore(firstDate) ? firstDate : initialDate);

    return showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: firstDate,
      lastDate: today,
      helpText: helpText,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.blushRose,
                  onPrimary: AppColors.pureWhite,
                  surface: AppColors.softWhite,
                  onSurface: AppColors.plumText,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }

  Future<void> _handleSave() async {
    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final id = widget.existingCycle?.id ??
        '${DailyLogEntry.formatDateKey(_startDate)}_${DateTime.now().microsecondsSinceEpoch}';

    final cycle = PeriodCycle(
      id: id,
      startDate: _startDate,
      endDate: _endDate,
      products: _selectedProducts,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    final error = await widget.controller.saveCycle(cycle);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorText = error;
      });
      return;
    }

    Navigator.of(context).pop(cycle);
  }

  Future<void> _handleDelete() async {
    final existing = widget.existingCycle;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.softWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete period record?'),
        content: Text(
          'Remove ${PeriodCycle.formatRange(existing)} from your cycle history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.blushRose),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await widget.controller.deleteCycle(existing.id);
    if (!mounted) return;
    Navigator.of(context).pop(null);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final today = DailyLogEntry.normalizeDate(DateTime.now());
    final earliest = DateTime(today.year - 2, today.month, today.day);
    final isEditing = widget.existingCycle != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 4, 22, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Period Dates' : 'Log Period Dates',
                      style: textTheme.headlineSmall,
                    ),
                  ),
                  if (isEditing)
                    IconButton(
                      onPressed: _handleDelete,
                      tooltip: 'Delete period record',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.blushRose,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Enter your start date and optional end date (leave end date '
                'blank if your period is still ongoing).',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),

              // Start date picker
              Text('Period start date', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              _DateRowTile(
                icon: Icons.play_circle_outline_rounded,
                text: _formatDate(_startDate),
                onTap: () async {
                  final picked = await _pickDate(
                    initialDate: _startDate,
                    firstDate: earliest,
                    helpText: 'Period start date',
                  );
                  if (picked != null) {
                    setState(() {
                      _startDate = picked;
                      if (_endDate != null && _endDate!.isBefore(picked)) {
                        _endDate = picked;
                      }
                      _errorText = null;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),

              // Optional End date picker
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Period end date (optional)',
                      style: textTheme.titleSmall,
                    ),
                  ),
                  if (_endDate != null)
                    TextButton(
                      onPressed: () => setState(() => _endDate = null),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.plumMuted,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _DateRowTile(
                icon: Icons.stop_circle_outlined,
                text: _endDate != null
                    ? _formatDate(_endDate!)
                    : 'Ongoing / not finished yet',
                isMuted: _endDate == null,
                onTap: () async {
                  final picked = await _pickDate(
                    initialDate: _endDate ?? _startDate,
                    firstDate: _startDate,
                    helpText: 'Period end date',
                  );
                  if (picked != null) {
                    setState(() {
                      _endDate = picked;
                      _errorText = null;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),
              Text(
                'Which product(s) are you using? (optional)',
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MenstrualProduct.values.map((product) {
                  final selected = _selectedProducts.contains(product);
                  return FilterChip(
                    label: Text(product.label),
                    avatar: Icon(
                      product.icon,
                      size: 16,
                      color:
                          selected ? product.accentColor : AppColors.plumLight,
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: product.bgColor,
                    backgroundColor: AppColors.softWhite,
                    side: BorderSide(
                      color: selected
                          ? product.accentColor
                          : AppColors.hairline,
                    ),
                    labelStyle: textTheme.labelMedium?.copyWith(
                      color: selected
                          ? product.accentColor
                          : AppColors.plumText,
                    ),
                    onSelected: (_) {
                      setState(() {
                        if (selected) {
                          _selectedProducts.remove(product);
                        } else {
                          _selectedProducts.add(product);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),
              Text('Note (optional)', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                style: textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Optional note about this period...',
                  hintStyle: textTheme.bodyMedium?.copyWith(
                    color: AppColors.plumLight,
                  ),
                  filled: true,
                  fillColor: AppColors.blushMist,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.blushRose,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],

              const SizedBox(height: 20),
              FleuviButton(
                label: _isSaving
                    ? 'Saving...'
                    : (isEditing ? 'Update Period' : 'Save Period'),
                icon: _isSaving ? null : Icons.check_rounded,
                expand: true,
                onPressed: _isSaving ? null : _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateRowTile extends StatelessWidget {
  const _DateRowTile({
    required this.icon,
    required this.text,
    required this.onTap,
    this.isMuted = false,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.blushMist,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.blushRose),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: isMuted ? AppColors.plumMuted : AppColors.plumText,
                    ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.plumLight,
            ),
          ],
        ),
      ),
    );
  }
}
