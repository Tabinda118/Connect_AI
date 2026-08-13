import 'package:connect_ai/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'blocs/auth/auth_bloc.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'repositories/auth_repository.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: 'https://ufnitorqixypualvsyoc.supabase.co',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(
    BlocProvider(
      create: (_) => AuthBloc(authRepository: AuthRepository()),
      child: const ConnectAI(),
    ),
  );
}

class ConnectAI extends StatelessWidget {
  const ConnectAI({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ConnectAI',
      home: const SplashScreen(),
    );
  }
}
