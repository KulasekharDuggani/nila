import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nila/app/nila_app.dart';
import 'package:nila/app/theme/nila_appearance_service.dart';
import 'package:nila/app/widgets/nila_logo.dart';
import 'package:nila/features/auth/auth_screen.dart';
import 'package:nila/features/dreams/dreams_screen.dart';
import 'package:nila/features/messaging/scheduled_messages_screen.dart';
import 'package:nila/features/onboarding/state/onboarding_controller.dart';
import 'package:nila/features/onboarding/welcome_screen.dart';
import 'package:nila/features/profile/services/ollama_avatar_service.dart';
import 'package:nila/features/profile/user_profile_screen.dart';
import 'package:nila/features/profile/widgets/avatar_action_sheet.dart';
import 'package:nila/features/reminders/reminders_screen.dart';
import 'package:nila/features/notifications/nila_notification_service.dart';
import 'package:nila/features/notifications/nila_notifications_screen.dart';
import 'package:nila/features/settings/services/nila_profile_preferences_service.dart';
import 'package:nila/features/settings/services/nila_settings_preferences_service.dart';
import 'package:nila/features/settings/settings_detail_screen.dart';
import 'package:nila/features/settings/widgets/nila_profile_card.dart';
import 'package:nila/features/settings/widgets/settings_tile.dart';
import 'package:nila/main.dart';

