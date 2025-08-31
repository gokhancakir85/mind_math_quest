import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/constants/app_constants.dart';
import 'package:mindmath_quest/src/core/repositories/user_progress_repository.dart';
import 'package:mindmath_quest/src/models/game_level_config.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';

final findPairsViewModelProvider =
    StateNotifierProvider.autoDispose<FindPairsViewModel, FindPairsState>(
        (ref) {
  return FindPairsViewModel(
    ref.watch(userProgressRepositoryProvider),
    ref.watch(soundServiceProvider),
  );
});

// GÜNCELLEME: State'e artık bir de "görünen soru" metni ekledik.
@immutable
class FindPairsState {
  final GameStage stage;
  final int level;
  final GameLevelConfig config;
  final List<int> numbers;
  final String actualQuestion; // Gerçek soru (örn: "Çift sayıları seçin")
  final String displayQuestion; // Ekranda o an gösterilen metin
  final Set<int> correctIndices;
  final Set<int> selectedIndices;
  final int progress;
  final bool? wasLastRoundCorrect;

  const FindPairsState({
    this.stage = GameStage.loading,
    this.level = 1,
    required this.config,
    this.numbers = const [],
    this.actualQuestion = '',
    this.displayQuestion = '',
    this.correctIndices = const {},
    this.selectedIndices = const {},
    this.progress = 0,
    this.wasLastRoundCorrect,
  });

  FindPairsState copyWith({
    GameStage? stage,
    int? level,
    GameLevelConfig? config,
    List<int>? numbers,
    String? actualQuestion,
    String? displayQuestion,
    Set<int>? correctIndices,
    Set<int>? selectedIndices,
    int? progress,
    bool? wasLastRoundCorrect,
    bool clearLastRoundResult = false,
  }) {
    return FindPairsState(
      stage: stage ?? this.stage,
      level: level ?? this.level,
      config: config ?? this.config,
      numbers: numbers ?? this.numbers,
      actualQuestion: actualQuestion ?? this.actualQuestion,
      displayQuestion: displayQuestion ?? this.displayQuestion,
      correctIndices: correctIndices ?? this.correctIndices,
      selectedIndices: selectedIndices ?? this.selectedIndices,
      progress: progress ?? this.progress,
      wasLastRoundCorrect: clearLastRoundResult
          ? null
          : wasLastRoundCorrect ?? this.wasLastRoundCorrect,
    );
  }
}

class FindPairsViewModel extends StateNotifier<FindPairsState> {
  final UserProgressRepository _progressRepository;
  final SoundService _soundService;

  FindPairsViewModel(this._progressRepository, this._soundService)
      : super(FindPairsState(config: GameLevelConfig.fromLevel(1)));

  Timer? _timer;
  final Random _random = Random();

  // ... (dispose, startGame, selectTile, _checkAnswer metotları büyük ölçüde aynı)
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startGame({required int level, bool isRetry = false}) {
    final config = GameLevelConfig.fromLevel(level);
    state = FindPairsState(
      level: level,
      config: config,
      progress: isRetry ? state.progress : 0,
    );
    _generateNewRound();
  }

  void _generateNewRound() {
    // GÜNCELLEME: Soru zamanlaması için başlangıç metni ayarlandı.
    state = state.copyWith(
      stage: GameStage.showingNumbers,
      selectedIndices: {},
      clearLastRoundResult: true,
      displayQuestion: "Sayıları Ezberle...",
    );

    final questionData = _generateGuaranteedQuestion();
    state = state.copyWith(
      numbers: questionData['numbers'],
      actualQuestion: questionData['question'],
      correctIndices: questionData['correctIndices']!.toSet().cast<int>(),
    );

    _timer?.cancel();
    _timer = Timer(state.config.revealDuration, () {
      if (mounted) {
        // GÜNCELLEME: Kartlar kapandığında gerçek soruyu göster.
        state = state.copyWith(
          stage: GameStage.awaitingInput,
          displayQuestion: state.actualQuestion,
        );
      }
    });
  }

  void selectTile(int index) {
    if (state.stage != GameStage.awaitingInput ||
        state.selectedIndices.contains(index)) {
      return;
    }
    _soundService.playClickSound();
    final newSelectedIndices = Set<int>.from(state.selectedIndices)..add(index);
    state = state.copyWith(selectedIndices: newSelectedIndices);
    if (newSelectedIndices.length == state.config.requiredAnswers) {
      _checkAnswer();
    }
  }

