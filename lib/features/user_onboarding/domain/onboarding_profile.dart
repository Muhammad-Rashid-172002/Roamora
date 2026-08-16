enum RoamoraRole {
  traveler,
  local,
}

enum TravelStyle {
  solo,
  couple,
  friends,
  family,
  backpacker,
  luxury,
  business,
  digitalNomad,
  slowTravel,
  adventure,
}

class TravelerAnswers {
  const TravelerAnswers({
    required this.travelStyles,
    required this.connectionPreferences,
  });

  final List<TravelStyle> travelStyles;
  final List<String> connectionPreferences;

  Map<String, dynamic> toMap() => {
        'travelStyles': travelStyles.map((e) => e.name).toList(),
        'connectionPreferences': connectionPreferences,
      };
}

class LocalAnswers {
  const LocalAnswers({
    required this.livedInCity,
    required this.knowledgeAreas,
    required this.availability,
    required this.connectionPreferences,
  });

  final String livedInCity;
  final List<String> knowledgeAreas;
  final List<String> availability;
  final List<String> connectionPreferences;

  Map<String, dynamic> toMap() => {
        'livedInCity': livedInCity,
        'knowledgeAreas': knowledgeAreas,
        'availability': availability,
        'connectionPreferences': connectionPreferences,
      };
}

class OnboardingProfile {
  const OnboardingProfile({
    required this.role,
    required this.country,
    required this.city,
    required this.languages,
    required this.interests,
    this.travelerAnswers,
    this.localAnswers,
  });

  final RoamoraRole role;
  final String country;
  final String city;
  final List<String> languages;
  final List<String> interests;
  final TravelerAnswers? travelerAnswers;
  final LocalAnswers? localAnswers;

  Map<String, dynamic> toMap() {
    return {
      'role': role.name,
      'country': country.trim(),
      'city': city.trim(),
      'languages': languages,
      'interests': interests,
      if (travelerAnswers != null) 'travelerProfile': travelerAnswers!.toMap(),
      if (localAnswers != null) 'localProfile': localAnswers!.toMap(),
      'profileSetupCompleted': true,
      'onboardingCompleted': false,
      'verificationStatus': 'pending',
    };
  }
}
