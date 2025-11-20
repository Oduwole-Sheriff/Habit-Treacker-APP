import 'package:flutter/material.dart';
import 'package:habit_tracker/theme/dark_mode.dart';
import 'package:habit_tracker/theme/light_mode.dart';

class ThemeProvider extends ChangeNotifier{
  // initial, ligth mode
  ThemeData _themeData = lightMode;

  // get current theme
  ThemeData get themeData => _themeData;

  // is current theme dark mode
  bool get isDarkMode => _themeData == darktMode;

  // set theme
  set themData(ThemeData themData){
    _themeData = themData;
    notifyListeners();
  }

  // toggle theme
  void toggleTheme(){
    if(_themeData == lightMode){
      themData = darktMode;
    } else{
      themData = lightMode;
    }
  }
}