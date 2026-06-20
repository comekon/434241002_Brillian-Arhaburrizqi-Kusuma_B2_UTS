import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/ticket_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/auth/reset_password_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/ticket/ticket_detail_screen.dart';
import 'presentation/screens/ticket/create_ticket_screen.dart';
import 'presentation/screens/notification/notifications_screen.dart';
import 'presentation/screens/profile/change_password_screen.dart';
import 'presentation/screens/profile/edit_profile_screen.dart';
import 'presentation/screens/profile/about_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';

const String _supabaseUrl = 'https://pcbssnedamssqkixbamr.supabase.co';
const String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBjYnNzbmVkYW1zc3FraXhiYW1yIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk0MjE4ODMsImV4cCI6MjA5NDk5Nzg4M30.RQVz-DqBH3WDXUfQDTze5ZlmvZf3Yg8w0xDyZ5wbf4Q';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'E-Ticketing Helpdesk',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/',
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/':
                  return MaterialPageRoute(builder: (_) => const SplashScreen());
                case '/login':
                  return MaterialPageRoute(builder: (_) => const LoginScreen());
                case '/register':
                  return MaterialPageRoute(builder: (_) => const RegisterScreen());
                case '/reset-password':
                  return MaterialPageRoute(builder: (_) => const ResetPasswordScreen());
                case '/home':
                  return MaterialPageRoute(builder: (_) => const DashboardScreen());
                case '/create-ticket':
                  return MaterialPageRoute(builder: (_) => const CreateTicketScreen());
                case '/ticket-detail':
                  final ticketId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => TicketDetailScreen(ticketId: ticketId),
                  );
                case '/notifications':
                  return MaterialPageRoute(builder: (_) => const NotificationsScreen());
                case '/change-password':
                  return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
                case '/edit-profile':
                  return MaterialPageRoute(builder: (_) => const EditProfileScreen());
                case '/about':
                  return MaterialPageRoute(builder: (_) => const AboutScreen());
                case '/settings':
                  return MaterialPageRoute(builder: (_) => const SettingsScreen());
                default:
                  return MaterialPageRoute(
                    builder: (_) => Scaffold(
                      body: Center(child: Text('Route not found: ${settings.name}')),
                    ),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
