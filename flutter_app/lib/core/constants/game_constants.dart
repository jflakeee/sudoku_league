/// Shared game constants used across the Sudoku League application.
///
/// Ported from `src/js/utils/constants.js` and various hardcoded values
/// scattered throughout the web app codebase.
library;

// ---------------------------------------------------------------------------
// Difficulty labels (Korean)
// ---------------------------------------------------------------------------

/// Difficulty key to Korean label mapping.
const Map<String, String> kDifficultyLabels = {
  'easy': '쉬움',
  'medium': '보통',
  'normal': '보통',
  'hard': '어려움',
  'expert': '전문가',
  'master': '마스터',
};

/// Canonical difficulty order used for sorting and iteration.
const List<String> kDifficultyOrder = [
  'easy',
  'normal',
  'hard',
  'expert',
  'master',
];

// ---------------------------------------------------------------------------
// Variant labels (Korean)
// ---------------------------------------------------------------------------

/// Variant key to Korean label mapping.
const Map<String, String> kVariantLabels = {
  'standard': '기본',
  'diagonal': '대각선',
  'anti-knight': '안티나이트',
  'anti-king': '안티킹',
  'even-odd': '짝홀',
  'windoku': '윈도쿠',
  'killer': '킬러',
  'thermo': '서모',
  'arrow': '화살표',
  'sandwich': '샌드위치',
  'fog-of-war': '안개전쟁',
};

// ---------------------------------------------------------------------------
// Scoring constants (from scorer.js)
// ---------------------------------------------------------------------------

/// Base points awarded per correct cell input.
const int kBaseCellScore = 250;

/// Base bonus points awarded when the puzzle is completed.
const int kBaseCompletionBonus = 1000;

/// Base bonus for time-attack mode completion.
const int kBaseTimeAttackBonus = 1500;

/// Difficulty-to-score multiplier mapping.
const Map<String, double> kDifficultyMultipliers = {
  'easy': 1.0,
  'normal': 1.5,
  'hard': 2.0,
  'expert': 2.5,
  'master': 3.0,
};

// ---------------------------------------------------------------------------
// XP base values per difficulty (from xp.js)
// ---------------------------------------------------------------------------

/// Base XP awarded per difficulty level on normal completion.
/// Authoritative values are in [BaseXp] (user_xp.dart).
const Map<String, int> kBaseXP = {
  'easy': 20,
  'normal': 40,
  'hard': 70,
  'expert': 100,
  'master': 150,
};

// ---------------------------------------------------------------------------
// Marking / cell colors
// ---------------------------------------------------------------------------

/// Available marking colors for cell highlighting (hex strings).
const List<String> kMarkingColors = [
  '#FFD700', // Gold
  '#FF6B6B', // Red
  '#4ECDC4', // Teal
  '#45B7D1', // Blue
  '#96CEB4', // Green
  '#FFEAA7', // Light yellow
  '#DDA0DD', // Plum
  '#98D8C8', // Mint
];

// ---------------------------------------------------------------------------
// Game limits & tuning
// ---------------------------------------------------------------------------

/// Maximum number of game history records to keep.
const int kMaxHistoryRecords = 200;

/// Auto-save interval in seconds.
const int kAutoSaveInterval = 30;

/// Maximum undo stack depth.
const int kMaxUndoStack = 100;

/// Default number of hints available per game.
const int kDefaultHints = 3;

// ---------------------------------------------------------------------------
// Even-Odd variant markers
// ---------------------------------------------------------------------------

/// No parity marker.
const int kParityNone = 0;

/// Cell contains an odd number.
const int kParityOdd = 1;

/// Cell contains an even number.
const int kParityEven = 2;

/// Probability of marking a cell in even-odd variant generation.
const double kEvenOddMarkProbability = 0.35;

// ---------------------------------------------------------------------------
// Supported board sizes
// ---------------------------------------------------------------------------

/// All supported Sudoku board sizes.
const List<int> kSupportedBoardSizes = [4, 6, 9, 12, 16];

/// Board sizes that support variant rules (diagonal, windoku, etc.).
const int kVariantOnlySize = 9;

// ---------------------------------------------------------------------------
// Defaults
// ---------------------------------------------------------------------------

/// Default locale for the app.
const String kDefaultLocale = 'ko';

/// Default display name for guest users.
const String kGuestDisplayName = '게스트';

// ---------------------------------------------------------------------------
// Ad Unit IDs (Google AdMob test IDs)
// ---------------------------------------------------------------------------

/// Test banner ad unit ID for Android.
const String kTestBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';

/// Test banner ad unit ID for iOS.
const String kTestBannerIos = 'ca-app-pub-3940256099942544/2934735716';

/// Test interstitial ad unit ID for Android.
const String kTestInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';

/// Test interstitial ad unit ID for iOS.
const String kTestInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';

/// Test rewarded ad unit ID for Android.
const String kTestRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';

/// Test rewarded ad unit ID for iOS.
const String kTestRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
