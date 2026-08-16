import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum VerificationCaptureType {
  idFront,
  idBack,
  liveSelfie,
}

class VerificationCameraService {
  VerificationCameraService({
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<File?> capture(
    BuildContext context, {
    required VerificationCaptureType type,
  }) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice:
            type == VerificationCaptureType.liveSelfie
                ? CameraDevice.front
                : CameraDevice.rear,
        imageQuality: 88,
        maxWidth: 1800,
        maxHeight: 1800,
      );

      if (pickedFile == null) {
        return null;
      }

      final File capturedFile = File(pickedFile.path);

      if (!await capturedFile.exists()) {
        if (context.mounted) {
          _showMessage(
            context,
            'Captured image was not found. Please try again.',
          );
        }

        return null;
      }

      return capturedFile;
    } on PlatformException catch (e, stackTrace) {
      debugPrint('IMAGE PICKER ERROR');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');
      debugPrint('Details: ${e.details}');
      debugPrint('StackTrace: $stackTrace');

      if (!context.mounted) {
        return null;
      }

      switch (e.code) {
        case 'camera_access_denied':
          _showMessage(
            context,
            'Camera permission was denied. Please allow camera access.',
          );
          break;

        case 'camera_access_denied_without_prompt':
          _showMessage(
            context,
            'Camera permission is disabled. Enable it from app settings.',
          );
          break;

        case 'camera_access_restricted':
          _showMessage(
            context,
            'Camera access is restricted on this device.',
          );
          break;

        case 'no_available_camera':
          _showMessage(
            context,
            'No camera is available on this device.',
          );
          break;

        default:
          _showMessage(
            context,
            e.message ?? 'Camera could not open. Please try again.',
          );
      }

      return null;
    } catch (e, stackTrace) {
      debugPrint('CAMERA ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (context.mounted) {
        _showMessage(
          context,
          'Camera could not open. Please try again.',
        );
      }

      return null;
    }
  }

  void _showMessage(
    BuildContext context,
    String message,
  ) {
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}