void main() {
  test('validateSupabaseConfig catches missing and invalid values', () {
    expect(
      validateSupabaseConfig(url: '', publishableKey: ''),
      'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
    );
    expect(
      validateSupabaseConfig(url: '', publishableKey: 'key'),
      'Missing SUPABASE_URL.',
    );
    expect(
      validateSupabaseConfig(url: '/auth/v1', publishableKey: 'key'),
      contains('Invalid SUPABASE_URL'),
    );
    expect(
      validateSupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: '',
      ),
      'Missing SUPABASE_PUBLISHABLE_KEY.',
    );
    expect(
      validateSupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_publishable_123',
      ),
      isNull,
    );
  });

  testWidgets(
    'NilaApp shows configuration screen when configurationError is set',
    (tester) async {
      await tester.pumpWidget(
        const NilaApp(
          configurationError:
              'Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
        ),
      );

      expect(find.text('Configuration required.'), findsOneWidget);
      expect(
        find.text('Missing SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('welcome screen shows the NILA logo and creator credit', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(controller: OnboardingController())),
    );

    expect(find.byType(NilaLogo), findsOneWidget);
    expect(find.text('Created by Sekhar Duggani'), findsOneWidget);
  });

  testWidgets(
    'AuthScreen renders full-width biometric login button at bottom',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.text('Use biometric to login'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    },
  );

  testWidgets(
    'NilaProfileCard shows username, NILA ID, and gender AI avatar without email',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NilaProfileCard(
              username: 'sekhar',
              nilaId: 'NILA-1234ABCD',
              preferences: const NilaProfilePreferences(
                gender: NilaAvatarGender.female,
              ),
              onAvatarTap: () {},
              onCardTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('@sekhar'), findsOneWidget);
      expect(find.text('NILA-1234ABCD'), findsOneWidget);
      expect(find.byIcon(Icons.face_3_rounded), findsOneWidget);
      expect(find.text('Avatar & Gender'), findsNothing);
    },
  );

  testWidgets('settings tiles have no arrows and long usernames fit fully', (
    tester,
  ) async {
    const longUsername = '@a_very_long_username_that_should_remain_visible';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const SettingsTile(icon: Icons.settings, title: 'Settings item'),
              NilaProfileCard(
                username: longUsername.substring(1),
                nilaId: 'NILA-1234ABCD',
                preferences: const NilaProfilePreferences(),
                onAvatarTap: () {},
                onCardTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    expect(find.text(longUsername), findsOneWidget);

    final username = tester.widget<Text>(find.text(longUsername));
    expect(username.maxLines, 1);
    expect(username.overflow, isNot(TextOverflow.ellipsis));
    expect(
      find.ancestor(
        of: find.text(longUsername),
        matching: find.byType(FittedBox),
      ),
      findsOneWidget,
    );
  });

  testWidgets('UserProfileScreen displays personal details sections', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MaterialApp(home: UserProfileScreen(controller: OnboardingController())),
    );
    await tester.pumpAndSettle();

    expect(find.text('User Profile'), findsOneWidget);
    expect(find.text('Capture or Upload Photo'), findsOneWidget);
    expect(find.text('AI AVATAR STUDIO'), findsNothing);
    expect(find.text('Create AI Avatar (Ollama)'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('ACCOUNT DETAILS'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ACCOUNT DETAILS'), findsOneWidget);
    expect(find.text('Bio / About You'), findsOneWidget);
    expect(find.text('Profile Picture URL (optional)'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('PERSONAL DETAILS'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PERSONAL DETAILS'), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Others'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Save Profile Details'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Save Profile Details'), findsOneWidget);
  });

  testWidgets('avatar picture sheet opens ready-made AI avatar templates', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    String? appliedAvatar;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showNilaAvatarActionsSheet(
                context: context,
                preferences: const NilaProfilePreferences(),
                onImageSaved: (dataUri) async {
                  appliedAvatar = dataUri;
                },
              ),
              child: const Text('Open avatar options'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open avatar options'));
    await tester.pumpAndSettle();
    expect(find.text('Capture image'), findsOneWidget);
    expect(find.text('Upload image'), findsOneWidget);
    expect(find.text('Create AI avatar'), findsOneWidget);

    await tester.tap(find.text('Create AI avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Template AI Avatars'), findsOneWidget);
    expect(find.text('Neon Cyber'), findsNWidgets(2));

    await tester.tap(find.text('Use This Avatar'));
    await tester.pumpAndSettle();
    expect(appliedAvatar, startsWith('data:image/svg+xml;base64,'));
  });

  testWidgets(
    'DreamsScreen removes header add icon and places Add dream in empty state',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const MaterialApp(home: DreamsScreen()));
      await tester.pumpAndSettle();

      final titleWidget = tester.widget<Text>(find.text('Dreams'));
      expect(titleWidget.style?.fontWeight, FontWeight.w700);

      // Header has no + button, and FAB is hidden when there are no dreams.
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.add),
        ),
        findsNothing,
      );

      // Add button appears below 'No dreams yet' and its subtext.
      expect(find.text('No dreams yet'), findsOneWidget);
      expect(
        find.text('When you remember a dream, save it here.'),
        findsOneWidget,
      );
      expect(find.text('Add dream'), findsOneWidget);
    },
  );

  test(
    'OllamaAvatarService builds valid SVG and sanitizes invalid spec values',
    () {
      final spec = OllamaAvatarSpec.fromJson({
        'title': 'Cyber Pilot',
        'bgStart': '#112233',
        'bgEnd': 'invalid',
        'hairStyle': 'spiky',
        'accessory': 'visor',
        'expression': 'confident',
      }, gender: NilaAvatarGender.male);

      expect(spec.title, 'Cyber Pilot');
      expect(spec.bgStart, '#112233');
      expect(spec.bgEnd, '#1E3A8A');
      expect(spec.hairStyle, 'spiky');
      expect(spec.accessory, 'visor');

      final svg = OllamaAvatarService.buildAvatarSvg(spec);
      expect(svg, contains('<svg'));
      expect(svg, contains('</svg>'));
      expect(svg, contains('#112233'));
    },
  );

  testWidgets(
    'ScheduledMessagesScreen template inserts text without placeholder name',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        const MaterialApp(home: ScheduledMessagesScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add App'), findsOneWidget);
      expect(find.text('Happy Birthday, x name'), findsOneWidget);

      await tester.tap(find.text('Happy Birthday, x name'));
      await tester.pump();

      final messageField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Message'),
      );
      expect(messageField.controller?.text, 'Happy Birthday ');
    },
  );

  testWidgets('RemindersScreen renders empty state and Add reminder button', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MaterialApp(home: RemindersScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('No reminders yet'), findsOneWidget);
    expect(find.text('Add reminder'), findsOneWidget);
  });

  test(
    'notification inbox hides future entries and tracks read state',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = NilaNotificationService.instance;
      final now = DateTime.now();

      await service.scheduleInboxEntry(
        id: 'reminder:due',
        title: 'Due reminder',
        body: 'A reminder',
        type: NilaNotificationType.reminder,
        receivedAt: now.subtract(const Duration(days: 1)),
      );
      await service.scheduleInboxEntry(
        id: 'reminder:future',
        title: 'Future reminder',
        body: 'A reminder',
        type: NilaNotificationType.reminder,
        receivedAt: now.add(const Duration(days: 1)),
      );

      expect((await service.getNotifications()).map((item) => item.id), [
        'reminder:due',
      ]);
      expect(await service.getUnreadCount(), 1);

      await service.markAsRead('reminder:due');

      expect(await service.getUnreadCount(), 0);
    },
  );

  testWidgets('NotificationsScreen lists all due NILA notifications', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = NilaNotificationService.instance;
    await service.scheduleInboxEntry(
      id: 'memory:due',
      title: 'A memory from this day',
      body: 'A saved memory',
      type: NilaNotificationType.memory,
      receivedAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );

    await tester.pumpWidget(const MaterialApp(home: NilaNotificationsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('A memory from this day'), findsOneWidget);
    expect(find.text('A saved memory'), findsOneWidget);
  });

  test('voice and AI settings persist per current account scope', () async {
    SharedPreferences.setMockInitialValues({});
    final service = NilaSettingsPreferencesService.instance;
    const voice = NilaVoiceSettings(
      language: 'en-GB',
      speechRate: 0.6,
      pitch: 1.2,
    );
    const ai = NilaAiSettings(
      aiEnabled: false,
      speakResponses: false,
      includeConversationContext: false,
      responseStyle: 'concise',
    );

    await service.saveVoiceSettings(voice);
    await service.saveAiSettings(ai);

    final loadedVoice = await service.loadVoiceSettings();
    final loadedAi = await service.loadAiSettings();

    expect(loadedVoice.language, voice.language);
    expect(loadedVoice.speechRate, voice.speechRate);
    expect(loadedVoice.pitch, voice.pitch);
    expect(loadedAi.aiEnabled, isFalse);
    expect(loadedAi.speakResponses, isFalse);
    expect(loadedAi.includeConversationContext, isFalse);
    expect(loadedAi.responseStyle, 'concise');
  });

  test('appearance mode persists and updates the app notifier', () async {
    SharedPreferences.setMockInitialValues({});
    final appearance = NilaAppearanceService.instance;

    await appearance.setMode(NilaThemeMode.light);

    expect(appearance.mode.value, NilaThemeMode.light);
    expect(
      (await SharedPreferences.getInstance()).getString('nila_appearance_mode'),
      'light',
    );

    await appearance.setMode(NilaThemeMode.dark);
  });

  testWidgets('Appearance settings provide dark, light, and system modes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await NilaAppearanceService.instance.setMode(NilaThemeMode.dark);

    await tester.pumpWidget(
      const MaterialApp(
        home: SettingsDetailScreen(detail: SettingsDetail.appearance),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Follow device setting'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(NilaAppearanceService.instance.mode.value, NilaThemeMode.light);

    await NilaAppearanceService.instance.setMode(NilaThemeMode.dark);
  });
}
