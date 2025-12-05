class Level {
  final List<List<String>> grid;
  final Set<String> validWords;
  final List<List<String>> possibleAnswers;

  Level(this.grid, List<String> words, List<List<String>> answerSets)
      : validWords = words.toSet(),
        possibleAnswers = answerSets;
}

final List<Level> levels = [
  //0
  Level(
    [
      ['T', 'E'],
      ['T', 'S'],
    ],
    ['TEST'],
    [
      ['TEST'],
    ],
  ),
  // 1
  Level(
    [
      ['C', 'A', 'T'],
      ['D', 'O', 'G'],
      ['R', 'U', 'N'],
    ],
    ['CAT', 'DOG', 'GOD', 'RUN', 'OUR'],
    [
      ['CAT', 'DOG', 'RUN'],
      ['CAT', 'GOD', 'RUN']
    ],
  ),

  // 2
  Level(
    [
      ['C', 'A', 'T'],
      ['O', 'R', 'E'],
      ['W', 'N', 'D'],
    ],
    [
      'CAT',
      'CAR',
      'CARE',
      'CATER',
      'CARED',
      'CARET',
      'CORE',
      'COW',
      'OWN',
      'ROW',
      'WORE',
      'WORN',
      'ORE',
      // 'OR',
      'ARE',
      'RAT',
      'TAR',
      'ATE',
      'TARE',
      'RED'
    ],
    [
      ['CAT', 'OWN', 'RED'] // one valid full-board tiling:
    ],
  ),

  // 3
  Level(
    [
      ['M', 'O', 'T'],
      ['O', 'R', 'I'],
      ['F', 'E', 'V'],
    ],
    [
      'MOTIVE',
      'FOR',
      'MORE',
      'TIRE',
      'MOVE',
      'FIRE',
      // 'TO',
      // 'OR',
      // 'IF',
      'MOT',
      'ORE',
      'REV',
      'FIVE',
      // 'OF'
    ],
    [
      ['MOTIVE', 'FOR']
    ],
  ),
  // 4
  Level(
    [
      ['C', 'A', 'E'],
      ['D', 'R', 'M'],
      ['T', 'H', 'E'],
    ],
    ['CAR', 'THE', 'THEM', 'ARM', 'EAR', 'HEM', 'CARD', 'THEME'],
    [
      ['CARD', 'THEME'] // one possible solution
    ],
  ),
  // 5
  Level([
    ['A', 'R', 'C', 'T'],
    ['N', 'I', 'H', 'A'],
    ['N', 'T', 'I', 'E'],
  ], [
    // 'AN',
    'ARC',
    'ARCH',
    // 'AT',
    'CHAT',
    'CHIT',
    'EAT',
    'HAT',
    'HIT',
    // 'IN',
    'INN',
    // 'IT',
    'NIT',
    'RAN',
    'TIN',
    'TIE'
  ], [
    ["ARC", "EAT", "INN", "HIT"],
    ["ARC", "HAT", "INN", "TIE"],
    // ["ARCH", "AT", "INN", "TIE"],
    // ["ARCH", "EAT", "INN", "IT"]
  ]),
  // 6
  Level([
    ['S', 'O', 'M'],
    ['H', 'T', 'E'],
    ['I', 'N', 'G']
  ], [
    'MET',
    'GET',
    'SOME',
    'THIN',
    'THING',
    'TOME',
    'MOTH',
    'SOMETHING'
  ], [
    ["SOMETHING"],
    ["THING", "SOME"]
  ]),
  // 7
  Level(
    [
      ['P', 'L', 'A'],
      ['U', 'S', 'N'],
      ['N', 'T', 'E'],
    ],
    [
      'PLANE',
      'PLAN',
      'SUN',
      'LANE',
      'TEN',
      'NET',
      'PLANET',
    ],
    [
      ['PLANET', 'SUN']
    ],
  ),
  // 8
  Level(
    [
      ['P', 'L', 'A'],
      ['H', 'O', 'N'],
      ['E', 'M', 'T'],
    ],
    ['ANT', 'HOME', 'PLAN', 'PLANT'],
    [
      ['PLANT', 'HOME']
    ],
  ),
  // 9
  Level(
    [
      ['D', 'E', 'M', 'I'],
      ['L', 'O', 'B', 'T'],
    ],
    ['TIME', 'BOLD', 'OLD', 'EMIT', 'LOB', 'DEMIT'],
    [
      ['TIME', 'BOLD'],
      ['EMIT', 'BOLD']
    ],
  ),

  // 10
  Level(
    [
      ['O', 'W', 'L'],
      ['N', 'E', 'E'],
      ['K', 'G', 'D'],
    ],
    [
      'KNOW',
      'NOW',
      'OWL',
      'EDGE',
      'KNOWLEDGE',
      'ONE',
      'LEDGE',
      'WON',
      'NEW',
      'KNEW',
      'KNEE',
      'NEED',
      'OWE',
      'WEED',
      'LED',
      'WONK'
    ],
    [
      ['KNOWLEDGE'], // full-board tiling
      ['KNOW', 'LEDGE'],
      ['WONK', 'LEDGE']
    ],
  ),

  //11
  Level(
    [
      ['T', 'S'],
      ['R', 'E'],
      ['O', 'T'],
      ['A', 'D'],
    ],
    [
      'ROAD',
      'TOAD',
      'TEST',
      'TORT',
      'TORE',
      'REST',
      'ROTE',
      'ROT',
      'ORE',
      'SET'
    ],
    [
      ['ROAD', 'TEST'],
      ['REST', 'TOAD']
    ],
  ),
  // 12
  Level(
    [
      ['G', 'O', 'E', 'M'],
      ['D', 'L', 'H', 'I'],
      ['F', 'I', 'S', 'L'],
    ],
    ['GOLD', 'FISH', 'LIME', 'LOG', 'SLIM', 'OLD'],
    [
      ['GOLD', 'FISH', 'LIME']
    ],
  ),

  // 13
  Level(
    [
      ['M', 'E', 'R'],
      ['A', 'K', 'T'],
      ['E', 'U', 'R'],
    ],
    ['MAKER', 'TRUE', 'MAKE', 'RUE', 'TREK'],
    [
      ['MAKER', 'TRUE']
    ],
  ),
// 14
  Level(
    [
      ['A', 'R'],
      ['E', 'T'],
      ['G', 'K'],
      ['N', 'I'],
    ],
    ['KING', 'TEAR', 'EAR', 'GET', 'TEA', 'GEAR', 'ART'],
    [
      ['KING', 'TEAR']
    ],
  ),

  // 15
  Level(
    [
      ['U', 'N'],
      ['O', 'T'],
      ['M', 'A'],
    ],
    ['AMOUNT', 'ATOM', 'UNTO', 'MAT', 'MOT', 'MOUNT'],
    [
      ['AMOUNT']
    ],
  ),

  // 16
  Level(
    [
      ['Y', 'K', 'N', 'I'],
      ['M', 'L', 'O', 'H'],
      ['R', 'A', 'T', 'T'],
    ],
    [
      'ARMY',
      'LOT',
      'THINK',
      'THIN',
      'LAT',
      'RAT',
      'ARM',
      'INK',
      'NOT',
      'HONK',
      'KNOT',
      'TON',
      'TAR'
    ],
    [
      ['ARMY', 'LOT', 'THINK']
    ],
  ),

  // 17
  Level(
    [
      ['A', 'R', 'D', 'E'],
      ['E', 'N', 'O', 'C'],
    ],
    ['NEAR', 'CODE', 'COD', 'EARN', 'ONE', 'NOD', 'CON', 'CONE', 'DONE'],
    [
      ['NEAR', 'CODE'],
      ['EARN', 'CODE']
    ],
  ),

  // 18
  Level(
    [
      ['A', 'I', 'R', 'P'],
      ['E', 'N', 'D', 'O'],
      ['P', 'B', 'L', 'R'],
      ['O', 'U', 'I', 'T'],
    ],
    [
      'AIRPORT',
      'OPEN',
      'BUILD',
      'AIR',
      'PORT',
      'LIT',
      'PEN',
      'PEA',
      'POD',
      'END',
      'ROD'
    ],
    [
      ['AIRPORT', 'OPEN', 'BUILD']
    ],
  ),
];
