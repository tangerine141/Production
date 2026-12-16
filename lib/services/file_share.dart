import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Chia sẻ / lưu file do app tạo ra (WAV, MIDI…).
/// Trên điện thoại mở bảng chia sẻ (lưu vào Files, gửi Zalo, Drive…);
/// trên web tự tải file về nếu trình duyệt không hỗ trợ chia sẻ.
abstract final class FileShare {
  /// Dùng trong kiểm thử: thay thao tác chia sẻ thật.
  @visibleForTesting
  static Future<void> Function(Uint8List bytes, String name, String mime)? testHook;

  static Future<bool> share(Uint8List bytes, String name, String mime, {String? text}) async {
    if (testHook != null) {
      await testHook!(bytes, name, mime);
      return true;
    }
    try {
      final r = await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, name: name, mimeType: mime)],
          fileNameOverrides: [name],
          title: name,
          text: text,
          downloadFallbackEnabled: true,
        ),
      );
      return r.status != ShareResultStatus.unavailable;
    } catch (e) {
      debugPrint('Share error: $e');
      return false;
    }
  }
}
