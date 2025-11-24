import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/search_provider.dart';
import 'screens/search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchProvider(),
      child: MaterialApp(
        title: 'Qiita Search',
        theme: ThemeData(
          primaryColor: const Color(0xFF55C500),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF55C500),
          ),
          useMaterial3: true,
        ),
        home: const SearchScreen(),
      ),
    );
  }
}
