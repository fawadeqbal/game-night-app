import 'package:material_ui/material_ui.dart';

/// The root widget. Theme, router and providers arrive in F1 to F4.
class GameNightApp extends StatelessWidget {
  const GameNightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Game Night',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('Game Night'))),
    );
  }
}
