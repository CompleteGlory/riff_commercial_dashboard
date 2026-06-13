import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/di/dependency_injection.dart';
import 'core/networks/dio_factory.dart';
import 'features/auth/logic/cubit/auth_cubit.dart';
import 'features/auth/ui/login/login_screen.dart';
import 'features/dashboard/ui/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupGetIt();
  runApp(const CommercialApp());
}

class CommercialApp extends StatefulWidget {
  const CommercialApp({super.key});
  @override
  State<CommercialApp> createState() => _CommercialAppState();
}

class _CommercialAppState extends State<CommercialApp> {
  late final Future<bool> _authCheck;

  @override
  void initState() {
    super.initState();
    _authCheck = _isLoggedIn();
  }

  Future<bool> _isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('commercial_token') ?? '';
    if (token.isNotEmpty) DioFactory.setToken(token);
    return token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riff Commercial',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(elevation: 0),
      ),
      home: FutureBuilder<bool>(
        future: _authCheck,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snap.data == true) {
            return const DashboardScreen();
          }
          return BlocProvider(
            create: (_) => getIt<AuthCubit>(),
            child: const LoginScreen(),
          );
        },
      ),
    );
  }
}
