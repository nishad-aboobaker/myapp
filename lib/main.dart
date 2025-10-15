
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:secure_video_call/services/auth_service.dart';
import 'package:secure_video_call/providers/call_provider.dart';
import 'package:secure_video_call/providers/queue_provider.dart';
import 'package:secure_video_call/ui/screens/home_screen.dart';
import 'firebase_options.dart';
import 'package:secure_video_call/models/user.dart';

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
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => CallProvider()),
        StreamProvider<AppUser?>.value(
          value: AuthService().user,
          initialData: null,
        ),
        ChangeNotifierProxyProvider2<AppUser?, CallProvider, QueueProvider>(
          create: (_) => QueueProvider(),
          update: (_, user, callProvider, queue) {
            if (user != null) {
              queue!.start(user, callProvider);
            }
            return queue!;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Secure Video Call',
        theme: ThemeData.dark(),
        home: const HomeScreen(),
      ),
    );
  }
}
