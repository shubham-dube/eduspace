
import 'package:eduspace/features/announcement/domains/repositories/announcement_repository.dart';
import 'package:eduspace/features/announcement/presentations/bloc/announcement_bloc.dart';
import 'package:eduspace/features/attendance/domains/repositories/attendance_repository.dart';
import 'package:eduspace/features/attendance/presentations/bloc/attendance_bloc.dart';
import 'package:eduspace/features/batch/presentation/bloc/batch_form_bloc.dart';
import 'package:eduspace/features/home/presentation/screens/home_screen.dart';
import 'package:eduspace/features/materials/presentation/bloc/material_bloc.dart';
import 'package:eduspace/features/tests/domains/repositories/test_repository.dart';
import 'package:eduspace/features/tests/presentations/bloc/test_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'core/theme/app_theme.dart';
import 'features/auth/domain/repositories/user_repository.dart';
import 'features/auth/domain/services/auth_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/role_selection_screen.dart';
import 'features/home/domain/repositories/batch_repository.dart';
import 'features/homework/domain/repositories/homework_repository.dart';
import 'features/homework/presentation/bloc/homework_bloc.dart';
import 'features/materials/domain/repositories/material_repository.dart';
import 'firebase_options.dart';
import 'keys.dart';


// https://supabase.com/dashboard/project/vbvmrungroksjddzxwbt/api
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: Keys.supabaseUrl,
    anonKey: Keys.supabaseAnonKey,
  );

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc(
            authService: AuthService(),
            userRepository: UserRepository(),
          ),
        ),
        BlocProvider(
          create: (context) => HomeworkBloc(HomeworkRepository()),
        ),
        BlocProvider(
          create: (context) => TestBloc(TestRepository()),
        ),
        BlocProvider(
          create: (context) => BatchFormBloc(batchRepository: BatchRepository()),
        ),
        BlocProvider(
          create: (context) => MaterialBloc(materialRepository: MaterialRepository()),
        ),
        BlocProvider(
          create: (context) => AttendanceBloc(AttendanceRepository()),
        ),
        BlocProvider(
          create: (context) => AnnouncementBloc(AnnouncementRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'EduSpace Classroom',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthenticationWrapper(),
      ),
    );
  }
}

class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is Authenticated) {
          return HomeScreen();
        }

        if (state is NeedRoleSelection) {
          return const RoleSelectionScreen();
        }

        // Unauthenticated or AuthError
        return const LoginScreen();
      },
    );
  }
}