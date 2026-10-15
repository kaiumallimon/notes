import 'package:uuid/uuid.dart';

/// UUID generator for uniquely identifying local notes without server coordination.
abstract final class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String generateId() {
    return _uuid.v4();
  }
}
