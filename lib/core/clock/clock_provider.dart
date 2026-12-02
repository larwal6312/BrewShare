import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time. Overridden in tests so dates are deterministic.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);
