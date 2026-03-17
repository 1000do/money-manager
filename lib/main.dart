import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_manager/providers/shared_prefs_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'UI/main_navigation.dart';
import 'UI/authentication/login_screen.dart';
import 'providers/account_notifier.dart';
import 'package:intl/date_symbol_data_local.dart'; // Required for locale-specific date formatting

void main() async {
  // Binding - Bảo đảm app phải được bind (LocalStorage) +
  // sqli cũng cần ensure binding
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi_VN', null);

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides:[sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  ); // riverpod
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Theo dõi trạng thái tài khoản để quyết định màn hình bắt đầu
    final accountAsync = ref.watch(accountProvider);

    return MaterialApp(
      title: 'Quản lí thu chi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
        ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF1E1E1E),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey,
          ),
        useMaterial3: true,
      ),
      // Kiểm tra trạng thái đăng nhập: nếu chưa có account thì vào LoginScreen
      home: accountAsync.when(
        data: (account) => account == null ? const LoginScreen() : const MainNavigation(),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (err, stack) => Scaffold(body: Center(child: Text('Lỗi: $err'))),
      ),
    );
  }
}
