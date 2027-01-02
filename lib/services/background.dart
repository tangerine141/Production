import 'package:flutter/foundation.dart';

/// Chạy phần tổng hợp âm thanh nặng ở luồng nền để giao diện không bị đứng
/// (trên web vẫn chạy tại chỗ). Kiểm thử widget thay bằng bản chạy trực tiếp,
/// vì isolate không hoàn thành được dưới đồng hồ giả của bộ test.
ComputeImpl runInBackground = compute;
