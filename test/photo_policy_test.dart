import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ipantau/utils/photo_policy.dart';

void main() {
  test('evidence photos may only come from the camera', () {
    expect(kEvidencePhotoSources, [ImageSource.camera]);
  });

  test('gallery is refused as an evidence source', () {
    expect(isEvidenceSourceAllowed(ImageSource.gallery), isFalse);
    expect(isEvidenceSourceAllowed(ImageSource.camera), isTrue);
  });
}
