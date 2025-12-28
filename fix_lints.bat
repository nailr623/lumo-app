@echo off
REM Fix all 19 lint issues

echo Fixing lint issues...

REM 1. Fix _isOnline to final in ai_studio_screen.dart
powershell -Command "(Get-Content 'lib\features\ai_studio\presentation\ai_studio_screen.dart') -replace '  bool _isOnline = true;', '  final bool _isOnline = true;' | Set-Content 'lib\features\ai_studio\presentation\ai_studio_screen.dart'"

REM 2. Fix curly braces in settings_provider.dart
powershell -Command "$content = Get-Content 'lib\core\providers\settings_provider.dart' -Raw; $content = $content -replace 'if \(prefs\.containsKey\(''theme_mode''\)\)\s+_themeMode', 'if (prefs.containsKey(''theme_mode'')) { _themeMode'; $content = $content -replace '_themeMode = ThemeMode\.values\[prefs\.getInt\(''theme_mode''\)!\];', '_themeMode = ThemeMode.values[prefs.getInt(''theme_mode'')!]; }'; $content = $content -replace 'if \(prefs\.containsKey\(''notifications_enabled''\)\)\s+_notificationsEnabled', 'if (prefs.containsKey(''notifications_enabled'')) { _notificationsEnabled'; $content = $content -replace '_notificationsEnabled = prefs\.getBool\(''notifications_enabled''\)!;', '_notificationsEnabled = prefs.getBool(''notifications_enabled'')!; }'; $content = $content -replace 'if \(prefs\.containsKey\(''privacy_mode''\)\)\s+_privacyMode', 'if (prefs.containsKey(''privacy_mode'')) { _privacyMode'; $content = $content -replace '_privacyMode = prefs\.getBool\(''privacy_mode''\)!;', '_privacyMode = prefs.getBool(''privacy_mode'')!; }'; Set-Content 'lib\core\providers\settings_provider.dart' $content"

REM 3. Fix deprecated activeColor - use activeThumbColor
powershell -Command "(Get-Content 'lib\features\match\presentation\translation_settings_overlay.dart') -replace 'activeColor:', 'activeTrackColor:' | Set-Content 'lib\features\match\presentation\translation_settings_overlay.dart'"

powershell -Command "(Get-Content 'lib\features\profile\presentation\general_settings_screen.dart') -replace 'activeColor:', 'activeTrackColor:' | Set-Content 'lib\features\profile\presentation\general_settings_screen.dart'"

powershell -Command "(Get-Content 'lib\features\settings\presentation\smart_controls_screen.dart') -replace 'activeColor:', 'activeTrackColor:' | Set-Content 'lib\features\settings\presentation\smart_controls_screen.dart'"

REM 4. Fix deprecated value in rooms_screen.dart
powershell -Command "(Get-Content 'lib\features\rooms\presentation\rooms_screen.dart') -replace 'value: selectedCategory,', 'initialValue: selectedCategory,' | Set-Content 'lib\features\rooms\presentation\rooms_screen.dart'"

echo Done! Run flutter analyze to verify.
pause
