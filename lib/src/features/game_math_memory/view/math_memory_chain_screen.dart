import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/repositories/user_progress_repository.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';
import 'package:mindmath_quest/src/features/game_math_memory/viewmodel/math_memory_chain_viewmodel.dart';

class MathMemoryChainScreen extends ConsumerStatefulWidget {
  final int level;
  const MathMemoryChainScreen({super.key, required this.level});

  @override
  ConsumerState<MathMemoryChainScreen> createState() =>
      _MathMemoryChainScreenState();
}

class _MathMemoryChainScreenState extends ConsumerState<MathMemoryChainScreen>
    with TickerProviderStateMixin {
  // Animation for operations appearing
  late final AnimationController _operationAnimationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  // Animation for answer feedback
  late final AnimationController _feedbackAnimationController;
  late final Animation<double> _shakeAnimation;

  // State variables
  List<String> _visibleOperations = [];
  bool _showChoices = false;
  Timer? _operationTimer;
  int? _selectedChoice;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    // Operation animation setup
    _operationAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
        parent: _operationAnimationController, curve: Curves.easeIn);
    _scaleAnimation = CurvedAnimation(
        parent: _operationAnimationController, curve: Curves.easeOutBack);

    // Feedback animation setup
    _feedbackAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 8).animate(CurvedAnimation(
      parent: _feedbackAnimationController,
      curve: Curves.elasticIn,
    ));

    // Start the game immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGame();
    });
  }

  @override
  void dispose() {
    _operationTimer?.cancel();
    _operationAnimationController.dispose();
    _feedbackAnimationController.dispose();
    super.dispose();
  }

  void _startGame({int? level}) {
    ref
        .read(mathMemoryChainViewModelProvider.notifier)
        .generateQuestion(level: level ?? widget.level);
  }

  void _startOperationAnimation(List<String> operations) {
    setState(() {
      _visibleOperations = [];
      _showChoices = false;
      _selectedChoice = null;
    });
    int currentIndex = 0;
    _operationTimer?.cancel();

    _operationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (currentIndex < operations.length) {
        setState(() {
          _visibleOperations.add(operations[currentIndex]);
        });
        _operationAnimationController.forward(from: 0.0);
        currentIndex++;
      } else {
        timer.cancel();
        setState(() {
          _showChoices = true;
        });
      }
    });
  }

  void _handleAnswer(int choice, MathMemoryChainViewModel viewModel) {
    ref.read(soundServiceProvider).playClickSound();
    final isCorrect = viewModel.isCorrectAnswer(choice);
    setState(() {
      _selectedChoice = choice;
      _isCorrect = isCorrect;
    });

    if (isCorrect) {
      ref.read(soundServiceProvider).playCorrectSound();
    } else {
      ref.read(soundServiceProvider).playIncorrectSound();

      _feedbackAnimationController.forward(from: 0.0);
    }

    // Wait for feedback animation to show, then proceed
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        viewModel.selectAnswer(choice);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MathMemoryChainState>(mathMemoryChainViewModelProvider,
        (previous, next) {
      if (next is MathMemoryChainLoaded) {
        _startOperationAnimation(next.operations);
      } else if (next is MathMemoryChainCorrect) {
        ref
            .read(userProgressRepositoryProvider)
            .updateLevelForCategory('math_memory_chain', widget.level);
      }
    });

    final state = ref.watch(mathMemoryChainViewModelProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Level ${widget.level}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: _buildContent(context, state, textTheme),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, MathMemoryChainState state, TextTheme textTheme) {
    if (state is MathMemoryChainInitial || state is MathMemoryChainLoading) {
      return const CircularProgressIndicator();
    }

    if (state is MathMemoryChainLoaded) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.spaceEvenly, // <-- BU SATIRI EKLEYİN
          children: [
            // const SizedBox(height: 32), // Artık bunlara gerek yok, silebilirsiniz.
            Column(
              children: [
                Text('Starting Number', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('${state.initialNumber}',
                    style: textTheme.displayMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            _buildAnimatedOperations(textTheme),
            if (_showChoices)
              _buildChoices(
                  state, ref.read(mathMemoryChainViewModelProvider.notifier)),
            // const SizedBox(height: 24), // Artık bunlara gerek yok, silebilirsiniz.
          ],
        ),
      );
    }

    if (state is MathMemoryChainCorrect) {
      return _buildFeedbackScreen(
          context, 'Correct!', Icons.check_circle, AppTheme.correctColor, true);
    }

    if (state is MathMemoryChainIncorrect) {
      return _buildFeedbackScreen(
          context, 'Wrong!', Icons.cancel, AppTheme.incorrectColor, false);
    }

    return const SizedBox.shrink();
  }

  Widget _buildAnimatedOperations(TextTheme textTheme) {
    return SizedBox(
      height: 80,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Text(
            _visibleOperations.isNotEmpty ? _visibleOperations.last : '',
            style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold, color: AppTheme.accentColor),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildChoices(
      MathMemoryChainLoaded state, MathMemoryChainViewModel viewModel) {
    return Column(
      children: [
        Text('Which number was NOT a result?',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        ...state.choices.map((choice) {
          final isSelected = _selectedChoice == choice;
          Color buttonColor = AppTheme.secondaryColor;
          if (isSelected) {
            buttonColor =
                _isCorrect ? AppTheme.correctColor : AppTheme.incorrectColor;
          }

          final button = ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              animationDuration: const Duration(milliseconds: 300),
            ),
            onPressed: _selectedChoice == null
                ? () => _handleAnswer(choice, viewModel)
                : null,
            child: Text(
              choice.toString(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textColor, // VEYA Colors.white
                    fontWeight: FontWeight.bold,
                  ),
            ),
          );

          if (isSelected && !_isCorrect) {
            return AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: button,
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: SizedBox(width: double.infinity, child: button),
          );
        }),
      ],
    );
  }

  Widget _buildFeedbackScreen(BuildContext context, String message,
      IconData icon, Color color, bool wasCorrect) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 120),
        const SizedBox(height: 24),
        Text(message,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
        ElevatedButton(
          // lib/src/features/game_math_memory/view/math_memory_chain_screen.dart -> _buildFeedbackScreen

          onPressed: () {
            ref.read(soundServiceProvider).playClickSound();
            if (wasCorrect) {
              // DEĞİŞTİ: Yeni sayfa açmak yerine, mevcut ekranın durumunu bir sonraki seviye için sıfırla.
              _startGame(level: widget.level + 1);
            } else {
              _startGame(); // Bu satır zaten doğru çalışıyordu, şimdi yeni metodu kullanacak.
            }
          },
          child: Text(wasCorrect ? 'Continue' : 'Try Again'),
        ),
      ],
    );
  }
}
