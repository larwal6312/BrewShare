/// Brew ratio as liquid divided by dose, so 18 g in and 36 g out is 2.0.
///
/// What the liquid is depends on the method: drink out for espresso, water in
/// for pour-over (see `RatioBasis`).
///
/// Null when the dose is zero or negative, since the ratio is meaningless.
double? brewRatio(double doseG, double liquidG) =>
    doseG > 0 ? liquidG / doseG : null;

/// Ratio as text like `1:2.0`, or `-` when it can't be calculated.
String formatRatio(double? ratio) =>
    ratio == null ? '-' : '1:${ratio.toStringAsFixed(1)}';
