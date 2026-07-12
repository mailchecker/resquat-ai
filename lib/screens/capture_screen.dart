import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/camera_image_converter.dart';
import '../services/pose_analysis_service.dart';
import '../services/squat_scoring_engine.dart';
import '../widgets/pose_painter.dart';
import 'analysis_result_screen.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _controller;
  final _poseDetector = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );

  bool _initializing = true;
  String? _errorMessage;
  bool _isDetecting = false;

  Pose? _lastPose;
  Size _lastImageSize = Size.zero;

  bool _isRecording = false;
  final List<FrameMetrics> _buffer = [];
  Timer? _recordingTimer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _initializing = false;
        _errorMessage = '카메라 권한이 필요합니다. 설정에서 권한을 허용해 주세요.';
      });
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _initializing = false;
          _errorMessage = '사용 가능한 카메라를 찾을 수 없습니다.';
        });
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup:
            Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();
      if (!mounted) return;

      await controller.startImageStream(_onFrame);

      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      setState(() {
        _initializing = false;
        _errorMessage = '카메라 초기화 중 오류가 발생했습니다: $e';
      });
    }
  }

  void _onFrame(CameraImage image) {
    if (_isDetecting) return;
    _isDetecting = true;
    _processFrame(image).whenComplete(() => _isDetecting = false);
  }

  Future<void> _processFrame(CameraImage image) async {
    final controller = _controller;
    if (controller == null) return;

    final inputImage = CameraImageConverter.toInputImage(
      image,
      controller.description,
      controller.value.deviceOrientation,
    );
    if (inputImage == null) return;

    try {
      final poses = await _poseDetector.processImage(inputImage);
      if (!mounted || poses.isEmpty) return;

      final pose = poses.first;
      final metrics = PoseAnalysisService.analyze(pose);

      if (_isRecording && metrics != null) {
        _buffer.add(metrics);
      }

      setState(() {
        _lastPose = pose;
        _lastImageSize = Size(image.width.toDouble(), image.height.toDouble());
      });
    } catch (_) {
      // 프레임 처리 실패는 무시하고 다음 프레임을 기다린다.
    }
  }

  void _startRecording() {
    _buffer.clear();
    _elapsedSeconds = 0;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
    setState(() => _isRecording = true);
  }

  void _stopRecordingAndAnalyze() {
    _recordingTimer?.cancel();
    setState(() => _isRecording = false);

    final result = SquatScoringEngine.evaluate(_buffer);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AnalysisResultScreen(analysis: result)),
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _controller?.stopImageStream();
    _controller?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('스쿼트 촬영')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_initializing) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: Text('카메라를 사용할 수 없습니다.'));
    }

    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              CameraPreview(controller),
              CustomPaint(
                painter: PosePainter(pose: _lastPose, imageSize: _lastImageSize),
              ),
              if (_isRecording)
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.fiber_manual_record, color: Colors.red, size: 14),
                        const SizedBox(width: 6),
                        Text('$_elapsedSeconds s', style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(_isRecording ? Icons.stop : Icons.videocam),
                label: Text(_isRecording ? '촬영 종료 및 분석' : '스쿼트 촬영 시작'),
                onPressed: _isRecording ? _stopRecordingAndAnalyze : _startRecording,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
