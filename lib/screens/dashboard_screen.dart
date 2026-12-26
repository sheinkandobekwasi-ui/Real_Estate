import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/ghana_regions.dart';
import '../models/property.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/editorial_property_card.dart';
import '../widgets/estate_image.dart';
import '../widgets/glass_sidebar.dart';

/// Editorial architectural showcase organized into 5 distinct monograph bands.
/// Strictly NO map or GPS viewport on the dashboard.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedRegion = GhanaRegions.all;

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.repoOf(context);

    return StreamBuilder<List<Property>>(
      stream: repo.watchProperties(),
      builder: (context, snapshot) {
        final properties = snapshot.data ?? const <Property>[];
        final filtered = _selectedRegion == GhanaRegions.all
            ? properties
            : properties.where((p) => p.area == _selectedRegion).toList();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // BAND 1: Full-bleed gated estate entrance hero banner
              _HeroEntranceBand(
                properties: properties,
                onExplore: () => context.go('/estates'),
              ),

              // BAND 2: Narrative overview block & metrics strip
              _NarrativeOverviewBand(propertyCount: properties.length),

              // BAND 3: Split editorial architectural feature cards
              const _EditorialChaptersBand(),

              // BAND 4: Regional pills & live Firestore residence showcase
              _ResidencesShowcaseBand(
                selectedRegion: _selectedRegion,
                onRegionSelected: (region) =>
                    setState(() => _selectedRegion = region),
                properties: filtered,
                isLoading: snapshot.connectionState == ConnectionState.waiting &&
                    properties.isEmpty,
              ),

              // BAND 5: Booking / Viewing inquiry band & compact footer
              _ViewingInquiryBand(properties: properties),
              const _EditorialFooter(),
            ],
          ),
        );
      },
    );
  }
}

class _HeroEntranceBand extends StatelessWidget {
  const _HeroEntranceBand({
    required this.properties,
    required this.onExplore,
  });

