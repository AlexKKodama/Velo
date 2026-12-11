import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velo_app/core/velo_config.dart';

final veloConfigProvider = Provider<VeloConfig>((ref) {
  return VeloConfig(
    veloBaseUrl: const String.fromEnvironment(
      'VELO_BASE_URL',
    ),
  );
});
