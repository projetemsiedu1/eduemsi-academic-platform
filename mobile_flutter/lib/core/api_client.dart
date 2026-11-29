import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/convocation_model.dart';
import '../models/examen_model.dart';
import '../models/pfe_model.dart';
import '../models/seance_model.dart';
import '../models/student_profile_model.dart';
import '../models/user_model.dart';
import 'constants.dart';

class ApiResult<T> {
  final T data;
  final bool fromCache;

  const ApiResult({required this.data, this.fromCache = false});
}

class AbsenceBilanData {
  final StudentProfileModel? summaryProfile;
  final double cumulHeuresAbsence;
  final double totalHeuresSemestre;
  final double pourcentageAbsence;
  final bool estRadieExamen;
  final List<AbsenceModel> syntheseModules;
  final List<AbsenceItemModel> historiqueAbsences;

  const AbsenceBilanData({
    this.summaryProfile,
    this.cumulHeuresAbsence = 0.0,
    this.totalHeuresSemestre = 90.0,
    this.pourcentageAbsence = 0.0,
    this.estRadieExamen = false,
    this.syntheseModules = const [],
    this.historiqueAbsences = const [],
  });
}

class ApiClient {
  static String? _token;
  static String? _usernameScope;

  static void setToken(String? token, {String? username}) {
    _token = token;
    if (username != null) {
      _usernameScope = username;
    }
  }

  static String? get token => _token;

  static Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  static String _cacheKey(String key) => 'cache_${_usernameScope ?? 'anon'}_$key';

