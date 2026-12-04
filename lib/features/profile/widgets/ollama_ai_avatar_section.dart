import 'package:flutter/material.dart';

import '../../../app/theme/nila_colors.dart';
import '../../../app/theme/nila_spacing.dart';
import '../../../app/theme/nila_text_style.dart';
import '../../../app/widgets/nila_user_avatar.dart';
import '../../settings/services/nila_profile_preferences_service.dart';
import '../services/ollama_avatar_service.dart';

/// Opens a modal sheet where users can pick a ready-made AI avatar template
/// or generate a custom AI avatar using their laptop's Ollama service.
Future<void> showAiAvatarCreatorSheet({
  required BuildContext context,
  required NilaAvatarGender gender,
  required Future<void> Function(String dataUri) onApplyAvatar,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: NilaColors.surfaceElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        builder: (_, scrollController) {
          return _AiAvatarCreatorContent(
            gender: gender,
            scrollController: scrollController,
            onApplyAvatar: (dataUri) async {
              await onApplyAvatar(dataUri);
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
            },
          );
        },
      );
    },
  );
}

class _AiAvatarCreatorContent extends StatefulWidget {
  final NilaAvatarGender gender;
  final ScrollController scrollController;
  final Future<void> Function(String dataUri) onApplyAvatar;

  const _AiAvatarCreatorContent({
    required this.gender,
    required this.scrollController,
    required this.onApplyAvatar,
  });

  @override
  State<_AiAvatarCreatorContent> createState() =>
      _AiAvatarCreatorContentState();
}

class _AiAvatarCreatorContentState extends State<_AiAvatarCreatorContent> {
  final OllamaAvatarService _ollamaService = OllamaAvatarService.instance;
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _promptController = TextEditingController();

  List<String> _models = const [];
  String _selectedModel = OllamaAvatarService.defaultModel;
  bool _isCheckingServer = false;
  bool _isGenerating = false;
  bool _serverConnected = false;
  bool _showServerSettings = false;
  String? _statusMessage;

  String? _selectedDataUri;
  String? _selectedTitle;

