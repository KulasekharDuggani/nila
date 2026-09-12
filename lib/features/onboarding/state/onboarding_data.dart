import '../models/assistant_identity.dart';

class OnboardingData {
  AssistantIdentity identity;

  OnboardingData({
    AssistantIdentity? identity,
  }) : identity = identity ??
            const AssistantIdentity(
              name: 'NILA',
              pronunciation: 'NILA',
              personality: 'Calm & gentle',
            );

  void updateName(String name) {
    identity = identity.copyWith(name: name);
  }

  void updatePronunciation(String pronunciation) {
    identity = identity.copyWith(
      pronunciation: pronunciation,
    );
  }

  void updatePersonality(String personality) {
    identity = identity.copyWith(
      personality: personality,
    );
  }
}