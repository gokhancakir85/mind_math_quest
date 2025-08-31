import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mathMemoryChainViewModelProvider = StateNotifierProvider.autoDispose<
    MathMemoryChainViewModel, MathMemoryChainState>((ref) {
  return MathMemoryChainViewModel();
});

class MathMemoryChainViewModel extends StateNotifier<MathMemoryChainState> {
  MathMemoryChainViewModel() : super(MathMemoryChainInitial());

  late int _wrongAnswer;
  bool _isSequenceValid(int initialNumber, List<String> operations) {
    num currentNumber = initialNumber;
    for (final opString in operations) {
      if (opString.startsWith('√')) {
        if (currentNumber < 0) {
          return false; // GEÇERSİZ: Negatif sayının karekökü!
        }
        currentNumber = sqrt(currentNumber);
      } else if (opString.startsWith('+')) {
        final value = int.parse(opString.split(' ')[1]);
        currentNumber += value;
      } else if (opString.startsWith('-')) {
        final value = int.parse(opString.split(' ')[1]);
        currentNumber -= value;
      } else if (opString.startsWith('/')) {
        final value = int.parse(opString.split(' ')[1]);
        if (currentNumber % value != 0) {
          return false; // GEÇERSİZ: Tam bölünmüyor!
        }
        currentNumber /= value;
      }
    }
    return true; // Dizi geçerli
  }

  void generateQuestion({required int level}) {
    state = MathMemoryChainLoading();
    final random = Random();

    // Değişkenleri döngünün dışında tanımlıyoruz ki döngü bittiğinde de erişebilelim.
    late int initialNumber;
    late List<String> forwardOperations;
    late List<int> choices;

    // Geçerli bir dizi üretene kadar bu döngü çalışmaya devam edecek.
    do {
      // Difficulty scaling based on level
      final int steps = 2 + (level / 2).floor();
      final int maxInitialValue = 10 + (level * 2);

      // 1. Start from a final result
      int currentNumber = random.nextInt(maxInitialValue) + 2;

      final List<int> intermediateResults = [currentNumber];
      // Her döngü başında işlemleri sıfırlıyoruz.
      forwardOperations = [];

      // 2. Apply inverse operations
      for (int i = 0; i < steps; i++) {
        int operationType = random.nextInt(4);

        // Make operations more complex as level increases
        if (level < 5 && operationType == 1) {
          // No square roots for first 5 levels
          operationType = 2; // Default to addition
        }

        switch (operationType) {
          case 0: // Multiply (inverse of divide)
            int factor = random.nextInt(3) + 2; // Keep factors small
            currentNumber *= factor;
            forwardOperations.insert(0, '/ $factor');
            break;
          case 1: // Square (inverse of square root)
            if (currentNumber < 20 + level) {
              currentNumber = currentNumber * currentNumber;
              forwardOperations.insert(0, '√');
            } else {
              int add = random.nextInt(10 + level) + 1;
              currentNumber += add;
              forwardOperations.insert(0, '- $add');
            }
            break;
          case 2: // Add (inverse of subtract)
            int add = random.nextInt(20 + level * 2) + 1;
            currentNumber += add;
            forwardOperations.insert(0, '- $add');
            break;
          case 3: // Subtract (inverse of add)
            int subtract = random.nextInt(20 + level * 2) + 1;
            if (currentNumber - subtract > 0) {
              currentNumber -= subtract;
              forwardOperations.insert(0, '+ $subtract');
            } else {
              int add = random.nextInt(10 + level) + 1;
              currentNumber += add;
              forwardOperations.insert(0, '- $add');
            }
            break;
        }
        intermediateResults.add(currentNumber);
      }

      initialNumber = intermediateResults.removeLast();

      int wrongAnswer;
      do {
        wrongAnswer = initialNumber + random.nextInt(20) - 10;
      } while (intermediateResults.contains(wrongAnswer) ||
          wrongAnswer == initialNumber);
      _wrongAnswer = wrongAnswer;

      choices = List.from(intermediateResults);
      choices.add(wrongAnswer);
      choices.shuffle();

      // Üretilen dizinin geçerli olup olmadığını kontrol et. Değilse, döngü başa döner.
    } while (!_isSequenceValid(initialNumber, forwardOperations));

    // Döngüden çıkıldığında, artık %100 geçerli bir bulmacamız var demektir.
    state = MathMemoryChainLoaded(
      initialNumber: initialNumber,
      operations: forwardOperations,
      choices: choices,
      aWrongAnswer: _wrongAnswer,
    );
  }

  bool isCorrectAnswer(int choice) => choice == _wrongAnswer;

  void selectAnswer(int answer) {
    if (answer == _wrongAnswer) {
      state = MathMemoryChainCorrect();
    } else {
      state = MathMemoryChainIncorrect();
    }
  }
}

// --- State Definitions ---

abstract class MathMemoryChainState {}

class MathMemoryChainInitial extends MathMemoryChainState {}

class MathMemoryChainLoading extends MathMemoryChainState {}

class MathMemoryChainLoaded extends MathMemoryChainState {
  final int initialNumber;
  final List<String> operations;
  final List<int> choices;
  final int aWrongAnswer;

  MathMemoryChainLoaded({
    required this.initialNumber,
    required this.operations,
    required this.choices,
    required this.aWrongAnswer,
  });
}

class MathMemoryChainCorrect extends MathMemoryChainState {}

class MathMemoryChainIncorrect extends MathMemoryChainState {}
