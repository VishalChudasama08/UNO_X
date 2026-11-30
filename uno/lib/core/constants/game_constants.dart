/// Exact timing, layout, and scoring constants from `uno_vertical/js/game.js` and `main.js`.
class GameConstants {
  const GameConstants._();

  // Virtual stage dimensions (portrait primary, landscape secondary).
  static const double portraitStageW = 768;
  static const double portraitStageH = 1024;
  static const double portraitContentW = 576;
  static const double portraitContentH = 900;

  static const double landscapeStageW = 1280;
  static const double landscapeStageH = 768;
  static const double landscapeContentW = 1024;
  static const double landscapeContentH = 576;

  // Card dimensions and spacing.
  static const double cardWidth = 100;
  static const double cardHeight = 150;
  static const double cardSpace = 50;
  static const double cardShadowX = 5;
  static const double cardShadowY = 5;

  // Hand span limits in portrait and landscape.
  static const double portraitMaxHandW = 300;
  static const double portraitMaxHandH = 500;
  static const double landscapeMaxHandW = 500;
  static const double landscapeMaxHandH = 300;

  // Exact TweenMax timing values (in milliseconds).
  static const int cardMoveMs = 200;
  static const int cardDealMs = 200;
  static const int cardFlipHalfMs = 200;
  static const int aiThinkMs = 1500;
  static const int aiPostDrawPlayMs = 200;
  static const int lastCardCallTimerMs = 1000;
  static const int playerReadyDelayMs = 1000;
  static const int pageFadeMs = 500;
  static const int blinkHalfMs = 300;
  static const int statusFadeMs = 500;
  static const int statusHoldMs = 1000;
  static const int statusLockMs = 2500;
  static const int roundWinLockMs = 3000;
  static const int scorePanelHoldMs = 4000;
  static const int trueSightRevealMs = 3000;
  static const int colorRouletteStepMs = 100;
  static const int colorRouletteFinalHoldMs = 1000;

  // Match defaults & options.
  static const int minPlayers = 2;
  static const int maxPlayers = 4;
  static const int initialHandSize = 7;
  static const List<int> goalPointOptions = [100, 200, 300, 400, 500];
  static const int totalTutorialPages = 15;
}
