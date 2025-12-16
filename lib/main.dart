import 'package:flutter/material.dart';
import '../services/login_screen.dart';
import '../services/register_screen.dart';
import '../services/dashboard_screen.dart';
import '../services/evacuation_areas_screen.dart';
import '../services/evacuation_area_detail_screen.dart';
import '../services/evacuation_area_create_screen.dart';
import '../services/facility_detail_screen.dart';
import '../services/facilities_screen.dart';
import '../services/facilities_edit_screen.dart';
import '../services/facilities_create_screen.dart';
import '../services/families_screen.dart';
import '../services/families_create.dart';
import '../services/family_detail_screen.dart';
import '../services/families_edit_screen.dart';
import '../services/evacuation_area_edit_screen.dart';
import '../services/settings_screen.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Evacuation App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
    
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),

        '/evacuation-areas': (context) => const EvacuationAreasScreen(),
        '/evacuation-areas/create': (context) => const EvacuationAreaCreateScreen(),
        '/evacuation-areas/edit': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const EvacuationAreasScreen();
          return EvacuationAreaEditScreen(area: args);
        },
        '/evacuation-areas/detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const EvacuationAreasScreen();
          return EvacuationAreaDetailScreen(area: args);
        },

        '/facilities': (context) => const FacilitiesScreen(),
        '/facilities/create': (context) => const CreateFacilityPage(),
        '/facilities/edit': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const FacilitiesScreen();
          return EditFacilityPage(facility: args);
        },
        '/facilities/detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const FacilitiesScreen();
          return FacilityDetailScreen(facility: args);
        },

        '/families': (context) => const FamiliesScreen(),
        '/families/create': (context) => const CreateFamilyPage(),
        '/families/edit': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const FamiliesScreen();
          return EditFamilyPage(family: args);
        },
        '/families/detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          if (args == null) return const FamiliesScreen();
          return FamilyDetailScreen(family: args);
        },

        '/settings': (context) => const SettingsScreen(),
    

        
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final int _counter = 0;

  void _incrementCounter() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
