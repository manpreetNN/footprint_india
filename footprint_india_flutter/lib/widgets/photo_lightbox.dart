import 'package:flutter/material.dart';

class PhotoLightbox extends StatelessWidget {
  const PhotoLightbox({
    super.key,
    required this.url,
    required this.caption,
    required this.source,
  });

  final String url;
  final String caption;
  final String source;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.image_not_supported_outlined,
                  size: 72,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
          Positioned(
            top: 24,
            right: 12,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption, style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 4),
                Text(
                  'Image: $source',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
