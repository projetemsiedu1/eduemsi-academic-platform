import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/student_provider.dart';
import 'providers/teacher_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/student/student_main_screen.dart';
import 'screens/teacher/teacher_main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EmsiUnivoraApp());
}

class EmsiUnivoraApp extends StatelessWidget {
  final bool checkSessionOnStartup;

  const EmsiUnivoraApp({super.key, this.checkSessionOnStartup = true});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => TeacherProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppConstants.primaryGreen,
            primary: AppConstants.primaryGreen,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: AppConstants.slateLight,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppConstants.slateDark,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: AppConstants.primarySoft,
            surfaceTintColor: Colors.transparent,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppConstants.primaryGreen);
              }
              return const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppConstants.slateMuted);
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: AppConstants.primaryGreen);
              }
              return const IconThemeData(color: AppConstants.slateMuted);
            }),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        home: checkSessionOnStartup ? const _SessionGateScreen() : const LoginScreen(),
      ),
    );
  }
}

class _SessionGateScreen extends StatefulWidget {
  const _SessionGateScreen();

  @override
  State<_SessionGateScreen> createState() => _SessionGateScreenState();
}

class _SessionGateScreenState extends State<_SessionGateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).tryRestoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    if (auth.isRestoring) {
      return const Scaffold(
        backgroundColor: AppConstants.slateLight,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppConstants.primaryGreen,
                child: Icon(Icons.school_rounded, size: 36, color: Colors.white),
              ),
              SizedBox(height: 16),
              Text(
                AppConstants.appName,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppConstants.slateDark),
              ),
              SizedBox(height: 12),
              CircularProgressIndicator(color: AppConstants.primaryGreen),
            ],
          ),
        ),
      );
    }

    if (auth.isAuthenticated) {
      return auth.isTeacher ? const TeacherMainScreen() : const StudentMainScreen();
    }
    return const LoginScreen();
  }
}
