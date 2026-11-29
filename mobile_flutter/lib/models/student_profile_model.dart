class StudentProfileModel {
  final int id;
  final String matricule;
  final String nom;
  final String prenom;
  final String email;
  final String? codeGroupe;
  final String? nomFiliere;
  final String? nomCampus;
  final double totalHeuresSemestre;
  final double cumulHeuresAbsence;
  final double tauxAbsence;
  final bool estRadieExamen;

  const StudentProfileModel({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.email,
    this.codeGroupe,
    this.nomFiliere,
    this.nomCampus,
    this.totalHeuresSemestre = 90.0,
    this.cumulHeuresAbsence = 0.0,
    this.tauxAbsence = 0.0,
    this.estRadieExamen = false,
  });

  String get fullName => '$prenom $nom'.trim();

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    return StudentProfileModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      matricule: (json['matricule'] ?? '').toString(),
      nom: (json['nom'] ?? '').toString(),
      prenom: (json['prenom'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      codeGroupe: json['codeGroupe']?.toString(),
      nomFiliere: json['nomFiliere']?.toString(),
      nomCampus: json['nomCampus']?.toString(),
      totalHeuresSemestre: (json['totalHeuresModuleSemestre'] as num?)?.toDouble() ?? 90.0,
      cumulHeuresAbsence: (json['cumulHeuresAbsence'] as num?)?.toDouble() ?? 0.0,
      tauxAbsence: (json['tauxAbsence'] as num?)?.toDouble() ?? 0.0,
      estRadieExamen: json['estRadieExamen'] == true,
    );
  }
}

class AbsenceItemModel {
  final int id;
  final String moduleNom;
  final String dateSeance;
  final String statut;
  final double heuresAbsence;
  final String? motifJustification;
  final bool valideParScolarite;

  const AbsenceItemModel({
    required this.id,
    required this.moduleNom,
    required this.dateSeance,
    required this.statut,
    required this.heuresAbsence,
    this.motifJustification,
    this.valideParScolarite = false,
  });

  bool get isJustifiee => statut == 'ABSENT_JUSTIFIE' || valideParScolarite;
  bool get isEnAttente => !isJustifiee && (motifJustification != null && motifJustification!.trim().isNotEmpty);

  factory AbsenceItemModel.fromJson(Map<String, dynamic> json) {
    return AbsenceItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      moduleNom: (json['moduleNom'] ?? 'Module académique').toString(),
      dateSeance: (json['dateSeance'] ?? '').toString(),
      statut: (json['statut'] ?? 'ABSENT_NON_JUSTIFIE').toString(),
      heuresAbsence: (json['heuresAbsence'] as num?)?.toDouble() ?? 1.5,
      motifJustification: json['motifJustification']?.toString(),
      valideParScolarite: json['valideParScolarite'] == true,
    );
  }
}

class NotificationModel {
  final int id;
  final String titre;
  final String message;
  final String typeNotification;
  bool lu;
  final String? dateEnvoi;
  final String? lienAction;

  NotificationModel({
    required this.id,
    required this.titre,
    required this.message,
    required this.typeNotification,
    this.lu = false,
    this.dateEnvoi,
    this.lienAction,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      titre: (json['titre'] ?? 'Notification Scolarité').toString(),
      message: (json['message'] ?? '').toString(),
      typeNotification: (json['typeNotification'] ?? 'SCOLARITE').toString(),
      lu: json['lu'] == true,
      dateEnvoi: json['dateEnvoi']?.toString(),
      lienAction: json['lienAction']?.toString(),
    );
  }
}

class TeacherProfileModel {
  final int id;
  final String matricule;
  final String nom;
  final String prenom;
  final String email;
  final String? specialite;
  final String? grade;
  final String typeContrat;
  final int heuresContractuellesSemaine;
  final int heuresPlanifiees;

  const TeacherProfileModel({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.email,
    this.specialite,
    this.grade,
    this.typeContrat = 'PERMANENT',
    this.heuresContractuellesSemaine = 18,
    this.heuresPlanifiees = 0,
  });

  String get fullName => '$prenom $nom'.trim();

  factory TeacherProfileModel.fromJson(Map<String, dynamic> json) {
    return TeacherProfileModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      matricule: (json['matricule'] ?? '').toString(),
      nom: (json['nom'] ?? '').toString(),
      prenom: (json['prenom'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      specialite: json['specialite']?.toString(),
      grade: json['grade']?.toString(),
      typeContrat: (json['typeContrat'] ?? 'PERMANENT').toString(),
      heuresContractuellesSemaine: (json['heuresContractuellesSemaine'] as num?)?.toInt() ?? 18,
      heuresPlanifiees: (json['heuresPlanifiees'] as num?)?.toInt() ?? 0,
    );
  }
}

class SujetCatalogueModel {
  final int id;
  final String titre;
  final String description;
  final String? technologies;
  final String? enseignantNomComplet;
  final String? enseignantGrade;
  final String? filiereCode;
  final int placesMax;
  final int placesOccupees;
  final bool estDisponible;

  const SujetCatalogueModel({
    required this.id,
    required this.titre,
    required this.description,
    this.technologies,
    this.enseignantNomComplet,
    this.enseignantGrade,
    this.filiereCode,
    this.placesMax = 1,
    this.placesOccupees = 0,
    this.estDisponible = true,
  });

  factory SujetCatalogueModel.fromJson(Map<String, dynamic> json) {
    return SujetCatalogueModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      titre: (json['titre'] ?? 'Sujet PFE').toString(),
      description: (json['description'] ?? '').toString(),
      technologies: json['technologies']?.toString(),
      enseignantNomComplet: json['enseignantNomComplet']?.toString(),
      enseignantGrade: json['enseignantGrade']?.toString(),
      filiereCode: json['filiereCode']?.toString(),
      placesMax: (json['placesMax'] as num?)?.toInt() ?? 1,
      placesOccupees: (json['placesOccupees'] as num?)?.toInt() ?? 0,
      estDisponible: json['estDisponible'] != false,
    );
  }
}
