import 'dart:io';

class VerificationCapture {
  const VerificationCapture({
    required this.idFront,
    required this.idBack,
    required this.liveSelfie,
  });

  final File idFront;
  final File idBack;
  final File liveSelfie;
}
