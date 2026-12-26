import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// The share sheet of the phone. Both answer whether something was sent.
abstract interface class ShareRepository {
  Future<bool> text(String text, {String? subject});
  Future<bool> picture(
    Uint8List png, {
    required String name,
    required String text,
  });
}

class PhoneShare implements ShareRepository {
  const PhoneShare();

  // Android often cannot say what happened, so only a clear no counts as no.
  Future<bool> _share(ShareParams p) async {
    try {
      return (await SharePlus.instance.share(p)).status !=
          ShareResultStatus.dismissed;
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> text(String text, {String? subject}) =>
      _share(ShareParams(text: text, subject: subject));

  @override
  Future<bool> picture(
    Uint8List png, {
    required String name,
    required String text,
  }) => _share(
    ShareParams(
      text: text,
      files: [XFile.fromData(png, mimeType: 'image/png', name: name)],
      fileNameOverrides: [name],
    ),
  );
}
