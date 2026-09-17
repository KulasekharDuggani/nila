import '../models/dream.dart';

class DreamCollaborationService {
  List<String> addCollaborator({
    required Dream dream,
    required String collaboratorUserId,
  }) {
    final userId = collaboratorUserId.trim();

    if (userId.isEmpty) {
      return dream.collaboratorUserIds;
    }

    // The owner cannot be added as their own collaborator.
    if (userId == dream.ownerUserId) {
      return dream.collaboratorUserIds;
    }

    // Avoid duplicate collaborators.
    if (dream.collaboratorUserIds.contains(userId)) {
      return dream.collaboratorUserIds;
    }

    return [
      ...dream.collaboratorUserIds,
      userId,
    ];
  }

  List<String> removeCollaborator({
    required Dream dream,
    required String collaboratorUserId,
  }) {
    return dream.collaboratorUserIds
        .where((id) => id != collaboratorUserId)
        .toList();
  }
}