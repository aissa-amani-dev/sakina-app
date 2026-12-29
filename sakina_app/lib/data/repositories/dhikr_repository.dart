import 'package:sqflite/sqflite.dart';
import '../../domain/models/dhikr_models.dart';
import '../services/adhkar_asset_service.dart';
import '../services/database_service.dart';

class DhikrRepository {
  DhikrRepository({
    DatabaseService? dbService,
    AdhkarAssetService? assetService,
  })  : _dbService = dbService ?? DatabaseService.instance,
        _assetService = assetService ?? AdhkarAssetService();

  final DatabaseService _dbService;
  final AdhkarAssetService _assetService;

  Future<AdhkarBundle> loadAdhkar() => _assetService.load();

  Future<List<TasbihCounter>> getTasbihCounters() async {
    final db = await _dbService.database;
    final rows = await db.query('tasbih');
    return rows
        .map(
          (r) => TasbihCounter(
            dhikr: r['dhikr'] as String,
            count: r['count'] as int,
            target: r['target'] as int,
            totalCompleted: r['total_completed'] as int? ?? 0,
          ),
        )
        .toList();
  }

  Future<void> saveTasbih(TasbihCounter counter) async {
    final db = await _dbService.database;
    await db.insert(
      'tasbih',
      {
        'dhikr': counter.dhikr,
        'count': counter.count,
        'target': counter.target,
        'total_completed': counter.totalCompleted,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
