import 'dart:io';

import 'package:flutter/material.dart';
import 'package:roamora/core/theme/app_colors.dart';

import '../data/user_onboarding_repository.dart';
import '../domain/onboarding_profile.dart';
import '../domain/verification_capture.dart';
import '../service/verification_camera_service.dart';
import 'verification_pending_screen.dart';
import 'widgets/onboarding_ui.dart';
import 'widgets/verification_capture_card.dart';

class UserOnboardingScreen extends StatefulWidget {
  const UserOnboardingScreen({
    super.key,
    required this.onTravelerApproved,
    required this.onLocalApproved,
  });

  final VoidCallback onTravelerApproved;
  final VoidCallback onLocalApproved;

  @override
  State<UserOnboardingScreen> createState() => _UserOnboardingScreenState();
}

class _UserOnboardingScreenState extends State<UserOnboardingScreen> {
  static const int _totalSteps = 7;

  final _pageController = PageController();
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();
  final _repository = UserOnboardingRepository();
  final _cameraService = VerificationCameraService();

  int _currentStep = 0;
  RoamoraRole? _role;

  final Set<String> _languages = {'English'};
  final Set<String> _interests = {};

  final Set<TravelStyle> _travelStyles = {};
  final Set<String> _travelerConnections = {};

  String? _livedInCity;
  final Set<String> _localKnowledge = {};
  final Set<String> _localAvailability = {};
  final Set<String> _localConnections = {};

  File? _idFront;
  File? _idBack;
  File? _liveSelfie;

  bool _submitting = false;
  bool _submittedForReview = false;

  static const _languagesList = [
    'English',
    'Urdu',
    'Pashto',
    'Arabic',
    'Turkish',
    'French',
    'Spanish',
    'German',
    'Italian',
    'Japanese',
    'Korean',
    'Chinese',
  ];

  static const _interestsList = [
    'Food',
    'Adventure',
    'History',
    'Nature',
    'Photography',
    'Nightlife',
    'Culture',
    'Art',
    'Shopping',
    'Wellness',
    'Sports',
    'Beaches',
    'Architecture',
    'Music',
    'Local Life',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();

    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_currentStep == 0) return;

    _pageController.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  bool get _canContinue {
    switch (_currentStep) {
      case 0:
        return _role != null;
      case 1:
        return _countryController.text.trim().isNotEmpty &&
            _cityController.text.trim().isNotEmpty;
      case 2:
        return _languages.isNotEmpty;
      case 3:
        return _interests.length >= 3;
      case 4:
        if (_role == RoamoraRole.local) {
          return _livedInCity != null &&
              _localKnowledge.length >= 2 &&
              _localAvailability.isNotEmpty &&
              _localConnections.isNotEmpty;
        }
        return _travelStyles.isNotEmpty &&
            _travelerConnections.isNotEmpty;
      case 5:
        return _idFront != null &&
            _idBack != null &&
            _liveSelfie != null;
      default:
        return true;
    }
  }

  bool _cameraBusy = false;

  Future<void> _runCapture(
    VerificationCaptureType type,
    void Function(File file) save,
  ) async {
    if (_cameraBusy) return;

    setState(() => _cameraBusy = true);

    try {
      final file = await _cameraService.capture(
        context,
        type: type,
      );

      if (!mounted || file == null) return;

      setState(() {
        save(file);
      });
    } finally {
      if (mounted) {
        setState(() => _cameraBusy = false);
      }
    }
  }

  Future<void> _captureIdFront() {
    return _runCapture(
      VerificationCaptureType.idFront,
      (file) => _idFront = file,
    );
  }

  Future<void> _captureIdBack() {
    return _runCapture(
      VerificationCaptureType.idBack,
      (file) => _idBack = file,
    );
  }

  Future<void> _captureSelfie() {
    return _runCapture(
      VerificationCaptureType.liveSelfie,
      (file) => _liveSelfie = file,
    );
  }

