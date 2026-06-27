import 'package:isar/isar.dart';

part 'mechanic.g.dart';

@collection
class Mechanic {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  final String name;

  Mechanic({required this.name});
}
