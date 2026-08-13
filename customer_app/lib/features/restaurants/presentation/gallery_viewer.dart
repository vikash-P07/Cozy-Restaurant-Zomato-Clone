import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GalleryViewer extends StatelessWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const GalleryViewer({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final PageController controller = PageController(initialPage: initialIndex);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: controller,
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          return Center(
            child: InteractiveViewer(
              clipBehavior: Clip.none,
              minScale: 0.5,
              maxScale: 4.0,
              child: CachedNetworkImage(
                imageUrl: imageUrls[index],
                fit: BoxFit.contain,
                placeholder: (c, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                errorWidget: (c, url, error) => const Icon(Icons.broken_image, color: Colors.white30, size: 64),
              ),
            ),
          );
        },
      ),
    );
  }
}
