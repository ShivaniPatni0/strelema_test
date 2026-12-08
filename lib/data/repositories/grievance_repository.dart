import 'package:hive/hive.dart';
import '../models/grievance_model.dart';
import '../services/api_service.dart';

class GrievanceRepository {
  final Box _box;
  final ApiService _api;

  GrievanceRepository(this._box, this._api);

  Future<void> save(Grievance g) => _box.put(g.id, g.toMap());

  List<Grievance> getAll() {
    final list = _box.values
        .map((e) => Grievance.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Grievance> getPending() => getAll().where((g) => !g.synced).toList();

  /// Uploads one entry; marks it synced only after the server accepted it.
  Future<void> syncOne(Grievance g) async {
    await _api.postGrievance(g.toMap());
    await _box.put(g.id, g.copyWith(synced: true).toMap());
  }
}