  @override
  void initState() {
    super.initState();
    final firstTemplate = OllamaAvatarService.templateAvatars.first;
    _selectedDataUri = OllamaAvatarService.dataUriForSpec(firstTemplate);
    _selectedTitle = firstTemplate.title;
    _initOllama();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _initOllama() async {
    final savedUrl = await _ollamaService.getSavedBaseUrl();
    final savedModel = await _ollamaService.getSavedModel();
    if (!mounted) return;
    setState(() {
      _urlController.text = savedUrl;
      _selectedModel = savedModel;
    });
    await _refreshModels(silent: true);
  }

  Future<void> _refreshModels({bool silent = false}) async {
    final baseUrl = _urlController.text.trim();
    if (baseUrl.isEmpty) return;

    setState(() {
      _isCheckingServer = true;
      if (!silent) _statusMessage = null;
    });

    try {
      await _ollamaService.saveBaseUrl(baseUrl);
      final models = await _ollamaService.fetchAvailableModels(baseUrl);
      if (!mounted) return;

      var nextModel = _selectedModel;
      if (models.isNotEmpty && !models.contains(nextModel)) {
        nextModel = models.first;
        await _ollamaService.saveModel(nextModel);
      }

      setState(() {
        _models = models;
        _selectedModel = nextModel;
        _serverConnected = true;
        if (!silent) {
          _statusMessage = models.isEmpty
              ? 'Connected to Ollama, but no models are installed.'
              : 'Connected to Ollama (${models.length} models ready).';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _serverConnected = false;
        _models = const [];
        if (!silent) {
          _statusMessage =
              'Could not reach Ollama at $baseUrl. Ensure Ollama is running on your laptop.';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingServer = false;
        });
      }
    }
  }

  Future<void> _generateWithOllama() async {
    FocusScope.of(context).unfocus();
    final baseUrl = _urlController.text.trim();
    setState(() {
      _isGenerating = true;
      _statusMessage = null;
    });

    try {
      await _ollamaService.saveBaseUrl(baseUrl);
      await _ollamaService.saveModel(_selectedModel);

      final result = await _ollamaService.generateAvatar(
        baseUrl: baseUrl,
        model: _selectedModel,
        userPrompt: _promptController.text,
        gender: widget.gender,
      );

      if (!mounted) return;
      setState(() {
        _selectedDataUri = result.dataUri;
        _selectedTitle = result.spec.title;
        _serverConnected = true;
        _statusMessage =
            'Generated "${result.spec.title}" with ${result.modelUsed}.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _serverConnected = false;
        _statusMessage =
            'Ollama generation failed. Check connection ($baseUrl).';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modelItems = _models.isNotEmpty
        ? _models
        : <String>{
            _selectedModel,
            'gemma3:latest',
            'llama3.2:latest',
          }.toList();

    return SafeArea(
      top: false,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(
          NilaSpacing.lg,
          NilaSpacing.md,
          NilaSpacing.lg,
          MediaQuery.of(context).viewInsets.bottom + NilaSpacing.lg,
        ),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: NilaColors.textMuted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: NilaSpacing.md),
          Row(
            children: [
               Expanded(
                child: Text(
                  'Create AI Avatar',
                  style: NilaTextStyles.sectionTitle,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _showServerSettings = !_showServerSettings;
                  });
                },
                tooltip: 'Ollama server settings',
                icon: Icon(
                  _showServerSettings
                      ? Icons.expand_less
                      : Icons.tune_outlined,
                  color: NilaColors.textSecondary,
                ),
              ),
            ],
          ),

          // Preview + Apply
          if (_selectedDataUri != null)
            Container(
              padding: const EdgeInsets.all(NilaSpacing.md),
              decoration: BoxDecoration(
                color: NilaColors.surface,
                borderRadius: BorderRadius.circular(NilaSpacing.cardRadius),
              ),
              child: Row(
                children: [
                  NilaUserAvatar(
                    preferences: NilaProfilePreferences(
                      gender: widget.gender,
                      avatarUrl: _selectedDataUri,
                    ),
                    size: 72,
                    showEditBadge: false,
                  ),
                  const SizedBox(width: NilaSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedTitle ?? 'AI Avatar',
                          style: NilaTextStyles.sectionTitle,
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 38,
                          child: FilledButton(
                            onPressed: () =>
                                widget.onApplyAvatar(_selectedDataUri!),
                            style: FilledButton.styleFrom(
                              backgroundColor: NilaColors.safetyGreen,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text(
                              'Use This Avatar',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: NilaSpacing.lg),

          // Ready-made AI Avatar Templates
           Text(
            'Template AI Avatars',
            style: NilaTextStyles.sectionTitle,
          ),
          const SizedBox(height: 4),
           Text(
            'Pick a template directly, or generate a custom one with Ollama below.',
            style: NilaTextStyles.caption,
          ),
          const SizedBox(height: NilaSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: OllamaAvatarService.templateAvatars.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.88,
            ),
            itemBuilder: (context, index) {
              final spec = OllamaAvatarService.templateAvatars[index];
              final uri = OllamaAvatarService.dataUriForSpec(spec);
              final isSelected = _selectedDataUri == uri;

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDataUri = uri;
                    _selectedTitle = spec.title;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: NilaColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? NilaColors.primaryBlue
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      NilaUserAvatar(
                        preferences: NilaProfilePreferences(
                          gender: widget.gender,
                          avatarUrl: uri,
                        ),
                        size: 56,
                        showEditBadge: false,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        spec.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: NilaTextStyles.caption.copyWith(
                          color: isSelected
                              ? NilaColors.textPrimary
                              : NilaColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: NilaSpacing.lg),

          // Custom Ollama AI Generator
          Row(
            children: [
               Expanded(
                child: Text(
                  'Custom AI Avatar (Ollama)',
                  style: NilaTextStyles.sectionTitle,
                ),
              ),
              Text(
                _serverConnected ? 'Connected' : 'Local AI',
                style: NilaTextStyles.caption.copyWith(
                  color: _serverConnected
                      ? NilaColors.safetyGreen
                      : NilaColors.textMuted,
                ),
              ),
            ],
          ),

          if (_showServerSettings) ...[
            const SizedBox(height: NilaSpacing.sm),
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              style:  TextStyle(color: NilaColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Ollama Server URL',
                hintText: 'http://127.0.0.1:11434',
                filled: true,
                fillColor: NilaColors.surface,
                prefixIcon: const Icon(Icons.dns_outlined),
                suffixIcon: IconButton(
                  onPressed: _isCheckingServer ? null : () => _refreshModels(),
                  icon: _isCheckingServer
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: NilaSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: modelItems.contains(_selectedModel)
                  ? _selectedModel
                  : modelItems.first,
              dropdownColor: NilaColors.surface,
              style:  TextStyle(color: NilaColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Ollama Model',
                filled: true,
                fillColor: NilaColors.surface,
                prefixIcon: const Icon(Icons.memory_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
                  borderSide: BorderSide.none,
                ),
              ),
              items: modelItems
                  .map(
                    (model) => DropdownMenuItem<String>(
                      value: model,
                      child: Text(model),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedModel = value;
                });
                _ollamaService.saveModel(value);
              },
            ),
          ],

          const SizedBox(height: NilaSpacing.sm),
          TextField(
            controller: _promptController,
            maxLines: 2,
            style:  TextStyle(color: NilaColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Describe custom AI avatar',
              hintText: 'e.g., futuristic neon style with headphones',
              filled: true,
              fillColor: NilaColors.surface,
              prefixIcon: const Icon(Icons.brush_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NilaSpacing.inputRadius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: NilaSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateWithOllama,
              style: ElevatedButton.styleFrom(
                backgroundColor: NilaColors.primaryBlue,
                foregroundColor: NilaColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(NilaSpacing.buttonRadius),
                ),
              ),
              icon: _isGenerating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                _isGenerating
                    ? 'Generating with Ollama...'
                    : 'Generate with Ollama',
                style: NilaTextStyles.button,
              ),
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: NilaSpacing.sm),
            Text(
              _statusMessage!,
              style: TextStyle(
                fontSize: 13,
                color: _serverConnected
                    ? NilaColors.safetyGreen
                    : Colors.amberAccent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
