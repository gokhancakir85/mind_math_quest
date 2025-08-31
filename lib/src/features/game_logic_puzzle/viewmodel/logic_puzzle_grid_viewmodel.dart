import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider tanımı aynı kalıyor
final logicPuzzleGridViewModelProvider =
    StateNotifierProvider.autoDispose<LogicPuzzleGridViewModel, MathGridState>(
        (ref) {
  return LogicPuzzleGridViewModel();
});

// --- Yeni Model ve Enum Sınıfları ---

/// Oyunun mevcut aşamasını temsil eder.
enum GameStage {
  loading,
  showingProblems, // İşlemlerin gösterildiği aşama
  awaitingInput, // Kullanıcının cevap girmesinin beklendiği aşama
  levelComplete,
  gameOver,
}

/// Her bir matematik probleminin verilerini tutar.
@immutable
class MathProblem {
  final int index;
  final String operation;
  final int answer;

  const MathProblem({
    required this.index,
    required this.operation,
    required this.answer,
  });
}

/// Oyunun tüm durumunu içeren ana state sınıfı.
@immutable
class MathGridState {
  final GameStage stage;
  final int level;
  final int gridSize;
  final int currentRound;
  final int maxRounds;
  final List<MathProblem> problemsForCurrentRound;
  final Set<int> solvedProblemIndices;
  final int? activeProblemIndex;
  final Duration memorizationTime;

  const MathGridState({
    this.stage = GameStage.loading,
    this.level = 1,
    this.gridSize = 2,
    this.currentRound = 1,
    this.maxRounds = 4,
    this.problemsForCurrentRound = const [],
    this.solvedProblemIndices = const {},
    this.activeProblemIndex,
    this.memorizationTime = const Duration(seconds: 2),
  });

  MathGridState copyWith({
    GameStage? stage,
    int? level,
    int? gridSize,
    int? currentRound,
    int? maxRounds,
    List<MathProblem>? problemsForCurrentRound,
    Set<int>? solvedProblemIndices,
    int? activeProblemIndex,
    bool clearActiveProblemIndex = false,
    Duration? memorizationTime,
  }) {
    return MathGridState(
      stage: stage ?? this.stage,
      level: level ?? this.level,
      gridSize: gridSize ?? this.gridSize,
      currentRound: currentRound ?? this.currentRound,
      maxRounds: maxRounds ?? this.maxRounds,
      problemsForCurrentRound:
          problemsForCurrentRound ?? this.problemsForCurrentRound,
      solvedProblemIndices: solvedProblemIndices ?? this.solvedProblemIndices,
      activeProblemIndex: clearActiveProblemIndex
          ? null
          : activeProblemIndex ?? this.activeProblemIndex,
      memorizationTime: memorizationTime ?? this.memorizationTime,
    );
  }
}

// --- ViewModel ---

class LogicPuzzleGridViewModel extends StateNotifier<MathGridState> {
  LogicPuzzleGridViewModel() : super(const MathGridState());

  Timer? _timer;
  final Random _random = Random();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startGame({required int level}) {
    int gridSize;
    int maxRounds;
    // Seviyeye göre grid boyutunu ve maksimum aşamayı belirle
    if (level <= 5) {
      // Easy
      gridSize = 2;
      maxRounds = 4;
    } else if (level <= 10) {
      // Medium
      gridSize = 3;
      maxRounds = 9;
    } else {
      // Hard & Insane
      gridSize = 4;
      maxRounds = 10;
    }

    state = state.copyWith(
      level: level,
      gridSize: gridSize,
      maxRounds: maxRounds,
      currentRound: 1,
      solvedProblemIndices: {},
    );
    _startNextRound();
  }

  void _startNextRound() {
    state = state.copyWith(
      stage: GameStage.showingProblems,
      solvedProblemIndices: {},
      clearActiveProblemIndex: true,
    );

    final totalCells = state.gridSize * state.gridSize;
    final availableIndices = List.generate(totalCells, (i) => i)..shuffle();
    final problems = <MathProblem>[];

    for (int i = 0; i < state.currentRound; i++) {
      problems.add(_generateProblem(availableIndices[i]));
    }

    final memorizationTime = Duration(seconds: state.currentRound * 2);

    state = state.copyWith(
      problemsForCurrentRound: problems,
      memorizationTime: memorizationTime,
    );

    _timer?.cancel();
    _timer = Timer(memorizationTime, () {
      state = state.copyWith(stage: GameStage.awaitingInput);
    });
  }

  void selectProblem(int index) {
    // Sadece cevaplanmamış bir probleme tıklanabilir
    if (!state.solvedProblemIndices.contains(index)) {
      state = state.copyWith(activeProblemIndex: index);
    }
  }

  void submitAnswer(int answer) {
    if (state.activeProblemIndex == null) return;

    final problem = state.problemsForCurrentRound
        .firstWhere((p) => p.index == state.activeProblemIndex);

    if (problem.answer == answer) {
      // Cevap doğru
      final newSolvedIndices = Set<int>.from(state.solvedProblemIndices)
        ..add(problem.index);
      state = state.copyWith(
        solvedProblemIndices: newSolvedIndices,
        clearActiveProblemIndex: true,
      );

      // Aşama tamamlandı mı?
      if (newSolvedIndices.length == state.currentRound) {
        // Seviye tamamlandı mı?
        if (state.currentRound == state.maxRounds) {
          state = state.copyWith(stage: GameStage.levelComplete);
        } else {
          // Sonraki aşamaya geç
          Future.delayed(const Duration(milliseconds: 500), () {
            state = state.copyWith(currentRound: state.currentRound + 1);
            _startNextRound();
          });
        }
      }
    } else {
      // Cevap yanlış, oyun bitti
      state = state.copyWith(stage: GameStage.gameOver);
    }
  }

  MathProblem _generateProblem(int index) {
    // Hard seviyesinden sonra zor işlemleri ekle
    bool useHardOps = state.level > 15; // "Insane" seviyeleri için

    int opType = _random.nextInt(useHardOps ? 5 : 3);
    int num1, num2, answer;
    String operation;

    switch (opType) {
      case 0: // Toplama
        num1 = _random.nextInt(10) + 1;
        num2 = _random.nextInt(10) + 1;
        answer = num1 + num2;
        operation = '$num1 + $num2';
        break;
      case 1: // Çıkarma
        num1 = _random.nextInt(15) + 5;
        num2 = _random.nextInt(num1) + 1;
        answer = num1 - num2;
        operation = '$num1 - $num2';
        break;
      case 2: // Çarpma
        num1 = _random.nextInt(8) + 2;
        num2 = _random.nextInt(8) + 2;
        answer = num1 * num2;
        operation = '$num1 × $num2';
        break;
      case 3: // Kare alma
        num1 = _random.nextInt(8) + 2; // 2^2 to 9^2
        answer = num1 * num1;
        operation = '$num1²';
        break;
      case 4: // Karekök
        final bases = [4, 9, 16, 25, 36, 49, 64, 81];
        num1 = bases[_random.nextInt(bases.length)];
        answer = sqrt(num1).toInt();
        operation = '√$num1';
        break;
      default:
        num1 = 1;
        num2 = 1;
        answer = 2;
        operation = '1 + 1';
    }

    return MathProblem(index: index, operation: operation, answer: answer);
  }
}
