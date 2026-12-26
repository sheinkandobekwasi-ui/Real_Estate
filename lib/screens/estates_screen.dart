import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/ghana_regions.dart';
import '../models/property.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/editorial_property_card.dart';
import '../widgets/glass_sidebar.dart';

/// Dedicated `/estates` catalogue screen with search, region pills, status
/// toggle, and price sorting backed by real-time Firestore `StreamBuilder`.
class EstatesScreen extends StatefulWidget {
  const EstatesScreen({super.key});

  @override
  State<EstatesScreen> createState() => _EstatesScreenState();
}

class _EstatesScreenState extends State<EstatesScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedRegion = GhanaRegions.all;
  String _statusFilter = 'ALL';
  String _sortBy = 'FEATURED';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Property> _applyFilters(List<Property> source) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = source.where((p) {
      if (_selectedRegion != GhanaRegions.all && p.area != _selectedRegion) {
        return false;
      }
      if (_statusFilter == 'AVAILABLE' && !p.isAvailable) return false;
      if (_statusFilter == 'RESERVED' && p.isAvailable) return false;
      if (query.isNotEmpty) {
        final match = p.title.toLowerCase().contains(query) ||
            p.area.toLowerCase().contains(query) ||
            p.description.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'PRICE_LOW':
        filtered.sort((a, b) => a.priceGhs.compareTo(b.priceGhs));
      case 'PRICE_HIGH':
        filtered.sort((a, b) => b.priceGhs.compareTo(a.priceGhs));
      default:
        filtered.sort((a, b) => (b.featured ? 1 : 0) - (a.featured ? 1 : 0));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.repoOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= GlassSidebarShell.desktopBreakpoint;
    final availableWidth =
        isDesktop ? width - GlassSidebarShell.sidebarWidth - 112 : width - 40;
    final columns = availableWidth >= 1020
        ? 3
        : availableWidth >= 620
            ? 2
            : 1;

    return SingleChildScrollView(
      padding: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: isDesktop ? 48 : 96,
        bottom: 64,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PORTFOLIO ARCHIVE', style: EditorialTheme.eyebrowStyle()),
          const SizedBox(height: 10),
          Text(
            'ALL GHANA RESIDENCES',
            style: EditorialTheme.displayStyle(isDesktop ? 56 : 38),
          ),
          const SizedBox(height: 8),
          Text(
            'Filter live listings by enclave, availability status, or GH₵ valuation.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),

          // Search + status + sort controls
          Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: isDesktop ? 360 : double.infinity,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search villa, enclave, or material…',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              _DropdownFilter(
                label: 'STATUS',
                value: _statusFilter,
                items: const {
                  'ALL': 'All Statuses',
                  'AVAILABLE': 'Available Only',
                  'RESERVED': 'Reserved',
                },
                onChanged: (v) => setState(() => _statusFilter = v),
              ),
              _DropdownFilter(
                label: 'SORT',
                value: _sortBy,
                items: const {
                  'FEATURED': 'Featured First',
                  'PRICE_LOW': 'GH₵ Low → High',
                  'PRICE_HIGH': 'GH₵ High → Low',
                },
                onChanged: (v) => setState(() => _sortBy = v),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Region pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: GhanaRegions.filterPills.map((region) {
                final active = _selectedRegion == region;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(region),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedRegion = region),
                    backgroundColor: EditorialColors.charcoal,
                    selectedColor: EditorialColors.bronze,
                    side: BorderSide(
                      color: active
                          ? EditorialColors.bronze
                          : EditorialColors.hairlineDark,
                    ),
                    labelStyle: TextStyle(
                      color: active
                          ? EditorialColors.obsidian
                          : EditorialColors.travertine,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 30),

          StreamBuilder<List<Property>>(
            stream: repo.watchProperties(),
            builder: (context, snapshot) {
              final all = snapshot.data ?? const <Property>[];
              final items = _applyFilters(all);

              if (snapshot.connectionState == ConnectionState.waiting &&
                  all.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 64),
                  child: Center(
                    child: CircularProgressIndicator(
                        color: EditorialColors.bronze),
                  ),
                );
              }

              if (items.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
                  decoration: BoxDecoration(
                    color: EditorialColors.espresso,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: EditorialColors.hairlineDark),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded,
                          color: EditorialColors.bronze, size: 36),
                      const SizedBox(height: 12),
                      Text(
                        'NO MATCHING RESIDENCES',
                        style: EditorialTheme.displayStyle(26),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Adjust your search or regional pill to explore more Ghanaian estates.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _selectedRegion = GhanaRegions.all;
                            _statusFilter = 'ALL';
                          });
                        },
                        child: const Text('RESET FILTERS'),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SHOWING ${items.length} OF ${all.length} RESIDENCES',
                    style: EditorialTheme.eyebrowStyle(
                      size: 10,
                      color: EditorialColors.sandMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < items.length; i += columns) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var j = 0; j < columns; j++) ...[
                          Expanded(
                            child: i + j < items.length
                                ? EditorialPropertyCard(
                                    property: items[i + j],
                                    onTap: () => context
                                        .go('/property/${items[i + j].id}'),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          if (j < columns - 1) const SizedBox(width: 22),
                        ],
                      ],
                    ),
                    if (i + columns < items.length) const SizedBox(height: 22),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DropdownFilter extends StatelessWidget {
  const _DropdownFilter({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: EditorialColors.charcoal,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EditorialColors.hairlineDark),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label:',
            style: EditorialTheme.eyebrowStyle(
              size: 9.5,
              color: EditorialColors.stone,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 8),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: EditorialColors.charcoal,
              style: const TextStyle(
                color: EditorialColors.ivory,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: items.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
