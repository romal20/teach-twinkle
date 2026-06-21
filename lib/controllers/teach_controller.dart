import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/teach_objects.dart';
import '../models/app_state.dart';
import '../models/teach_object.dart';
import '../services/analytics_service.dart';

const String kPrefSessionCount = 'sprout_teach_session_count';
const String kPrefInstructionsSeen = 'sprout_teach_instructions_seen';

class TeachController extends ChangeNotifier {
  int _glowLevel = 0;
  int _roundIndex = 0;
  AppState _appState = AppState.intro;
  bool _isSleeping = false;
  int _sessionCount = 0;
  bool _instructionsSeen = false;
  final List<bool> _progressStars = [false, false, false, false, false];

  // Per-round mini-celebration flag
  bool _showRoundCelebration = false;
  String _feedbackMessage = '';

  // ── Session objects (randomised each session) ─────────────────────────────
  List<TeachObject> _sessionObjects = pickSessionObjects();

  Timer? _sleepTimer;

  // static const List<String> _feedbackMessages = [
  //   'Awesome! 🌟',
  //   'Great Job! 🎉',
  //   'Fantastic! ⭐',
  //   'You Did It! 🌈',
  //   'Super Star! 💫',
  //   'Yay! 🥳',
  //   'Amazing! ✨',
  // ];

static const List<String> _feedbackMessages = [];
  // ── Getters ────────────────────────────────────────────────────────────────
  int get glowLevel => _glowLevel;
  int get roundIndex => _roundIndex;
  AppState get appState => _appState;
  bool get isSleeping => _isSleeping;
  int get sessionCount => _sessionCount;
  bool get instructionsSeen => _instructionsSeen;
  List<bool> get progressStars => List.unmodifiable(_progressStars);
  bool get showRoundCelebration => _showRoundCelebration;
  String get feedbackMessage => _feedbackMessage;
  List<TeachObject> get sessionObjects => List.unmodifiable(_sessionObjects);

  /// Current object for this round.
  TeachObject get currentObject =>
      _sessionObjects[_roundIndex.clamp(0, _sessionObjects.length - 1)];

  TeachController() {
    _loadPrefs();
  }

  // ── Prefs ──────────────────────────────────────────────────────────────────
  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _sessionCount = prefs.getInt(kPrefSessionCount) ?? 0;
      _instructionsSeen = prefs.getBool(kPrefInstructionsSeen) ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('TeachController: failed to load prefs: $e');
    }
  }

  Future<void> _persistSessionCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(kPrefSessionCount, _sessionCount);
    } catch (e) {
      debugPrint('TeachController: failed to persist session count: $e');
    }
  }

  Future<void> _persistInstructionsSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kPrefInstructionsSeen, true);
    } catch (e) {
      debugPrint('TeachController: persist instructions error: $e');
    }
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void onStartTapped() {
    if (_instructionsSeen) {
      _beginTeaching();
    } else {
      _appState = AppState.instructions;
      notifyListeners();
    }
  }

  void onInstructionsContinue() {
    _instructionsSeen = true;
    _persistInstructionsSeen();
    _beginTeaching();
  }

  void _beginTeaching() {
    // Fresh random objects every session
    _sessionObjects = pickSessionObjects();
    _glowLevel = 0;
    _roundIndex = 0;
    for (int i = 0; i < _progressStars.length; i++) {
      _progressStars[i] = false;
    }
    _appState = AppState.teaching;
    _isSleeping = false;
    _resetSleepTimer();

    AnalyticsService.instance.sessionStarted(sessionCount: _sessionCount);
    AnalyticsService.instance.objectShown(
      objectId: currentObject.id,
      round: _roundIndex,
    );

    notifyListeners();
  }

  // ── Teaching loop ──────────────────────────────────────────────────────────

  void startRound(int index) {
    _roundIndex = index;
    _appState = AppState.teaching;
    _isSleeping = false;
    _showRoundCelebration = false;
    _resetSleepTimer();

    AnalyticsService.instance.objectShown(
      objectId: currentObject.id,
      round: index,
    );

    notifyListeners();
  }

  void onObjectTapped() {
    if (_appState != AppState.teaching || _isSleeping) return;
    if (_glowLevel >= 5) return;

    final obj = currentObject;
    AnalyticsService.instance.objectTapped(
      objectId: obj.id,
      round: _roundIndex,
    );

    _glowLevel++;
    _progressStars[_glowLevel - 1] = true;
    _resetSleepTimer();

    // _feedbackMessage =
    //     _feedbackMessages[Random().nextInt(_feedbackMessages.length)];
    // _showRoundCelebration = true;
_feedbackMessage = '';
_showRoundCelebration = false;
    notifyListeners();

    if (_glowLevel >= 5) {
      AnalyticsService.instance.roundCompleted(
        round: _roundIndex,
        objectId: obj.id,
      );
      Future.delayed(const Duration(milliseconds: 1600), _triggerCompletion);
    } else {
      AnalyticsService.instance.roundCompleted(
        round: _roundIndex,
        objectId: obj.id,
      );
    }
  }

  void onRoundCelebrationDone() {
    _showRoundCelebration = false;
    notifyListeners();
  }

  void onBackgroundTapped() {
    if (_isSleeping) return;
    if (_appState != AppState.teaching) return;
    _resetSleepTimer();
    notifyListeners();
  }

  void onWakeUp() {
    if (!_isSleeping) return;
    _isSleeping = false;
    _appState = AppState.teaching;
    _resetSleepTimer();
    notifyListeners();
  }

  // ── Sleep timer ────────────────────────────────────────────────────────────
  void _resetSleepTimer() {
    _sleepTimer?.cancel();
    if (_appState == AppState.teaching && !_isSleeping) {
      _sleepTimer = Timer(const Duration(seconds: 30), onSleepTimerExpired);
    }
  }

  void onSleepTimerExpired() {
    if (_appState != AppState.teaching) return;
    _isSleeping = true;
    _appState = AppState.sleeping;
    _sleepTimer?.cancel();
    notifyListeners();
  }

  // ── Completion ─────────────────────────────────────────────────────────────
  void _triggerCompletion() {
    _sleepTimer?.cancel();
    _appState = AppState.completion;
    notifyListeners();
  }

  void onCompletionShown() {
    _sessionCount++;
    _persistSessionCount();
    AnalyticsService.instance.sessionCompleted(
      totalRounds: 5,
      sessionCount: _sessionCount,
    );
    _appState = AppState.done;
    notifyListeners();
  }

  // Legacy
  void onCelebrationComplete() => onCompletionShown();

  // ── Replay ─────────────────────────────────────────────────────────────────
  void onReplayTapped() {
    _sessionObjects = pickSessionObjects(); // fresh objects each replay
    _glowLevel = 0;
    _roundIndex = 0;
    _appState = AppState.teaching;
    _isSleeping = false;
    _showRoundCelebration = false;
    _feedbackMessage = '';
    for (int i = 0; i < _progressStars.length; i++) {
      _progressStars[i] = false;
    }
    _sleepTimer?.cancel();
    _resetSleepTimer();

    AnalyticsService.instance.sessionStarted(sessionCount: _sessionCount);
    AnalyticsService.instance.objectShown(
      objectId: currentObject.id,
      round: 0,
    );

    notifyListeners();
  }

  void onGoHome() {
    _glowLevel = 0;
    _roundIndex = 0;
    _appState = AppState.intro;
    _isSleeping = false;
    _showRoundCelebration = false;
    _feedbackMessage = '';
    for (int i = 0; i < _progressStars.length; i++) {
      _progressStars[i] = false;
    }
    _sleepTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}
