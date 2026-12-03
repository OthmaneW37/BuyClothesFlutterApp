import 'package:flutter/material.dart';
import '../models/vetement.dart';
import '../theme.dart';

/// Photo arrondie d'un vêtement, utilisée par la liste et le détail.
/// Le [Hero] la fait glisser d'une page à l'autre.
class PhotoVetement extends StatelessWidget {
  final Vetement vetement;
  const PhotoVetement({super.key, required this.vetement});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'photo-${vetement.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: AppColors.trait,
          child: Image.network(
            vetement.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) => const Icon(
              Icons.image_not_supported_outlined,
              size: 48,
              color: AppColors.discret,
            ),
          ),
        ),
      ),
    );
  }
}
