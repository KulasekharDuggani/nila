import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../settings/services/nila_profile_preferences_service.dart';

class OllamaAvatarSpec {
  final String title;
  final String bgStart;
  final String bgEnd;
  final String accentColor;
  final String skinTone;
  final String hairColor;
  final String outfitColor;
  final String eyeColor;
  final String hairStyle;
  final String accessory;
  final String expression;
  final String auraPattern;
  final String outfitStyle;

  const OllamaAvatarSpec({
    required this.title,
    required this.bgStart,
    required this.bgEnd,
    required this.accentColor,
    required this.skinTone,
    required this.hairColor,
    required this.outfitColor,
    required this.eyeColor,
    required this.hairStyle,
    required this.accessory,
    required this.expression,
    required this.auraPattern,
    required this.outfitStyle,
  });

  static final RegExp _hexRegex = RegExp(r'^#[0-9A-Fa-f]{6}$');

  static String _sanitizeHex(Object? raw, String fallback) {
    if (raw is String) {
      final trimmed = raw.trim();
      final normalized = trimmed.startsWith('#') ? trimmed : '#$trimmed';
      if (_hexRegex.hasMatch(normalized)) {
        return normalized.toUpperCase();
      }
    }
    return fallback;
  }

  static String _sanitizeEnum(
    Object? raw,
    List<String> allowed,
    String fallback,
  ) {
    if (raw is String) {
      final normalized = raw.trim().toLowerCase().replaceAll(' ', '_');
      if (allowed.contains(normalized)) {
        return normalized;
      }
    }
    return fallback;
  }

  factory OllamaAvatarSpec.fromJson(
    Map<String, dynamic> json, {
    required NilaAvatarGender gender,
  }) {
    final defaultHair = switch (gender) {
      NilaAvatarGender.female => 'long',
      NilaAvatarGender.male => 'short',
      NilaAvatarGender.neutral => 'bob',
    };

    return OllamaAvatarSpec(
      title: (json['title'] is String && (json['title'] as String).trim().isNotEmpty)
          ? (json['title'] as String).trim()
          : 'AI Persona',
      bgStart: _sanitizeHex(json['bgStart'], '#0F172A'),
      bgEnd: _sanitizeHex(json['bgEnd'], '#1E3A8A'),
      accentColor: _sanitizeHex(json['accentColor'], '#38BDF8'),
      skinTone: _sanitizeHex(json['skinTone'], '#F1C27D'),
      hairColor: _sanitizeHex(json['hairColor'], '#1F2937'),
      outfitColor: _sanitizeHex(json['outfitColor'], '#2979FF'),
      eyeColor: _sanitizeHex(json['eyeColor'], '#0F172A'),
      hairStyle: _sanitizeEnum(
        json['hairStyle'],
        const ['short', 'long', 'curly', 'bob', 'spiky', 'bun', 'hood', 'bald'],
        defaultHair,
      ),
      accessory: _sanitizeEnum(
        json['accessory'],
        const [
          'none',
          'glasses',
          'sunglasses',
          'headphones',
          'visor',
          'halo',
          'crown',
          'earrings',
        ],
        'none',
      ),
      expression: _sanitizeEnum(
        json['expression'],
        const ['smile', 'calm', 'confident', 'wink', 'excited'],
        'smile',
      ),
      auraPattern: _sanitizeEnum(
        json['auraPattern'],
        const ['rings', 'stars', 'grid', 'waves', 'glow'],
        'rings',
      ),
      outfitStyle: _sanitizeEnum(
        json['outfitStyle'],
        const ['hoodie', 'jacket', 'collar', 'cyber_suit'],
        'hoodie',
      ),
    );
  }
}

class OllamaGeneratedAvatar {
  final OllamaAvatarSpec spec;
  final String svg;
  final String dataUri;
  final String modelUsed;

  const OllamaGeneratedAvatar({
    required this.spec,
    required this.svg,
    required this.dataUri,
    required this.modelUsed,
  });
}

class OllamaAvatarService {
  OllamaAvatarService._();

