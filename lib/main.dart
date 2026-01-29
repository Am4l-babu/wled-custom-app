import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'providers/device_provider.dart';
import 'providers/distributed_provider.dart';

void main() {
  runApp(const WLEDDistributedApp());
}

class WLEDDistributedApp extends StatelessWidget {
  const WLEDDistributedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DeviceProvider()),
        ChangeNotifierProvider(create: (_) => DistributedProvider()),
      ],
      child: MaterialApp(
        title: 'WLED Distributed Control',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          brightness: Brightness.dark,
          useMaterial3: true,
          colorScheme: ColorScheme.dark(
            primary: Colors.deepPurple,
            secondary: Colors.purpleAccent,
            surface: Color(0xFF1E1E1E),
            background: Color(0xFF121212),
          ),
          cardTheme: CardTheme(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
