import 'dart:convert';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../services/image_picker_service.dart';
import '../theme/kostku_theme.dart';

/// Layar kamera langsung (live viewfinder) untuk memotret foto kamar kost
/// secara real-time di Windows, Chrome/Edge Web, Android, dan iOS.
///
/// Mengembalikan [PickedImageResult] (Data URI Base64) saat pengguna menekan
/// "Gunakan Foto", atau `null` bila dibatalkan.
class LiveCameraView extends StatefulWidget {
  const LiveCameraView({super.key});

  @override
  State<LiveCameraView> createState() => _LiveCameraViewState();
}

class _LiveCameraViewState extends State<LiveCameraView>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = const [];
  int _selectedCameraIndex = 0;
  CameraController? _controller;
  bool _isInitializing = true;
  bool _isCapturing = false;
  String? _errorMessage;

  Uint8List? _capturedBytes;
  String? _capturedName;
  String? _capturedMime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      _disposeController();
    } else if (state == AppLifecycleState.resumed && _capturedBytes == null) {
      _startCamera(_selectedCameraIndex);
    }
  }

  Future<void> _disposeController() async {
    final old = _controller;
    _controller = null;
    if (old != null) {
      try {
        await old.dispose();
      } catch (_) {}
    }
  }

  Future<void> _initCameras() async {
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _cameras = const [];
          _isInitializing = false;
          _errorMessage =
              'Kamera tidak ditemukan pada perangkat ini. Pastikan webcam terpasang dan tidak dipakai aplikasi lain.';
        });
        return;
      }

      // Prioritaskan kamera belakang bila tersedia (mobile), selain itu index 0.
      var initialIndex = cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      if (initialIndex < 0) initialIndex = 0;

      _cameras = cameras;
      _selectedCameraIndex = initialIndex;
      await _startCamera(initialIndex);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = _mapCameraError(e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage =
            'Tidak dapat membuka kamera langsung. Periksa izin kamera pada sistem atau browser kamu.';
      });
    }
  }

  Future<void> _startCamera(int index) async {
    if (_cameras.isEmpty) return;

    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    await _disposeController();

    final description = _cameras[index];
    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _isInitializing = false;
      });
    } on CameraException catch (e) {
      await _disposeController();
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage = _mapCameraError(e);
      });
    } catch (_) {
      await _disposeController();
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _errorMessage =
            'Gagal memulai preview kamera. Pastikan izin kamera aktif dan webcam tidak sedang dipakai aplikasi lain.';
      });
    }
  }

  String _mapCameraError(CameraException e) {
    final code = e.code.toLowerCase();
    if (code.contains('accessdenied') || code.contains('permission')) {
      return 'Izin akses kamera ditolak. Izinkan akses kamera di pengaturan browser/Windows lalu tekan "Coba Lagi".';
    }
    if (code.contains('notfound') || code.contains('no_camera')) {
      return 'Kamera tidak terdeteksi di perangkat ini.';
    }
    return e.description?.trim().isNotEmpty == true
        ? e.description!.trim()
        : 'Gagal mengakses kamera (${e.code}).';
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isInitializing || _isCapturing) return;
    final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
    _selectedCameraIndex = nextIndex;
    await _startCamera(nextIndex);
  }

  Future<void> _capturePhoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _isCapturing ||
        _isInitializing) {
      return;
    }

    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;

      if (bytes.isEmpty) {
        setState(() {
          _isCapturing = false;
          _errorMessage = 'Hasil foto kosong. Silakan coba potret ulang.';
        });
        return;
      }

      final mime = _detectMime(file.name, file.mimeType);
      setState(() {
        _isCapturing = false;
        _capturedBytes = bytes;
        _capturedName = file.name.isNotEmpty
            ? file.name
            : 'kost_${DateTime.now().millisecondsSinceEpoch}.jpg';
        _capturedMime = mime;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _errorMessage = _mapCameraError(e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _errorMessage = 'Gagal mengambil foto. Silakan coba lagi.';
      });
    }
  }

  void _retake() {
    setState(() {
      _capturedBytes = null;
      _capturedName = null;
      _capturedMime = null;
      _errorMessage = null;
    });
    if (_controller == null || !_controller!.value.isInitialized) {
      _startCamera(_selectedCameraIndex);
    }
  }

  void _usePhoto() {
    final bytes = _capturedBytes;
    if (bytes == null) return;
    final mime = _capturedMime ?? 'image/jpeg';
    final encoded = base64Encode(bytes);
    Navigator.of(context).pop(
      PickedImageResult(
        status: PickImageStatus.success,
        dataUri: 'data:$mime;base64,$encoded',
        fileName: _capturedName ?? 'kost_camera.jpg',
      ),
    );
  }

  String _detectMime(String name, String? mimeType) {
    if (mimeType != null && mimeType.startsWith('image/')) return mimeType;
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Widget build(BuildContext context) {
    final hasReview = _capturedBytes != null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Tutup Kamera',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hasReview ? 'Pratinjau Foto' : 'Kamera Langsung',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!hasReview && _cameras.length > 1)
                    IconButton(
                      tooltip: 'Ganti Kamera',
                      onPressed: _switchCamera,
                      icon: const Icon(
                        Icons.cameraswitch_rounded,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),

            // Viewfinder / Captured preview / Error state
            Expanded(
              child: Center(
                child: _buildCenterContent(hasReview),
              ),
            ),

            // Bottom shutter or review actions
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              color: Colors.black,
              child: hasReview ? _buildReviewBar() : _buildShutterBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterContent(bool hasReview) {
    if (hasReview) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.memory(
          _capturedBytes!,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KostkuColors.darkErrorBackground,
                border: Border.all(color: KostkuColors.darkErrorBorder),
              ),
              child: const Icon(
                Icons.videocam_off_rounded,
                color: KostkuColors.darkErrorText,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _initCameras,
              style: ElevatedButton.styleFrom(
                backgroundColor: KostkuColors.darkAccent,
                foregroundColor: KostkuColors.espressoBrown,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final controller = _controller;
    if (_isInitializing || controller == null || !controller.value.isInitialized) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: KostkuColors.darkAccent),
          SizedBox(height: 14),
          Text(
            'Membuka kamera langsung...',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CameraPreview(controller),
    );
  }

  Widget _buildShutterBar() {
    final canCapture =
        !_isInitializing && !_isCapturing && _errorMessage == null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: canCapture ? _capturePhoto : null,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 160),
            opacity: canCapture ? 1.0 : 0.45,
            child: Container(
              width: 74,
              height: 74,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3.5),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: _isCapturing
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: KostkuColors.espressoBrown,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt_rounded,
                        color: KostkuColors.espressoBrown,
                        size: 28,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewBar() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _retake,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Foto Ulang'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _usePhoto,
              style: ElevatedButton.styleFrom(
                backgroundColor: KostkuColors.darkAccent,
                foregroundColor: KostkuColors.espressoBrown,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Gunakan Foto'),
            ),
          ),
        ),
      ],
    );
  }
}
