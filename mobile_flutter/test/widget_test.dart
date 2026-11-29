import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_flutter/main.dart';
import 'package:mobile_flutter/models/seance_model.dart';
import 'package:mobile_flutter/models/student_profile_model.dart';
import 'package:mobile_flutter/providers/auth_provider.dart';
import 'package:mobile_flutter/providers/student_provider.dart';
import 'package:mobile_flutter/providers/teacher_provider.dart';
import 'package:mobile_flutter/screens/student/student_absences_tab.dart';
import 'package:mobile_flutter/screens/student/student_notifications_tab.dart';
import 'package:mobile_flutter/widgets/mobile_components.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('EmsiUnivoraApp renders LoginScreen cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const EmsiUnivoraApp(checkSessionOnStartup: false));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('EMSI Univora'), findsOneWidget);
    expect(find.text('Accéder à mon espace'), findsOneWidget);
    expect(find.text('Étudiant'), findsOneWidget);
    expect(find.text('Enseignant'), findsOneWidget);
  });

  test('AuthProvider.tryRestoreSession stays unauthenticated without stored JWT', () async {
    final auth = AuthProvider();
    await auth.tryRestoreSession();

    expect(auth.isRestoring, isFalse);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.currentUser, isNull);
  });

  test('AbsenceModel handles decimal hours and EMSI 20% threshold accurately', () {
    final radie = AbsenceModel(
      moduleCode: 'IIR501',
      moduleNom: 'Architecture JEE',
      totalHeuresModule: 7.5,
      heuresAbsence: 1.5,
      nombreAbsences: 1,
    );
    expect(radie.tauxAbsence, closeTo(20.0, 0.01));
    expect(radie.estEliminatoire, isTrue);

    final warning = AbsenceModel(
      moduleCode: 'IIR502',
      moduleNom: 'Cloud & DevOps',
      totalHeuresModule: 40.0,
      heuresAbsence: 6.0,
      nombreAbsences: 4,
    );
    expect(warning.tauxAbsence, closeTo(15.0, 0.01));
    expect(warning.estAvertissement, isTrue);
    expect(warning.estEliminatoire, isFalse);
  });

  test('Profile and Notification models parse backend DTO fields cleanly', () {
    final student = StudentProfileModel.fromJson({
      'id': 4,
      'matricule': 'EMSI-2026-004',
      'nom': 'Benjelloun',
      'prenom': 'Anas',
      'email': 'anas.benjelloun@emsi.ma',
      'codeGroupe': '5IIR-G1',
      'nomFiliere': 'Ingénierie Informatique & Réseaux',
      'nomCampus': 'Campus Les Orangers',
      'tauxAbsence': 12.5,
      'estRadieExamen': false,
    });
    expect(student.fullName, 'Anas Benjelloun');
    expect(student.codeGroupe, '5IIR-G1');

    final teacher = TeacherProfileModel.fromJson({
      'id': 1,
      'matricule': 'ENS-01',
      'nom': 'Alami',
      'prenom': 'Karim',
      'email': 'karim.alami@emsi-edu.ma',
      'grade': 'Docteur',
      'specialite': 'IA & Cloud',
      'typeContrat': 'VACATAIRE',
      'heuresContractuellesSemaine': 12,
      'heuresPlanifiees': 9,
    });
    expect(teacher.heuresPlanifiees, 9);
    expect(teacher.typeContrat, 'VACATAIRE');
  });

  testWidgets('SessionCard and StudentNotificationsTab render structured data', (WidgetTester tester) async {
    final seance = SeanceModel(
      id: 1,
      jour: 'LUNDI',
      heureDebut: '08:30',
      heureFin: '10:00',
      moduleIntitule: 'Architecture Spring Boot',
      moduleCode: 'IIR501',
      salleCode: 'LAB-102',
      enseignantNom: 'Dr. Alami',
      groupeCode: '5IIR-G1',
      typeSeance: 'TP',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              SessionCard(seance: seance),
              SessionCard(seance: seance, showGroupInsteadOfTeacher: true),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Architecture Spring Boot'), findsNWidgets(2));
    expect(find.text('Dr. Alami'), findsOneWidget);
    expect(find.text('5IIR-G1'), findsOneWidget);
  });

  testWidgets('StudentNotificationsTab and StudentAbsencesTab render empty/header states cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => StudentProvider()),
          ChangeNotifierProvider(create: (_) => TeacherProvider()),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Expanded(child: StudentNotificationsTab()),
                Expanded(child: StudentAbsencesTab()),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Toutes (0)'), findsOneWidget);
    expect(find.text('Règle d\'Assiduité EMSI (Seuil 20%)'), findsOneWidget);
    expect(find.text('Assiduité exemplaire (0 absence)'), findsOneWidget);
  });
}
