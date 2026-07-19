import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/dashboard.dart';
import 'screens/login_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/Lost_item_screen.dart';
import 'screens/found_item.dart';
import 'screens/found_list_screen.dart';
import 'screens/lost_item_list.dart';
import 'screens/SearchScreen.dart';
import 'screens/profile_screen.dart';
import 'services/firestore_service.dart';
import 'services/storage_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        Provider<StorageService>(create: (_) => StorageService()),
      ],
      child: MaterialApp(
        title: 'Lost & Found',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.green.shade50,
        ),
        initialRoute: '/splash', // ← Start with Splash Screen
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/report_lost': (context) => const ReportLostItemScreen(),
          '/report_found': (context) => const ReportFoundItemScreen(),
          '/found_items': (context) => const FoundItemsListScreen(),
          '/lost_items': (context) => const LostItemsListScreen(),
          '/search': (context) => const SearchScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/item_detail': (context) =>
              const ItemDetailScreen(itemId: '', itemType: ''),
        },
      ),
    );
  }
}
