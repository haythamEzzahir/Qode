import '../models/level.dart';
import '../models/question.dart';
import '../models/quiz.dart';
import 'predefined_quizzes.dart';

final List<Question> seedQuestions = <Question>[
  Question(
    id: 'seed-dart-b-01',
    statement:
        'Quel mot-clé déclare une variable dont la valeur ne change pas en Dart ?',
    options: const ['var', 'final', 'static', 'late'],
    correctIndex: 1,
    explanation:
        'final affecte une valeur unique qui ne peut plus être réassignée.',
    language: 'Dart',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-dart-b-02',
    statement: 'Quel type représente une suite ordonnée d’éléments en Dart ?',
    options: const ['List', 'Map', 'Set', 'Future'],
    correctIndex: 0,
    explanation: 'List stocke des éléments ordonnés et indexés.',
    language: 'Dart',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-dart-b-03',
    statement: 'Que fait la méthode print() en Dart ?',
    options: const [
      'Elle lit une entrée clavier',
      'Elle affiche une valeur dans la console',
      'Elle arrête le programme',
      'Elle compile le code',
    ],
    correctIndex: 1,
    explanation:
        'print() écrit une représentation de la valeur dans la console.',
    language: 'Dart',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-dart-b-04',
    statement:
        'Quel mot-clé place-t-on devant le corps d’une fonction asynchrone en Dart ?',
    options: const ['await', 'async', 'yield', 'sync'],
    correctIndex: 1,
    explanation:
        'async marque une fonction asynchrone ; await attend un Future à l’intérieur.',
    language: 'Dart',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-dart-b-05',
    statement:
        'Que signifie le type de retour void pour une fonction en Dart ?',
    options: const [
      'Elle retourne null',
      'Elle retourne 0',
      'Elle retourne false',
      'Elle ne retourne aucune valeur',
    ],
    correctIndex: 3,
    explanation: 'void indique que la fonction ne renvoie aucune valeur.',
    language: 'Dart',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-python-b-01',
    statement: 'Comment affiche-t-on du texte dans la console en Python ?',
    options: const [
      'print("Bonjour")',
      'echo "Bonjour"',
      'console.log("Bonjour")',
      'printf("Bonjour")',
    ],
    correctIndex: 0,
    explanation:
        'La fonction intégrée print() affiche un texte dans la console.',
    language: 'Python',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-python-b-02',
    statement: 'Quel symbole commence un commentaire en Python ?',
    options: const ['//', '#', '--', '/*'],
    correctIndex: 1,
    explanation:
        'Le dièse # démarre un commentaire jusqu’à la fin de la ligne.',
    language: 'Python',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-python-b-03',
    statement:
        'Quelle structure répète un bloc un nombre de fois connu en Python ?',
    options: const ['if', 'for', 'def', 'class'],
    correctIndex: 1,
    explanation: 'La boucle for parcourt une séquence ou un range.',
    language: 'Python',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-python-b-04',
    statement: 'Quel type Python représente une valeur vraie ou fausse ?',
    options: const ['int', 'str', 'bool', 'float'],
    correctIndex: 2,
    explanation: 'bool possède deux valeurs : True et False.',
    language: 'Python',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-python-b-05',
    statement: 'Quelle fonction renvoie la longueur d’une liste en Python ?',
    options: const ['count()', 'size()', 'len()', 'length()'],
    correctIndex: 2,
    explanation: 'len(liste) renvoie le nombre d’éléments de la liste.',
    language: 'Python',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-js-i-01',
    statement:
        'Quelle méthode transforme chaque élément d’un tableau et renvoie un nouveau tableau ?',
    options: const ['forEach', 'map', 'filter', 'find'],
    correctIndex: 1,
    explanation:
        'map() applique une fonction à chaque élément et retourne le tableau des résultats.',
    language: 'JavaScript',
    level: Level.intermediate,
  ),
  Question(
    id: 'seed-js-i-02',
    statement: 'Quelle est la valeur de typeof null en JavaScript ?',
    options: const ['"null"', '"undefined"', '"object"', '"number"'],
    correctIndex: 2,
    explanation:
        'typeof null vaut "object" : c’est un comportement historique du langage.',
    language: 'JavaScript',
    level: Level.intermediate,
  ),
  Question(
    id: 'seed-js-i-03',
    statement:
        'Quel mot-clé crée une variable de portée de bloc non réassignable ?',
    options: const ['var', 'let', 'const', 'static'],
    correctIndex: 2,
    explanation:
        'const déclare une liaison de portée de bloc qui ne peut pas être réassignée.',
    language: 'JavaScript',
    level: Level.intermediate,
  ),
  Question(
    id: 'seed-js-i-04',
    statement: 'Que fait la méthode then() sur une Promise ?',
    options: const [
      'Elle crée une promesse',
      'Elle exécute un callback quand la promesse est résolue',
      'Elle annule une promesse',
      'Elle convertit une promesse en tableau',
    ],
    correctIndex: 1,
    explanation:
        'then() enregistre un callback appelé avec la valeur de résolution.',
    language: 'JavaScript',
    level: Level.intermediate,
  ),
  Question(
    id: 'seed-js-i-05',
    statement: 'Quel opérateur vérifie l’égalité stricte en JavaScript ?',
    options: const ['==', '===', '=', '!='],
    correctIndex: 1,
    explanation: '=== compare la valeur et le type sans conversion implicite.',
    language: 'JavaScript',
    level: Level.intermediate,
  ),
  Question(
    id: 'seed-java-b-01',
    statement: 'Quelle méthode est le point d’entrée d’un programme Java ?',
    options: const ['start()', 'run()', 'main()', 'execute()'],
    correctIndex: 2,
    explanation: 'La JVM lance le programme via la méthode statique main().',
    language: 'Java',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-java-b-02',
    statement: 'Quel type Java stocke un nombre entier ?',
    options: const ['int', 'double', 'boolean', 'char'],
    correctIndex: 0,
    explanation: 'int est un type primitif entier de 32 bits.',
    language: 'Java',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-java-b-03',
    statement: 'Quel mot-clé permet d’hériter d’une classe en Java ?',
    options: const ['implements', 'extends', 'inherits', 'super'],
    correctIndex: 1,
    explanation: 'extends établit l’héritage entre deux classes.',
    language: 'Java',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-java-b-04',
    statement: 'Quelle classe est la racine de toutes les classes en Java ?',
    options: const ['Object', 'String', 'Class', 'System'],
    correctIndex: 0,
    explanation:
        'Toutes les classes héritent implicitement de java.lang.Object.',
    language: 'Java',
    level: Level.beginner,
  ),
  Question(
    id: 'seed-java-b-05',
    statement: 'Quel bloc s’exécute lorsqu’une exception est levée ?',
    options: const ['finally', 'catch', 'throw', 'assert'],
    correctIndex: 1,
    explanation: 'catch intercepte et traite une exception levée dans le try.',
    language: 'Java',
    level: Level.beginner,
  ),
  ...predefinedQuestions,
];

