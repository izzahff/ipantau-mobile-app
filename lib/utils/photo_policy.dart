import 'package:image_picker/image_picker.dart';

/// Where a work-evidence photo may come from.
///
/// BQ item B1(j) asks for the real date and time of the photo. A picture chosen from the
/// gallery was taken earlier, but the app stamps it with the time of upload, so an old photo
/// would pass as fresh evidence. Only the camera is allowed.
const List<ImageSource> kEvidencePhotoSources = [ImageSource.camera];

bool isEvidenceSourceAllowed(ImageSource source) => kEvidencePhotoSources.contains(source);
