import 'dart:math';

import '../../core/data/mock_data.dart';
import '../../core/debug/app_change_notifier.dart';
import '../../core/models/models.dart';
import '../../core/services/ai_client.dart';
import '../../core/services/app_services.dart';

class AiGuideProvider extends AppChangeNotifier {
  AiGuideProvider(this._repository, this._aiClient)
      : _conversation = _repository.loadAiConversation(),
        _profile = _repository.loadAiProfile(),
        super('AiGuideProvider');

  final AppRepository _repository;
  final AiClient _aiClient;
  final List<String> _conversation;
  AiPreferenceProfile _profile;
  bool _loading = false;
  bool _usingLiveAi = false;

  List<String> get conversation => _conversation;
  AiPreferenceProfile get profile => _profile;
  bool get loading => _loading;
  bool get usingLiveAi => _usingLiveAi;
  bool get isAiConfigured => _aiClient.isConfigured;

  Future<void> ask(String prompt) async {
    _loading = true;
    _conversation.add('You: $prompt');
    _repository.saveAiConversation(_conversation);
    notifyChange('queued AI prompt');

    await Future<void>.delayed(const Duration(milliseconds: 250));
    final remote = await _aiClient.generateRecommendation(
      prompt: prompt,
      preferences: _profile.interests,
      budget: _profile.budget,
      atmosphereTags: _profile.atmosphereTags,
      recentSignals: _profile.recentSignals,
    );
    final response =
        remote ?? MockData.aiSeedReplies[Random().nextInt(MockData.aiSeedReplies.length)];

    _usingLiveAi = remote != null;
    _conversation.add('AI Guide: $response');
    _profile = _profile.copyWith(
      recentSignals: [..._profile.recentSignals, prompt],
    );
    _repository.saveAiConversation(_conversation);
    _repository.saveAiProfile(_profile);
    _loading = false;
    notifyChange(remote != null ? 'received live AI response' : 'used fallback AI response');
  }
}
