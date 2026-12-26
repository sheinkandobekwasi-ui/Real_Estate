import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/ghana_regions.dart';
import '../models/property.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/estate_image.dart';
import '../widgets/glass_sidebar.dart';

/// Dedicated `/property/:id` architectural detail screen.
///
/// Strict Map/GPS Rule: GPS coordinates and route directions live EXCLUSIVELY
/// behind the explicit "Track Route / Get Directions" button on this screen.
class PropertyDetailScreen extends StatelessWidget {
  const PropertyDetailScreen({super.key, required this.propertyId});

  final String propertyId;

  Future<void> _openDirections(BuildContext context, Property property) async {
    final cleanCoords = property.locationGps.replaceAll(' ', '');
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$cleanCoords',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('ROUTE COORDINATES', style: EditorialTheme.displayStyle(26)),
          content: Text(
            'Destination: ${property.area}, Ghana\nGPS: ${property.locationGps}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: property.locationGps));
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('GPS coordinates copied.')),
                );
              },
              child: const Text('COPY GPS'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('CLOSE'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.repoOf(context);
    final isDesktop =
        MediaQuery.sizeOf(context).width >= GlassSidebarShell.desktopBreakpoint;

    return StreamBuilder<Property?>(
      stream: repo.watchPropertyById(propertyId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: EditorialColors.bronze),
          );
        }

        final property = snapshot.data;
        if (property == null) {
          return Padding(
            padding: GlassSidebarShell.contentPadding(context, top: 120),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('RESIDENCE NOT FOUND', style: EditorialTheme.displayStyle(36)),
                const SizedBox(height: 12),
                Text(
                  'This listing may have been removed from the portfolio.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/estates'),
                  child: const Text('RETURN TO RESIDENCES'),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Monumental hero photograph
              SizedBox(
                height: isDesktop ? 520 : 380,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EstateImage(path: property.imagePath),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(110),
                            Colors.transparent,
                            EditorialColors.obsidian,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      top: isDesktop ? 28 : 74,
                      left: isDesktop ? GlassSidebarShell.sidebarWidth + 36 : 16,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/estates'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0x880E0C0A),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('BACK'),
                      ),
                    ),
                    Positioned(
                      left: isDesktop ? GlassSidebarShell.sidebarWidth + 56 : 20,
                      right: isDesktop ? 56 : 20,
                      bottom: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _Tag(
                                text: property.area.toUpperCase(),
                                color: EditorialColors.bronzeLight,
                              ),
                              _Tag(
                                text: property.status.wireValue,
                                color: property.isAvailable
                                    ? EditorialColors.emerald
                                    : EditorialColors.amber,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            property.title.toUpperCase(),
                            style: EditorialTheme.displayStyle(
                              isDesktop ? 56 : 36,
                              height: 0.96,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Body narrative & action panel
              Padding(
                padding: GlassSidebarShell.contentPadding(
                  context,
                  horizontal: 56,
                  top: 32,
                  bottom: 72,
                ),
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 7, child: _NarrativeColumn(property: property)),
                          const SizedBox(width: 40),
                          Expanded(
                            flex: 4,
                            child: _ActionPanel(
                              property: property,
                              onDirections: () => _openDirections(context, property),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ActionPanel(
                            property: property,
                            onDirections: () => _openDirections(context, property),
                          ),
                          const SizedBox(height: 28),
                          _NarrativeColumn(property: property),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xBB0E0C0A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(165)),
      ),
      child: Text(
        text,
        style: EditorialTheme.eyebrowStyle(
          size: 9.5,
          letterSpacing: 1.8,
          color: color,
        ),
      ),
    );
  }
}

class _NarrativeColumn extends StatelessWidget {
  const _NarrativeColumn({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Key specs bar
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 22),
          decoration: BoxDecoration(
            color: EditorialColors.espresso,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: EditorialColors.hairlineDark),
          ),
          child: Row(
            children: [
              _DetailSpec(label: 'BEDROOMS', value: '${property.bedrooms}'),
              _vDivider(),
              _DetailSpec(label: 'BATHROOMS', value: '${property.bathrooms}'),
              _vDivider(),
              _DetailSpec(label: 'INTERIOR', value: '${property.areaSqm} m²'),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text('ARCHITECTURAL NOTE', style: EditorialTheme.eyebrowStyle()),
        const SizedBox(height: 10),
        Text(
          property.architectNote,
          style: EditorialTheme.displayStyle(
            28,
            color: EditorialColors.travertine,
            weight: FontWeight.w500,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 24),
        const Divider(color: EditorialColors.hairlineDark),
        const SizedBox(height: 24),
        Text('OVERVIEW', style: EditorialTheme.eyebrowStyle()),
        const SizedBox(height: 12),
        Text(
          property.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 15.5),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: EditorialColors.charcoal,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EditorialColors.hairlineDark),
          ),
          child: Row(
            children: [
              const Icon(Icons.photo_library_outlined,
                  color: EditorialColors.bronzeLight, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCAL ASSET PATH (FREE-TIER FIRESTORE)',
                      style: EditorialTheme.eyebrowStyle(
                        size: 9,
                        color: EditorialColors.sandMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      property.imagePath,
                      style: const TextStyle(
                        color: EditorialColors.travertine,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _vDivider() => Container(
        height: 36,
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        color: EditorialColors.hairlineDark,
      );
}

class _DetailSpec extends StatelessWidget {
  const _DetailSpec({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: EditorialTheme.eyebrowStyle(
              size: 9,
              color: EditorialColors.stone,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: EditorialTheme.displayStyle(
              30,
              color: EditorialColors.bronzeLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.property,
    required this.onDirections,
  });

  final Property property;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: EditorialColors.espresso,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EditorialColors.bronze.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('GUIDE VALUATION', style: EditorialTheme.eyebrowStyle(size: 10)),
          const SizedBox(height: 6),
          Text(
            GhanaRegions.formatGhs(property.priceGhs),
            style: EditorialTheme.displayStyle(
              42,
              color: EditorialColors.bronzeLight,
            ),
          ),
          Text(
            GhanaRegions.formatGhsCompact(property.priceGhs),
            style: const TextStyle(color: EditorialColors.sandMuted, fontSize: 12),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => showBookingDialog(context, property: property),
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: const Text('BOOK PRIVATE VIEWING'),
            ),
          ),
          const SizedBox(height: 12),
          // Strictly gated GPS/Directions action on the single property view.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onDirections,
              icon: const Icon(Icons.near_me_outlined, size: 17),
              label: const Text('TRACK ROUTE / GET DIRECTIONS'),
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: EditorialColors.hairlineDark),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: EditorialColors.bronze),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${property.area}, Ghana  •  ${property.locationGps}',
                  style: const TextStyle(
                    color: EditorialColors.sandMuted,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copy GPS coordinates',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: property.locationGps));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('GPS coordinates copied.')),
                  );
                },
                icon: const Icon(Icons.copy_rounded,
                    size: 15, color: EditorialColors.bronzeLight),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'GPS navigation opens only when requested. No persistent tracking map runs on the showcase dashboard.',
            style: TextStyle(color: EditorialColors.stone, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
