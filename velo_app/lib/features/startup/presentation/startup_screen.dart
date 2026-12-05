import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/features/home/presentation/screens/home_screen.dart';
import 'package:velo_app/features/location/di/location_dependencies.dart';
import 'package:velo_app/features/location/domain/entities/location.dart';

class StartupScreen extends ConsumerStatefulWidget {
  const StartupScreen({super.key});

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen> {
  static const Location _fallbackLocation = Location(
    latitude: -23.5505,
    longitude: -46.6333,
  );

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<Location> _getInitialCenter() async {
    try {
      final getCurrentLocation = ref.read(getCurrentLocationProvider);

      return await getCurrentLocation().timeout(
        const Duration(seconds: 10),
      );
    } on TimeoutException {
      debugPrint('Location request timed out.');
      return _fallbackLocation;
    } catch (error, stackTrace) {
      debugPrint('Could not get location: $error');
      debugPrintStack(stackTrace: stackTrace);
      return _fallbackLocation;
    }
  }

  Future<void> _initialize() async {
    final initialCenter = await _getInitialCenter();

    if(!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          initialCenter: initialCenter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FlutterLogo(size: 80),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
