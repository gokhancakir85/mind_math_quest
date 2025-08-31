import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mindmath_quest/src/models/game_category.dart';
import 'package:mindmath_quest/src/core/constants/app_constants.dart'; // YENİ IMPORT

part 'home_viewmodel.g.dart';

/// A viewmodel for the home screen.
@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  Future<List<GameCategory>> build() async {
    // In a real application, you would fetch this data from a service.
    // DEĞİŞİKLİK: ID'leri artık sabitler dosyamızdan alıyoruz.
    return [
      GameCategory(
          id: AppConstants.mathMemoryChainId, name: 'Math Memory Chain'),
      GameCategory(
          id: AppConstants.logicPuzzleGridId, name: 'Logic Puzzle Grid'),
      GameCategory(id: AppConstants.findPairsGameId, name: 'Find Pairs'),
    ];
  }
}