  void _checkAnswer() {
    final isCorrect = setEquals(state.selectedIndices, state.correctIndices);
    if (isCorrect) {
      _soundService.playCorrectSound();
    } else {
      _soundService.playIncorrectSound();
    }
    state = state.copyWith(
      stage: isCorrect ? GameStage.roundCorrect : GameStage.roundIncorrect,
      wasLastRoundCorrect: isCorrect,
    );
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (isCorrect) {
        final newProgress = state.progress + 1;
        if (newProgress >= state.config.requiredProgress) {
          _soundService.playCorrectSound();
          _progressRepository.updateLevelForCategory(
              AppConstants.findPairsGameId, state.level);
          state = state.copyWith(
              stage: GameStage.levelComplete, progress: newProgress);
        } else {
          state = state.copyWith(progress: newProgress);
          _generateNewRound();
        }
      } else {
        state = state.copyWith(progress: 0);
        _generateNewRound();
      }
    });
  }

  // YENİ: Soru üretme mantığı artık daha çeşitli.
  Map<String, dynamic> _generateGuaranteedQuestion() {
    final questionType = _random.nextInt(3); // 0: Çift, 1: Tek, 2: Tam Kare

    switch (questionType) {
      case 0:
        return _generateEvenNumberQuestion();
      case 1:
        return _generateOddNumberQuestion();
      case 2:
      default:
        return _generatePerfectSquareQuestion();
    }
  }

  // GÜNCELLENDİ: Artık tam olarak istenen sayıda çift sayı ve geri kalanını tek sayı üretiyor.
  Map<String, dynamic> _generateEvenNumberQuestion() {
    final totalCells = state.config.gridSize * state.config.gridSize;
    final requiredCount = state.config.requiredAnswers;

    final numbers = <int>[];
    // Doğru cevapları (çift sayılar) ekle
    for (int i = 0; i < requiredCount; i++) {
      numbers.add((_random.nextInt(10) + 1) * 2); // 2, 4, ..., 20
    }
    // Kalan hücreleri çeldirici (tek sayılar) ile doldur
    while (numbers.length < totalCells) {
      numbers.add(_random.nextInt(10) * 2 + 1); // 1, 3, ..., 19
    }
    numbers.shuffle();

    final correctIndices = _getIndicesWhere(numbers, (n) => n % 2 == 0);

    return {
      'numbers': numbers,
      'question': "Çift sayıları seçin",
      'correctIndices': correctIndices
    };
  }

  // YENİ: Tek sayı sorusu üreten metot.
  Map<String, dynamic> _generateOddNumberQuestion() {
    final totalCells = state.config.gridSize * state.config.gridSize;
    final requiredCount = state.config.requiredAnswers;

    final numbers = <int>[];
    // Doğru cevapları (tek sayılar) ekle
    for (int i = 0; i < requiredCount; i++) {
      numbers.add(_random.nextInt(10) * 2 + 1);
    }
    // Kalan hücreleri çeldirici (çift sayılar) ile doldur
    while (numbers.length < totalCells) {
      numbers.add((_random.nextInt(10) + 1) * 2);
    }
    numbers.shuffle();

    final correctIndices = _getIndicesWhere(numbers, (n) => n % 2 != 0);

    return {
      'numbers': numbers,
      'question': "Tek sayıları seçin",
      'correctIndices': correctIndices
    };
  }

  // YENİ: Tam kare sorusu üreten metot.
  Map<String, dynamic> _generatePerfectSquareQuestion() {
    final totalCells = state.config.gridSize * state.config.gridSize;
    final requiredCount = state.config.requiredAnswers;
    final perfectSquares = [4, 9, 16, 25, 36, 49, 64, 81]..shuffle();
    final nonPerfectSquares = [2, 3, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15]
      ..shuffle();

    // Yeterli sayıda tam kare yoksa, daha basit bir soruya dön.
    if (perfectSquares.length < requiredCount) {
      return _generateEvenNumberQuestion();
    }

    final numbers = <int>[];
    // Doğru cevapları (tam kareler) ekle
    numbers.addAll(perfectSquares.sublist(0, requiredCount));

    // Kalan hücreleri çeldirici (tam kare olmayan) ile doldur
    int nonSquareIndex = 0;
    while (numbers.length < totalCells) {
      numbers.add(nonPerfectSquares[nonSquareIndex % nonPerfectSquares.length]);
      nonSquareIndex++;
    }
    numbers.shuffle();

    final correctIndices = _getIndicesWhere(numbers, (n) {
      final sqrtVal = sqrt(n);
      return sqrtVal == sqrtVal.floor();
    });

    return {
      'numbers': numbers,
      'question': "Tam kare olanları seçin",
      'correctIndices': correctIndices
    };
  }

  List<int> _getIndicesWhere(List<int> numbers, bool Function(int) test) {
    List<int> indices = [];
    for (int i = 0; i < numbers.length; i++) {
      if (test(numbers[i])) {
        indices.add(i);
      }
    }
    return indices;
  }
}
