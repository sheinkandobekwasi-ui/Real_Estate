import 'package:intl/intl.dart';

/// Official Ghanaian luxury real estate regions specified for the portfolio.
abstract final class GhanaRegions {
  static const String all = 'All Regions';

  static const List<String> list = [
    'East Legon',
    'Cantonments',
    'Airport Residential',
    'Spintex',
    'Osu',
    'Kumasi Ahodwo',
    'Sunyani',
    'Takoradi',
  ];

  static const List<String> filterPills = [all, ...list];

  static final NumberFormat _ghsWhole = NumberFormat('#,##0', 'en_US');

  /// Format amount as `GH₵ 12,850,000`.
  static String formatGhs(double amount) {
    return 'GH₵ ${_ghsWhole.format(amount.round())}';
  }

  /// Format compact amount as `GHS 12.9M`.
  static String formatGhsCompact(double amount) {
    if (amount >= 1000000) {
      final millions = amount / 1000000;
      return 'GHS ${millions.toStringAsFixed(millions >= 10 ? 1 : 2)}M';
    }
    return 'GHS ${_ghsWhole.format(amount.round())}';
  }

  /// Default GPS coordinates per region for quick admin form entry.
  static String defaultGpsFor(String area) {
    switch (area) {
      case 'East Legon':
        return '5.6355, -0.1610';
      case 'Cantonments':
        return '5.5747, -0.1753';
      case 'Airport Residential':
        return '5.6052, -0.1816';
      case 'Spintex':
        return '5.6327, -0.0956';
      case 'Osu':
        return '5.5560, -0.1820';
      case 'Kumasi Ahodwo':
        return '6.6634, -1.6227';
      case 'Sunyani':
        return '7.3349, -2.3123';
      case 'Takoradi':
        return '4.8845, -1.7554';
      default:
        return '5.6037, -0.1870';
    }
  }
}

/// Curated local bundled image catalog stored strictly as asset paths in
/// Cloud Firestore (zero Firebase Storage billing dependency).
class LocalEstateImageOption {
  const LocalEstateImageOption({
    required this.label,
    required this.path,
  });

  final String label;
  final String path;
}

abstract final class EstateImageCatalog {
  static const String heroEntrance = 'assets/images/estates/hero_entrance.jpg';

  static const List<LocalEstateImageOption> options = [
    LocalEstateImageOption(
      label: 'Gated Estate Entrance',
      path: 'assets/images/estates/hero_entrance.jpg',
    ),
    LocalEstateImageOption(
      label: 'East Legon Twilight Villa',
      path: 'assets/images/estates/east_legon_villa.jpg',
    ),
    LocalEstateImageOption(
      label: 'Cantonments Limestone Courtyard',
      path: 'assets/images/estates/cantonments_residence.jpg',
    ),
    LocalEstateImageOption(
      label: 'Airport Residential Pavilion',
      path: 'assets/images/estates/airport_pavilion.jpg',
    ),
    LocalEstateImageOption(
      label: 'Spintex Terracotta Townhouse',
      path: 'assets/images/estates/spintex_townhouse.jpg',
    ),
    LocalEstateImageOption(
      label: 'Osu Arched Coastal Residence',
      path: 'assets/images/estates/osu_residence.jpg',
    ),
    LocalEstateImageOption(
      label: 'Takoradi Oceanfront Villa',
      path: 'assets/images/estates/takoradi_coastal.jpg',
    ),
  ];
}
