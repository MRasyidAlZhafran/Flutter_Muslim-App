import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'dart:async';
import 'dart:io';

class CustomImageCropper extends StatefulWidget {
  final XFile imageFile;
  final double aspectRatio; // 1.0 untuk square

  const CustomImageCropper({
    super.key,
    required this.imageFile,
    this.aspectRatio = 1.0,
  });

  @override
  State<CustomImageCropper> createState() => _CustomImageCropperState();
}

class _CustomImageCropperState extends State<CustomImageCropper> {
  img.Image? _originalImage;
  ui.Image? _displayImage;
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  bool _isLoading = true;
  final double _cropSize = 250.0; // Ukuran crop box

  // Untuk gesture
  double _startScale = 1.0;
  Offset _startOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      // Baca file sebagai bytes
      final bytes = await widget.imageFile.readAsBytes();

      // Decode gambar menggunakan package image
      _originalImage = img.decodeImage(bytes);

      if (_originalImage == null) {
        throw Exception('Gagal decode gambar');
      }

      // Konversi ke ui.Image untuk ditampilkan
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(bytes, (result) {
        completer.complete(result);
      });

      _displayImage = await completer.future;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading image: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat gambar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<XFile?> cropImage() async {
    try {
      if (_originalImage == null) return null;

      // Hitung area crop berdasarkan posisi dan scale
      final imageWidth = _originalImage!.width.toDouble();
      final imageHeight = _originalImage!.height.toDouble();

      // Ukuran crop dalam koordinat gambar original
      double cropSizeInImage = _cropSize / _scale;

      // Hitung posisi crop berdasarkan offset
      double cropX =
          (_offset.dx / -_scale) + (imageWidth / 2) - (cropSizeInImage / 2);
      double cropY =
          (_offset.dy / -_scale) + (imageHeight / 2) - (cropSizeInImage / 2);

      // Batasi agar tidak keluar dari gambar
      cropX = cropX.clamp(0, imageWidth - cropSizeInImage);
      cropY = cropY.clamp(0, imageHeight - cropSizeInImage);

      // Crop gambar
      final croppedImage = img.copyCrop(
        _originalImage!,
        x: cropX.toInt(),
        y: cropY.toInt(),
        width: cropSizeInImage.toInt(),
        height: cropSizeInImage.toInt(),
      );

      // Resize ke ukuran yang lebih kecil untuk upload
      final resizedImage = img.copyResize(
        croppedImage,
        width: 500,
        height: 500,
      );

      // Encode ke JPEG
      final croppedBytes = img.encodeJpg(resizedImage, quality: 85);

      // Simpan ke file temporary
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(croppedBytes);

      return XFile(tempFile.path);
    } catch (e) {
      print('Error cropping: $e');
      return null;
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _startScale = _scale;
    _startOffset = _offset;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Update scale
      _scale = (_startScale * details.scale).clamp(0.5, 3.0);

      // Update offset (ini menangani drag/pan)
      _offset = _startOffset + details.focalPoint - details.localFocalPoint;

      // Batasi pergerakan agar tidak keluar dari batas wajar
      final maxOffsetX = (_cropSize * (_scale - 1)) / 2;
      final maxOffsetY = (_cropSize * (_scale - 1)) / 2;
      _offset = Offset(
        _offset.dx.clamp(-maxOffsetX, maxOffsetX),
        _offset.dy.clamp(-maxOffsetY, maxOffsetY),
      );
    });
  }

  void _handleMouseWheel(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      setState(() {
        // Zoom dengan mouse wheel
        double zoomFactor = 1.0;
        if (event.scrollDelta.dy > 0) {
          zoomFactor = 1.1; // Zoom in
        } else if (event.scrollDelta.dy < 0) {
          zoomFactor = 0.9; // Zoom out
        }

        double newScale = (_scale * zoomFactor).clamp(0.5, 3.0);

        // Sesuaikan offset agar zoom terpusat di posisi mouse
        if (newScale != _scale) {
          // Hitung offset baru berdasarkan posisi mouse
          final localPosition =
              (event.localPosition - Offset(_cropSize / 2, _cropSize / 2));
          final focalPoint = localPosition;

          // Sesuaikan offset
          _offset = _offset - focalPoint * (newScale / _scale - 1);
          _scale = newScale;

          // Batasi offset
          final maxOffsetX = (_cropSize * (_scale - 1)) / 2;
          final maxOffsetY = (_cropSize * (_scale - 1)) / 2;
          _offset = Offset(
            _offset.dx.clamp(-maxOffsetX, maxOffsetX),
            _offset.dy.clamp(-maxOffsetY, maxOffsetY),
          );
        }
      });
    }
  }

  List<Widget> _buildCropOverlay() {
    final screenSize = MediaQuery.of(context).size;
    final cropLeft = (screenSize.width - _cropSize) / 2;
    final cropTop = (screenSize.height - _cropSize) / 2;

    return [
      // Top overlay
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: cropTop,
        child: Container(color: Colors.black.withOpacity(0.7)),
      ),
      // Bottom overlay
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        height: cropTop,
        child: Container(color: Colors.black.withOpacity(0.7)),
      ),
      // Left overlay
      Positioned(
        top: cropTop,
        left: 0,
        width: cropLeft,
        height: _cropSize,
        child: Container(color: Colors.black.withOpacity(0.7)),
      ),
      // Right overlay
      Positioned(
        top: cropTop,
        right: 0,
        width: cropLeft,
        height: _cropSize,
        child: Container(color: Colors.black.withOpacity(0.7)),
      ),

      // Grid lines pada area crop
      Positioned(
        top: cropTop,
        left: cropLeft,
        width: _cropSize,
        height: _cropSize,
        child: IgnorePointer(child: CustomPaint(painter: _GridPainter())),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Atur Foto Profil'),
        actions: [
          TextButton(
            onPressed: () async {
              final croppedFile = await cropImage();
              if (croppedFile != null && mounted) {
                Navigator.pop(context, croppedFile);
              }
            },
            child: const Text(
              'Selesai',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Listener(
              onPointerSignal: _handleMouseWheel,
              child: GestureDetector(
                // Scale gesture sudah mencakup pan (drag) dan scale (zoom)
                onScaleStart: _handleScaleStart,
                onScaleUpdate: _handleScaleUpdate,

                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Gambar yang bisa di-zoom dan di-pan
                    Center(
                      child: Transform.translate(
                        offset: _offset,
                        child: Transform.scale(
                          scale: _scale,
                          child: _displayImage != null
                              ? CustomPaint(
                                  size: Size(
                                    _displayImage!.width.toDouble(),
                                    _displayImage!.height.toDouble(),
                                  ),
                                  painter: _ImagePainter(_displayImage!),
                                )
                              : Container(),
                        ),
                      ),
                    ),

                    // Crop overlay dengan grid
                    ..._buildCropOverlay(),

                    // Informasi kontrol
                    Positioned(
                      top: 20,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getPlatformIcon(),
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getInstructionText(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Instruksi detail
                    Positioned(
                      bottom: 40,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getDetailedInstructions(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  IconData _getPlatformIcon() {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.android || platform == TargetPlatform.iOS) {
      return Icons.touch_app;
    } else {
      return Icons.mouse;
    }
  }

  String _getInstructionText() {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.android || platform == TargetPlatform.iOS) {
      return 'Geser & cubit untuk mengatur';
    } else {
      return 'Drag & scroll untuk mengatur';
    }
  }

  String _getDetailedInstructions() {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.android || platform == TargetPlatform.iOS) {
      return 'Geser untuk memindahkan • Cubit untuk zoom';
    } else {
      return 'Drag untuk memindahkan • Scroll untuk zoom';
    }
  }
}

class _ImagePainter extends CustomPainter {
  final ui.Image image;

  _ImagePainter(this.image);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImage(image, Offset.zero, Paint());
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Garis vertikal (rule of thirds)
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(2 * size.width / 3, 0),
      Offset(2 * size.width / 3, size.height),
      paint,
    );

    // Garis horizontal (rule of thirds)
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );

    canvas.drawLine(
      Offset(0, 2 * size.height / 3),
      Offset(size.width, 2 * size.height / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
