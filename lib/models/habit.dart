import 'package:isar/isar.dart';

// run cmd to generate file: dart run build_runner build
part 'habit.g.dart';

@Collection()
class Habit{
  // habit id
  Id id = Isar.autoIncrement;

  // habit name
  late String name;

  // complete days
  List<DateTime> complete = [
    // DateTime(year, month, day),
    // DateTime(2025, 11, 15)
  ];
}