// lib/data/bonus_level_data.dart

class BonusLevel {
  final List<List<String>> grid; // 4x4
  final List<String> targetWords; // 4 words

  BonusLevel(this.grid, this.targetWords);
}

// ONE BONUS LEVEL PER 10 REGULAR LEVELS
final List<BonusLevel> bonusLevels = [
  //0
  BonusLevel(
    [
      ['T', 'E', 'S', 'T'],
      ['N', 'E', 'E', 'F'],
      ['B', 'O', 'D', 'I'],
      ['K', 'O', 'M', 'L'],
    ],
    ['TEST', 'NEED', 'BOOK', 'FILM'],
  ),
  // Bonus Level 1 (after level 10)
  BonusLevel(
    [
      ['C', 'H', 'A', 'T'],
      ['N', 'E', 'E', 'F'],
      ['B', 'O', 'D', 'I'],
      ['K', 'O', 'M', 'L'],
    ],
    ['CHAT', 'NEED', 'BOOK', 'FILM'],
  ),
  //2
  BonusLevel(
    [
      ['F', 'W', 'W', 'L'],
      ['I', 'O', 'I', 'A'],
      ['R', 'O', 'N', 'N'],
      ['E', 'D', 'D', 'D'],
    ],
    ['FIRE', 'WOOD', 'WIND', 'LAND'],
  ),
  // 3
  BonusLevel(
    [
      ['K', 'N', 'O', 'W'],
      ['L', 'A', 'C', 'K'],
      ['Q', 'U', 'I', 'T'],
      ['V', 'O', 'T', 'E'],
    ],
    ['KNOW', 'LACK', 'QUIT', 'VOTE'],
  ),
  //4
  BonusLevel(
    [
      ['C', 'M', 'L', 'W'],
      ['A', 'O', 'O', 'E'],
      ['L', 'R', 'C', 'A'],
      ['L', 'E', 'K', 'R'],
    ],
    ['CALL', 'MORE', 'LOCK', 'WEAR'],
  ),
  //5
  BonusLevel(
    [
      ['F', 'R', 'O', 'M'],
      ['B', 'A', 'L', 'L'],
      ['L', 'I', 'F', 'T'],
      ['K', 'E', 'E', 'P'],
    ],
    ['FROM', 'BALL', 'LIFT', 'KEEP'],
  ),
  // Add more bonus levels here...
];
