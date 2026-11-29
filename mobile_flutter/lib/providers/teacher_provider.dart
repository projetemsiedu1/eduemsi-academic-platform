import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/examen_model.dart';
import '../models/pfe_model.dart';
import '../models/seance_model.dart';
import '../models/student_profile_model.dart';

class TeacherProvider extends ChangeNotifier {
  TeacherProfileModel? _profile;
  List<SeanceModel> _seances = [];
  List<ExamenModel> _supervisions = [];
  List<PfeModel> _mesJurys = [];
  List<ExamenAffectationModel> _currentRoomPlaces = [];
  bool _isLoading = false;
  bool _isLoadingPlaces = false;
  bool _isOffline = false;
  String? _errorMessage;

  TeacherProfileModel? get profile => _profile;
  List<SeanceModel> get seances => _seances;
  List<ExamenModel> get supervisions => _supervisions;
  List<PfeModel> get mesJurys => _mesJurys;
  List<ExamenAffectationModel> get currentRoomPlaces => _currentRoomPlaces;
  bool get isLoading => _isLoading;
  bool get isLoadingPlaces => _isLoadingPlaces;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  List<SeanceModel> getSeancesByDay(String jour) {
    return _seances.where((s) => s.jour.toUpperCase() == jour.toUpperCase()).toList();
  }

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    bool usedCache = false;
    int failures = 0;

    Future<void> run<T>(Future<ApiResult<T>> future, void Function(T) assign) async {
      try {
        final result = await future;
        assign(result.data);
        if (result.fromCache) usedCache = true;
      } catch (e) {
        failures++;
        debugPrint('Erreur chargement enseignant: $e');
      }
    }

    await Future.wait([
      run(ApiClient.getTeacherProfile(), (v) => _profile = v),
      run(ApiClient.getEmploiDuTempsEnseignant(), (v) => _seances = v),
      run(ApiClient.getSurveillancesEnseignant(), (v) => _supervisions = v),
      run(ApiClient.getMesJurys(), (v) => _mesJurys = v),
    ]);

    _isOffline = usedCache;
    if (failures == 4 && !usedCache) {
      _errorMessage = 'Impossible de charger les données de l\'enseignant.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRoomPlaces(int examenId) async {
    _isLoadingPlaces = true;
    notifyListeners();

    try {
      final res = await ApiClient.getPlacesExamen(examenId);
      _currentRoomPlaces = res.data;
      _isOffline = res.fromCache;
    } catch (e) {
      debugPrint('Erreur loadRoomPlaces: $e');
    } finally {
      _isLoadingPlaces = false;
      notifyListeners();
    }
  }

  Future<bool> updateStudentPresence(int affectationId, String statut) async {
    final success = await ApiClient.updatePresenceEtudiant(affectationId, statut);
    if (success) {
      final index = _currentRoomPlaces.indexWhere((p) => p.id == affectationId);
      if (index != -1) {
        _currentRoomPlaces[index].statutPresence = statut;
        notifyListeners();
      }
    }
    return success;
  }

  Future<void> evaluerJuryPfe({
    required int pfeId,
    required double noteTechnique,
    required double noteRapport,
    required double noteDemo,
    required double noteReponses,
    String? commentaire,
  }) async {
    await ApiClient.evaluerPfe(
      pfeId: pfeId,
      noteTechnique: noteTechnique,
      noteRapport: noteRapport,
      noteDemo: noteDemo,
      noteReponses: noteReponses,
      commentaire: commentaire,
    );
    final res = await ApiClient.getMesJurys();
    _mesJurys = res.data;
    notifyListeners();
  }

  Future<void> verrouillerPv(int pfeId) async {
    await ApiClient.verrouillerPvPfe(pfeId);
    final res = await ApiClient.getMesJurys();
    _mesJurys = res.data;
    notifyListeners();
  }
}
