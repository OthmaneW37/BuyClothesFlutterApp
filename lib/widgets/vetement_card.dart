import 'package:flutter/material.dart';
import '../models/vetement.dart';
import '../theme.dart';

/// Une entrée de la liste : photo, étiquette de prix, titre et taille.
class VetementCard extends StatelessWidget {
  final Vetement vetement;
  const VetementCard({super.key, required this.vetement});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 4 / 5,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ColoredBox(
                  color: AppColors.trait,
                  child: Image.network(
                    vetement.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                      color: AppColors.discret,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 20,
                child: _EtiquettePrix(prix: vetement.prix),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                vetement.titre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _PastilleTaille(taille: vetement.taille),
          ],
        ),
      ],
    );
  }
}

class _EtiquettePrix extends StatelessWidget {
  final double prix;
  const _EtiquettePrix({required this.prix});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.horizontal(left: Radius.circular(30)),
      ),
      child: Text(
        '${prix.toStringAsFixed(2).replaceAll('.', ',')} €',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _PastilleTaille extends StatelessWidget {
  final String taille;
  const _PastilleTaille({required this.taille});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.encre),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        'Taille $taille',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
