import 'package:flutter/material.dart';

import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';

/// Full-screen, zoomable gallery opened from a product image.
Future<void> showProductImageViewer({
  required BuildContext context,
  required List<String> images,
  required int initialIndex,
}) async {
  var activeIndex = initialIndex;
  final controller = PageController(initialPage: initialIndex);

  await showDialog<void>(
    context: context,
    barrierColor: AppTheme.scrimImageViewer,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: controller,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setModalState(() => activeIndex = index);
                    },
                    itemBuilder: (context, index) => Center(
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: AppNetworkImageWidget(
                          url: images[index],
                          fit: BoxFit.contain,
                          backgroundColor: Colors.transparent,
                          iconSize: 42,
                          iconColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      color: Colors.white,
                    ),
                  ),
                  if (images.length > 1)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Text(
                        '${activeIndex + 1}/${images.length}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  controller.dispose();
}
