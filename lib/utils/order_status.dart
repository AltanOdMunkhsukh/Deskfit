import '../l10n/strings.dart';

const List<String> kOrderStatuses = [
  'new',
  'confirmed',
  'shipped',
  'delivered',
  'cancelled',
];

String statusLabel(Object? status) {
  final s = '${status ?? ''}';
  return kOrderStatuses.contains(s) ? S.t('status_$s') : S.t('status_unknown');
}

/// Localised one-line summary of an order item's `details` map
/// (size, material, colour). Unknown keys are ignored.
String orderDetailsText(Object? details) {
  if (details is! Map || details.isEmpty) return '';
  final cm = S.t('cm');
  String num0(Object? v) => v is num ? v.toStringAsFixed(0) : '$v';
  final parts = <String>[];
  void dim(String label, List<String> keys) {
    for (final k in keys) {
      if (details[k] != null) {
        parts.add('${S.t(label)}: ${num0(details[k])} $cm');
        return;
      }
    }
  }

  dim('ord_width', ['widthCm', 'width', 'width_cm']);
  dim('ord_depth', ['depthCm', 'depth', 'depth_cm']);
  dim('ord_height', ['heightCm', 'height']);
  if (details['material'] != null) {
    parts.add('${S.t('ord_material')}: ${details['material']}');
  }
  if (details['coloured'] == true || details['colour'] != null || details['color'] != null) {
    parts.add(S.t('ord_coloured'));
  }
  return parts.join(' · ');
}
