import 'package:material_ui/material_ui.dart';
import 'screens/main_shell.dart';
import 'theme/flooda_theme.dart';

void main() {
  runApp(const FloodaApp());
}

class FloodaApp extends StatelessWidget {
  const FloodaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FLOODA',
      debugShowCheckedModeBanner: false,
      theme: FloodaTheme.light(),
      darkTheme: FloodaTheme.dark(),
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}
