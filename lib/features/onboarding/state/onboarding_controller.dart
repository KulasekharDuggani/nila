import 'onboarding_data.dart';

class OnboardingController {
  final OnboardingData data;

  OnboardingController({
    OnboardingData? data,
  }) : data = data ?? OnboardingData();

  void setAssistantName(String name) {
    data.updateName(name);
  }

  void setPronunciation(String pronunciation) {
    data.updatePronunciation(pronunciation);
  }

  void setPersonality(String personality) {
    data.updatePersonality(personality);
  }
}