  Future<void> _submit() async {
    if (!_canContinue ||
        _role == null ||
        _idFront == null ||
        _idBack == null ||
        _liveSelfie == null) {
      return;
    }

    setState(() => _submitting = true);

    try {
      final profile = OnboardingProfile(
        role: _role!,
        country: _countryController.text,
        city: _cityController.text,
        languages: _languages.toList(),
        interests: _interests.toList(),
        travelerAnswers: _role == RoamoraRole.traveler
            ? TravelerAnswers(
                travelStyles: _travelStyles.toList(),
                connectionPreferences: _travelerConnections.toList(),
              )
            : null,
        localAnswers: _role == RoamoraRole.local
            ? LocalAnswers(
                livedInCity: _livedInCity!,
                knowledgeAreas: _localKnowledge.toList(),
                availability: _localAvailability.toList(),
                connectionPreferences: _localConnections.toList(),
              )
            : null,
      );

      await _repository.submitOnboarding(
        profile: profile,
        verification: VerificationCapture(
          idFront: _idFront!,
          idBack: _idBack!,
          liveSelfie: _liveSelfie!,
        ),
      );

      if (!mounted) return;

      setState(() {
        _submittedForReview = true;
      });
    } on UserOnboardingException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('We could not submit your verification. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (_submittedForReview) {
      return VerificationPendingScreen(
        onTravelerApproved: widget.onTravelerApproved,
        onLocalApproved: widget.onLocalApproved,
        onRejected: () {
          setState(() {
            _submittedForReview = false;
            _idFront = null;
            _idBack = null;
            _liveSelfie = null;
            _currentStep = 5;
          });

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _pageController.jumpToPage(5);
          });
        },
      );
    }

    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      onPageChanged: (index) {
        setState(() => _currentStep = index);
      },
      children: [
        _roleStep(),
        _locationStep(),
        _languagesStep(),
        _interestsStep(),
        _roleSpecificStep(),
        _verificationStep(),
        _reviewStep(),
      ],
    );
  }

  Widget _roleStep() {
    return OnboardingShell(
      step: 1,
      totalSteps: _totalSteps,
      title: 'Choose your Roamora mode',
      subtitle:
          'Select the experience that best describes how you want to start. Your primary home experience will be built around this choice.',
      primaryLabel: 'Continue',
      primaryEnabled: _canContinue,
      onPrimaryPressed: _next,
      child: Column(
        children: [
          SelectionCard(
            title: 'Traveler',
            subtitle:
                'Plan trips, discover locals and travelers, and book authentic experiences.',
            icon: Icons.flight_takeoff_rounded,
            selected: _role == RoamoraRole.traveler,
            onTap: () => setState(() => _role = RoamoraRole.traveler),
          ),
          const SizedBox(height: 14),
          SelectionCard(
            title: 'Local',
            subtitle:
                'Connect with travelers visiting your city, answer local requests and share local knowledge.',
            icon: Icons.location_city_rounded,
            selected: _role == RoamoraRole.local,
            onTap: () => setState(() => _role = RoamoraRole.local),
          ),
          const SizedBox(height: 18),
          const InfoNote(
            icon: Icons.info_outline_rounded,
            text:
                'Local is a community role, not a paid Guide role. Paid experiences will use a separate Guide approval flow later.',
          ),
        ],
      ),
    );
  }

  Widget _locationStep() {
    return OnboardingShell(
      step: 2,
      totalSteps: _totalSteps,
      title: _role == RoamoraRole.local
          ? 'Tell us about your home city'
          : 'Where do you call home?',
      subtitle: _role == RoamoraRole.local
          ? 'Your city powers your Local home, nearby traveler discovery and local requests.'
          : 'Your home location helps personalize recommendations and community matches.',
      primaryLabel: 'Continue',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Column(
        children: [
          ModernTextField(
            controller: _countryController,
            label: 'Country',
            hint: 'e.g. Pakistan',
            icon: Icons.public_rounded,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          ModernTextField(
            controller: _cityController,
            label: 'City',
            hint: 'e.g. Peshawar',
            icon: Icons.location_on_outlined,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),
          const InfoNote(
            icon: Icons.lock_outline_rounded,
            text:
                'Your exact home address is never displayed. Roamora uses city-level information here.',
          ),
        ],
      ),
    );
  }

  Widget _languagesStep() {
    return OnboardingShell(
      step: 3,
      totalSteps: _totalSteps,
      title: 'Which languages do you speak?',
      subtitle:
          'Languages improve connections and help Roamora translate conversations more accurately.',
      primaryLabel: 'Continue',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _languagesList.map((language) {
          return AppChoiceChip(
            label: language,
            selected: _languages.contains(language),
            onTap: () {
              setState(() {
                _languages.contains(language)
                    ? _languages.remove(language)
                    : _languages.add(language);
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _interestsStep() {
    return OnboardingShell(
      step: 4,
      totalSteps: _totalSteps,
      title: _role == RoamoraRole.local
          ? 'What do you enjoy about your city?'
          : 'What makes a trip unforgettable?',
      subtitle:
          'Choose at least 3. These help personalize people, places and experiences.',
      primaryLabel:
          _interests.length < 3 ? 'Choose ${3 - _interests.length} more' : 'Continue',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: _interestsList.map((interest) {
          return AppChoiceChip(
            label: interest,
            selected: _interests.contains(interest),
            onTap: () {
              setState(() {
                _interests.contains(interest)
                    ? _interests.remove(interest)
                    : _interests.add(interest);
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _roleSpecificStep() {
    return _role == RoamoraRole.local
        ? _localQuestionsStep()
        : _travelerQuestionsStep();
  }

  Widget _travelerQuestionsStep() {
    const connections = [
      'Meet locals',
      'Meet travelers',
      'Find verified guides',
      'Join travel groups',
    ];

    final styles = <TravelStyle, String>{
      TravelStyle.solo: 'Solo',
      TravelStyle.couple: 'Couple',
      TravelStyle.friends: 'Friends',
      TravelStyle.family: 'Family',
      TravelStyle.backpacker: 'Backpacker',
      TravelStyle.luxury: 'Luxury',
      TravelStyle.business: 'Business',
      TravelStyle.digitalNomad: 'Digital Nomad',
      TravelStyle.slowTravel: 'Slow Travel',
      TravelStyle.adventure: 'Adventure',
    };

    return OnboardingShell(
      step: 5,
      totalSteps: _totalSteps,
      title: 'Shape your traveler experience',
      subtitle:
          'Tell Roamora how you travel and the kind of connections you want to discover.',
      primaryLabel: 'Continue',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How do you usually travel?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: styles.entries.map((entry) {
              return AppChoiceChip(
                label: entry.value,
                selected: _travelStyles.contains(entry.key),
                onTap: () {
                  setState(() {
                    _travelStyles.contains(entry.key)
                        ? _travelStyles.remove(entry.key)
                        : _travelStyles.add(entry.key);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          const Text(
            'What connections are you open to?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: connections.map((item) {
              return AppChoiceChip(
                label: item,
                selected: _travelerConnections.contains(item),
                onTap: () {
                  setState(() {
                    _travelerConnections.contains(item)
                        ? _travelerConnections.remove(item)
                        : _travelerConnections.add(item);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _localQuestionsStep() {
    const durations = [
      'Less than 1 year',
      '1–3 years',
      '3–5 years',
      '5+ years',
      'Born & raised',
    ];
    const knowledge = [
      'Local food',
      'Culture',
      'Hidden places',
      'History',
      'Nightlife',
      'Photography',
      'Shopping',
      'Nature',
      'Transport tips',
      'Family activities',
    ];
    const availability = [
      'Weekdays',
      'Weekends',
      'Evenings',
      'Flexible',
    ];
    const connections = [
      'Answer questions',
      'Share recommendations',
      'Meet travelers',
      'Show local places',
    ];

    return OnboardingShell(
      step: 5,
      totalSteps: _totalSteps,
      title: 'Build your Local profile',
      subtitle:
          'This helps visiting travelers understand how you can help them discover your city.',
      primaryLabel: 'Continue',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How long have you lived here?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: durations.map((item) {
              return AppChoiceChip(
                label: item,
                selected: _livedInCity == item,
                onTap: () => setState(() => _livedInCity = item),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          const Text(
            'What do you know best?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: knowledge.map((item) {
              return AppChoiceChip(
                label: item,
                selected: _localKnowledge.contains(item),
                onTap: () {
                  setState(() {
                    _localKnowledge.contains(item)
                        ? _localKnowledge.remove(item)
                        : _localKnowledge.add(item);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          const Text(
            'When are you usually available?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: availability.map((item) {
              return AppChoiceChip(
                label: item,
                selected: _localAvailability.contains(item),
                onTap: () {
                  setState(() {
                    _localAvailability.contains(item)
                        ? _localAvailability.remove(item)
                        : _localAvailability.add(item);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          const Text(
            'How would you like to help travelers?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: connections.map((item) {
              return AppChoiceChip(
                label: item,
                selected: _localConnections.contains(item),
                onTap: () {
                  setState(() {
                    _localConnections.contains(item)
                        ? _localConnections.remove(item)
                        : _localConnections.add(item);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _verificationStep() {
    return OnboardingShell(
      step: 6,
      totalSteps: _totalSteps,
      title: 'Verify your identity',
      subtitle:
          'Roamora connects real people around the world. Capture your National ID card and a live selfie before entering the community.',
      primaryLabel: 'Review submission',
      primaryEnabled: _canContinue,
      onBack: _back,
      onPrimaryPressed: _next,
      child: Column(
        children: [
          VerificationCaptureCard(
            title: 'National ID — front',
            subtitle: 'Use your rear camera and keep all details visible.',
            icon: Icons.badge_outlined,
            file: _idFront,
            onCapture: _captureIdFront,
            loading: _cameraBusy,
          ),
          VerificationCaptureCard(
            title: 'National ID — back',
            subtitle: 'Capture the back side of the same National ID card.',
            icon: Icons.badge_outlined,
            file: _idBack,
            onCapture: _captureIdBack,
            loading: _cameraBusy,
          ),
          VerificationCaptureCard(
            title: 'Live selfie',
            subtitle:
                'Use the front camera. Gallery upload is not available for this step.',
            icon: Icons.face_retouching_natural_rounded,
            file: _liveSelfie,
            onCapture: _captureSelfie,
            loading: _cameraBusy,
          ),
          const SizedBox(height: 6),
          const InfoNote(
            icon: Icons.shield_outlined,
            text:
                'Only a National ID card is accepted in this onboarding flow. Identity files must be protected by strict Firebase Storage and Firestore security rules.',
          ),
        ],
      ),
    );
  }

  Widget _reviewStep() {
    final mode = _role == RoamoraRole.local ? 'Local' : 'Traveler';

    return OnboardingShell(
      step: 7,
      totalSteps: _totalSteps,
      title: 'Ready for verification review',
      subtitle:
          'Review your setup. After submission, an admin must approve your identity before you can enter your $mode experience.',
      primaryLabel: 'Submit for verification',
      onBack: _back,
      onPrimaryPressed: _submit,
      loading: _submitting,
      child: Column(
        children: [
          _ReviewTile(
            icon: _role == RoamoraRole.local
                ? Icons.location_city_rounded
                : Icons.flight_takeoff_rounded,
            title: 'Primary mode',
            value: mode,
          ),
          _ReviewTile(
            icon: Icons.location_on_outlined,
            title: 'Home',
            value:
                '${_cityController.text.trim()}, ${_countryController.text.trim()}',
          ),
          _ReviewTile(
            icon: Icons.translate_rounded,
            title: 'Languages',
            value: '${_languages.length} selected',
          ),
          _ReviewTile(
            icon: Icons.interests_outlined,
            title: 'Interests',
            value: '${_interests.length} selected',
          ),
          const _ReviewTile(
            icon: Icons.badge_outlined,
            title: 'National ID',
            value: 'Front & back captured',
          ),
          const _ReviewTile(
            icon: Icons.face_rounded,
            title: 'Live selfie',
            value: 'Captured',
          ),
          const SizedBox(height: 8),
          const InfoNote(
            icon: Icons.schedule_rounded,
            text:
                'After submitting, you’ll stay on the verification status screen until an admin approves your account.',
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (_submittedForReview) {
      return VerificationPendingScreen(
        onTravelerApproved: widget.onTravelerApproved,
        onLocalApproved: widget.onLocalApproved,
        onRejected: () {
          setState(() {
            _submittedForReview = false;
            _idFront = null;
            _idBack = null;
            _liveSelfie = null;
            _currentStep = 5;
          });

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _pageController.jumpToPage(5);
          });
        },
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
