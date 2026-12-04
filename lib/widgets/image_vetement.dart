import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Image d'un vêtement : adresse web, ou image enregistrée dans la base
/// sous la forme « data:image/...;base64,... ».
class ImageVetement extends StatefulWidget {
  final String source;
  final double? width;
  final double? height;
  const ImageVetement(this.source, {super.key, this.width, this.height});

  @override
  State<ImageVetement> createState() => _ImageVetementState();
}

class _ImageVetementState extends State<ImageVetement> {
  /// Décodée une seule fois, pour éviter un clignotement à chaque affichage.
  late Uint8List? _octets = _decoder();

  @override
  void didUpdateWidget(ImageVetement ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.source != widget.source) _octets = _decoder();
  }

  Uint8List? _decoder() {
    if (!widget.source.startsWith('data:')) return null;
    try {
      return UriData.parse(widget.source).contentAsBytes();
    } on FormatException {
      return null;
    }
  }

  Widget _erreur(BuildContext context, Object erreur, StackTrace? pile) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 40,
        color: AppColors.discret,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final octets = _octets;
    if (octets != null) {
      return Image.memory(
        octets,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: _erreur,
      );
    }
    return Image.network(
      widget.source,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.cover,
      errorBuilder: _erreur,
    );
  }
}
