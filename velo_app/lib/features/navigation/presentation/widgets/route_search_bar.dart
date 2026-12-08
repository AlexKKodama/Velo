import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velo_app/features/navigation/presentation/providers/navigation_provider.dart';

class RouteSearchBar extends ConsumerWidget {
  const RouteSearchBar({
    super.key,
    required this.onOriginTap,
    required this.onDestinationTap,
  });

  final VoidCallback onOriginTap;
  final VoidCallback onDestinationTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigationState = ref.watch(navigationProvider);

    final originName =
        navigationState.origin?.name ?? 'Your location';

    final destinationName =
        navigationState.destination?.name ?? 'Choose destination';

    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.my_location),
            title: Text(originName),
            onTap: onOriginTap,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(destinationName),
            onTap: onDestinationTap,
          ),
        ],
      ),
    );
  }
}
