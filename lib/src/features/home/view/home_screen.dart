import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindmath_quest/src/core/repositories/user_progress_repository.dart';
import 'package:mindmath_quest/src/core/theme/app_theme.dart';
import 'package:mindmath_quest/src/features/game_flow/view/category_level_screen.dart';
import 'package:mindmath_quest/src/features/home/viewmodel/home_viewmodel.dart';
import 'package:mindmath_quest/src/features/settings/view/settings_screen.dart';
import 'package:mindmath_quest/src/shared/widgets/background_painter.dart';
import 'package:mindmath_quest/src/shared/widgets/custom_card.dart';

/// The home screen of the application.
class HomeScreen extends ConsumerWidget {
  /// Creates a new home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(homeViewModelProvider);
    final userProgressAsync = ref.watch(userProgressProvider);
    final theme = Theme.of(context);

    // Define lists for icons and gradients here, inside the build method.
    const List<IconData> icons = [
      Icons.psychology, // More fitting for memory
      Icons.grid_view_rounded, // More fitting for grid
      Icons.calculate_rounded, // More fitting for sequence
    ];

    final List<Gradient> gradients = [
      LinearGradient(
        colors: [
          AppTheme.primaryColor,
          AppTheme.secondaryColor.withAlpha((255 * 0.8).round())
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      LinearGradient(
        colors: [
          AppTheme.accentColor,
          AppTheme.accentColor.withAlpha((255 * 0.6).round())
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      LinearGradient(
        colors: [
          AppTheme.correctColor,
          AppTheme.correctColor.withAlpha((255 * 0.6).round())
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true, // Allows body to go behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Transparent AppBar
        elevation: 0,
        title: Text(
          'MindMath Quest',
          style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                const Shadow(
                    color: Colors.black38, blurRadius: 10, offset: Offset(0, 2))
              ]),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Painter
          CustomPaint(
            size: Size.infinite,
            painter: BackgroundPainter(),
          ),
          // Main Content
          SafeArea(
            child: categories.when(
              data: (data) => userProgressAsync.when(
                data: (userProgress) => LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final crossAxisCount = (width / 200)
                        .floor()
                        .clamp(2, 4); // Adjust item width (200) as needed
                    final childAspectRatio = width < 400 ? 0.75 : 0.8;

                    return GridView.builder(
                      padding: const EdgeInsets.all(20.0),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 20.0,
                        mainAxisSpacing: 20.0,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final category = data[index];
                        final completedLevel =
                            userProgress.completedLevels[category.id] ?? 0;
                        final icon = icons[index % icons.length];
                        final gradient = gradients[index % gradients.length];

                        return CustomCard(
                          title: category.name,
                          progress:
                              'Level $completedLevel/20', // Assuming 20 levels per category
                          icon: icon,
                          gradient: gradient,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CategoryLevelScreen(
                                    categoryId: category.id),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) =>
                    Center(child: Text('Error: $error')),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}
