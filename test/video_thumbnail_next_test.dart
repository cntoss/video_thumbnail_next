
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_thumbnail_next/video_thumbnail_next.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.justsoft.xyz/video_thumbnail');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'file') return '/tmp/thumb.jpg';
      return Uint8List.fromList([1, 2, 3]);
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('thumbnailFile sends expected arguments', () async {
    final result = await VideoThumbnail.thumbnailFile(
      video: 'video.mp4',
      thumbnailPath: '/tmp',
      imageFormat: ImageFormat.JPEG,
      maxWidth: 123,
      maxHeight: 456,
      quality: 45,
    );
    expect(result, '/tmp/thumb.jpg');
    expect(calls.single.method, 'file');
    expect(calls.single.arguments, {
      'video': 'video.mp4',
      'headers': null,
      'path': '/tmp',
      'format': ImageFormat.JPEG.index,
      'maxh': 456,
      'maxw': 123,
      'timeMs': 0,
      'quality': 45,
    });
  });

  test('thumbnailData returns bytes', () async {
    final result = await VideoThumbnail.thumbnailData(video: 'video.mp4');
    expect(result, Uint8List.fromList([1, 2, 3]));
    expect(calls.single.method, 'data');
  });
}