  final List<Property> properties;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width >= GlassSidebarShell.desktopBreakpoint;
    final heroHeight = (size.height * (isDesktop ? 0.92 : 0.84)).clamp(580.0, 860.0);

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const EstateImage(
            path: EstateImageCatalog.heroEntrance,
            fit: BoxFit.cover,
            alignment: Alignment(0.15, 0.0),
          ),
          // Dramatic warm editorial gradient veil for razor-sharp typography
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xD80B0907),
                  const Color(0x900E0C0A),
                  Colors.black.withAlpha(55),
                ],
                stops: const [0.0, 0.52, 1.0],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withAlpha(115),
                  Colors.transparent,
                  EditorialColors.obsidian.withAlpha(245),
                ],
                stops: const [0.0, 0.58, 1.0],
              ),
            ),
          ),
          Padding(
            padding: GlassSidebarShell.contentPadding(
              context,
              horizontal: 56,
              top: isDesktop ? 48 : 96,
              bottom: 52,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top edition marker
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 1,
                      color: EditorialColors.bronzeLight,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'EDITION 2026  •  ACCRA  /  KUMASI  /  TAKORADI',
                      style: EditorialTheme.eyebrowStyle(
                        size: isDesktop ? 11 : 9.5,
                        letterSpacing: 2.5,
                        color: EditorialColors.bronzeLight,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRIVATE GATED\nARCHITECTURAL\nESTATES.',
                        style: EditorialTheme.displayStyle(
                          isDesktop ? 82 : 52,
                          height: 0.9,
                          letterSpacing: 1.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Text(
                          'Curated contemporary residences across Ghana’s most enduring addresses — sculpted in travertine, iroko timber, and quiet golden light.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: EditorialColors.travertine.withAlpha(235),
                                fontSize: isDesktop ? 16 : 14.5,
                                height: 1.65,
                              ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        children: [
                          ElevatedButton.icon(
                            onPressed: onExplore,
                            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                            label: const Text('EXPLORE RESIDENCES'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => showBookingDialog(
                              context,
                              availableProperties: properties,
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0x40120F0C),
                              side: const BorderSide(
                                color: EditorialColors.glassBorder,
                              ),
                            ),
                            icon: const Icon(Icons.calendar_today_outlined, size: 15),
                            label: const Text('BOOK PRIVATE VIEWING'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Bottom metadata strip
                Row(
                  children: [
                    _HeroMetric(
                      label: 'ENCLAVES',
                      value: '08 REGIONS',
                    ),
                    const SizedBox(width: 32),
                    _HeroMetric(
                      label: 'VALUATIONS',
                      value: 'FROM GH₵ 4.85M',
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 32),
                      _HeroMetric(
                        label: 'ACCESS',
                        value: '24/7 CONCIERGE',
                      ),
                    ],
                    const Spacer(),
                    if (isDesktop)
                      Row(
                        children: [
                          Text(
                            'SCROLL TO DISCOVER',
                            style: EditorialTheme.eyebrowStyle(
                              size: 9.5,
                              color: EditorialColors.sandMuted,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: EditorialColors.bronzeLight,
                            size: 18,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: EditorialTheme.eyebrowStyle(
            size: 9,
            color: EditorialColors.sandMuted,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: EditorialTheme.displayStyle(
            18,
            color: EditorialColors.ivory,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _NarrativeOverviewBand extends StatelessWidget {
  const _NarrativeOverviewBand({required this.propertyCount});

  final int propertyCount;

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    return Container(
      color: EditorialColors.espresso,
      padding: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: isDesktop ? 88 : 56,
        bottom: isDesktop ? 88 : 56,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('00  /  THE MONOGRAPH', style: EditorialTheme.eyebrowStyle()),
          const SizedBox(height: 18),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Text(
                    'QUIET PERMANENCE FOR\nWEST AFRICAN LIVING.',
                    style: EditorialTheme.displayStyle(52, height: 0.96),
                  ),
                ),
                const SizedBox(width: 48),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aurelia curates low-density gated communities designed around climate intelligence, tactile local masonry, and discreet residential security. From East Legon’s tree-lined avenues to Takoradi’s coastal ridge, every residence is composed for lasting generational ownership.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      _StatRow(propertyCount: propertyCount),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QUIET PERMANENCE FOR\nWEST AFRICAN LIVING.',
                  style: EditorialTheme.displayStyle(38, height: 0.98),
                ),
                const SizedBox(height: 18),
                Text(
                  'Aurelia curates low-density gated communities designed around climate intelligence, tactile local masonry, and discreet residential security across eight prime Ghanaian enclaves.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                _StatRow(propertyCount: propertyCount),
              ],
            ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.propertyCount});

  final int propertyCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: EditorialColors.hairlineDark),
        ),
      ),
      child: Row(
        children: [
          _MiniStat(
            number: propertyCount.toString().padLeft(2, '0'),
            label: 'Active Estates',
          ),
          const SizedBox(width: 32),
          const _MiniStat(number: '08', label: 'Ghanaian Regions'),
          const SizedBox(width: 32),
          const _MiniStat(number: '100%', label: 'Freehold & Titled'),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: EditorialTheme.displayStyle(
            34,
            color: EditorialColors.bronzeLight,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: EditorialTheme.eyebrowStyle(
            size: 9.5,
            letterSpacing: 1.5,
            color: EditorialColors.sandMuted,
          ),
        ),
      ],
    );
  }
}

class _EditorialChaptersBand extends StatelessWidget {
  const _EditorialChaptersBand();

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    const chapters = [
      (
        number: '01',
        eyebrow: 'THRESHOLD & ARRIVAL',
        title: 'MONUMENTAL GATED PRESENCE',
        body:
            'Every estate begins with recessed architectural lighting, sculpted travertine arrival courts, and dark bronze access gates that transition seamlessly from city pulse into calm private grounds.',
        image: 'assets/images/estates/hero_entrance.jpg',
        detail: '24/7 Biometric Gatehouse  •  Landscaped Drives',
      ),
      (
        number: '02',
        eyebrow: 'CLIMATE-RESPONSIVE CRAFT',
        title: 'TIMBER, STONE & SHADOW',
        body:
            'Cantilevered board-formed concrete slabs and vertical iroko louver screens temper the equatorial sun while inviting constant coastal and garden cross-ventilation through double-height interiors.',
        image: 'assets/images/estates/east_legon_villa.jpg',
        detail: 'Solar Micro-Grid Ready  •  Cross-Ventilation',
      ),
      (
        number: '03',
        eyebrow: 'SANCTUARY LIVING',
        title: 'INWARD COURTYARD STILLNESS',
        body:
            'Natural limestone courtyard walls frame reflection pools, shaded pergolas, and private gardens — creating serene diplomatic-grade privacy in Cantonments, Airport Residential, and Kumasi Ahodwo.',
        image: 'assets/images/estates/cantonments_residence.jpg',
        detail: 'Acoustic Privacy Walls  •  Private Pools',
      ),
    ];

    return Container(
      color: EditorialColors.obsidian,
      padding: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: isDesktop ? 84 : 52,
        bottom: isDesktop ? 64 : 40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ARCHITECTURAL GESTURES', style: EditorialTheme.eyebrowStyle()),
          const SizedBox(height: 10),
          Text(
            'THREE DESIGN PRINCIPLES',
            style: EditorialTheme.displayStyle(isDesktop ? 44 : 34),
          ),
          const SizedBox(height: 36),
          for (var i = 0; i < chapters.length; i++) ...[
            _SplitChapterCard(
              number: chapters[i].number,
              eyebrow: chapters[i].eyebrow,
              title: chapters[i].title,
              body: chapters[i].body,
              imagePath: chapters[i].image,
              detail: chapters[i].detail,
              reversed: i.isOdd,
            ),
            if (i < chapters.length - 1) const SizedBox(height: 28),
          ],
        ],
      ),
    );
  }
}

class _SplitChapterCard extends StatelessWidget {
  const _SplitChapterCard({
    required this.number,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.imagePath,
    required this.detail,
    this.reversed = false,
  });

  final String number;
  final String eyebrow;
  final String title;
  final String body;
  final String imagePath;
  final String detail;
  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    final imageWidget = AspectRatio(
      aspectRatio: isDesktop ? 16 / 10 : 16 / 10.5,
      child: EstateImage(path: imagePath),
    );

    final textWidget = Padding(
      padding: EdgeInsets.all(isDesktop ? 40 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Text(
                number,
                style: EditorialTheme.displayStyle(
                  38,
                  color: EditorialColors.bronze,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  eyebrow,
                  style: EditorialTheme.eyebrowStyle(
                    size: 10.5,
                    letterSpacing: 2.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: EditorialTheme.displayStyle(isDesktop ? 34 : 28),
          ),
          const SizedBox(height: 14),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: EditorialColors.hairlineDark),
              ),
            ),
            child: Text(
              detail.toUpperCase(),
              style: EditorialTheme.eyebrowStyle(
                size: 9.5,
                color: EditorialColors.sandMuted,
                letterSpacing: 1.6,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: EditorialColors.espresso,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EditorialColors.hairlineDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: isDesktop
          ? Row(
              children: reversed
                  ? [
                      Expanded(flex: 5, child: textWidget),
                      Expanded(flex: 6, child: imageWidget),
                    ]
                  : [
                      Expanded(flex: 6, child: imageWidget),
                      Expanded(flex: 5, child: textWidget),
                    ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [imageWidget, textWidget],
            ),
    );
  }
}

class _ResidencesShowcaseBand extends StatelessWidget {
  const _ResidencesShowcaseBand({
    required this.selectedRegion,
    required this.onRegionSelected,
    required this.properties,
    required this.isLoading,
  });

  final String selectedRegion;
  final ValueChanged<String> onRegionSelected;
  final List<Property> properties;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= GlassSidebarShell.desktopBreakpoint;
    final availableWidth =
        isDesktop ? width - GlassSidebarShell.sidebarWidth - 112 : width - 40;
    final columns = availableWidth >= 1020
        ? 3
        : availableWidth >= 620
            ? 2
            : 1;

    return Container(
      color: EditorialColors.obsidian,
      padding: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: 32,
        bottom: 84,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CURATED COLLECTION', style: EditorialTheme.eyebrowStyle()),
                    const SizedBox(height: 10),
                    Text(
                      'SIGNATURE RESIDENCES',
                      style: EditorialTheme.displayStyle(isDesktop ? 46 : 34),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go('/estates'),
                icon: const Text('VIEW ALL'),
                label: const Icon(Icons.arrow_forward_rounded, size: 16),
                style: TextButton.styleFrom(
                  foregroundColor: EditorialColors.bronzeLight,
                  textStyle: EditorialTheme.eyebrowStyle(size: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // Ghanaian regional filter pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: GhanaRegions.filterPills.map((region) {
                final active = selectedRegion == region;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(region),
                    selected: active,
                    showCheckmark: false,
                    onSelected: (_) => onRegionSelected(region),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 28),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(color: EditorialColors.bronze),
              ),
            )
          else if (properties.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 24),
              decoration: BoxDecoration(
                color: EditorialColors.espresso,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: EditorialColors.hairlineDark),
              ),
              child: Column(
                children: [
                  const Icon(Icons.villa_outlined,
                      color: EditorialColors.bronze, size: 36),
                  const SizedBox(height: 12),
                  Text(
                    'NO LISTINGS IN ${selectedRegion.toUpperCase()} YET',
                    style: EditorialTheme.displayStyle(24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select another Ghanaian enclave or publish a listing from Admin Studio.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: () => onRegionSelected(GhanaRegions.all),
                    child: const Text('SHOW ALL REGIONS'),
                  ),
                ],
              ),
            )
          else
            _ResponsivePropertyGrid(
              columns: columns,
              properties: properties,
            ),
        ],
      ),
    );
  }
}

class _ResponsivePropertyGrid extends StatelessWidget {
  const _ResponsivePropertyGrid({
    required this.columns,
    required this.properties,
  });

  final int columns;
  final List<Property> properties;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < properties.length; i += columns) {
      final slice = properties.skip(i).take(columns).toList();
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              Expanded(
                child: j < slice.length
                    ? EditorialPropertyCard(
                        property: slice[j],
                        onTap: () => context.go('/property/${slice[j].id}'),
                      )
                    : const SizedBox.shrink(),
              ),
              if (j < columns - 1) const SizedBox(width: 22),
            ],
          ],
        ),
      );
      if (i + columns < properties.length) rows.add(const SizedBox(height: 22));
    }
    return Column(children: rows);
  }
}

