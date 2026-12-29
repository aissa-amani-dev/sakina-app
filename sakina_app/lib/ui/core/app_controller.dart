import 'package:flutter/foundation.dart';
import '../../data/repositories/community_repository.dart';
import '../../data/repositories/dhikr_repository.dart';
import '../../data/repositories/prayer_repository.dart';
import '../../data/repositories/quran_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/tracking_repository.dart';
import '../../data/services/audio_player_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/widget_bridge_service.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/quran_models.dart';

/// حالة التطبيق المركزية وحاوية الحقن (Dependency Container) بنمط خفيف وواضح.
class AppController extends ChangeNotifier {
  AppController({
    SettingsRepository? settingsRepo,
    PrayerRepository? prayerRepo,
    QuranRepository? quranRepo,
    DhikrRepository? dhikrRepo,
    TrackingRepository? trackingRepo,
    ICommunityRepository? communityRepo,
    AudioPlayerService? audioService,
    LocationService? locationService,
    NotificationService? notificationService,
    WidgetBridgeService? widgetBridge,
  })  : settingsRepo = settingsRepo ?? SettingsRepository(),
        prayerRepo = prayerRepo ?? PrayerRepository(),
        quranRepo = quranRepo ?? QuranRepository(),
        dhikrRepo = dhikrRepo ?? DhikrRepository(),
        trackingRepo = trackingRepo ?? TrackingRepository(),
        communityRepo = communityRepo ?? LocalCommunityRepository(),
        audioService = audioService ?? AudioPlayerService(),
        locationService = locationService ?? const LocationService(),
        notificationService = notificationService ?? NotificationService.instance,
        widgetBridge = widgetBridge ?? const WidgetBridgeService();

  final SettingsRepository settingsRepo;
  final PrayerRepository prayerRepo;
  final QuranRepository quranRepo;
  final DhikrRepository dhikrRepo;
  final TrackingRepository trackingRepo;
  final ICommunityRepository communityRepo;
  final AudioPlayerService audioService;
  final LocationService locationService;
  final NotificationService notificationService;
  final WidgetBridgeService widgetBridge;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  List<SurahMeta> _surahs = const [];
  List<SurahMeta> get surahs => _surahs;

  bool _isReady = false;
  bool get isReady => _isReady;

  bool _showMiniPlayer = false;
  bool get showMiniPlayer => _showMiniPlayer;

  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  bool _travelBannerVisible = false;
  bool get travelBannerVisible => _travelBannerVisible;

  Future<void> bootstrap() async {
    _settings = await settingsRepo.load();
    _surahs = await quranRepo.getSurahs();
    audioService.setReciter(_settings.selectedReciterId);
    _isReady = true;
    notifyListeners();

    // جدولة الأذان وتحديث الودجت في الخلفية بعد جاهزية الواجهة
    await _syncWidgetAndNotifications();
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void dismissTravelBanner() {
    _travelBannerVisible = false;
    notifyListeners();
  }

  Future<void> playAyah(int surah, int ayah) async {
    _showMiniPlayer = true;
    notifyListeners();
    await audioService.playAyah(surah, ayah);
  }

  void hideMiniPlayer() {
    _showMiniPlayer = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated, {bool reschedule = true}) async {
    final travelled = locationService.didTravelFar(
      oldLat: _settings.latitude,
      oldLon: _settings.longitude,
      newLat: updated.latitude,
      newLon: updated.longitude,
    );
    _settings = updated;
    if (travelled) _travelBannerVisible = true;
    audioService.setReciter(updated.selectedReciterId);
    await settingsRepo.save(updated);
    notifyListeners();

    if (reschedule) {
      await _syncWidgetAndNotifications();
    }
  }

  Future<void> completeOnboarding(AppSettings initialSettings) async {
    await updateSettings(initialSettings.copyWith(onboardingDone: true));
  }

  Future<void> resetAllData() async {
    await settingsRepo.deleteAllData();
    _settings = const AppSettings();
    _selectedTabIndex = 0;
    _showMiniPlayer = false;
    notifyListeners();
  }

  Future<int> rescheduleNotifications() async {
    return notificationService.scheduleNextDays(
      settings: _settings,
      calculator: prayerRepo.calculator,
    );
  }

  Future<void> _syncWidgetAndNotifications() async {
    try {
      final times = prayerRepo.getTimesForDate(DateTime.now(), _settings);
      final log = await prayerRepo.getPrayerLog(DateTime.now());
      final prayedCount = log.values.where((v) => v).length;
      final payload = widgetBridge.buildWidgetPayload(
        times: times,
        cityName: _settings.cityName,
        prayedCount: prayedCount,
      );
      await widgetBridge.pushUpdate(payload);
    } catch (_) {}

    if (_settings.onboardingDone) {
      try {
        await rescheduleNotifications();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    audioService.dispose();
    super.dispose();
  }
}
