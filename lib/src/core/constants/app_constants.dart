/// Uygulama genelinde kullanılacak sabit değerleri içeren sınıf.
/// Bu, "magic strings" kullanımını önler ve kodun bakımını kolaylaştırır.
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // --- Game Category IDs ---
  static const String mathMemoryChainId = 'math_memory_chain';
  static const String logicPuzzleGridId = 'logic_puzzle_grid';
  static const String findPairsGameId = 'find_pairs_game';
}
