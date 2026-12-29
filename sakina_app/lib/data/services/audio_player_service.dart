import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_constants.dart';

/// مشغل الصوت الدائم للتلاوات مع التحكم بالسرعة وتجهيز التخزين المؤقت دون إنترنت.
class AudioPlayerService extends ChangeNotifier {
  AudioPlayerService() {
    _player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      notifyListeners();
    });
  }

  final AudioPlayer _player = AudioPlayer();

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  int _currentSurah = 1;
  int get currentSurah => _currentSurah;

  int _currentAyah = 1;
  int get currentAyah => _currentAyah;

  String _reciterId = AppConstants.reciters.first['id']!;
  String get reciterId => _reciterId;

  double _speed = 1.0;
  double get speed => _speed;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  Map<String, String> get currentReciter => AppConstants.reciters.firstWhere(
        (r) => r['id'] == _reciterId,
        orElse: () => AppConstants.reciters.first,
      );

  /// يبني رابط EveryAyah القياسي لآية محددة (يُنصح بمراجعة شروط المصدر قبل النشر — التقرير ص20).
  String _buildAyahUrl(String folder, int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/$s$a.mp3';
  }

  Future<File> _localCacheFile(String reciterId, int surah, int ayah) async {
    final dir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory(p.join(dir.path, 'audio_cache', reciterId));
    if (!await cacheDir.exists()) await cacheDir.create(recursive: true);
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return File(p.join(cacheDir.path, '$s$a.mp3'));
  }

  Future<int> countDownloadedFiles(String reciterId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory(p.join(dir.path, 'audio_cache', reciterId));
      if (!await cacheDir.exists()) return 0;
      return cacheDir.listSync().whereType<File>().length;
    } catch (_) {
      return 0;
    }
  }

  void setReciter(String id) {
    _reciterId = id;
    notifyListeners();
  }

  Future<void> setSpeed(double newSpeed) async {
    _speed = newSpeed;
    try {
      await _player.setSpeed(newSpeed);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> cycleSpeed() async {
    const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
    final idx = speeds.indexOf(_speed);
    final next = speeds[(idx + 1) % speeds.length];
    await setSpeed(next);
  }

  Future<void> playAyah(int surah, int ayah) async {
    _currentSurah = surah;
    _currentAyah = ayah;
    _statusMessage = null;
    notifyListeners();

    try {
      final localFile = await _localCacheFile(_reciterId, surah, ayah);
      if (await localFile.exists()) {
        await _player.setFilePath(localFile.path);
      } else {
        final folder = currentReciter['folder']!;
        await _player.setUrl(_buildAyahUrl(folder, surah, ayah));
      }
      await _player.setSpeed(_speed);
      await _player.play();
    } catch (_) {
      _statusMessage = 'تحقق من اتصال الإنترنت أو من توفر الملف المحلي للتلاوة.';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await playAyah(_currentSurah, _currentAyah);
    }
  }

  Future<void> nextAyah() => playAyah(_currentSurah, _currentAyah + 1);

  Future<void> previousAyah() {
    final prev = (_currentAyah - 1).clamp(1, 300);
    return playAyah(_currentSurah, prev);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
