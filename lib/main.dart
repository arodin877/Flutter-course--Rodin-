import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/books_bloc.dart';
import 'bloc/books_event.dart';
import 'data/books_repository.dart';
import 'firebase_options.dart';
import 'ui/screens/catalog_screen.dart';
import 'ui/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user != null) {
            return BlocProvider(
              key: ValueKey(user.uid),
              create: (_) => BooksBloc(repository: BooksRepository())
                ..add(BooksStarted(user.uid)),
              child: CatalogScreen(uid: user.uid),
            );
          }
          return const LoginScreen();
        },
      ),
    );
  }
}