  static final OllamaAvatarService instance = OllamaAvatarService._();

  static const String defaultBaseUrl = 'http://127.0.0.1:11434';
  static const String defaultModel = 'gemma3:latest';

  static const List<OllamaAvatarSpec> templateAvatars = [
    OllamaAvatarSpec(
      title: 'Neon Cyber',
      bgStart: '#0F172A',
      bgEnd: '#1D4ED8',
      accentColor: '#38BDF8',
      skinTone: '#F1C27D',
      hairColor: '#1E293B',
      outfitColor: '#0284C7',
      eyeColor: '#0F172A',
      hairStyle: 'spiky',
      accessory: 'visor',
      expression: 'confident',
      auraPattern: 'grid',
      outfitStyle: 'cyber_suit',
    ),
    OllamaAvatarSpec(
      title: 'Aurora',
      bgStart: '#311042',
      bgEnd: '#7C3AED',
      accentColor: '#F472B6',
      skinTone: '#FFDBAC',
      hairColor: '#4C1D95',
      outfitColor: '#9333EA',
      eyeColor: '#1E1B4B',
      hairStyle: 'long',
      accessory: 'earrings',
      expression: 'smile',
      auraPattern: 'stars',
      outfitStyle: 'collar',
    ),
    OllamaAvatarSpec(
      title: 'Studio Beats',
      bgStart: '#111827',
      bgEnd: '#0F766E',
      accentColor: '#34D399',
      skinTone: '#C68642',
      hairColor: '#111827',
      outfitColor: '#059669',
      eyeColor: '#0F172A',
      hairStyle: 'curly',
      accessory: 'headphones',
      expression: 'wink',
      auraPattern: 'waves',
      outfitStyle: 'hoodie',
    ),
    OllamaAvatarSpec(
      title: 'Space Explorer',
      bgStart: '#090D16',
      bgEnd: '#1E3A8A',
      accentColor: '#FACC15',
      skinTone: '#E0AC69',
      hairColor: '#374151',
      outfitColor: '#2563EB',
      eyeColor: '#0F172A',
      hairStyle: 'short',
      accessory: 'glasses',
      expression: 'excited',
      auraPattern: 'stars',
      outfitStyle: 'cyber_suit',
    ),
    OllamaAvatarSpec(
      title: 'Minimal Zen',
      bgStart: '#0B132B',
      bgEnd: '#1C2541',
      accentColor: '#5BC0BE',
      skinTone: '#F1C27D',
      hairColor: '#1F2937',
      outfitColor: '#3A506B',
      eyeColor: '#0B132B',
      hairStyle: 'bun',
      accessory: 'halo',
      expression: 'calm',
      auraPattern: 'rings',
      outfitStyle: 'hoodie',
    ),
    OllamaAvatarSpec(
      title: 'Royal Gold',
      bgStart: '#1F140E',
      bgEnd: '#78350F',
      accentColor: '#FBBF24',
      skinTone: '#8D5524',
      hairColor: '#111827',
      outfitColor: '#B45309',
      eyeColor: '#111827',
      hairStyle: 'short',
      accessory: 'crown',
      expression: 'confident',
      auraPattern: 'glow',
      outfitStyle: 'jacket',
    ),
    OllamaAvatarSpec(
      title: 'Sunset Shades',
      bgStart: '#4C0519',
      bgEnd: '#EA580C',
      accentColor: '#FDBA74',
      skinTone: '#FFDBAC',
      hairColor: '#7C2D12',
      outfitColor: '#C2410C',
      eyeColor: '#111827',
      hairStyle: 'bob',
      accessory: 'sunglasses',
      expression: 'smile',
      auraPattern: 'waves',
      outfitStyle: 'jacket',
    ),
    OllamaAvatarSpec(
      title: 'Shadow Hood',
      bgStart: '#09090B',
      bgEnd: '#27272A',
      accentColor: '#2979FF',
      skinTone: '#E0AC69',
      hairColor: '#18181B',
      outfitColor: '#1E293B',
      eyeColor: '#09090B',
      hairStyle: 'hood',
      accessory: 'none',
      expression: 'calm',
      auraPattern: 'rings',
      outfitStyle: 'hoodie',
    ),
    OllamaAvatarSpec(
      title: 'Emerald Spark',
      bgStart: '#064E3B',
      bgEnd: '#047857',
      accentColor: '#A7F3D0',
      skinTone: '#C68642',
      hairColor: '#064E3B',
      outfitColor: '#10B981',
      eyeColor: '#022C22',
      hairStyle: 'bob',
      accessory: 'glasses',
      expression: 'smile',
      auraPattern: 'glow',
      outfitStyle: 'collar',
    ),
  ];

