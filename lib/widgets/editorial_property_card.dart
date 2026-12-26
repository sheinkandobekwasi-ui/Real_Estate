import 'package:flutter/material.dart';

import '../data/ghana_regions.dart';
import '../models/property.dart';
import '../theme/editorial_theme.dart';
import 'estate_image.dart';

/// Editorial residence card with smooth hover zoom, hairline border,
/// architectural metadata, and Ghanaian cedi (`GH₵`) pricing.
class EditorialPropertyCard extends StatefulWidget {
  const EditorialPropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    this.compact = false,
  });

  final Property property;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<EditorialPropertyCard> createState() => _EditorialPropertyCardState();
}

class _EditorialPropertyCardState extends State<EditorialPropertyCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.property;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: EditorialColors.espresso,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? EditorialColors.bronze.withAlpha(165)
                  : EditorialColors.hairlineDark,
            ),
            boxShadow: [
              if (_hovered)
                BoxShadow(
                  color: Colors.black.withAlpha(120),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: widget.compact ? 16 / 10 : 16 / 10.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.045 : 1.0,
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutCubic,
                      child: EstateImage(path: p.imagePath),
                    ),
                    // Subtle warm gradient vignette at bottom for legibility
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withAlpha(20),
                              Colors.transparent,
                              Colors.black.withAlpha(170),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: _StatusBadge(status: p.status),
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0x990E0C0A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: EditorialColors.glassBorder),
                        ),
                        child: Text(
                          p.area.toUpperCase(),
                          style: EditorialTheme.eyebrowStyle(
                            size: 9,
                            letterSpacing: 1.5,
                            color: EditorialColors.ivory,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 14,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              GhanaRegions.formatGhs(p.priceGhs),
                              style: EditorialTheme.displayStyle(
                                widget.compact ? 22 : 25,
                                color: EditorialColors.bronzeLight,
                                weight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _hovered
                                  ? EditorialColors.bronze
                                  : const Color(0x88141210),
                              border: Border.all(
                                color: _hovered
                                    ? EditorialColors.bronze
                                    : EditorialColors.glassBorder,
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_outward_rounded,
                              size: 16,
                              color: _hovered
                                  ? EditorialColors.obsidian
                                  : EditorialColors.ivory,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(widget.compact ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EditorialTheme.displayStyle(
                        widget.compact ? 22 : 26,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.architectNote,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: EditorialColors.sandMuted,
                            fontSize: 12.8,
                          ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: EditorialColors.hairlineDark),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _SpecChip(
                          icon: Icons.bed_outlined,
                          label: '${p.bedrooms} Beds',
                        ),
                        const SizedBox(width: 14),
                        _SpecChip(
                          icon: Icons.bathtub_outlined,
                          label: '${p.bathrooms} Baths',
                        ),
                        const SizedBox(width: 14),
                        _SpecChip(
                          icon: Icons.square_foot_rounded,
                          label: '${p.areaSqm} sqm',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final PropertyStatus status;

  @override
  Widget build(BuildContext context) {
    final available = status == PropertyStatus.available;
    final accent = available ? EditorialColors.emerald : EditorialColors.amber;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xBB0E0C0A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withAlpha(170)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.wireValue,
            style: EditorialTheme.eyebrowStyle(
              size: 9,
              letterSpacing: 1.5,
              color: EditorialColors.ivory,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: EditorialColors.bronzeLight),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: EditorialColors.travertine,
            fontSize: 11.8,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
