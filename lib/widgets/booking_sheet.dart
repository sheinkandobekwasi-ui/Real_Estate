import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/property.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';

/// Opens a refined private-viewing booking modal wired to `/bookings`.
Future<void> showBookingDialog(
  BuildContext context, {
  Property? property,
  List<Property> availableProperties = const [],
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _BookingDialog(
      initialProperty: property,
      availableProperties: availableProperties,
    ),
  );
}

class _BookingDialog extends StatefulWidget {
  const _BookingDialog({
    this.initialProperty,
    required this.availableProperties,
  });

  final Property? initialProperty;
  final List<Property> availableProperties;

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  Property? _selectedProperty;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedProperty = widget.initialProperty ??
        (widget.availableProperties.isNotEmpty
            ? widget.availableProperties.first
            : null);
    final suggested = DateTime.now().add(const Duration(days: 2));
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(suggested);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = AppScope.authOf(context).currentUser;
    if (user != null && _nameCtrl.text.isEmpty) {
      _nameCtrl.text = user.name;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      builder: (context, child) => Theme(
        data: EditorialTheme.dark(),
        child: child!,
      ),
    );
    if (picked != null) {
      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      final repo = AppScope.repoOf(context);
      final target = _selectedProperty;
      await repo.submitBooking(
        propertyId: target?.id ?? 'general-inquiry',
        propertyTitle: target?.title ?? 'Private Portfolio Tour',
        clientName: _nameCtrl.text,
        clientPhone: _phoneCtrl.text,
        preferredDate: _dateCtrl.text,
        notes: _notesCtrl.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Viewing request submitted for ${target?.title ?? 'Aurelia Portfolio'}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit booking: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'PRIVATE VIEWING',
                      style: EditorialTheme.eyebrowStyle(),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close,
                          size: 20, color: EditorialColors.sandMuted),
                    ),
                  ],
                ),
                Text(
                  'REQUEST AN APPOINTMENT',
                  style: EditorialTheme.displayStyle(32),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reserve a private architectural walkthrough in Accra, Kumasi, Sunyani, or Takoradi.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                if (widget.initialProperty == null &&
                    widget.availableProperties.isNotEmpty) ...[
                  DropdownButtonFormField<Property>(
                    initialValue: _selectedProperty,
                    dropdownColor: EditorialColors.charcoal,
                    decoration:
                        const InputDecoration(labelText: 'Select Residence'),
                    items: widget.availableProperties
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(
                                '${p.title} (${p.area})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedProperty = v),
                  ),
                  const SizedBox(height: 14),
                ] else if (widget.initialProperty != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: EditorialColors.charcoal,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: EditorialColors.bronze.withAlpha(90)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.initialProperty!.area.toUpperCase(),
                          style: EditorialTheme.eyebrowStyle(size: 9.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.initialProperty!.title,
                          style: const TextStyle(
                            color: EditorialColors.ivory,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'e.g. Kwame Boateng',
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Ghana Phone / WhatsApp',
                    hintText: '+233 24 000 0000',
                  ),
                  validator: (v) => (v == null || v.trim().length < 7)
                      ? 'Enter a valid phone number'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Viewing Date',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Choose a date' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Concierge Notes (Optional)',
                    hintText: 'Preferred time, architect attendance, etc.',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: EditorialColors.obsidian,
                            ),
                          )
                        : const Text('CONFIRM VIEWING REQUEST'),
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
