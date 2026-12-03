import '../domain/brew_details.dart';
import 'enum_list_converter.dart';

/// Stores a tea's additions as JSON text of their names, like
/// `["milk","honey"]`. Unknown names and repeats are dropped on reading.
class TeaAdditionsConverter extends EnumListConverter<TeaAddition> {
  const TeaAdditionsConverter() : super(TeaAddition.values);
}
