import 'package:material_ui/material_ui.dart';

class GigFlowApp extends StatelessWidget {
  const GigFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GigFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('GigFlow'),
        ),
        body: const Center(
          child: Text(
            'Welcome to GigFlow',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}