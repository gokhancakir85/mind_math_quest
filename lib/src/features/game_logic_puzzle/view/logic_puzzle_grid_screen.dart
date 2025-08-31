import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/repositories/user_progress_repository.dart';
import 'package:mindmath_quest/src/core/services/sound_service.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';
import 'package:mindmath_quest/src/features/game_logic_puzzle/viewmodel/logic_puzzle_grid_viewmodel.dart';

class LogicPuzzleGridScreen extends ConsumerStatefulWidget {
  final int level;
  const LogicPuzzleGridScreen({super.key, required this.level});

  @override
  ConsumerState<LogicPuzzleGridScreen> createState() =>
      _LogicPuzzleGridScreenState();
}

class _LogicPuzzleGridScreenState extends ConsumerState<LogicPuzzleGridScreen> {
  @override
  void initState() {
    super.initState();
    // Start the game immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(logicPuzzleGridViewModelProvider.notifier)
          .startGame(level: widget.level);
    });
  }

  void _showAnswerDialog(LogicPuzzleGridViewModel viewModel) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.secondaryColor,
        title: const Text('Sonuç Nedir?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final answer = int.tryParse(controller.text);
              if (answer != null) {
                ref.read(soundServiceProvider).playClickSound();
                viewModel.submitAnswer(answer);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(logicPuzzleGridViewModelProvider);
    final viewModel = ref.read(logicPuzzleGridViewModelProvider.notifier);
    final theme = Theme.of(context);

    // Listen for state changes to show dialog or play sounds
    ref.listen<MathGridState>(logicPuzzleGridViewModelProvider,
        (previous, next) {
      if (previous?.activeProblemIndex != next.activeProblemIndex &&
          next.activeProblemIndex != null) {
        _showAnswerDialog(viewModel);
      }
      if (previous?.stage != GameStage.levelComplete &&
          next.stage == GameStage.levelComplete) {
        ref.read(soundServiceProvider).playCorrectSound();
        ref
            .read(userProgressRepositoryProvider)
            .updateLevelForCategory('logic_puzzle_grid', widget.level);
      }
      if (previous?.stage != GameStage.gameOver &&
          next.stage == GameStage.gameOver) {
        ref.read(soundServiceProvider).playIncorrectSound();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Math Memory Grid - Level ${widget.level}'),
        bottom: state.stage == GameStage.showingProblems
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4.0),
                child: TweenAnimationBuilder<double>(
                  duration: state.memorizationTime,
                  curve: Curves.linear,
                  tween: Tween<double>(begin: 1.0, end: 0.0),
                  builder: (context, value, _) =>
                      LinearProgressIndicator(value: value),
                ),
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildContent(context, state, viewModel, theme),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MathGridState state,
      LogicPuzzleGridViewModel viewModel, ThemeData theme) {
    switch (state.stage) {
      case GameStage.loading:
        return const Center(child: CircularProgressIndicator());
      case GameStage.showingProblems:
      case GameStage.awaitingInput:
        return _buildGameGrid(context, state, viewModel, theme);
      case GameStage.levelComplete:
        return _buildFeedbackScreen(context, 'Seviye Tamamlandı!',
            Icons.check_circle, AppTheme.correctColor, true);
      case GameStage.gameOver:
        return _buildFeedbackScreen(context, 'Hatalı Cevap!', Icons.cancel,
            AppTheme.incorrectColor, false);
    }
  }

  Widget _buildGameGrid(BuildContext context, MathGridState state,
      LogicPuzzleGridViewModel viewModel, ThemeData theme) {
    return Column(
      children: [
        Text(
          'Aşama: ${state.currentRound} / ${state.maxRounds}',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1.0,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: state.gridSize,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: state.gridSize * state.gridSize,
              itemBuilder: (context, index) {
                final problem = state.problemsForCurrentRound
                    .where((p) => p.index == index)
                    .firstOrNull;

                bool isSolved = state.solvedProblemIndices.contains(index);
                bool isActive = problem != null;

                Widget content;
                Color cardColor = AppTheme.secondaryColor.withAlpha(125);

                if (state.stage == GameStage.showingProblems && isActive) {
                  content = Text(problem.operation,
                      style: theme.textTheme.headlineMedium);
                  cardColor = AppTheme.accentColor.withAlpha(200);
                } else if (state.stage == GameStage.awaitingInput && isActive) {
                  if (isSolved) {
                    content = Text(problem.answer.toString(),
                        style: theme.textTheme.headlineMedium);
                    cardColor = AppTheme.correctColor;
                  } else {
                    content = const Icon(Icons.question_mark, size: 40);
                    cardColor = AppTheme.accentColor;
                  }
                } else {
                  content = const SizedBox.shrink();
                }

                return InkWell(
                  onTap: (state.stage == GameStage.awaitingInput &&
                          isActive &&
                          !isSolved)
                      ? () => viewModel.selectProblem(index)
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: content),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackScreen(BuildContext context, String message,
      IconData icon, Color color, bool wasCorrect) {
    return Center(
      child: Column(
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
            onPressed: () {
              ref.read(soundServiceProvider).playClickSound();
              if (wasCorrect) {
                // Bir sonraki seviyeye geç
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                        LogicPuzzleGridScreen(level: widget.level + 1),
                  ),
                );
              } else {
                // Aynı seviyeyi yeniden başlat
                ref
                    .read(logicPuzzleGridViewModelProvider.notifier)
                    .startGame(level: widget.level);
              }
            },
            child: Text(wasCorrect ? 'Sıradaki Seviye' : 'Tekrar Dene'),
          ),
        ],
      ),
    );
  }
}
