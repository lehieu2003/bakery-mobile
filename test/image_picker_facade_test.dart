import 'package:bakery_mobile/src/features/admin/products/presentation/widgets/product_images_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

/// Records the options the facade asks the plugin for.
class _RecordingPicker extends ImagePicker {
  double? maxWidth;
  double? maxHeight;
  int? imageQuality;

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    this.maxWidth = maxWidth;
    this.maxHeight = maxHeight;
    this.imageQuality = imageQuality;
    return [XFile('/tmp/a.jpg'), XFile('/tmp/b.jpg')];
  }
}

void main() {
  test('picked photos are scaled down before upload', () async {
    final picker = _RecordingPicker();

    final files = await ImagePickerFacade(picker: picker).pickMultiImage();

    // A phone photo (4032×3024, several MB) is stored on Cloudinary as
    // uploaded; bound its longer side and recompress it on the device.
    expect(picker.maxWidth, maxPickedImageDimension);
    expect(picker.maxHeight, maxPickedImageDimension);
    expect(picker.imageQuality, pickedImageQuality);
    expect(maxPickedImageDimension, lessThanOrEqualTo(1600));
    expect(files.map((f) => f.path), ['/tmp/a.jpg', '/tmp/b.jpg']);
  });
}
