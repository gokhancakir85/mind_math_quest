import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  // Private constructor
  StorageService._();

  static const String userProgressBoxName = 'user_progress';

  /// Initializes the storage service.
  /// This should be called in main.dart before runApp().
  static Future<void> init() async {
    // Initialize Hive for Flutter
    await Hive.initFlutter();

    // Open boxes
    await Hive.openBox(userProgressBoxName);
    await Hive.openBox('settings');
  }

  /// A generic method to get a value from a box.
  static T? getValue<T>(String boxName, dynamic key, {T? defaultValue}) {
    final box = Hive.box(boxName);
    return box.get(key, defaultValue: defaultValue) as T?;
  }

  /// A generic method to put a value into a box.
  static Future<void> setValue<T>(String boxName, dynamic key, T value) async {
    final box = Hive.box(boxName);
    await box.put(key, value);
  }
}
