import '../domain/flavor_tag.dart';
import 'enum_list_converter.dart';

/// Stores a brew's flavor tags as JSON text of their names, like
/// `["citrus","honey"]`. Unknown names and repeats are dropped on reading.
class FlavorTagsConverter extends EnumListConverter<FlavorTag> {
  const FlavorTagsConverter() : super(FlavorTag.values);
}