  static Future<void> _writeCache(String key, String rawJson) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey(key), rawJson);
    } catch (e) {
      debugPrint('Erreur écriture cache $key: $e');
    }
  }

  static Future<String?> _readCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_cacheKey(key));
    } catch (_) {
      return null;
    }
  }

  static String _extractError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
      if (decoded is Map && decoded['error'] != null) {
        return decoded['error'].toString();
      }
    } catch (_) {}
    return '$fallback (HTTP ${response.statusCode})';
  }

  static Future<ApiResult<dynamic>> _getWithCache(
    String endpoint,
    String cacheKey, {
    bool allowEmpty204 = false,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    try {
      final response = await http.get(url, headers: _headers()).timeout(const Duration(seconds: 7));
      if (allowEmpty204 && response.statusCode == 204) {
        await _writeCache(cacheKey, '');
        return const ApiResult(data: null);
      }
      if (response.statusCode == 200) {
        final raw = utf8.decode(response.bodyBytes);
        await _writeCache(cacheKey, raw);
        if (raw.trim().isEmpty) {
          return const ApiResult(data: null);
        }
        return ApiResult(data: jsonDecode(raw));
      }
      throw Exception(_extractError(response, 'Erreur lors du chargement'));
    } catch (e) {
      debugPrint('GET $endpoint error: $e');
      final cached = await _readCache(cacheKey);
      if (cached != null) {
        if (cached.trim().isEmpty && allowEmpty204) {
          return const ApiResult(data: null, fromCache: true);
        }
        if (cached.trim().isNotEmpty) {
          return ApiResult(data: jsonDecode(cached), fromCache: true);
        }
      }
      rethrow;
    }
  }

  static Future<dynamic> _sendJson(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final encoded = body != null ? jsonEncode(body) : null;
    late final http.Response response;
    try {
      if (method == 'POST') {
        response = await http.post(url, headers: _headers(), body: encoded).timeout(const Duration(seconds: 8));
      } else if (method == 'PUT') {
        response = await http.put(url, headers: _headers(), body: encoded).timeout(const Duration(seconds: 8));
      } else if (method == 'PATCH') {
        response = await http.patch(url, headers: _headers(), body: encoded).timeout(const Duration(seconds: 8));
      } else {
        throw UnsupportedError('Méthode HTTP non supportée : $method');
      }
    } catch (e) {
      throw Exception('Connexion serveur impossible : $e');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final raw = utf8.decode(response.bodyBytes);
      return raw.trim().isEmpty ? null : jsonDecode(raw);
    }
    throw Exception(_extractError(response, 'Opération refusée'));
  }

  // ---------------------------------------------------------------------------
  // AUTHENTIFICATION & SESSION PERSISTANTE
  // ---------------------------------------------------------------------------
  static Future<UserModel> login(String usernameOrEmail, String password) async {
    final url = Uri.parse('${AppConstants.baseUrl}/auth/login');
    final http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': usernameOrEmail.trim(), 'password': password}),
          )
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('API login network error: $e');
      throw Exception('Impossible de joindre le serveur académique.');
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final token = data['accessToken'] ?? data['token'];
      if (token == null || token.toString().isEmpty) {
        throw Exception('Réponse d\'authentification invalide.');
      }
      final user = UserModel.fromJson(data, token: token.toString());
      setToken(token.toString(), username: user.username);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', _token!);
      await prefs.setString('user_data', jsonEncode(user.toJson()));
      return user;
    }

    throw Exception(_extractError(response, 'Identifiants invalides'));
  }

  static Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('jwt_token');
    final savedUserJson = prefs.getString('user_data');
    if (savedToken == null || savedToken.isEmpty || savedUserJson == null) {
      return null;
    }

    _token = savedToken;
    try {
      final cachedUser = UserModel.fromJson(jsonDecode(savedUserJson) as Map<String, dynamic>, token: savedToken);
      _usernameScope = cachedUser.username;

      // Vérifier la validité du jeton auprès de /auth/me (tolérant au mode hors-ligne)
      final url = Uri.parse('${AppConstants.baseUrl}/auth/me');
      try {
        final response = await http.get(url, headers: _headers()).timeout(const Duration(seconds: 5));
        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
          final fresh = UserModel.fromJson(data, token: savedToken);
          await prefs.setString('user_data', jsonEncode(fresh.toJson()));
          return fresh;
        }
        if (response.statusCode == 401 || response.statusCode == 403) {
          await logout();
          return null;
        }
      } catch (_) {
        // Hors-ligne : on restaure la session connue pour permettre la lecture du cache
        return cachedUser;
      }
      return cachedUser;
    } catch (_) {
      await logout();
      return null;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = 'cache_${_usernameScope ?? 'anon'}_';
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith(prefix)) {
        await prefs.remove(key);
      }
    }
    _token = null;
    _usernameScope = null;
    await prefs.remove('jwt_token');
    await prefs.remove('user_data');
  }

  // ---------------------------------------------------------------------------
  // ESPACE ÉTUDIANT
  // ---------------------------------------------------------------------------
  static Future<ApiResult<StudentProfileModel?>> getStudentProfile() async {
    final res = await _getWithCache('/etudiants/me', 'student_profile');
    if (res.data is Map<String, dynamic>) {
      return ApiResult(data: StudentProfileModel.fromJson(res.data as Map<String, dynamic>), fromCache: res.fromCache);
    }
    return ApiResult(data: null, fromCache: res.fromCache);
  }

  static Future<ApiResult<List<ConvocationModel>>> getConvocationsEtudiant() async {
    final res = await _getWithCache('/examens/convocations/me', 'student_convocations');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => ConvocationModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<ApiResult<List<SeanceModel>>> getEmploiDuTempsEtudiant() async {
    final res = await _getWithCache('/etudiants/me/emploi', 'student_emploi');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => SeanceModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<ApiResult<AbsenceBilanData>> getAbsenceBilan() async {
    final res = await _getWithCache('/absences/me', 'student_absences');
    if (res.data is! Map<String, dynamic>) {
      return ApiResult(data: const AbsenceBilanData(), fromCache: res.fromCache);
    }
    final data = res.data as Map<String, dynamic>;
    final List synthese = data['syntheseModules'] as List? ?? [];
    final List historique = data['historiqueAbsences'] as List? ?? [];

    final modules = synthese.map((item) {
      final map = item as Map<String, dynamic>;
      return AbsenceModel(
        moduleCode: (map['moduleCode'] ?? 'MOD').toString(),
        moduleNom: (map['moduleNom'] ?? 'Module').toString(),
        totalHeuresModule: (map['totalHeures'] as num?)?.toDouble() ?? 40.0,
        heuresAbsence: (map['heuresAbsence'] as num?)?.toDouble() ?? 0.0,
        nombreAbsences: (map['absencesNonJustifiees'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    final items = historique.map((item) => AbsenceItemModel.fromJson(item as Map<String, dynamic>)).toList();

    return ApiResult(
      data: AbsenceBilanData(
        cumulHeuresAbsence: (data['cumulHeuresAbsence'] as num?)?.toDouble() ?? 0.0,
        totalHeuresSemestre: (data['totalHeuresModuleSemestre'] as num?)?.toDouble() ?? 90.0,
        pourcentageAbsence: (data['pourcentageAbsence'] as num?)?.toDouble() ?? 0.0,
        estRadieExamen: data['estRadieExamen'] == true,
        syntheseModules: modules,
        historiqueAbsences: items,
      ),
      fromCache: res.fromCache,
    );
  }

  static Future<void> justifierAbsenceEtudiant(int absenceId, String motif) async {
    await _sendJson('POST', '/absences/$absenceId/justifier-etudiant', body: {'motif': motif.trim()});
  }

  static Future<ApiResult<List<NotificationModel>>> getNotifications() async {
    final res = await _getWithCache('/notifications/me', 'notifications');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => NotificationModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<bool> marquerNotificationLue(int id) async {
    try {
      await _sendJson('PATCH', '/notifications/$id/lire', body: {});
      return true;
    } catch (e) {
      debugPrint('Erreur marquerNotificationLue: $e');
      return false;
    }
  }

  static Future<ApiResult<PfeModel?>> getMonPfe() async {
    final res = await _getWithCache('/pfe/me', 'student_pfe', allowEmpty204: true);
    if (res.data is Map<String, dynamic> && (res.data as Map<String, dynamic>)['id'] != null) {
      return ApiResult(data: PfeModel.fromJson(res.data as Map<String, dynamic>), fromCache: res.fromCache);
    }
    return ApiResult(data: null, fromCache: res.fromCache);
  }

  static Future<ApiResult<List<SujetCatalogueModel>>> getSujetsPfeCatalogue() async {
    final res = await _getWithCache('/pfe/sujets', 'pfe_catalogue');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => SujetCatalogueModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<PfeModel> choisirSujetCatalogue(int sujetId) async {
    final res = await _sendJson('POST', '/pfe/sujets/$sujetId/choisir', body: {});
    return PfeModel.fromJson(res as Map<String, dynamic>);
  }

  static Future<PfeModel> soumettreSujetStage({
    required String titre,
    required String entrepriseAccueil,
    required String resume,
    String? technologiesCles,
  }) async {
    final res = await _sendJson('POST', '/pfe/me', body: {
      'titre': titre.trim(),
      'entrepriseAccueil': entrepriseAccueil.trim(),
      'resume': resume.trim(),
      if (technologiesCles != null && technologiesCles.trim().isNotEmpty) 'technologiesCles': technologiesCles.trim(),
    });
    return PfeModel.fromJson(res as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // ESPACE ENSEIGNANT : PROFIL, COURS, SURVEILLANCES & JURYS PFE
  // ---------------------------------------------------------------------------
  static Future<ApiResult<TeacherProfileModel?>> getTeacherProfile() async {
    final res = await _getWithCache('/enseignants/me', 'teacher_profile');
    if (res.data is Map<String, dynamic>) {
      return ApiResult(data: TeacherProfileModel.fromJson(res.data as Map<String, dynamic>), fromCache: res.fromCache);
    }
    return ApiResult(data: null, fromCache: res.fromCache);
  }

  static Future<ApiResult<List<ExamenModel>>> getSurveillancesEnseignant() async {
    final res = await _getWithCache('/examens/surveillances/me', 'teacher_surveillances');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => ExamenModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<ApiResult<List<ExamenAffectationModel>>> getPlacesExamen(int examenId) async {
    final res = await _getWithCache('/examens/$examenId/places', 'exam_places_$examenId');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => ExamenAffectationModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<bool> updatePresenceEtudiant(int affectationId, String statut) async {
    try {
      await _sendJson('PUT', '/examens/affectations/$affectationId/presence?statut=${Uri.encodeComponent(statut)}');
      return true;
    } catch (e) {
      debugPrint('Erreur updatePresenceEtudiant: $e');
      return false;
    }
  }

  static Future<ApiResult<List<SeanceModel>>> getEmploiDuTempsEnseignant() async {
    final res = await _getWithCache('/enseignants/me/emploi', 'teacher_emploi');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => SeanceModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<ApiResult<List<PfeModel>>> getMesJurys() async {
    final res = await _getWithCache('/pfe/jurys/me', 'teacher_jurys');
    final List list = (res.data as List?) ?? [];
    return ApiResult(
      data: list.map((item) => PfeModel.fromJson(item as Map<String, dynamic>)).toList(),
      fromCache: res.fromCache,
    );
  }

  static Future<void> evaluerPfe({
    required int pfeId,
    required double noteTechnique,
    required double noteRapport,
    required double noteDemo,
    required double noteReponses,
    String? commentaire,
  }) async {
    await _sendJson('PUT', '/pfe/$pfeId/evaluations/me', body: {
      'noteTechnique': noteTechnique,
      'noteRapport': noteRapport,
      'noteDemo': noteDemo,
      'noteReponses': noteReponses,
      if (commentaire != null && commentaire.trim().isNotEmpty) 'commentaire': commentaire.trim(),
    });
  }

  static Future<void> verrouillerPvPfe(int pfeId) async {
    await _sendJson('POST', '/pfe/$pfeId/pv/verrouiller', body: {});
  }
}
