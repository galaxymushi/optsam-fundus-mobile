import 'package:material_ui/material_ui.dart';

/// App-wide language choice shared by the welcome screen and Settings.
/// 0 = English (EN), 1 = Kiswahili (SW).
final ValueNotifier<int> appLanguage = ValueNotifier<int>(0);
