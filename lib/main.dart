import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'presentation/providers/ai_assistant_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/grade_provider.dart';
import 'presentation/providers/homework_provider.dart';
import 'presentation/providers/locale_provider.dart';
import 'presentation/providers/student_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/main_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final localeProvider = LocaleProvider();
  await localeProvider.loadLocale();

  runApp(ParentMonitorApp(localeProvider: localeProvider));
}

class ParentMonitorApp extends StatelessWidget {
  final LocaleProvider localeProvider;

  const ParentMonitorApp({super.key, required this.localeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => GradeProvider()),
        ChangeNotifierProvider(create: (_) => HomeworkProvider()),
        ChangeNotifierProvider(create: (_) => AiAssistantProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) {
          return MaterialApp(
            title: 'ОқуMonitor',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            locale: locale.locale,
            supportedLocales: const [
              Locale('kk'),
              Locale('ru'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: '/splash',
            onGenerateRoute: (settings) {
              Widget page;
              switch (settings.name) {
                case '/splash':
                  page = const SplashScreen();
                case '/login':
                  page = const LoginScreen();
                case '/register':
                  page = const RegisterScreen();
                case '/main':
                  page = const MainScreen();
                default:
                  page = const SplashScreen();
              }
              return PageRouteBuilder(
                settings: settings,
                pageBuilder: (_, _, _) => page,
                transitionsBuilder: (_, animation, _, child) {
                  return FadeTransition(
                    opacity: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOut,
                    ),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.05, 0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      )),
                      child: child,
                    ),
                  );
                },
                transitionDuration: const Duration(milliseconds: 350),
              );
            },
          );
        },
      ),
    );
  }
}
