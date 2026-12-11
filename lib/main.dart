import 'package:flutter/material.dart';
import 'screens/session_list.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStore.instance.init();
  runApp(const BeeRememberApp());
}

class BeeRememberApp extends StatelessWidget {
  const BeeRememberApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BeeRemember',
        debugShowCheckedModeBanner: false,
        theme: Bee.theme(),
        home: const SessionListScreen(),
      );
}
