import 'package:material_ui/material_ui.dart';
import 'package:granama2/puzzle.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  Future<void> load() async {
    int color;
    bool uc;
    int a;
    color = await _load('selectedColor', _selectedColor.toARGB32());
    _selectedColor = Color(color);
    color = await _load('lockedColor', _lockedColor.toARGB32());
    _lockedColor = Color(color);
    uc = await _load('solutionLettersUC', _solutionLettersUC);
    _solutionLettersUC = uc;
    uc = await _load('anagramLettersUC', _anagramLettersUC);
    _anagramLettersUC = uc;
    a = await _load('arrangement', _arrangement.index);
    _arrangement = ArrangementType.values[a];
  }

  Future _load(String key, defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.get(key) ?? defaultValue;
  }

  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(key, value);
  }

  Future<void> _saveInt(String key, value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(key, value);
  }

  Future<void> _saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble(key, value);
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool(key, value);
  }

  final double inputEdgeInset = 8;
  final double setupRowSpacing = 5;
  final double solverColumnSpacing = 10;
  final double solverRowSpacing = 10;
  final double tileSize = 40;
  final double tilePadding = 2.5;
  final int minNumberOfLetters = 3;
  double anagramTileRadiusPC = 0;
  double solutionTileRadiusPC = 0;
  Color _selectedColor = Colors.yellow;
  Color _lockedColor = Colors.green;
  bool _solutionLettersUC = true;
  bool _anagramLettersUC = true;
  ArrangementType _arrangement = ArrangementType.alignedWithSolution;

  Color get selectedColor => _selectedColor;
  void setSelectedColor(Color color) {
    _selectedColor = color;
    _saveInt('selectedColor', color.toARGB32());
  }

  Color get lockedColor => _lockedColor;
  void setLockedColor(Color color) {
    _lockedColor = color;
    _saveInt('lockedColor', color.toARGB32());
  }

  bool get anagramLettersUC => _anagramLettersUC;
  void setAnagramLettersUC(bool uc) {
    _anagramLettersUC = uc;
    _saveBool('anagramLettersUC', uc);
  }

  bool get solutionLettersUC => _solutionLettersUC;
  void setSolutionLettersUC(bool uc) {
    _solutionLettersUC = uc;
    _saveBool('setSolutionLettersUC', uc);
  }

  double get anagramTileRadius => anagramTileRadiusPC / 100 * tileSize / 2;
  void setAnagramTileRadiusPC(double pc) async {
    anagramTileRadiusPC = pc;
    await _saveDouble('anagramTileRadiusPC', pc);
  }

  double get solutionTileRadius => solutionTileRadiusPC / 100 * tileSize / 2;
  void setSolutionTileRadiusPC(double pc) async {
    solutionTileRadiusPC = pc;
    await _saveDouble('solutionTileRadiusPC', pc);
  }

  ArrangementType get arrangement => _arrangement;
  void setArrangement(ArrangementType a) async {
    _arrangement = a;
    await _saveInt('arrangement', a.index);
  }
}

