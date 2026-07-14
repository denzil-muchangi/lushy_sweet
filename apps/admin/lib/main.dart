import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:admin_app/core/theme/admin_theme.dart';
import 'package:admin_app/presentation/widgets/admin_layout.dart';
import 'package:admin_app/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:admin_app/presentation/screens/widgets_screen/widgets_screen.dart';
import 'package:admin_app/presentation/screens/charts_screen/charts_screen.dart';
import 'package:admin_app/presentation/screens/auth/login_screen.dart';
import 'package:admin_app/presentation/screens/management/users_screen.dart';
import 'package:admin_app/presentation/screens/management/ads_screen.dart';
import 'package:admin_app/presentation/screens/management/system_control_screen.dart';
import 'package:admin_app/presentation/screens/map/map_screen.dart';
import 'package:admin_app/logic/providers/admin_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const AdminApp(),
    ),
  );
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lushy Sweet Admin',
      theme: AdminTheme.lightTheme,
      home: Consumer<AdminProvider>(
        builder: (context, auth, _) {
          return auth.isAuthenticated ? const MainAdminScreen() : const LoginScreen();
        },
      ),
    );
  }
}

class MainAdminScreen extends StatefulWidget {
  const MainAdminScreen({super.key});

  @override
  State<MainAdminScreen> createState() => _MainAdminScreenState();
}

class _MainAdminScreenState extends State<MainAdminScreen> {
  final _controller = SidebarXController(selectedIndex: 0, extended: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          switch (_controller.selectedIndex) {
            case 0:
              return const DashboardScreen();
            case 1:
              return const SystemControlScreen();
            case 2:
              return const UsersManagementScreen();
            case 3:
              return const AdsManagementScreen();
            case 5:
              return const MapScreen();
            case 6:
              return const WidgetsScreen();
            case 7:
              return const ChartsScreen();
            default:
              return Center(
                child: Text(
                  'Module ${_controller.selectedIndex} coming soon...',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              );
          }
        },
      ),
    );
  }
}
