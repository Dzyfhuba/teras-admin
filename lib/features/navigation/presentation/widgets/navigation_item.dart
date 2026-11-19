import 'package:material_ui/material_ui.dart';

class NavigationItem extends StatelessWidget {
  const NavigationItem({
    required this.icon,
    required this.label,
    required this.location,
    required this.selectedLocation,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final String location;
  final String selectedLocation;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -1),
      minLeadingWidth: 32,
      horizontalTitleGap: 8,
      leading: Icon(icon, size: 20),
      title: Text(label),
      selected: location == selectedLocation,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () => onTap(location),
    );
  }
}
