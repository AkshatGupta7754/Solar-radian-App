//lib/features/employee/screens/attendance_screen.dart
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:solar_radian/core/services/attendance_service.dart';
import 'package:solar_radian/features/shared/providers/auth_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo; // CHANGED: Added alias

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with WidgetsBindingObserver {
  final AttendanceService _service = AttendanceService();
  CameraController? _cameraController;
  Uint8List? _photoBytes;
  String? _photoName;
  Position? _position;
  String _placeName =
      'Getting location...'; // CHANGED: Use address instead of coordinates
  bool _loading = false;
  bool _isCameraInitialized = false;
  bool _isGettingLocation = false;
  bool _photoCaptured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _getCurrentPosition(); // CHANGED: Call the new method
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      _cameraController = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.medium,
      );

      await _cameraController!.initialize();
      setState(() => _isCameraInitialized = true);
    } catch (e) {
      _showSnackBar('Camera initialization failed: ${e.toString()}');
    }
  }

  Future<void> _capturePhoto() async {
    if (!_isCameraInitialized || _cameraController == null) return;

    try {
      setState(() => _loading = true);
      final photo = await _cameraController!.takePicture();
      final bytes = await photo.readAsBytes();

      setState(() {
        _photoBytes = bytes;
        _photoName = 'attendance_${DateTime.now().toIso8601String()}.jpg';
        _photoCaptured = true;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showSnackBar('Failed to capture photo: ${e.toString()}');
    }
  }

  // REPLACED: the _getCurrentLocation method with this:
  Future<void> _getCurrentPosition() async {
    setState(() => _isGettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('Please enable location services');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse) {
          _showSnackBar('Location permissions are required');
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      // REVERSE GEOCODING - Get address from coordinates
      String address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _position = position;
        _placeName = address; // Store the address instead of coordinates
      });
    } catch (e) {
      _showSnackBar('Location error: ${e.toString()}');
      // Fallback to coordinates if geocoding fails
      if (_position != null) {
        setState(() {
          _placeName =
              'Lat: ${_position!.latitude.toStringAsFixed(4)}, '
              'Lng: ${_position!.longitude.toStringAsFixed(4)}';
        });
      }
    } finally {
      setState(() => _isGettingLocation = false);
    }
  }

  // ADDED: This new method for reverse geocoding
  Future<String> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      final placemarks = await geo.placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        final place = placemarks[0];

        // Build a readable address
        List<String> addressParts = [];

        if (place.street != null && place.street!.isNotEmpty) {
          addressParts.add(place.street!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          addressParts.add(place.locality!);
        }
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty) {
          addressParts.add(place.administrativeArea!);
        }
        if (place.country != null && place.country!.isNotEmpty) {
          addressParts.add(place.country!);
        }

        return addressParts.isNotEmpty
            ? addressParts.join(', ')
            : 'Unknown Location';
      }
      return 'Unknown Location';
    } catch (e) {
      print('Reverse geocoding error: $e');
      return 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
    }
  }

  Future<void> _submitAttendance() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.authToken;

    if (token == null) {
      _showSnackBar('Authentication error. Please login again.');
      return;
    }

    if (!_photoCaptured || _photoBytes == null) {
      _showSnackBar('Please capture a photo first');
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await _service.markAttendance(
        token: token,
        placeName:
            _placeName, // CHANGED: Use the address instead of coordinates
        markedAt: DateTime.now(),
        photoBytes: _photoBytes!,
        photoName: _photoName ?? 'attendance.jpg',
        latitude: _position?.latitude,
        longitude: _position?.longitude,
      );

      if (response['status'] == true) {
        _showSnackBar('Attendance submitted successfully!');
        setState(() {
          _photoBytes = null;
          _photoName = null;
          _photoCaptured = false;
        });
      } else {
        _showSnackBar(response['message'] ?? 'Submission failed');
      }
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _buildCameraPreview() {
    if (_photoBytes != null) {
      return Image.memory(_photoBytes!, fit: BoxFit.cover);
    }
    return _isCameraInitialized && _cameraController != null
        ? CameraPreview(_cameraController!)
        : const Center(child: CircularProgressIndicator());
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Location display - CHANGED to show address
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isGettingLocation) const LinearProgressIndicator(),
                  // UPDATED: Show address instead of coordinates
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      '📍 $_placeName',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_position != null)
                    Text(
                      '🌐 Coordinates: ${_position!.latitude.toStringAsFixed(6)}, ${_position!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Camera preview
            Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildCameraPreview(),
              ),
            ),

            const SizedBox(height: 20),

            // Capture button
            ElevatedButton.icon(
              onPressed: _loading ? null : _capturePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capture Photo'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 12),

            // Refresh location button
            OutlinedButton.icon(
              onPressed: _loading
                  ? null
                  : _getCurrentPosition, // CHANGED: Call the new method
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Refresh Location'),
            ),

            const SizedBox(height: 12),

            // Submit button
            ElevatedButton(
              onPressed: _loading ? null : _submitAttendance,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: _loading
                    ? Colors.grey
                    : Theme.of(context).primaryColor,
              ),
              child: _loading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Submit Attendance',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