  static String dataUriForSpec(OllamaAvatarSpec spec) {
    final svg = buildAvatarSvg(spec);
    return 'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';
  }

  static const String _baseUrlKey = 'nila_ollama_base_url';
  static const String _modelKey = 'nila_ollama_avatar_model';

  Future<String> getSavedBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_baseUrlKey)?.trim();
    return (saved != null && saved.isNotEmpty) ? saved : defaultBaseUrl;
  }

  Future<void> saveBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = _normalizeBaseUrl(url);
    await prefs.setString(_baseUrlKey, cleaned);
  }

  Future<String> getSavedModel() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_modelKey)?.trim();
    return (saved != null && saved.isNotEmpty) ? saved : defaultModel;
  }

  Future<void> saveModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modelKey, model.trim());
  }

  String _normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return defaultBaseUrl;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<List<String>> fetchAvailableModels(String baseUrl) async {
    final normalized = _normalizeBaseUrl(baseUrl);
    final client = HttpClient();
    try {
      final request = await client
          .getUrl(Uri.parse('$normalized/api/tags'))
          .timeout(const Duration(seconds: 4));
      final response = await request.close().timeout(const Duration(seconds: 4));
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw HttpException(
          'Ollama returned status ${response.statusCode}',
          uri: Uri.parse(normalized),
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return const [];
      }
      final models = decoded['models'];
      if (models is! List) {
        return const [];
      }

      return models
          .whereType<Map>()
          .map((item) => item['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } finally {
      client.close(force: true);
    }
  }

  Future<OllamaGeneratedAvatar> generateAvatar({
    required String baseUrl,
    required String model,
    required String userPrompt,
    required NilaAvatarGender gender,
  }) async {
    final normalized = _normalizeBaseUrl(baseUrl);
    final chosenModel = model.trim().isEmpty ? defaultModel : model.trim();
    final genderHint = switch (gender) {
      NilaAvatarGender.female => 'female',
      NilaAvatarGender.male => 'male',
      NilaAvatarGender.neutral => 'androgynous / non-binary',
    };

    final instruction = '''
Design a stylish, vibrant digital portrait avatar JSON for a user.
User prompt: "${userPrompt.trim().isEmpty ? 'modern futuristic friendly AI portrait' : userPrompt.trim()}"
Gender preference: $genderHint

Return ONLY valid JSON with these exact keys:
{
  "title": "short 2-3 word persona title",
  "bgStart": "#RRGGBB",
  "bgEnd": "#RRGGBB",
  "accentColor": "#RRGGBB",
  "skinTone": "#RRGGBB",
  "hairColor": "#RRGGBB",
  "outfitColor": "#RRGGBB",
  "eyeColor": "#RRGGBB",
  "hairStyle": "one of: short, long, curly, bob, spiky, bun, hood, bald",
  "accessory": "one of: none, glasses, sunglasses, headphones, visor, halo, crown, earrings",
  "expression": "one of: smile, calm, confident, wink, excited",
  "auraPattern": "one of: rings, stars, grid, waves, glow",
  "outfitStyle": "one of: hoodie, jacket, collar, cyber_suit"
}
''';

    final client = HttpClient();
    try {
      final request = await client
          .postUrl(Uri.parse('$normalized/api/generate'))
          .timeout(const Duration(seconds: 10));
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'model': chosenModel,
          'prompt': instruction,
          'format': 'json',
          'stream': false,
        }),
      );

      final response =
          await request.close().timeout(const Duration(seconds: 45));
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw HttpException(
          'Ollama error (${response.statusCode}): $body',
          uri: Uri.parse(normalized),
        );
      }

      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final rawResponse = decoded['response']?.toString() ?? '{}';
      final specMap = jsonDecode(rawResponse) as Map<String, dynamic>;
      final spec = OllamaAvatarSpec.fromJson(specMap, gender: gender);
      final svg = buildAvatarSvg(spec);
      final dataUri =
          'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';

      return OllamaGeneratedAvatar(
        spec: spec,
        svg: svg,
        dataUri: dataUri,
        modelUsed: chosenModel,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Renders a clean, layered 200x200 SVG illustration from [spec].
  static String buildAvatarSvg(OllamaAvatarSpec spec) {
    final bgPattern = switch (spec.auraPattern) {
      'stars' => '''
        <circle cx="34" cy="40" r="3" fill="${spec.accentColor}" opacity="0.7"/>
        <circle cx="166" cy="48" r="2.5" fill="#FFFFFF" opacity="0.75"/>
        <circle cx="152" cy="144" r="3.5" fill="${spec.accentColor}" opacity="0.55"/>
        <circle cx="44" cy="138" r="2" fill="#FFFFFF" opacity="0.65"/>
        <path d="M162 28 L165 34 L171 37 L165 40 L162 46 L159 40 L153 37 L159 34 Z" fill="${spec.accentColor}" opacity="0.75"/>
      ''',
      'grid' => '''
        <line x1="0" y1="50" x2="200" y2="50" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
        <line x1="0" y1="100" x2="200" y2="100" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
        <line x1="0" y1="150" x2="200" y2="150" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
        <line x1="50" y1="0" x2="50" y2="200" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
        <line x1="100" y1="0" x2="100" y2="200" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
        <line x1="150" y1="0" x2="150" y2="200" stroke="${spec.accentColor}" stroke-width="1" opacity="0.18"/>
      ''',
      'waves' => '''
        <path d="M0 148 Q50 132 100 148 T200 148" fill="none" stroke="${spec.accentColor}" stroke-width="3" opacity="0.28"/>
        <path d="M0 165 Q50 149 100 165 T200 165" fill="none" stroke="#FFFFFF" stroke-width="2" opacity="0.2"/>
      ''',
      'glow' => '''
        <circle cx="100" cy="96" r="68" fill="${spec.accentColor}" opacity="0.2"/>
        <circle cx="100" cy="96" r="50" fill="#FFFFFF" opacity="0.08"/>
      ''',
      _ => '''
        <circle cx="100" cy="100" r="78" fill="none" stroke="${spec.accentColor}" stroke-width="2" opacity="0.28"/>
        <circle cx="100" cy="100" r="62" fill="none" stroke="#FFFFFF" stroke-width="1.5" opacity="0.18"/>
      ''',
    };

    final backHair = switch (spec.hairStyle) {
      'long' =>
        '<path d="M56 90 C50 145 52 178 62 190 L138 190 C148 178 150 145 144 90 C140 50 60 50 56 90 Z" fill="${spec.hairColor}"/>',
      'bob' =>
        '<path d="M56 88 C52 126 56 146 68 154 L132 154 C144 146 148 126 144 88 C140 50 60 50 56 88 Z" fill="${spec.hairColor}"/>',
      'curly' => '''
        <circle cx="62" cy="86" r="20" fill="${spec.hairColor}"/>
        <circle cx="138" cy="86" r="20" fill="${spec.hairColor}"/>
        <circle cx="58" cy="112" r="18" fill="${spec.hairColor}"/>
        <circle cx="142" cy="112" r="18" fill="${spec.hairColor}"/>
      ''',
      'bun' =>
        '<circle cx="100" cy="36" r="18" fill="${spec.hairColor}"/>',
      _ => '',
    };

    final outfitSvg = switch (spec.outfitStyle) {
      'jacket' => '''
        <path d="M36 200 C40 162 66 150 100 150 C134 150 160 162 164 200 Z" fill="${spec.outfitColor}"/>
        <path d="M84 152 L100 198 L116 152 Z" fill="#FFFFFF" opacity="0.9"/>
        <path d="M74 152 L88 184 L82 152 Z" fill="${spec.accentColor}"/>
        <path d="M126 152 L112 184 L118 152 Z" fill="${spec.accentColor}"/>
      ''',
      'collar' => '''
        <path d="M36 200 C40 162 66 150 100 150 C134 150 160 162 164 200 Z" fill="${spec.outfitColor}"/>
        <path d="M82 150 L100 172 L118 150" fill="none" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round"/>
      ''',
      'cyber_suit' => '''
        <path d="M36 200 C40 160 68 148 100 148 C132 148 160 160 164 200 Z" fill="${spec.outfitColor}"/>
        <path d="M62 166 L100 182 L138 166" fill="none" stroke="${spec.accentColor}" stroke-width="3.5" stroke-linecap="round"/>
        <circle cx="100" cy="182" r="5" fill="${spec.accentColor}"/>
      ''',
      _ => '''
        <path d="M36 200 C40 162 66 150 100 150 C134 150 160 162 164 200 Z" fill="${spec.outfitColor}"/>
        <path d="M72 156 Q100 172 128 156" fill="none" stroke="${spec.accentColor}" stroke-width="4" stroke-linecap="round"/>
      ''',
    };

    final eyesSvg = switch (spec.expression) {
      'wink' => '''
        <circle cx="82" cy="96" r="4.5" fill="${spec.eyeColor}"/>
        <circle cx="83.5" cy="94.5" r="1.4" fill="#FFFFFF"/>
        <path d="M111 96 Q118 90 125 96" fill="none" stroke="${spec.eyeColor}" stroke-width="3" stroke-linecap="round"/>
      ''',
      'calm' => '''
        <path d="M76 96 Q82 100 88 96" fill="none" stroke="${spec.eyeColor}" stroke-width="3" stroke-linecap="round"/>
        <path d="M112 96 Q118 100 124 96" fill="none" stroke="${spec.eyeColor}" stroke-width="3" stroke-linecap="round"/>
      ''',
      _ => '''
        <circle cx="82" cy="96" r="4.5" fill="${spec.eyeColor}"/>
        <circle cx="118" cy="96" r="4.5" fill="${spec.eyeColor}"/>
        <circle cx="83.5" cy="94.5" r="1.4" fill="#FFFFFF"/>
        <circle cx="119.5" cy="94.5" r="1.4" fill="#FFFFFF"/>
      ''',
    };

    final mouthSvg = switch (spec.expression) {
      'excited' =>
        '<path d="M88 118 Q100 132 112 118 Z" fill="#FFFFFF" stroke="#8B3A3A" stroke-width="2"/>',
      'calm' =>
        '<path d="M90 120 Q100 124 110 120" fill="none" stroke="#6B3E2E" stroke-width="2.6" stroke-linecap="round"/>',
      'confident' =>
        '<path d="M89 121 Q102 126 113 117" fill="none" stroke="#6B3E2E" stroke-width="2.8" stroke-linecap="round"/>',
      _ =>
        '<path d="M88 118 Q100 129 112 118" fill="none" stroke="#6B3E2E" stroke-width="2.8" stroke-linecap="round"/>',
    };

    final frontHair = switch (spec.hairStyle) {
      'bald' => '',
      'spiky' => '''
        <path d="M58 84 L66 48 L84 64 L100 38 L116 64 L134 48 L142 84 C132 66 68 66 58 84 Z" fill="${spec.hairColor}"/>
      ''',
      'curly' => '''
        <circle cx="72" cy="60" r="16" fill="${spec.hairColor}"/>
        <circle cx="100" cy="54" r="18" fill="${spec.hairColor}"/>
        <circle cx="128" cy="60" r="16" fill="${spec.hairColor}"/>
      ''',
      'hood' => '''
        <path d="M52 104 C50 48 150 48 148 104 C144 68 56 68 52 104 Z" fill="${spec.outfitColor}"/>
      ''',
      'long' || 'bob' || 'bun' => '''
        <path d="M58 92 C58 50 142 50 142 92 C128 66 86 64 58 92 Z" fill="${spec.hairColor}"/>
      ''',
      _ => '''
        <path d="M59 88 C60 50 140 50 141 88 C126 64 74 64 59 88 Z" fill="${spec.hairColor}"/>
      ''',
    };

    final accessorySvg = switch (spec.accessory) {
      'glasses' => '''
        <rect x="69" y="86" width="24" height="18" rx="6" fill="none" stroke="#E2E8F0" stroke-width="2.5"/>
        <rect x="107" y="86" width="24" height="18" rx="6" fill="none" stroke="#E2E8F0" stroke-width="2.5"/>
        <line x1="93" y1="95" x2="107" y2="95" stroke="#E2E8F0" stroke-width="2.5"/>
      ''',
      'sunglasses' => '''
        <rect x="68" y="86" width="26" height="18" rx="6" fill="#0F172A" stroke="${spec.accentColor}" stroke-width="2"/>
        <rect x="106" y="86" width="26" height="18" rx="6" fill="#0F172A" stroke="${spec.accentColor}" stroke-width="2"/>
        <line x1="94" y1="94" x2="106" y2="94" stroke="${spec.accentColor}" stroke-width="2"/>
      ''',
      'visor' => '''
        <rect x="65" y="84" width="70" height="20" rx="10" fill="${spec.accentColor}" opacity="0.72" stroke="#FFFFFF" stroke-width="2"/>
      ''',
      'headphones' => '''
        <path d="M56 96 C56 44 144 44 144 96" fill="none" stroke="${spec.accentColor}" stroke-width="6" stroke-linecap="round"/>
        <rect x="48" y="84" width="12" height="28" rx="6" fill="${spec.accentColor}"/>
        <rect x="140" y="84" width="12" height="28" rx="6" fill="${spec.accentColor}"/>
      ''',
      'halo' => '''
        <ellipse cx="100" cy="34" rx="34" ry="8" fill="none" stroke="#FDE047" stroke-width="4"/>
      ''',
      'crown' => '''
        <path d="M72 56 L78 34 L92 46 L100 30 L108 46 L122 34 L128 56 Z" fill="#FACC15"/>
      ''',
      'earrings' => '''
        <circle cx="58" cy="112" r="4" fill="${spec.accentColor}"/>
        <circle cx="142" cy="112" r="4" fill="${spec.accentColor}"/>
      ''',
      _ => '',
    };

    return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="${spec.bgStart}"/>
      <stop offset="100%" stop-color="${spec.bgEnd}"/>
    </linearGradient>
  </defs>
  <rect width="200" height="200" fill="url(#bg)"/>
  $bgPattern
  $backHair
  $outfitSvg
  <rect x="88" y="128" width="24" height="26" rx="10" fill="${spec.skinTone}"/>
  <circle cx="60" cy="100" r="8" fill="${spec.skinTone}"/>
  <circle cx="140" cy="100" r="8" fill="${spec.skinTone}"/>
  <ellipse cx="100" cy="98" rx="40" ry="44" fill="${spec.skinTone}"/>
  <path d="M74 84 Q82 80 89 84" fill="none" stroke="${spec.hairColor}" stroke-width="2.5" stroke-linecap="round"/>
  <path d="M111 84 Q118 80 126 84" fill="none" stroke="${spec.hairColor}" stroke-width="2.5" stroke-linecap="round"/>
  $eyesSvg
  <path d="M98 102 Q100 109 103 108" fill="none" stroke="#8D5524" stroke-width="1.8" stroke-linecap="round" opacity="0.45"/>
  $mouthSvg
  $frontHair
  $accessorySvg
</svg>
''';
  }
}
