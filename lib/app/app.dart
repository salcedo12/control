// lib/app/app.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/admin_users/data/admin_users_repository.dart';
import '../features/admin_users/presentation/create_worker_page.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/profile_repository.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/login_cubit.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/profile_cubit.dart';
import '../features/fuel_logs/data/fuel_logs_repository.dart';
import '../features/fuel_logs/presentation/admin_fuel_logs_page.dart';
import '../features/fuel_logs/presentation/worker_home_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  // Marca
  static const _brandGold = Color(0xFFB49739);
  static const _brandGold2 = Color(0xFFD9B545);
  static const _brandGoldDark = Color(0xFF947018);
  static const _brandDark = Color(0xFF373634);
  static const _brandBlack = Color(0xFF0D060A);

  ThemeData _lightTheme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _brandGold,
          brightness: Brightness.light,
        ).copyWith(
          primary: _brandGold,
          secondary: const Color(0xFFB7871C),
          tertiary: const Color(0xFFF4BA3E),
          surface: Colors.white,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFFFFBF2),
      appBarTheme: const AppBarTheme(foregroundColor: Colors.white),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }

  ThemeData _darkTheme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _brandGold,
          brightness: Brightness.dark,
        ).copyWith(
          primary: _brandGold2,
          secondary: const Color(0xFFF4BA3E),
          surface: _brandDark,
          background: _brandBlack,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: _brandBlack,
      appBarTheme: const AppBarTheme(foregroundColor: Colors.white),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.black,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: Colors.black,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(FirebaseAuth.instance),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => ProfileRepository(FirebaseFirestore.instance),
        ),
        RepositoryProvider<AdminUsersRepository>(
          create: (_) => AdminUsersRepository(FirebaseFunctions.instance),
        ),
        RepositoryProvider<FuelLogsRepository>(
          create: (_) => FuelLogsRepository(
            FirebaseFirestore.instance,
            FirebaseStorage.instance,
          ),
        ),
      ],
      child: BlocProvider<AuthBloc>(
        create: (context) =>
            AuthBloc(context.read<AuthRepository>())..add(AuthStarted()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fuel Audit',
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          themeMode: ThemeMode.system,
          home: const AppGate(),
        ),
      ),
    );
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState.status == AuthStatus.unauthenticated) {
          return BlocProvider<LoginCubit>(
            create: (context) => LoginCubit(context.read<AuthRepository>()),
            child: const LoginPage(),
          );
        }

        if (authState.status == AuthStatus.authenticated) {
          final uid = authState.user!.uid;

          return BlocProvider<ProfileCubit>(
            create: (context) =>
                ProfileCubit(context.read<ProfileRepository>())..load(uid),
            child: const RoleGatePage(),
          );
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class RoleGatePage extends StatelessWidget {
  const RoleGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.error != null) {
          return Scaffold(
            body: Center(
              child: Text('Error: ${state.error}', textAlign: TextAlign.center),
            ),
          );
        }

        final p = state.profile!;
        if (!p.active) {
          return const Scaffold(
            body: Center(child: Text('Cuenta desactivada')),
          );
        }

        if (p.role == 'admin') {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Admin'),
              flexibleSpace: const _BrandAppBarGradient(),
              actions: [
                IconButton(
                  onPressed: () =>
                      context.read<AuthBloc>().add(AuthLogoutRequested()),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Hola ${p.name}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CreateWorkerPage(),
                        ),
                      );
                    },
                    child: const Text('Crear trabajador'),
                  ),

                  const SizedBox(height: 12),

                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminFuelLogsPage(),
                        ),
                      );
                    },
                    child: const Text('Ver cargues'),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Siguiente: lista de trabajadores, cambiar proyecto, desactivar.',
                  ),
                ],
              ),
            ),
          );
        }

        if (p.role == 'worker') {
          return const WorkerHomePage();
        }

        return const Scaffold(
          body: Center(child: Text('Rol inválido en Firestore')),
        );
      },
    );
  }
}

class _BrandAppBarGradient extends StatelessWidget {
  const _BrandAppBarGradient();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [App._brandGoldDark, App._brandGold, App._brandGold2],
        ),
      ),
    );
  }
}
