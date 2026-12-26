import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/ghana_regions.dart';
import '../models/booking.dart';
import '../models/property.dart';
import '../services/firebase_bootstrap.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/estate_image.dart';
import '../widgets/glass_sidebar.dart';

/// Executive `/admin` studio with:
/// - Real-time `/properties` CRUD + visual local image path picker (zero Storage).
/// - Real-time `/bookings` queue with status updates & deletion.
/// - One-tap preview toggle to `/dashboard`.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _gpsCtrl = TextEditingController(text: GhanaRegions.defaultGpsFor('East Legon'));
  final _imageCtrl = TextEditingController(text: EstateImageCatalog.options[1].path);
  final _bedsCtrl = TextEditingController(text: '5');
  final _bathsCtrl = TextEditingController(text: '5');
  final _sqmCtrl = TextEditingController(text: '540');

  String _selectedArea = GhanaRegions.list.first;
  PropertyStatus _selectedStatus = PropertyStatus.available;
  bool _featured = true;
  Property? _editingProperty;
  bool _saving = false;
  int _activeTab = 0; // 0 = Properties, 1 = Bookings

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _noteCtrl.dispose();
    _gpsCtrl.dispose();
    _imageCtrl.dispose();
    _bedsCtrl.dispose();
    _bathsCtrl.dispose();
    _sqmCtrl.dispose();
    super.dispose();
  }

  void _loadForEdit(Property p) {
    setState(() {
      _editingProperty = p;
      _titleCtrl.text = p.title;
      _priceCtrl.text = p.priceGhs.round().toString();
      _descCtrl.text = p.description;
      _noteCtrl.text = p.architectNote;
      _gpsCtrl.text = p.locationGps;
      _imageCtrl.text = p.imagePath;
      _bedsCtrl.text = p.bedrooms.toString();
      _bathsCtrl.text = p.bathrooms.toString();
      _sqmCtrl.text = p.areaSqm.toString();
      _selectedArea = GhanaRegions.list.contains(p.area)
          ? p.area
          : GhanaRegions.list.first;
      _selectedStatus = p.status;
      _featured = p.featured;
      _activeTab = 0;
    });
  }

  void _resetForm() {
    setState(() {
      _editingProperty = null;
      _titleCtrl.clear();
      _priceCtrl.clear();
      _descCtrl.clear();
      _noteCtrl.clear();
      _selectedArea = GhanaRegions.list.first;
      _gpsCtrl.text = GhanaRegions.defaultGpsFor(_selectedArea);
      _imageCtrl.text = EstateImageCatalog.options[1].path;
      _bedsCtrl.text = '5';
      _bathsCtrl.text = '5';
      _sqmCtrl.text = '540';
      _selectedStatus = PropertyStatus.available;
      _featured = false;
    });
  }

  Future<void> _saveListing() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final repo = AppScope.repoOf(context);
      final parsedPrice =
          double.tryParse(_priceCtrl.text.replaceAll(',', '').trim()) ?? 0;

      final property = Property(
        id: _editingProperty?.id ?? '',
        title: _titleCtrl.text.trim(),
        area: _selectedArea,
        priceGhs: parsedPrice,
        description: _descCtrl.text.trim(),
        imagePath: _imageCtrl.text.trim().isEmpty
            ? EstateImageCatalog.options[1].path
            : _imageCtrl.text.trim(),
        status: _selectedStatus,
        locationGps: _gpsCtrl.text.trim().isEmpty
            ? GhanaRegions.defaultGpsFor(_selectedArea)
            : _gpsCtrl.text.trim(),
        bedrooms: int.tryParse(_bedsCtrl.text.trim()) ?? 4,
        bathrooms: int.tryParse(_bathsCtrl.text.trim()) ?? 4,
        areaSqm: int.tryParse(_sqmCtrl.text.trim()) ?? 450,
        architectNote: _noteCtrl.text.trim().isEmpty
            ? 'Contemporary Ghanaian architecture crafted in natural stone and timber.'
            : _noteCtrl.text.trim(),
        featured: _featured,
      );

      final isNew = _editingProperty == null;
      await repo.saveProperty(property, isNew: isNew);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isNew
              ? 'Published "${property.title}" to /properties.'
              : 'Updated "${property.title}".'),
        ),
      );
      _resetForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.repoOf(context);
    final user = AppScope.authOf(context).currentUser;
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    return StreamBuilder<List<Property>>(
      stream: repo.watchProperties(),
      builder: (context, propSnap) {
        final properties = propSnap.data ?? const <Property>[];
        return StreamBuilder<List<Booking>>(
          stream: repo.watchBookings(),
          builder: (context, bookSnap) {
            final bookings = bookSnap.data ?? const <Booking>[];
            final availableCount =
                properties.where((p) => p.isAvailable).length;
            final reservedCount = properties.length - availableCount;
            final pendingBookings = bookings
                .where((b) => b.status == BookingStatus.pending)
                .length;
            final totalValue = properties.fold<double>(
              0,
              (sum, p) => sum + p.priceGhs,
            );

            return SingleChildScrollView(
              padding: GlassSidebarShell.contentPadding(
                context,
                horizontal: 44,
                top: isDesktop ? 40 : 92,
                bottom: 72,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('ADMIN STUDIO',
                                  style: EditorialTheme.eyebrowStyle()),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: EditorialColors.emerald.withAlpha(32),
                                  border: Border.all(
                                      color: EditorialColors.emerald
                                          .withAlpha(140)),
                                ),
                                child: Text(
                                  FirebaseBootstrap.modeLabel.toUpperCase(),
                                  style: EditorialTheme.eyebrowStyle(
                                    size: 8.5,
                                    color: EditorialColors.emerald,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'PORTFOLIO & BOOKING CONSOLE',
                            style: EditorialTheme.displayStyle(
                              isDesktop ? 48 : 34,
                            ),
                          ),
                          Text(
                            'Signed in as ${user?.name ?? 'Instant Admin'} (${user?.role.wireValue ?? 'ADMIN'}) — zero Firebase Storage billing.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              await repo.seedGhanaPortfolio();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Seeded curated Ghana estate portfolio.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.auto_awesome_outlined,
                                size: 16),
                            label: const Text('SEED PORTFOLIO'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/dashboard'),
                            icon: const Icon(Icons.visibility_outlined, size: 16),
                            label: const Text('PREVIEW /DASHBOARD'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // KPI Cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 740;
                      final cards = [
                        _KpiCard(
                          label: 'PORTFOLIO VALUE',
                          value: GhanaRegions.formatGhsCompact(totalValue),
                          icon: Icons.account_balance_outlined,
                        ),
                        _KpiCard(
                          label: 'AVAILABLE',
                          value: '$availableCount',
                          icon: Icons.check_circle_outline_rounded,
                          accent: EditorialColors.emerald,
                        ),
                        _KpiCard(
                          label: 'RESERVED',
                          value: '$reservedCount',
                          icon: Icons.bookmark_border_rounded,
                          accent: EditorialColors.amber,
                        ),
                        _KpiCard(
                          label: 'PENDING VIEWINGS',
                          value: '$pendingBookings',
                          icon: Icons.event_note_outlined,
                          accent: EditorialColors.bronzeLight,
                        ),
                      ];

                      if (wide) {
                        return Row(
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              Expanded(child: cards[i]),
                              if (i < cards.length - 1)
                                const SizedBox(width: 14),
                            ],
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Row(children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 12),
                            Expanded(child: cards[1]),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: cards[2]),
                            const SizedBox(width: 12),
                            Expanded(child: cards[3]),
                          ]),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  // Section Tabs
                  Row(
                    children: [
                      _TabButton(
                        label: 'LISTINGS (${properties.length})',
                        icon: Icons.villa_outlined,
                        active: _activeTab == 0,
                        onTap: () => setState(() => _activeTab = 0),
                      ),
                      const SizedBox(width: 12),
                      _TabButton(
                        label: 'BOOKINGS QUEUE (${bookings.length})',
                        icon: Icons.calendar_month_outlined,
                        active: _activeTab == 1,
                        badge: pendingBookings > 0 ? '$pendingBookings' : null,
                        onTap: () => setState(() => _activeTab = 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (_activeTab == 0)
                    isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildPropertyForm(),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 6,
                                child: _buildListingsColumn(properties),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _buildPropertyForm(),
                              const SizedBox(height: 24),
                              _buildListingsColumn(properties),
                            ],
                          )
                  else
                    _buildBookingsQueue(bookings),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPropertyForm() {
    final isEditing = _editingProperty != null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: EditorialColors.espresso,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEditing
              ? EditorialColors.bronze
              : EditorialColors.hairlineDark,
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  isEditing ? 'EDIT LISTING' : 'NEW LISTING',
                  style: EditorialTheme.eyebrowStyle(),
                ),
                const Spacer(),
                if (isEditing)
                  TextButton(
                    onPressed: _resetForm,
                    child: const Text('Cancel Edit'),
                  ),
              ],
            ),
            Text(
              isEditing
                  ? _editingProperty!.title.toUpperCase()
                  : 'PUBLISH TO /PROPERTIES',
              style: EditorialTheme.displayStyle(28),
            ),
            const SizedBox(height: 18),

            // Live preview of selected local asset path
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 16 / 8.5,
                child: EstateImage(path: _imageCtrl.text),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'LOCAL IMAGE ASSET SELECTOR (NO STORAGE BILLING)',
              style: EditorialTheme.eyebrowStyle(
                size: 9,
                color: EditorialColors.sandMuted,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 58,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: EstateImageCatalog.options.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final opt = EstateImageCatalog.options[idx];
                  final selected = _imageCtrl.text.trim() == opt.path;
                  return Tooltip(
                    message: opt.label,
                    child: InkWell(
                      onTap: () => setState(() => _imageCtrl.text = opt.path),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 86,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? EditorialColors.bronze
                                : EditorialColors.hairlineDark,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: EstateImage(path: opt.path),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Local Image Path',
                hintText: 'assets/images/estates/east_legon_villa.jpg',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Residence Title',
                hintText: 'e.g. Ridge House No. 7',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedArea,
                    dropdownColor: EditorialColors.charcoal,
                    decoration: const InputDecoration(labelText: 'Ghana Region'),
                    items: GhanaRegions.list
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _selectedArea = v;
                        if (_editingProperty == null) {
                          _gpsCtrl.text = GhanaRegions.defaultGpsFor(v);
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<PropertyStatus>(
                    initialValue: _selectedStatus,
                    dropdownColor: EditorialColors.charcoal,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: PropertyStatus.values
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s.wireValue)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedStatus = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price (GH₵)',
                      hintText: '12500000',
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(
                          (v ?? '').replaceAll(',', '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter valid GH₵ price';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 5,
                  child: TextFormField(
                    controller: _gpsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'GPS Coordinates',
                      hintText: '5.6355, -0.1610',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _bedsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Beds'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _bathsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Baths'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _sqmCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Area (m²)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Architectural Highlight (Short)',
                hintText: 'Travertine courtyard & iroko timber louvers.',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Full Editorial Description',
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Add a brief editorial description'
                  : null,
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              value: _featured,
              onChanged: (v) => setState(() => _featured = v),
              contentPadding: EdgeInsets.zero,
              activeThumbColor: EditorialColors.bronzeLight,
              title: const Text(
                'Feature prominently in catalogue',
                style: TextStyle(fontSize: 13.5, color: EditorialColors.ivory),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _saveListing,
                icon: Icon(
                  isEditing ? Icons.save_outlined : Icons.add_home_outlined,
                  size: 18,
                ),
                label: Text(
                  _saving
                      ? 'SAVING…'
                      : isEditing
                          ? 'SAVE CHANGES'
                          : 'PUBLISH RESIDENCE',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListingsColumn(List<Property> properties) {
    final repo = AppScope.repoOf(context);

    if (properties.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(42),
        decoration: BoxDecoration(
          color: EditorialColors.espresso,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EditorialColors.hairlineDark),
        ),
        child: Column(
          children: [
            const Icon(Icons.villa_outlined,
                color: EditorialColors.bronze, size: 36),
            const SizedBox(height: 12),
            Text('NO PROPERTIES PUBLISHED', style: EditorialTheme.displayStyle(26)),
            const SizedBox(height: 8),
            Text(
              'Use the form or click "Seed Portfolio" above to populate all 8 Ghanaian regions.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LIVE /PROPERTIES (${properties.length})',
          style: EditorialTheme.eyebrowStyle(size: 10),
        ),
        const SizedBox(height: 12),
        for (final p in properties)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: EditorialColors.espresso,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _editingProperty?.id == p.id
                    ? EditorialColors.bronze
                    : EditorialColors.hairlineDark,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 88,
                    height: 66,
                    child: EstateImage(path: p.imagePath),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: EditorialColors.ivory,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${p.area}  •  ${GhanaRegions.formatGhs(p.priceGhs)}',
                        style: const TextStyle(
                          color: EditorialColors.bronzeLight,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.status.wireValue}  •  GPS ${p.locationGps}',
                        style: const TextStyle(
                          color: EditorialColors.stone,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: p.isAvailable ? 'Mark Reserved' : 'Mark Available',
                  onPressed: () => repo.togglePropertyStatus(p),
                  icon: Icon(
                    p.isAvailable
                        ? Icons.bookmark_add_outlined
                        : Icons.check_circle_outline,
                    size: 19,
                    color: p.isAvailable
                        ? EditorialColors.amber
                        : EditorialColors.emerald,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit listing',
                  onPressed: () => _loadForEdit(p),
                  icon: const Icon(Icons.edit_outlined,
                      size: 19, color: EditorialColors.travertine),
                ),
                IconButton(
                  tooltip: 'Delete listing',
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('DELETE LISTING?',
                            style: EditorialTheme.displayStyle(24)),
                        content: Text('Remove "${p.title}" from /properties?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            style: TextButton.styleFrom(
                                foregroundColor: EditorialColors.crimson),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await repo.deleteProperty(p.id);
                      if (_editingProperty?.id == p.id) _resetForm();
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 19, color: EditorialColors.crimson),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBookingsQueue(List<Booking> bookings) {
    final repo = AppScope.repoOf(context);
    final fmt = DateFormat('MMM d, HH:mm');

    if (bookings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: EditorialColors.espresso,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EditorialColors.hairlineDark),
        ),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined,
                color: EditorialColors.bronze, size: 36),
            const SizedBox(height: 12),
            Text('NO VIEWING REQUESTS YET',
                style: EditorialTheme.displayStyle(26)),
            const SizedBox(height: 6),
            Text(
              'Client bookings submitted from the showcase or property detail screens appear here live.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LIVE /BOOKINGS STREAM (${bookings.length})',
          style: EditorialTheme.eyebrowStyle(size: 10),
        ),
        const SizedBox(height: 12),
        for (final b in bookings) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: EditorialColors.espresso,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EditorialColors.hairlineDark),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 260, maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _BookingStatusPill(status: b.status),
                          const SizedBox(width: 10),
                          Text(
                            fmt.format(b.createdAt),
                            style: const TextStyle(
                              color: EditorialColors.stone,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${b.clientName}  •  ${b.clientPhone}',
                        style: const TextStyle(
                          color: EditorialColors.ivory,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${b.propertyTitle}  •  Preferred: ${b.preferredDate}',
                        style: const TextStyle(
                          color: EditorialColors.bronzeLight,
                          fontSize: 12.5,
                        ),
                      ),
                      if (b.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          b.notes,
                          style: const TextStyle(
                            color: EditorialColors.sandMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (b.status != BookingStatus.confirmed)
                      OutlinedButton.icon(
                        onPressed: () => repo.updateBookingStatus(
                          b.id,
                          BookingStatus.confirmed,
                        ),
                        icon: const Icon(Icons.check_rounded, size: 15),
                        label: const Text('CONFIRM'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: EditorialColors.emerald,
                          side: BorderSide(
                            color: EditorialColors.emerald.withAlpha(140),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                        ),
                      ),
                    if (b.status != BookingStatus.completed)
                      OutlinedButton(
                        onPressed: () => repo.updateBookingStatus(
                          b.id,
                          BookingStatus.completed,
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                        ),
                        child: const Text('COMPLETE'),
                      ),
                    IconButton(
                      tooltip: 'Delete booking',
                      onPressed: () => repo.deleteBooking(b.id),
                      icon: const Icon(Icons.delete_outline_rounded,
                          size: 19, color: EditorialColors.crimson),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    this.accent = EditorialColors.bronzeLight,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: EditorialColors.espresso,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EditorialColors.hairlineDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: EditorialTheme.eyebrowStyle(
                    size: 9,
                    color: EditorialColors.sandMuted,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              Icon(icon, size: 17, color: accent),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: EditorialTheme.displayStyle(32, color: accent, height: 1.0),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.badge,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: active
              ? EditorialColors.bronze.withAlpha(42)
              : EditorialColors.charcoal,
          border: Border.all(
            color: active
                ? EditorialColors.bronze
                : EditorialColors.hairlineDark,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: active
                    ? EditorialColors.bronzeLight
                    : EditorialColors.sandMuted),
            const SizedBox(width: 8),
            Text(
              label,
              style: EditorialTheme.eyebrowStyle(
                size: 10.5,
                color: active
                    ? EditorialColors.bronzeLight
                    : EditorialColors.travertine,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: EditorialColors.bronze,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: EditorialColors.obsidian,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BookingStatusPill extends StatelessWidget {
  const _BookingStatusPill({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.confirmed => EditorialColors.emerald,
      BookingStatus.completed => EditorialColors.bronzeLight,
      BookingStatus.pending => EditorialColors.amber,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withAlpha(32),
        border: Border.all(color: color.withAlpha(150)),
      ),
      child: Text(
        status.wireValue,
        style: EditorialTheme.eyebrowStyle(
          size: 8.5,
          letterSpacing: 1.5,
          color: color,
        ),
      ),
    );
  }
}