final List<Quiz> seedQuizzes = <Quiz>[
  Quiz(
    id: 'DART26',
    title: 'Dart – Débutant',
    language: 'Dart',
    level: Level.beginner,
    questionIds: const [
      'seed-dart-b-01',
      'seed-dart-b-02',
      'seed-dart-b-03',
      'seed-dart-b-04',
      'seed-dart-b-05',
    ],
    createdAt: DateTime(2026, 1, 12),
  ),
  Quiz(
    id: 'JSCR26',
    title: 'JavaScript – Intermédiaire',
    language: 'JavaScript',
    level: Level.intermediate,
    questionIds: const [
      'seed-js-i-01',
      'seed-js-i-02',
      'seed-js-i-03',
      'seed-js-i-04',
      'seed-js-i-05',
    ],
    createdAt: DateTime(2026, 1, 11),
  ),
  Quiz(
    id: 'PYTH26',
    title: 'Python – Débutant',
    language: 'Python',
    level: Level.beginner,
    questionIds: const [
      'seed-python-b-01',
      'seed-python-b-02',
      'seed-python-b-03',
      'seed-python-b-04',
      'seed-python-b-05',
    ],
    createdAt: DateTime(2026, 1, 10),
  ),
  Quiz(
    id: 'JAVA26',
    title: 'Java – Débutant',
    language: 'Java',
    level: Level.beginner,
    questionIds: const [
      'seed-java-b-01',
      'seed-java-b-02',
      'seed-java-b-03',
      'seed-java-b-04',
      'seed-java-b-05',
    ],
    createdAt: DateTime(2026, 1, 9),
  ),
  ...predefinedQuizzes,
];
