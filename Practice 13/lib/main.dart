import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/profile/avatar_model.dart';
import 'features/settings/settings_model.dart';
// import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final storedCity = await prefs.getString('cityFilter') ?? '';
  final city = storedCity.isEmpty ? null : storedCity;
  final avatarPath = await prefs.getString('avatarPath') ?? '';
  final secureStore = SecureStore();
  final token = await secureStore.readToken();
  final api = ApiClient(http.Client(), secureStore);
  final UserRepository repository = HttpUserRepository(api);
  // final UserRepository repository = FakeUserRepository();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: secureStore),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs, dark, city)),
        ChangeNotifierProvider(
          create: (_) =>
              AvatarModel(prefs, avatarPath.isEmpty ? null : avatarPath),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(secureStore, token)),
        ChangeNotifierProvider(
          create: (_) => _usersModel(repository, load: token != null),
        ),
      ],
      child: const App(),
    ),
  );
}

UsersModel _usersModel(UserRepository repository, {required bool load}) {
  final model = UsersModel(repository);
  if (load) unawaited(model.load());
  return model;
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Users Offline',
      debugShowCheckedModeBanner: false,
      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
