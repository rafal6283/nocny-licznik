import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const defaultTags = [
  'fasola',
  'kapusta',
  'cebula',
  'nabiał',
  'piwo',
  'alkohol',
  'kawa',
  'późna kolacja',
  'ostre jedzenie',
  'słodycze',
  'trening',
  'stres',
  'chory',
];

/// Ustawienia aplikacji (SharedPreferences) z powiadamianiem UI o zmianach.
class Settings extends ChangeNotifier {
  Settings._();
  static final Settings instance = Settings._();
  late SharedPreferences _p;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
  }

  /// Po przywróceniu kopii: ponowny odczyt z dysku i odświeżenie ekranów.
  Future<void> reload() async {
    await _p.reload();
    notifyListeners();
  }

  int _i(String k, int d) => _p.getInt(k) ?? d;
  double _d(String k, double d) => _p.getDouble(k) ?? d;
  bool _b(String k, bool d) => _p.getBool(k) ?? d;
  String _s(String k, String d) => _p.getString(k) ?? d;

  Future<void> _set(String k, Object v) async {
    if (v is int) await _p.setInt(k, v);
    if (v is double) await _p.setDouble(k, v);
    if (v is bool) await _p.setBool(k, v);
    if (v is String) await _p.setString(k, v);
    if (v is List<String>) await _p.setStringList(k, v);
    notifyListeners();
  }

  // --- Budzik ---
  bool get alarmEnabled => _b('alarmEnabled', true);
  set alarmEnabled(bool v) => _set('alarmEnabled', v);
  int get alarmHour => _i('alarmHour', 7);
  set alarmHour(int v) => _set('alarmHour', v);
  int get alarmMinute => _i('alarmMinute', 0);
  set alarmMinute(int v) => _set('alarmMinute', v);
  int get smartWindowMin => _i('smartWindow', 30);
  set smartWindowMin(int v) => _set('smartWindow', v);
  int get snoozeMin => _i('snooze', 10);
  set snoozeMin(int v) => _set('snooze', v);
  int get rampSec => _i('rampSec', 60);
  set rampSec(int v) => _set('rampSec', v);
  bool get alarmVibrate => _b('alarmVibrate', true);
  set alarmVibrate(bool v) => _set('alarmVibrate', v);

  /// 'none' | 'math' | 'shake'
  String get captcha => _s('captcha', 'math');
  set captcha(String v) => _set('captcha', v);
  int get mathProblems => _i('mathProblems', 2);
  set mathProblems(int v) => _set('mathProblems', v);
  int get shakeCount => _i('shakeCount', 30);
  set shakeCount(int v) => _set('shakeCount', v);

  // --- Wykrywanie ---
  /// Czułość 0..1 (wyżej = czulej, więcej wykryć i fałszywych alarmów).
  double get fartSensitivity => _d('sensFart', 0.6);
  set fartSensitivity(double v) => _set('sensFart', v);
  double get snoreSensitivity => _d('sensSnore', 0.5);
  set snoreSensitivity(double v) => _set('sensSnore', v);
  /// Liczenie wiatrów — opcjonalne, domyślnie wyłączone.
  bool get detectFarts => _b('detectFarts', false);
  set detectFarts(bool v) => _set('detectFarts', v);

  /// Sonar (Android): niesłyszalny ton 19 kHz do pomiaru oddechu bez kontaktu.
  bool get sonarEnabled => _b('sonar', false);
  set sonarEnabled(bool v) => _set('sonar', v);
  /// Źródło mikrofonu dla sonaru: 'unprocessed' | 'voiceRecognition' | 'mic' | 'defaultSource'
  String get sonarSource => _s('sonarSource', 'unprocessed');
  set sonarSource(String v) => _set('sonarSource', v);
  double get sonarVolume => _d('sonarVol', 0.6);
  set sonarVolume(double v) => _set('sonarVol', v);

  /// Tryb CPAP — zapamiętany wybór na kolejne noce.
  bool get cpapDefault => _b('cpap', false);
  set cpapDefault(bool v) => _set('cpap', v);

  // --- Pogoda ---
  double? get weatherLat => _p.getDouble('wLat');
  double? get weatherLon => _p.getDouble('wLon');
  String get weatherPlace => _s('wPlace', '');
  bool get weatherReady => weatherLat != null && weatherLon != null;
  Future<void> setWeatherPlace(String name, double lat, double lon) async {
    await _p.setDouble('wLat', lat);
    await _p.setDouble('wLon', lon);
    await _p.setString('wPlace', name);
    notifyListeners();
  }

  Future<void> clearWeatherPlace() async {
    await _p.remove('wLat');
    await _p.remove('wLon');
    await _p.remove('wPlace');
    notifyListeners();
  }

  int get stagingVersion => _i('stagingVersion', 1);
  set stagingVersion(int v) => _set('stagingVersion', v);

  bool get detectTalk => _b('detectTalk', true);
  set detectTalk(bool v) => _set('detectTalk', v);
  bool get detectCough => _b('detectCough', true);
  set detectCough(bool v) => _set('detectCough', v);
  bool get recordClips => _b('recordClips', true);
  set recordClips(bool v) => _set('recordClips', v);
  bool get antiSnore => _b('antiSnore', false);
  set antiSnore(bool v) => _set('antiSnore', v);
  /// Kalibracja mikrofonu: dB SPL = dBFS + przesunięcie. Typowe telefony: 90–100.
  double get micOffset => _d('micOffset', 92);
  set micOffset(double v) => _set('micOffset', v);
  double spl(double dbfs) => (dbfs + micOffset).clamp(0, 140).toDouble();

  int get luxIntervalSec => _i('luxInterval', 60);
  set luxIntervalSec(int v) => _set('luxInterval', v);

  // --- Sen ---
  int get sleepGoalMin => _i('sleepGoal', 480);
  set sleepGoalMin(int v) => _set('sleepGoal', v);
  bool get bedtimeReminder => _b('bedReminder', false);
  set bedtimeReminder(bool v) => _set('bedReminder', v);
  int get bedtimeHour => _i('bedHour', 22);
  set bedtimeHour(int v) => _set('bedHour', v);
  int get bedtimeMinute => _i('bedMinute', 30);
  set bedtimeMinute(int v) => _set('bedMinute', v);
  int get delayStartMin => _i('delayStart', 0);
  set delayStartMin(int v) => _set('delayStart', v);
  /// Zapis każdej nocy do Health Connect (Android).
  bool get healthConnect => _b('healthConnect', false);
  set healthConnect(bool v) => _set('healthConnect', v);
  /// Karta „Zapisuj noce w Health Connect” na ekranie głównym została zamknięta.
  bool get hcPromptDone => _b('hcPromptDone', false);
  set hcPromptDone(bool v) => _set('hcPromptDone', v);
  /// Tętno, HRV, oddech i tętno spoczynkowe nocy do Health Connect.
  bool get healthVitals => _b('healthVitals', false);
  set healthVitals(bool v) => _set('healthVitals', v);

  /// Odczyt tętna, SpO₂ i faz snu z zegarka przez Health Connect (np. Huawei przez Health Sync).
  // --- Opaska na klatkę piersiową (BLE, np. Polar H10) ---
  bool get strapOn => _b('strapOn', false);
  set strapOn(bool v) => _set('strapOn', v);
  String get strapId => _s('strapId', '');
  set strapId(String v) => _set('strapId', v);
  String get strapName => _s('strapName', '');
  set strapName(String v) => _set('strapName', v);
  /// Kalibracja pozycji (kierunek grawitacji „x,y,z”): leżąc na plecach i na prawym boku.
  String get strapBack => _s('strapBack', '');
  set strapBack(String v) => _set('strapBack', v);
  String get strapRight => _s('strapRight', '');
  set strapRight(String v) => _set('strapRight', v);
  /// Delikatna wibracja telefonu przy chrapaniu / przerwie w oddechu na plecach (zachęta do obrotu).
  bool get positionNudge => _b('positionNudge', false);
  set positionNudge(bool v) => _set('positionNudge', v);

  bool get watchData => _b('watchData', false);
  set watchData(bool v) => _set('watchData', v);

  // --- Home Assistant: świt i ściemnianie ---
  bool get haOn => _b('haOn', false);
  set haOn(bool v) => _set('haOn', v);
  String get haUrl => _s('haUrl', '');
  set haUrl(String v) => _set('haUrl', v);
  /// Encje świateł, oddzielone przecinkami (np. light.sypialnia).
  String get haLights => _s('haLights', '');
  set haLights(String v) => _set('haLights', v);
  int get haSunriseMin => _i('haSunriseMin', 20);
  set haSunriseMin(int v) => _set('haSunriseMin', v);
  bool get haDimAtStart => _b('haDimAtStart', true);
  set haDimAtStart(bool v) => _set('haDimAtStart', v);

  // --- Termometr w sypialni (BLE) ---
  bool get roomSensorOn => _b('roomOn', false);
  set roomSensorOn(bool v) => _set('roomOn', v);
  String get roomSensorId => _s('roomId', '');
  set roomSensorId(String v) => _set('roomId', v);
  String get roomSensorName => _s('roomName', '');
  /// Źródło termometru: 'ble' (Xiaomi przez Bluetooth) albo 'tuya' (Smart Life przez chmurę Tuya).
  String get roomSource => _s('roomSource', 'ble');
  set roomSource(String v) => _set('roomSource', v);
  /// Centrum danych Tuya (adres API), np. https://openapi.tuyaeu.com
  String get tuyaHost => _s('tuyaHost', 'https://openapi.tuyaeu.com');
  set tuyaHost(String v) => _set('tuyaHost', v);
  String get tuyaDevice => _s('tuyaDevice', '');
  set tuyaDevice(String v) => _set('tuyaDevice', v);
  String get tuyaDeviceName => _s('tuyaDeviceName', '');
  set tuyaDeviceName(String v) => _set('tuyaDeviceName', v);
  set roomSensorName(String v) => _set('roomName', v);

  // --- Maska CPAP na żywo ---
  bool get maskAlerts => _b('maskAlerts', true);
  set maskAlerts(bool v) => _set('maskAlerts', v);

  // --- Treningi i posiłki z Health Connect ---
  bool get lifestyleOn => _b('lifestyleOn', false);
  set lifestyleOn(bool v) => _set('lifestyleOn', v);

  /// Eksperymenty (JSON).
  String get experimentsJson => _s('experiments', '');
  set experimentsJson(String v) => _set('experiments', v);

  /// Ile dni wstecz trzymać pełny zapis oddechu z aparatu CPAP (pliki BRP); 0 = wszystkie.
  int get cpapWaveDays => _i('cpapWaveDays', 90);
  set cpapWaveDays(int v) => _set('cpapWaveDays', v);

  bool get watchStagesBackfilled => _b('watchStagesBf', false);
  set watchStagesBackfilled(bool v) => _set('watchStagesBf', v);

  // --- Kalibracja (uczenie na zegarku, aparacie CPAP i ocenach nagrań) ---
  bool get autoCalibration => _b('autoCalib', true);
  set autoCalibration(bool v) => _set('autoCalib', v);
  String get stageModelJson => _s('stageModel', '');
  set stageModelJson(String v) => _set('stageModel', v);
  /// Progi pewności na rodzaj dźwięku (JSON: {"snore":0.42,...}).
  String get minConfJson => _s('minConf', '');
  set minConfJson(String v) => _set('minConf', v);
  int get calibSnoreNights => _i('calibSnoreN', 0);
  set calibSnoreNights(int v) => _set('calibSnoreN', v);

  bool get keepScreenOn => _b('keepScreenOn', false);
  set keepScreenOn(bool v) => _set('keepScreenOn', v);

  // --- Kołysanki ---
  /// 'none' | 'white' | 'pink' | 'brown' | 'rain' | 'waves' | 'fan'
  String get lullaby => _s('lullaby', 'none');
  set lullaby(String v) => _set('lullaby', v);
  int get lullabyMin => _i('lullabyMin', 20);
  set lullabyMin(int v) => _set('lullabyMin', v);
  double get lullabyVolume => _d('lullabyVol', 0.5);
  set lullabyVolume(double v) => _set('lullabyVol', v);

  // --- Tagi ---
  List<String> get tags => _p.getStringList('tags') ?? defaultTags;
  set tags(List<String> v) => _set('tags', v);
  List<String> get tonightTags => _p.getStringList('tonightTags') ?? const [];
  set tonightTags(List<String> v) => _set('tonightTags', v);
  String get tonightLight => _s('tonightLight', '');
  set tonightLight(String v) => _set('tonightLight', v);
}
