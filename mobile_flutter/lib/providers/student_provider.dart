import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/convocation_model.dart';
import '../models/pfe_model.dart';
import '../models/seance_model.dart';
import '../models/student_profile_model.dart';

class StudentProvider extends ChangeNotifier {
  StudentProfileModel? _profile;
  List<SeanceModel> _seances = [];
  List<ConvocationModel> _convocations = [];
  AbsenceBilanData _absenceBilan = const AbsenceBilanData();
  List<NotificationModel> _notifications = [];
  PfeModel? _monPfe;
  List<SujetCatalogueModel> _sujetsCatalogue = [];
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;

  StudentProfileModel? get profile => _profile;
  List<SeanceModel> get seances => _seances;
  List<ConvocationModel> get convocations => _convocations;
  AbsenceBilanData get absenceBilan => _absenceBilan;
  List<AbsenceModel> get absences => _absenceBilan.syntheseModules;
  List<AbsenceItemModel> get historiqueAbsences => _absenceBilan.historiqueAbsences;
  List<NotificationModel> get notifications => _notifications;
  PfeModel? get monPfe => _monPfe;
  List<SujetCatalogueModel> get sujetsCatalogue => _sujetsCatalogue;
  int get unreadNotificationsCount => _notifications.where((n) => !n.lu).length;
  bool get isLoading => _isLoading;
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
        debugPrint('Erreur chargement étudiant: $e');
      }
    }

    await Future.wait([
      run(ApiClient.getStudentProfile(), (v) => _profile = v),
      run(ApiClient.getEmploiDuTempsEtudiant(), (v) => _seances = v),
      run(ApiClient.getConvocationsEtudiant(), (v) => _convocations = v),
      run(ApiClient.getAbsenceBilan(), (v) => _absenceBilan = v),
      run(ApiClient.getNotifications(), (v) => _notifications = v),
      run(ApiClient.getMonPfe(), (v) => _monPfe = v),
      run(ApiClient.getSujetsPfeCatalogue(), (v) => _sujetsCatalogue = v),
    ]);

    _isOffline = usedCache;
    if (failures == 7 && !usedCache) {
      _errorMessage = 'Impossible de charger votre espace étudiant pour le moment.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> markNotificationAsRead(int id) async {
    final success = await ApiClient.marquerNotificationLue(id);
    if (success) {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1 && !_notifications[index].lu) {
        _notifications[index].lu = true;
        notifyListeners();
      }
    }
    return success;
  }

  Future<int> markAllNotificationsAsRead() async {
    final unread = _notifications.where((n) => !n.lu).toList();
    if (unread.isEmpty) return 0;
    int updated = 0;
    for (final notif in unread) {
      if (await ApiClient.marquerNotificationLue(notif.id)) {
        notif.lu = true;
        updated++;
      }
    }
    if (updated > 0) notifyListeners();
    return updated;
  }

  Future<void> soumettreJustification(int absenceId, String motif) async {
    await ApiClient.justifierAbsenceEtudiant(absenceId, motif);
    final refreshed = await ApiClient.getAbsenceBilan();
    _absenceBilan = refreshed.data;
    notifyListeners();
  }

  Future<void> choisirSujetCatalogue(int sujetId) async {
    _monPfe = await ApiClient.choisirSujetCatalogue(sujetId);
    notifyListeners();
  }

  Future<void> soumettreSujetStage({
    required String titre,
    required String entrepriseAccueil,
    required String resume,
    String? technologiesCles,
  }) async {
    _monPfe = await ApiClient.soumettreSujetStage(
      titre: titre,
      entrepriseAccueil: entrepriseAccueil,
      resume: resume,
      technologiesCles: technologiesCles,
    );
    notifyListeners();
  }
}
