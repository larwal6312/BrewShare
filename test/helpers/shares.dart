import 'package:brewshare/features/brews/domain/bag_share.dart';

/// A shot whose whole dose came out of one bag, or none if there is no bag.
List<BagShare> wholeFrom(String? bagId, double doseG) =>
    bagId == null ? const [] : [BagShare(bagId: bagId, grams: doseG)];
