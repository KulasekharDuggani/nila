import 'dart:convert';
import 'dart:io';

import '../../features/settings/services/nila_settings_preferences_service.dart';

class NilaAssistantService {
  final String Function() getAssistantName;
  final String Function() getPronunciation;
  final String Function() getPersonality;

  NilaAssistantService({
    required this.getAssistantName,
    required this.getPronunciation,
    required this.getPersonality,
  });

  static const String _backendUrl =
      'https://nila-backend-x6b2.onrender.com/chat';

  // ===========================================================
  // RECENT AI CONVERSATION
  // ===========================================================

  final List<Map<String, String>> _conversation = [];

  // ===========================================================
  // COMPLETE COMMAND HISTORY
  // ===========================================================

  final List<String> _commandHistory = [];

  // ===========================================================
  // MAIN COMMAND ENTRY POINT
  // ===========================================================

  Future<String> generateResponse(String input) async {
    final message = input.trim();

    if (message.isEmpty) {
      return 'I didn’t catch that.';
    }

    // ---------------------------------------------------------
    // COMMAND ROUTER
    //
    // Local NILA functions are checked BEFORE AI.
    // ---------------------------------------------------------

    final localResponse =
        _routeCommand(message);

    if (localResponse != null) {
      return localResponse;
    }

    // ---------------------------------------------------------
    // No local command matched.
    //
    // Send the command to the AI backend.
    // ---------------------------------------------------------

    return _askAI(message);
  }

    // ===========================================================
    // COMMAND ROUTER
    // ===========================================================

    String? _routeCommand(String message) {
      // ---------------------------------------------------------
      // CURRENT TIME
      // ---------------------------------------------------------

      final timeResponse = _handleCurrentTime(message);

      if (timeResponse != null) {
        _commandHistory.add(message);

        _addToRecentConversation(
          message,
          timeResponse,
        );

        return timeResponse;
      }

      // ---------------------------------------------------------
      // COMMAND HISTORY
      // ---------------------------------------------------------

      final historyResponse =
          _handleCommandHistory(message);

      if (historyResponse != null) {
        _addToRecentConversation(
          message,
          historyResponse,
        );

        // IMPORTANT:
        // A history question is NOT itself a command.
        return historyResponse;
      }

      // ---------------------------------------------------------
      // Future local features will be added here.
      // ---------------------------------------------------------

      return null;
    }

    // ===========================================================
    // CURRENT TIME
    // ===========================================================

    String? _handleCurrentTime(String message) {
      final text = message.toLowerCase().trim();

      final isTimeRequest =
          text.contains('what is the time') ||
          text.contains('what time is it') ||
          text.contains('current time') ||
          text.contains('tell me the time') ||
          text.contains('time now') ||
          text == 'time';

      if (!isTimeRequest) {
        return null;
      }

      final now = DateTime.now();

      final hour = now.hour % 12 == 0
          ? 12
          : now.hour % 12;

      final minute =
          now.minute.toString().padLeft(2, '0');

      final period =
          now.hour >= 12 ? 'PM' : 'AM';

      return 'It’s $hour:$minute $period.';
    }

  // ===========================================================
  // AI REQUEST
  // ===========================================================

  Future<String> _askAI(String message) async {
    HttpClient? client;

    try {
      final preferences =
          NilaSettingsPreferencesService.instance;
      final settings = await preferences.loadAiSettings();
      if (!settings.aiEnabled) {
        return 'AI responses are turned off in Settings.';
      }
      await preferences.recordAiRequest();
      client = HttpClient();

      final request = await client
          .postUrl(Uri.parse(_backendUrl))
          .timeout(
            const Duration(seconds: 8),
          );

      request.headers.contentType =
          ContentType.json;

      final body = jsonEncode({
        'message': message,

        // Current assistant identity.
        'assistantName': getAssistantName(),
        'pronunciation': getPronunciation(),
        'personality': getPersonality(),

        'conversation': settings.includeConversationContext
            ? _conversation
            : const <Map<String, String>>[],
        'responseStyle': settings.responseStyle,
      });

      request.write(body);

      final response =
          await request.close();

      final responseBody =
          await response
              .transform(utf8.decoder)
              .join();

      if (response.statusCode != 200) {
        print(
          'NILA backend error: '
          '${response.statusCode} $responseBody',
        );

        return 'I’m having trouble connecting right now.';
      }

      final decoded =
          jsonDecode(responseBody);

      if (decoded is! Map<String, dynamic>) {
        return 'I received an invalid response.';
      }

      final reply =
          decoded['response'];

      if (reply is! String ||
          reply.trim().isEmpty) {
        return 'I didn’t receive a response.';
      }

      final cleanReply =
          reply.trim();

      // -------------------------------------------------------
      // Store the exact successful user command.
      // -------------------------------------------------------

      _commandHistory.add(message);

      // -------------------------------------------------------
      // Store recent AI conversation.
      // -------------------------------------------------------

      _addToRecentConversation(
        message,
        cleanReply,
      );

      return cleanReply;
    } on SocketException catch (error) {
      print(
        'NILA connection error: $error',
      );

      return 'I can’t reach my AI service right now.';
    } on HttpException catch (error) {
      print(
        'NILA HTTP error: $error',
      );

      return 'I’m having trouble connecting right now.';
    } on FormatException catch (error) {
      print(
        'NILA response format error: $error',
      );

      return 'I received an invalid response.';
    } on Exception catch (error) {
      print(
        'NILA assistant error: $error',
      );

      return 'Something went wrong while I was thinking.';
    } finally {
      client?.close(force: true);
    }
  }

