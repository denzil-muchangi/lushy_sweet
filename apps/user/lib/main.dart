import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'logic/providers/user_provider.dart';
import 'features/navigation/presentation/screens/main_navigation_screen.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/navigation/presentation/widgets/responsive_shell.dart';
import 'core/services/payment_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Paystack
  await PaymentService().initialize();

  if (kIsWeb) {
    // Disable persistence on Web to avoid "Unexpected state (ID: ca9)" assertion errors 
    // in Firebase JS SDK 11.9.1
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const LushySweetApp(),
    ),
  );
}

class LushySweetApp extends StatelessWidget {
  const LushySweetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final isAuthenticated = userProvider.isAuthenticated;
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: SharedConstants.appName,
      theme: userProvider.highContrast ? AppTheme.highContrastLightTheme : AppTheme.lightTheme,
      darkTheme: userProvider.highContrast ? AppTheme.highContrastDarkTheme : AppTheme.darkTheme,
      themeMode: userProvider.themeMode,
      locale: userProvider.locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('es'),
        Locale('fr'),
        Locale('de'),
        Locale('it'),
        Locale('pt'),
        Locale('ru'),
        Locale('zh'),
        Locale('ar'),
        Locale('ja'),
        Locale('ko'),
        Locale('tr'),
        Locale('nl'),
        Locale('el'),
        Locale('hi'),
      ],
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        
        final mediaQueryData = MediaQuery.of(context);
        final finalChild = MediaQuery(
          data: mediaQueryData.copyWith(
            disableAnimations: !userProvider.animationsEnabled,
          ),
          child: child,
        );

        if (!isAuthenticated) return finalChild;
        return ResponsiveShell(
          navigatorKey: navigatorKey,
          child: finalChild,
        );
      },
      home: isAuthenticated ? const MainNavigationScreen() : const AuthScreen(),
    );
  }
}
