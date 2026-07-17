import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../utils/constants.dart';

/// Full-screen camera view that captures a photo and returns the file path.
class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isInitialized = false;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // We should safely dispose the controller asynchronously
    final controller = _controller;
    if (controller != null) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final allCameras = await availableCameras();
      if (allCameras.isEmpty) {
        setState(() {
          _errorMessage = 'Tidak ada kamera yang tersedia di perangkat ini.';
        });
        return;
      }

      // Filter to only include the main back camera (ID "0") and main front camera (ID "1")
      // to avoid using auxiliary lenses (like ultrawide, telephoto, macro).
      CameraDescription? mainBack;
      CameraDescription? mainFront;

      for (var cam in allCameras) {
        if (cam.lensDirection == CameraLensDirection.back) {
          if (cam.name == '0') {
            mainBack = cam;
          } else if (mainBack == null) {
            mainBack = cam; // fallback if name '0' is not found
          }
        } else if (cam.lensDirection == CameraLensDirection.front) {
          if (cam.name == '1') {
            mainFront = cam;
          } else if (mainFront == null) {
            mainFront = cam; // fallback if name '1' is not found
          }
        }
      }

      _cameras = [];
      if (mainBack != null) _cameras.add(mainBack);
      if (mainFront != null) _cameras.add(mainFront);

      if (_cameras.isEmpty) {
        // Fallback to all cameras if filtering somehow resulted in an empty list
        _cameras = allCameras;
      }

      // Default to front camera (selfie) for attendance if available
      int frontCameraIndex = _cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front
      );
      if (frontCameraIndex != -1 && _selectedCameraIndex == 0) {
        _selectedCameraIndex = frontCameraIndex;
      }

      await _setupController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal menginisialisasi kamera: $e';
      });
    }
  }

  Future<void> _setupController(CameraDescription camera) async {
    if (_controller != null) {
      // Must await the old controller to finish disposing before opening a new session,
      // otherwise Android camera hardware will lock up and freeze (loading forever).
      await _controller!.dispose();
      _controller = null;
    }

    _controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Izin kamera ditolak atau kamera tidak dapat diakses.';
        });
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    setState(() {
      _isInitialized = false;
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });

    await _setupController(_cameras[_selectedCameraIndex]);
  }

  Future<void> _capturePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      final XFile image = await _controller!.takePicture();

      // Save to temp directory with unique name
      final directory = await getTemporaryDirectory();
      final String filePath = '${directory.path}/absen_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(image.path).copy(filePath);

      if (mounted) {
        Navigator.pop(context, filePath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil foto: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _errorMessage != null
          ? _buildErrorState()
          : !_isInitialized
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : _buildCameraPreview(),
    );
  }

  Widget _buildErrorState() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.white54),
              const SizedBox(height: 24),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('KEMBALI'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * _controller!.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return Stack(
      children: [
        // Camera Preview (full screen cropped correctly without stretching/peyang)
        Positioned.fill(
          child: ClipRect(
            child: Transform.scale(
              scale: scale,
              child: Center(
                child: CameraPreview(_controller!),
              ),
            ),
          ),
        ),

        // Top bar with back button and switch camera
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  if (_cameras.length > 1)
                    IconButton(
                      icon: const Icon(Icons.cameraswitch_rounded, color: Colors.white, size: 28),
                      onPressed: _switchCamera,
                    ),
                ],
              ),
            ),
          ),
        ),

        // Bottom capture button
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: GestureDetector(
                  onTap: _isCapturing ? null : _capturePhoto,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      color: _isCapturing ? Colors.grey : AppConstants.signalAmber,
                    ),
                    child: _isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(18.0),
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                          )
                        : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 32),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