  // ===========================================================
  // RECENT CONVERSATION
  // ===========================================================

  void _addToRecentConversation(
    String userMessage,
    String assistantMessage,
  ) {
    _conversation.add({
      'role': 'user',
      'text': userMessage,
    });

    _conversation.add({
      'role': 'assistant',
      'text': assistantMessage,
    });

    // Keep only the latest 12 messages for AI.
    if (_conversation.length > 12) {
      _conversation.removeRange(
        0,
        _conversation.length - 12,
      );
    }
  }

  // ===========================================================
  // COMMAND HISTORY
  // ===========================================================

  String? _handleCommandHistory(
    String message,
  ) {
    final text =
        message.toLowerCase().trim();

    // ---------------------------------------------------------
    // HOW MANY COMMANDS?
    // ---------------------------------------------------------

    if (text.contains('how many commands') ||
        text.contains(
          'how many commands have i given',
        ) ||
        text.contains(
          'how many commands did i give',
        )) {
      if (_commandHistory.isEmpty) {
        return 'You haven’t given me any commands yet.';
      }

      return 'You have given me '
          '${_commandHistory.length} '
          'commands so far.';
    }

    // ---------------------------------------------------------
    // LAST COMMAND
    // ---------------------------------------------------------

    if (text.contains('last command') ||
        text.contains('my last command')) {
      if (_commandHistory.isEmpty) {
        return 'You haven’t given me any commands yet.';
      }

      return 'Your last command was: '
          '"${_commandHistory.last}".';
    }

    // ---------------------------------------------------------
    // LIST ALL COMMANDS
    // ---------------------------------------------------------

    if (text.contains('list my commands') ||
        text.contains('list all my commands') ||
        text.contains('show my commands') ||
        text.contains('show all my commands') ||
        text.contains(
          'what commands have i given',
        )) {
      if (_commandHistory.isEmpty) {
        return 'You haven’t given me any commands yet.';
      }

      final buffer =
          StringBuffer();

      buffer.writeln(
        'Here are your commands so far:',
      );

      for (
        int i = 0;
        i < _commandHistory.length;
        i++
      ) {
        buffer.writeln(
          '${i + 1}. '
          '${_commandHistory[i]}',
        );
      }

      return buffer
          .toString()
          .trim();
    }

    // ---------------------------------------------------------
    // NUMERIC ORDINAL
    // ---------------------------------------------------------

    final ordinalMatch =
        RegExp(
          r'\b(\d+)(?:st|nd|rd|th)\s+command\b',
        ).firstMatch(text);

    if (ordinalMatch != null) {
      final number =
          int.tryParse(
        ordinalMatch.group(1)!,
      );

      if (number == null ||
          number <= 0) {
        return 'I couldn’t determine which command you mean.';
      }

      return _getCommandByNumber(
        number,
      );
    }

    // ---------------------------------------------------------
    // WORD ORDINAL
    // ---------------------------------------------------------

    final wordNumbers =
        <String, int>{
      'first': 1,
      'second': 2,
      'third': 3,
      'fourth': 4,
      'fifth': 5,
      'sixth': 6,
      'seventh': 7,
      'eighth': 8,
      'ninth': 9,
      'tenth': 10,
      'eleventh': 11,
      'twelfth': 12,
      'thirteenth': 13,
      'fourteenth': 14,
      'fifteenth': 15,
      'sixteenth': 16,
      'seventeenth': 17,
      'eighteenth': 18,
      'nineteenth': 19,
      'twentieth': 20,
    };

    for (
      final entry
      in wordNumbers.entries
    ) {
      if (text.contains(
        '${entry.key} command',
      )) {
        return _getCommandByNumber(
          entry.value,
        );
      }
    }

    return null;
  }

  // ===========================================================
  // GET SPECIFIC COMMAND
  // ===========================================================

  String _getCommandByNumber(
    int number,
  ) {
    if (_commandHistory.isEmpty) {
      return 'You haven’t given me any commands yet.';
    }

    if (number >
        _commandHistory.length) {
      return 'You haven’t given me a '
          '$number${_ordinalSuffix(number)} '
          'command yet. '
          'You have given me '
          '${_commandHistory.length} '
          'commands so far.';
    }

    final command =
        _commandHistory[number - 1];

    return 'Your '
        '$number${_ordinalSuffix(number)} '
        'command was: '
        '"$command".';
  }

  // ===========================================================
  // ORDINAL SUFFIX
  // ===========================================================

  String _ordinalSuffix(
    int number,
  ) {
    if (number % 100 >= 11 &&
        number % 100 <= 13) {
      return 'th';
    }

    switch (number % 10) {
      case 1:
        return 'st';

      case 2:
        return 'nd';

      case 3:
        return 'rd';

      default:
        return 'th';
    }
  }

  // ===========================================================
  // CLEAR SESSION
  // ===========================================================

  void clearConversation() {
    _conversation.clear();
    _commandHistory.clear();
  }
}