class _ViewingInquiryBand extends StatelessWidget {
  const _ViewingInquiryBand({required this.properties});

  final List<Property> properties;

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    return Container(
      margin: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: 0,
        bottom: 64,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EditorialColors.bronze.withAlpha(110)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF211A14),
            Color(0xFF14110E),
          ],
        ),
      ),
      padding: EdgeInsets.all(isDesktop ? 52 : 28),
      child: isDesktop
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRIVATE CONCIERGE',
                          style: EditorialTheme.eyebrowStyle()),
                      const SizedBox(height: 12),
                      Text(
                        'ARRANGE A PERSONAL\nARCHITECTURAL VIEWING.',
                        style: EditorialTheme.displayStyle(44, height: 0.96),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Direct walkthroughs hosted by our estate directors across Greater Accra, Ashanti, Bono, and the Western Region.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => showBookingDialog(
                        context,
                        availableProperties: properties,
                      ),
                      icon: const Icon(Icons.event_available_outlined, size: 18),
                      label: const Text('SCHEDULE VIEWING'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '+233 (0) 30 278 4920  •  CONCIERGE@AURELIA.GH',
                      style: EditorialTheme.eyebrowStyle(
                        size: 9.5,
                        color: EditorialColors.sandMuted,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PRIVATE CONCIERGE', style: EditorialTheme.eyebrowStyle()),
                const SizedBox(height: 10),
                Text(
                  'ARRANGE A PERSONAL\nARCHITECTURAL VIEWING.',
                  style: EditorialTheme.displayStyle(34, height: 0.98),
                ),
                const SizedBox(height: 12),
                Text(
                  'Direct walkthroughs across Accra, Kumasi, Sunyani, and Takoradi.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => showBookingDialog(
                      context,
                      availableProperties: properties,
                    ),
                    icon: const Icon(Icons.event_available_outlined, size: 18),
                    label: const Text('SCHEDULE VIEWING'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EditorialFooter extends StatelessWidget {
  const _EditorialFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: GlassSidebarShell.contentPadding(
        context,
        horizontal: 56,
        top: 28,
        bottom: 36,
      ),
      decoration: const BoxDecoration(
        color: EditorialColors.espresso,
        border: Border(top: BorderSide(color: EditorialColors.hairlineDark)),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AURELIA GHANA ESTATES',
                style: EditorialTheme.displayStyle(20, letterSpacing: 2.2),
              ),
              const SizedBox(height: 4),
              Text(
                'East Legon  •  Cantonments  •  Airport Residential  •  Spintex  •  Osu  •  Kumasi Ahodwo  •  Sunyani  •  Takoradi',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11.5,
                      color: EditorialColors.stone,
                    ),
              ),
            ],
          ),
          Text(
            '© 2026 AURELIA  •  GH₵ PORTFOLIO',
            style: EditorialTheme.eyebrowStyle(
              size: 9.5,
              color: EditorialColors.stone,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
