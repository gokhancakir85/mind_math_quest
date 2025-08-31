import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';
import 'package:mindmath_quest/src/features/game_find_pairs/viewmodel/find_pairs_viewmodel.dart';
import 'package:mindmath_quest/src/models/game_level_config.dart';
import 'package:mindmath_quest/src/shared/widgets/feedback_screen.dart';
import 'package:mindmath_quest/src/shared/widgets/game_progress_bar.dart';

class FindPairsScreen extends ConsumerStatefulWidget {
  final int level;
  const FindPairsScreen({super.key, required this.level});

  @override
  ConsumerState<FindPairsScreen> createState() => _FindPairsScreenState();
}

class _FindPairsScreenState extends ConsumerState<FindPairsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(findPairsViewModelProvider.notifier)
          .startGame(level: widget.level);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(findPairsViewModelProvider);
    final viewModel = ref.read(findPairsViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Find The Pairs - Level ${state.level}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _buildContent(state, viewModel),
      ),
    );
  }

  Widget _buildContent(FindPairsState state, FindPairsViewModel viewModel) {
    final theme = Theme.of(context);

    if (state.stage == GameStage.levelComplete) {
      return FeedbackScreen(
        key: const ValueKey('feedback_screen'),
        message: 'Seviye Tamamlandı!',
        icon: Icons.check_circle,
        color: AppTheme.correctColor,
        buttonText: 'Sıradaki Seviye',
        onButtonPressed: () {
          viewModel.startGame(level: state.level + 1);
        },
      );
    }

    return Padding(
      key: const ValueKey('game_area'),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          SizedBox(
            height: 80,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  );
                },
                child: Text(
                  state.displayQuestion,
                  key: ValueKey<String>(state.displayQuestion),
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: _buildGameGrid(state),
            ),
          ),
          const SizedBox(height: 20),
          GameProgressBar(
            currentProgress: state.progress,
            maxProgress: state.config.requiredProgress,
          ),
        ],
      ),
    );
  }

  Widget _buildGameGrid(FindPairsState state) {
    if (state.stage == GameStage.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: state.config.gridSize,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: state.config.gridSize * state.config.gridSize,
      itemBuilder: (context, index) {
        return _buildCard(context, state, index);
      },
    );
  }

  Widget _buildCard(BuildContext context, FindPairsState state, int index) {
    final theme = Theme.of(context);
    final viewModel = ref.read(findPairsViewModelProvider.notifier);
    final number = state.numbers.isNotEmpty ? state.numbers[index] : 0;
    final isSelected = state.selectedIndices.contains(index);
    Color cardColor;
    Widget content;
    BoxBorder? border;
    if (state.stage == GameStage.roundCorrect ||
        state.stage == GameStage.roundIncorrect) {
      content = Text(number.toString(), style: theme.textTheme.headlineMedium);
      if (isSelected) {
        cardColor = state.wasLastRoundCorrect!
            ? AppTheme.correctColor
            : AppTheme.incorrectColor;
      } else {
        cardColor = AppTheme.secondaryColor.withAlpha(100);
      }
    } else if (state.stage == GameStage.showingNumbers) {
      content = Text(number.toString(), style: theme.textTheme.headlineMedium);
      cardColor = AppTheme.secondaryColor;
    } else {
      // awaitingInput
      content = const Icon(Icons.question_mark,
          size: 40, color: AppTheme.primaryColor);
      cardColor = AppTheme.accentColor;
      if (isSelected) {
        border = Border.all(color: AppTheme.primaryColor, width: 4);
      }
    }
    return GestureDetector(
      onTap: () => viewModel.selectTile(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: border,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Container(
                key: ValueKey<String>('$content${state.stage}'),
                child: content),
          ),
        ),
      ),
    );
  }
}
