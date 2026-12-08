import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail_next/video_thumbnail_next.dart';

void main() => runApp(const MaterialApp(home: DemoHome()));

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  final _video = TextEditingController(
      text:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4');
  ImageFormat _format = ImageFormat.JPEG;
  double _quality = 50;
  double _maxHeight = 0;
  double _timeMs = 0;
  bool _toFile = false;
  Future<Uint8List?>? _thumbnail;

  Future<Uint8List?> _generate() async {
    if (_toFile) {
      final dir = (await getTemporaryDirectory()).path;
      final path = await VideoThumbnail.thumbnailFile(
        video: _video.text,
        thumbnailPath: dir,
        imageFormat: _format,
        maxHeight: _maxHeight.toInt(),
        timeMs: _timeMs.toInt(),
        quality: _quality.toInt(),
      );
      return path == null ? null : File(path).readAsBytes();
    }
    return VideoThumbnail.thumbnailData(
      video: _video.text,
      imageFormat: _format,
      maxHeight: _maxHeight.toInt(),
      timeMs: _timeMs.toInt(),
      quality: _quality.toInt(),
    );
  }

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker().pickVideo(source: source);
    if (file != null) setState(() => _video.text = file.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('video_thumbnail_next example')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            controller: _video,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), labelText: 'Video URI'),
          ),
          Text('Max height: ${_maxHeight.toInt()} (0 = original)'),
          Slider(
              value: _maxHeight,
              max: 256,
              divisions: 256,
              onChanged: (v) => setState(() => _maxHeight = v)),
          Text('Time: ${_timeMs.toInt()} ms'),
          Slider(
              value: _timeMs,
              max: 10000,
              divisions: 1000,
              onChanged: (v) => setState(() => _timeMs = v)),
          Text('Quality: ${_quality.toInt()}'),
          Slider(
              value: _quality,
              max: 100,
              divisions: 100,
              onChanged: (v) => setState(() => _quality = v)),
          SegmentedButton<ImageFormat>(
            segments: const [
              ButtonSegment(value: ImageFormat.JPEG, label: Text('JPEG')),
              ButtonSegment(value: ImageFormat.PNG, label: Text('PNG')),
              ButtonSegment(value: ImageFormat.WEBP, label: Text('WebP')),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.first),
          ),
          SwitchListTile(
            title: const Text('Save to file'),
            value: _toFile,
            onChanged: (v) => setState(() => _toFile = v),
          ),
          Row(children: [
            FilledButton(
                onPressed: () => setState(() => _thumbnail = _generate()),
                child: const Text('Generate')),
            const SizedBox(width: 8),
            IconButton(
                onPressed: () => _pick(ImageSource.camera),
                icon: const Icon(Icons.videocam)),
            IconButton(
                onPressed: () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.video_library)),
          ]),
          FutureBuilder<Uint8List?>(
            future: _thumbnail,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) return Text('Error: ${snap.error}');
              final bytes = snap.data;
              if (bytes == null) return const SizedBox();
              return Column(children: [
                Text('${bytes.length} bytes'),
                Image.memory(bytes),
              ]);
            },
          ),
        ],
      ),
    );
  }
}
