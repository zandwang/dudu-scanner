import 'package:image_picker/image_picker.dart';

abstract interface class MemberAvatarPicker {
  Future<String?> pickFromGallery();
}

class ImagePickerMemberAvatarPicker implements MemberAvatarPicker {
  ImagePickerMemberAvatarPicker({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<String?> pickFromGallery() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 88,
      requestFullMetadata: false,
    );
    return image?.path;
  }
}
