import '../models/level.dart';
import '../models/question.dart';
import '../models/quiz.dart';

/// Built-in quizzes that complete `demo_dataset.dart`: with it, every
/// technology has one quiz per level (BR-19).
typedef _Item =
    ({String ask, List<String> options, int answer, String explanation});

class _Set {
  const _Set(this.code, this.language, this.level, this.items);

  final String code;
  final String language;
  final Level level;
  final List<_Item> items;

  String questionId(int index) =>
      'seed-${code.toLowerCase()}-${(index + 1).toString().padLeft(2, '0')}';
}

final List<Question> predefinedQuestions = [
  for (final set in _sets)
    for (final (index, item) in set.items.indexed)
      Question(
        id: set.questionId(index),
        statement: item.ask,
        options: item.options,
        correctIndex: item.answer,
        explanation: item.explanation,
        language: set.language,
        level: set.level,
      ),
];

final List<Quiz> predefinedQuizzes = [
  for (final set in _sets)
    Quiz(
      id: set.code,
      title: '${set.language} – ${set.level.label}',
      language: set.language,
      level: set.level,
      questionIds: [
        for (var index = 0; index < set.items.length; index++)
          set.questionId(index),
      ],
      createdAt: DateTime(2026),
    ),
];

const List<_Set> _sets = [
  _Set('DART27', 'Dart', Level.intermediate, [
    (
      ask: 'Que vaut x ?? 5 quand x est null ?',
      options: ['null', '5', '0', 'Une erreur'],
      answer: 1,
      explanation:
          '?? renvoie la valeur de droite quand celle de gauche est null.',
    ),
    (
      ask:
          'Quel opérateur appelle une méthode seulement si l’objet n’est pas null ?',
      options: ['!.', '??', '?.', '..'],
      answer: 2,
      explanation:
          'objet?.methode() renvoie null au lieu d’échouer si l’objet est null.',
    ),
    (
      ask: 'Que vaut [1, 2, 3].where((n) => n > 1).toList() ?',
      options: ['[2, 3]', '[1]', '[1, 2, 3]', '[false, true, true]'],
      answer: 0,
      explanation:
          'where() garde seulement les éléments qui vérifient la condition.',
    ),
    (
      ask: 'Que représente un Future ?',
      options: [
        'Une liste infinie',
        'Une variable globale',
        'Un type de boucle',
        'Une valeur ou une erreur disponible plus tard',
      ],
      answer: 3,
      explanation:
          'Un Future représente le résultat d’une opération asynchrone.',
    ),
    (
      ask: 'Quel mot-clé rend obligatoire un paramètre nommé ?',
      options: ['needed', 'final', 'required', 'const'],
      answer: 2,
      explanation: 'required oblige l’appelant à fournir le paramètre nommé.',
    ),
  ]),
  _Set('DART28', 'Dart', Level.advanced, [
    (
      ask: 'Quelle est la différence entre final et const ?',
      options: [
        'Il n’y a aucune différence',
        'const est connu à la compilation, final peut être calculé à l’exécution',
        'final est connu à la compilation, const est calculé à l’exécution',
        'const ne s’applique qu’aux nombres',
      ],
      answer: 1,
      explanation:
          'Une valeur const doit être connue à la compilation ; final est affecté une seule fois, même à l’exécution.',
    ),
    (
      ask: 'Quel mot-clé ajoute un mixin à une classe ?',
      options: ['with', 'extends', 'implements', 'on'],
      answer: 0,
      explanation: 'class A with B ajoute à A les membres du mixin B.',
    ),
    (
      ask: 'Que renvoie une fonction marquée async* ?',
      options: ['Un Future', 'Un Iterable', 'Une List', 'Un Stream'],
      answer: 3,
      explanation:
          'async* avec yield produit plusieurs valeurs asynchrones dans un Stream.',
    ),
    (
      ask: 'À quoi sert une extension ?',
      options: [
        'À créer automatiquement une sous-classe',
        'À rendre une classe abstraite',
        'À ajouter des méthodes à un type existant sans le modifier',
        'À importer un package',
      ],
      answer: 2,
      explanation:
          'extension on Type ajoute des membres utilisables sur ce type, sans héritage.',
    ),
    (
      ask: 'Que permet une classe sealed ?',
      options: [
        'Elle n’a qu’une seule instance',
        'Le compilateur connaît tous ses sous-types directs',
        'Tous ses champs deviennent privés',
        'Elle ne peut avoir aucun sous-type',
      ],
      answer: 1,
      explanation:
          'Les sous-types directs sont dans la même bibliothèque : un switch peut donc vérifier que tous les cas sont traités.',
    ),
  ]),
  _Set('PYTH27', 'Python', Level.intermediate, [
    (
      ask: 'Que vaut [n * 2 for n in range(3)] ?',
      options: ['[2, 4, 6]', '[0, 2, 4]', '[0, 1, 2]', '[0, 2, 4, 6]'],
      answer: 1,
      explanation:
          'range(3) donne 0, 1, 2 ; chaque valeur est ensuite doublée.',
    ),
    (
      ask: 'Quelle structure associe des clés à des valeurs ?',
      options: ['list', 'tuple', 'set', 'dict'],
      answer: 3,
      explanation: 'Un dict associe chaque clé unique à une valeur.',
    ),
    (
      ask: 'Que vaut "python"[0:2] ?',
      options: ['"py"', '"pyt"', '"yt"', '"p"'],
      answer: 0,
      explanation: 'La tranche va de l’indice 0 inclus à l’indice 2 exclu.',
    ),
    (
      ask: 'Quel bloc s’exécute avec ou sans exception ?',
      options: ['except', 'else', 'finally', 'raise'],
      answer: 2,
      explanation:
          'finally s’exécute dans les deux cas, par exemple pour fermer un fichier.',
    ),
    (
      ask: 'Que signifie *args dans les paramètres d’une fonction ?',
      options: [
        'Un pointeur vers une liste',
        'Un nombre variable d’arguments positionnels',
        'Un nombre variable d’arguments nommés',
        'Une multiplication',
      ],
      answer: 1,
      explanation:
          '*args regroupe les arguments positionnels dans un tuple ; **kwargs regroupe les arguments nommés.',
    ),
  ]),
  _Set('PYTH28', 'Python', Level.advanced, [
    (
      ask: 'Que fait le mot-clé yield dans une fonction ?',
      options: [
        'Il arrête le programme',
        'Il importe un module',
        'Il crée un thread',
        'Il produit une valeur et met la fonction en pause',
      ],
      answer: 3,
      explanation:
          'Une fonction avec yield est un générateur : elle reprend où elle s’était arrêtée.',
    ),
    (
      ask: 'Que fait en général un décorateur de fonction ?',
      options: [
        'Il reçoit une fonction et en renvoie une version modifiée',
        'Il ajoute un commentaire à la fonction',
        'Il supprime la fonction après son appel',
        'Il répète la fonction dans une boucle',
      ],
      answer: 0,
      explanation: '@decorateur équivaut à f = decorateur(f).',
    ),
    (
      ask:
          'def f(x, l=[]): l.append(x); return l\nAprès un appel f(1), que renvoie f(2) ?',
      options: ['[2]', '[1, 2]', '[1]', 'Une erreur'],
      answer: 1,
      explanation:
          'La liste par défaut est créée une seule fois, à la définition de la fonction, puis partagée entre les appels.',
    ),
    (
      ask: 'Quelle méthode est appelée à l’entrée d’un bloc with ?',
      options: ['__init__', '__open__', '__enter__', '__call__'],
      answer: 2,
      explanation: 'with appelle __enter__ au début et __exit__ à la fin.',
    ),
    (
      ask: 'Que fait le GIL dans la version standard de CPython ?',
      options: [
        'Il laisse un seul thread à la fois exécuter le bytecode Python',
        'Il limite la mémoire à 4 Go',
        'Il limite le nombre de modules importés',
        'Il interdit la création de threads',
      ],
      answer: 0,
      explanation:
          'Le GIL est un verrou global : les threads existent, mais n’exécutent pas le bytecode Python en parallèle.',
    ),
  ]),
  _Set('JSCR25', 'JavaScript', Level.beginner, [
    (
      ask: 'Quel mot-clé déclare une variable qu’on peut réassigner ?',
      options: ['let', 'const', 'define', 'int'],
      answer: 0,
      explanation:
          'let crée une variable réassignable ; const interdit la réassignation.',
    ),
    (
      ask: 'Comment affiche-t-on un texte dans la console ?',
      options: [
        'print("Bonjour")',
        'echo "Bonjour"',
        'console.log("Bonjour")',
        'System.out.println("Bonjour")',
      ],
      answer: 2,
      explanation:
          'console.log() écrit dans la console du navigateur ou de Node.js.',
    ),
    (
      ask: 'Quelle propriété donne le nombre d’éléments d’un tableau ?',
      options: ['size', 'length', 'count', 'total'],
      answer: 1,
      explanation: '[1, 2, 3].length vaut 3.',
    ),
    (
      ask: 'Que vaut "5" + 2 ?',
      options: ['7', 'NaN', 'Une erreur', '"52"'],
      answer: 3,
      explanation: 'Avec une chaîne, + concatène : 2 est converti en "2".',
    ),
    (
      ask: 'Comment écrit-on un commentaire sur une ligne ?',
      options: [
        '# commentaire',
        '-- commentaire',
        '// commentaire',
        '** commentaire',
      ],
      answer: 2,
      explanation: 'Tout ce qui suit // est ignoré jusqu’à la fin de la ligne.',
    ),
  ]),
  _Set('JSCR27', 'JavaScript', Level.advanced, [
    (
      ask: 'Qu’est-ce qu’une closure ?',
      options: [
        'Une fonction sans paramètre',
        'Une fonction qui garde accès aux variables du contexte où elle est créée',
        'Une boucle qui se termine seule',
        'Un objet qui ne peut plus être modifié',
      ],
      answer: 1,
      explanation:
          'La fonction conserve l’accès à ces variables même après la fin de la fonction qui les contient.',
    ),
    (
      ask:
          'console.log("A");\n'
          'setTimeout(() => console.log("B"), 0);\n'
          'Promise.resolve().then(() => console.log("C"));\n'
          'console.log("D");\n'
          'Quel est l’ordre d’affichage ?',
      options: ['A B C D', 'A D B C', 'A D C B', 'A C D B'],
      answer: 2,
      explanation:
          'Le code synchrone passe d’abord, puis les promesses (microtâches), puis setTimeout.',
    ),
    (
      ask: 'Que renvoie une fonction async ?',
      options: [
        'Toujours undefined',
        'Un callback',
        'Un générateur',
        'Toujours une Promise',
      ],
      answer: 3,
      explanation:
          'La valeur renvoyée est automatiquement placée dans une Promise.',
    ),
    (
      ask: 'Que vaut this dans une fonction fléchée ?',
      options: [
        'La fonction elle-même',
        'Le this du contexte où elle est définie',
        'Toujours l’objet global',
        'L’objet qui appelle la fonction',
      ],
      answer: 1,
      explanation: 'Une fonction fléchée n’a pas son propre this.',
    ),
    (
      ask: 'Que donne Promise.all() si une des promesses est rejetée ?',
      options: [
        'Une promesse rejetée',
        'Un tableau avec null à sa place',
        'Une promesse qui ne se termine jamais',
        'Seulement les promesses réussies',
      ],
      answer: 0,
      explanation:
          'Promise.all() échoue dès le premier rejet ; Promise.allSettled() attend tous les résultats.',
    ),
  ]),
  _Set('JAVA27', 'Java', Level.intermediate, [
    (
      ask: 'Quelle collection refuse les doublons ?',
      options: ['ArrayList', 'LinkedList', 'HashSet', 'Vector'],
      answer: 2,
      explanation:
          'Un Set, comme HashSet, ne contient jamais deux éléments égaux.',
    ),
    (
      ask: 'Comment compare-t-on le contenu de deux String a et b ?',
      options: ['a == b', 'a.equals(b)', 'a = b', 'a.same(b)'],
      answer: 1,
      explanation: '== compare les références ; equals() compare le texte.',
    ),
    (
      ask: 'Quel mot-clé interdit d’hériter d’une classe ?',
      options: ['final', 'static', 'abstract', 'const'],
      answer: 0,
      explanation: 'Une classe final ne peut pas avoir de sous-classe.',
    ),
    (
      ask: 'Combien d’interfaces une classe peut-elle implémenter ?',
      options: [
        'Une seule',
        'Deux au maximum',
        'Aucune si elle hérite d’une classe',
        'Plusieurs',
      ],
      answer: 3,
      explanation:
          'Java limite l’héritage à une classe, mais autorise plusieurs interfaces.',
    ),
    (
      ask: 'Quel modificateur réserve un champ à sa propre classe ?',
      options: ['public', 'private', 'protected', 'static'],
      answer: 1,
      explanation:
          'Un champ private n’est pas accessible depuis les autres classes.',
    ),
  ]),
  _Set('JAVA28', 'Java', Level.advanced, [
    (
      ask: 'Que fait la méthode filter() d’un Stream ?',
      options: [
        'Elle trie les éléments',
        'Elle garde les éléments qui vérifient une condition',
        'Elle supprime des éléments de la collection d’origine',
        'Elle compte les éléments',
      ],
      answer: 1,
      explanation:
          'filter() renvoie un nouveau Stream ; la collection d’origine ne change pas.',
    ),
    (
      ask: 'Si on redéfinit equals(), quelle méthode faut-il aussi redéfinir ?',
      options: ['toString()', 'clone()', 'finalize()', 'hashCode()'],
      answer: 3,
      explanation:
          'Deux objets égaux doivent avoir le même hashCode, sinon HashMap et HashSet fonctionnent mal.',
    ),
    (
      ask:
          'Quelle interface fonctionnelle reçoit une valeur et renvoie un booléen ?',
      options: ['Predicate', 'Supplier', 'Consumer', 'Runnable'],
      answer: 0,
      explanation: 'Predicate<T> définit la méthode boolean test(T valeur).',
    ),
    (
      ask: 'À quoi sert try-with-resources ?',
      options: [
        'À relancer le code en cas d’erreur',
        'À ignorer les exceptions',
        'À fermer automatiquement les ressources',
        'À lancer un nouveau thread',
      ],
      answer: 2,
      explanation:
          'Les objets AutoCloseable déclarés dans le try sont fermés à la fin du bloc.',
    ),
    (
      ask: 'Que garantit le mot-clé volatile sur un champ ?',
      options: [
        'Sa valeur ne change jamais',
        'Les threads voient la dernière valeur écrite',
        'Une opération comme i++ devient atomique',
        'Le champ est enregistré sur le disque',
      ],
      answer: 1,
      explanation:
          'volatile assure la visibilité entre threads, mais ne rend pas i++ atomique.',
    ),
  ]),
  _Set('CLNG26', 'C', Level.beginner, [
    (
      ask: 'Quelle fonction affiche un texte formaté en C ?',
      options: ['print', 'echo', 'printf', 'cout'],
      answer: 2,
      explanation: 'printf() écrit un texte formaté sur la sortie standard.',
    ),
    (
      ask: 'Quel fichier d’en-tête déclare printf ?',
      options: ['<stdio.h>', '<string.h>', '<math.h>', '<time.h>'],
      answer: 0,
      explanation: 'stdio.h contient les fonctions d’entrée et de sortie.',
    ),
    (
      ask: 'Quel caractère termine une instruction en C ?',
      options: [':', '.', ',', ';'],
      answer: 3,
      explanation: 'Une instruction simple se termine par un point-virgule.',
    ),
    (
      ask: 'Quel est l’indice du premier élément d’un tableau en C ?',
      options: ['1', '0', '-1', 'Cela dépend du type'],
      answer: 1,
      explanation: 'Un tableau de n éléments va de l’indice 0 à n - 1.',
    ),
    (
      ask: 'Quel format affiche un int avec printf ?',
      options: ['%s', '%f', '%d', '%c'],
      answer: 2,
      explanation:
          '%d affiche un entier, %s une chaîne, %f un réel et %c un caractère.',
    ),
  ]),
  _Set('CLNG27', 'C', Level.intermediate, [
    (
      ask: 'Que donne l’expression &x ?',
      options: [
        'La valeur de x',
        'L’adresse de x',
        'La taille de x',
        'Le double de x',
      ],
      answer: 1,
      explanation: '& donne l’adresse mémoire d’une variable.',
    ),
    (
      ask: 'Quel caractère marque la fin d’une chaîne en C ?',
      options: [r"'\n'", r"'\t'", "'.'", r"'\0'"],
      answer: 3,
      explanation: r"Le caractère nul '\0' indique la fin de la chaîne.",
    ),
    (
      ask: 'Quelle fonction libère la mémoire obtenue avec malloc ?',
      options: ['delete', 'free', 'clear', 'release'],
      answer: 1,
      explanation:
          'Chaque malloc() réussi doit être suivi d’un free() quand la mémoire ne sert plus.',
    ),
    (
      ask: 'Que vaut 7 / 2 en C ?',
      options: ['3', '3.5', '4', 'Une erreur'],
      answer: 0,
      explanation:
          'Entre deux entiers, la division garde seulement la partie entière.',
    ),
    (
      ask:
          'Quel opérateur accède au champ d’une structure depuis un pointeur ?',
      options: ['.', '::', '->', '&'],
      answer: 2,
      explanation: 'p->champ est équivalent à (*p).champ.',
    ),
  ]),
  _Set('CLNG28', 'C', Level.advanced, [
    (
      ask: 'Que reçoit une fonction quand on lui passe un tableau ?',
      options: [
        'Un pointeur vers le premier élément',
        'Une copie complète du tableau',
        'La taille du tableau',
        'Le dernier élément',
      ],
      answer: 0,
      explanation:
          'Le tableau est converti en pointeur : la fonction ne connaît donc pas sa taille.',
    ),
    (
      ask: 'Que se passe-t-il si on lit la mémoire après free(p) ?',
      options: [
        'On obtient toujours 0',
        'Le compilateur refuse le code',
        'Le comportement est indéfini',
        'La mémoire est allouée à nouveau',
      ],
      answer: 2,
      explanation:
          'Le programme peut sembler marcher, afficher n’importe quoi ou planter.',
    ),
    (
      ask: 'int t[5]; int *p = t;\nQue désigne p + 2 ?',
      options: [
        'L’adresse située 2 octets après t',
        'L’adresse de t[2]',
        'La valeur t[0] + 2',
        'L’adresse de t[1]',
      ],
      answer: 1,
      explanation:
          'L’arithmétique des pointeurs avance d’éléments, pas d’octets.',
    ),
    (
      ask: 'Que change static devant une variable locale ?',
      options: [
        'Elle devient constante',
        'Elle est visible dans tous les fichiers',
        'Elle est stockée sur la pile',
        'Elle garde sa valeur entre les appels',
      ],
      answer: 3,
      explanation:
          'La variable est initialisée une seule fois et existe pendant tout le programme.',
    ),
    (
      ask: 'Que vaut 5 & 3 en C ?',
      options: ['1', '7', '6', '8'],
      answer: 0,
      explanation: '101 & 011 = 001 en binaire, donc 1.',
    ),
  ]),
  _Set('CPPX26', 'C++', Level.beginner, [
    (
      ask: 'Quel objet affiche du texte dans la console en C++ ?',
      options: ['std::cin', 'std::cout', 'std::console', 'std::out'],
      answer: 1,
      explanation: 'std::cout est la sortie standard ; std::cin est l’entrée.',
    ),
    (
      ask: 'Quel opérateur envoie une valeur vers std::cout ?',
      options: ['>>', '->', '<<', '::'],
      answer: 2,
      explanation: 'std::cout << valeur écrit la valeur dans la console.',
    ),
    (
      ask: 'Quel type de la bibliothèque standard contient du texte ?',
      options: ['std::string', 'std::text', 'std::varchar', 'std::word'],
      answer: 0,
      explanation:
          'std::string gère une chaîne de caractères de taille variable.',
    ),
    (
      ask: 'Quel mot-clé définit une classe en C++ ?',
      options: ['object', 'class', 'type', 'define'],
      answer: 1,
      explanation: 'class Nom { ... }; définit une classe.',
    ),
    (
      ask: 'Quel conteneur est un tableau dont la taille peut changer ?',
      options: ['std::array', 'std::pair', 'std::tuple', 'std::vector'],
      answer: 3,
      explanation:
          'std::vector s’agrandit avec push_back() ; std::array a une taille fixe.',
    ),
  ]),
  _Set('CPPX27', 'C++', Level.intermediate, [
    (
      ask: 'Que signifie & dans void f(int& x) ?',
      options: [
        'x est une copie',
        'x est un pointeur nul',
        'x est une référence vers la variable passée',
        'x est une constante',
      ],
      answer: 2,
      explanation:
          'Modifier x dans la fonction modifie la variable de l’appelant.',
    ),
    (
      ask: 'Qu’est-ce qui est appelé quand un objet est détruit ?',
      options: [
        'Son destructeur',
        'Son constructeur',
        'Sa méthode delete()',
        'La fonction main()',
      ],
      answer: 0,
      explanation: 'Le destructeur ~Classe() libère les ressources de l’objet.',
    ),
    (
      ask: 'Quel mot-clé active le polymorphisme sur une méthode ?',
      options: ['static', 'inline', 'friend', 'virtual'],
      answer: 3,
      explanation:
          'Avec virtual, la version appelée dépend du type réel de l’objet.',
    ),
    (
      ask: 'Quelle est la visibilité par défaut des membres d’une class ?',
      options: ['public', 'private', 'protected', 'friend'],
      answer: 1,
      explanation:
          'Les membres d’une class sont private ; ceux d’une struct sont public.',
    ),
    (
      ask: 'Dans quel ordre std::map parcourt-il ses clés ?',
      options: [
        'L’ordre d’insertion',
        'Un ordre aléatoire',
        'L’ordre croissant par défaut',
        'L’ordre inverse d’insertion',
      ],
      answer: 2,
      explanation:
          'std::map garde ses clés triées ; std::unordered_map ne garantit aucun ordre.',
    ),
  ]),
  _Set('CPPX28', 'C++', Level.advanced, [
    (
      ask: 'Quel pointeur intelligent est le seul propriétaire de son objet ?',
      options: [
        'std::shared_ptr',
        'std::unique_ptr',
        'std::weak_ptr',
        'std::raw_ptr',
      ],
      answer: 1,
      explanation:
          'std::unique_ptr ne se copie pas ; il peut seulement être déplacé.',
    ),
    (
      ask: 'Que fait std::move(x) ?',
      options: [
        'Elle copie x',
        'Elle détruit x',
        'Elle déplace x sur la pile',
        'Elle convertit x en rvalue pour permettre un déplacement',
      ],
      answer: 3,
      explanation:
          'std::move ne déplace rien elle-même : c’est une conversion qui autorise le déplacement.',
    ),
    (
      ask: 'Quel est le principe RAII ?',
      options: [
        'Lier une ressource à la durée de vie d’un objet',
        'Allouer toute la mémoire au démarrage',
        'Interdire les exceptions',
        'Exécuter le code en parallèle',
      ],
      answer: 0,
      explanation:
          'Le constructeur prend la ressource et le destructeur la libère, même en cas d’exception.',
    ),
    (
      ask: 'À quoi sert un template ?',
      options: [
        'À mettre en forme l’affichage',
        'À importer une bibliothèque',
        'À écrire un code générique pour plusieurs types',
        'À lancer un thread',
      ],
      answer: 2,
      explanation:
          'Le compilateur génère une version du code pour chaque type utilisé.',
    ),
    (
      ask: 'Pourquoi rendre virtuel le destructeur d’une classe de base ?',
      options: [
        'Pour interdire l’héritage',
        'Pour bien détruire un objet dérivé via un pointeur de base',
        'Pour accélérer la destruction',
        'Pour rendre la classe abstraite',
      ],
      answer: 1,
      explanation:
          'Sans destructeur virtuel, delete sur un pointeur de base a un comportement indéfini si l’objet est dérivé.',
    ),
  ]),
  _Set('PHPX26', 'PHP', Level.beginner, [
    (
      ask: 'Par quel caractère commence une variable en PHP ?',
      options: ['@', '#', r'$', '%'],
      answer: 2,
      explanation:
          r'Une variable PHP s’écrit toujours avec $, par exemple $nom.',
    ),
    (
      ask: 'Quelle instruction affiche du texte en PHP ?',
      options: ['echo', 'console.log', 'cout', 'puts'],
      answer: 0,
      explanation: 'echo "Bonjour"; envoie le texte dans la page.',
    ),
    (
      ask: 'Quelle balise ouvre un bloc de code PHP ?',
      options: ['<script>', '<code>', '{{', '<?php'],
      answer: 3,
      explanation: 'Le code PHP se place entre <?php et ?>.',
    ),
    (
      ask: 'Quel opérateur assemble deux chaînes en PHP ?',
      options: ['+', '.', '&', '~'],
      answer: 1,
      explanation: '"Bon" . "jour" donne "Bonjour".',
    ),
    (
      ask: 'Quelle fonction compte les éléments d’un tableau en PHP ?',
      options: ['length()', 'size()', 'count()', 'total()'],
      answer: 2,
      explanation: 'count([1, 2, 3]) vaut 3.',
    ),
  ]),
  _Set('PHPX27', 'PHP', Level.intermediate, [
    (
      ask:
          'Quelle variable contient les champs d’un formulaire envoyé en POST ?',
      options: [r'$_GET', r'$_POST', r'$_SESSION', r'$_COOKIE'],
      answer: 1,
      explanation: r'$_POST contient les champs envoyés avec la méthode POST.',
    ),
    (
      ask: 'Comment crée-t-on un tableau associatif en PHP ?',
      options: [
        "['nom' => 'Sara']",
        "['nom' : 'Sara']",
        "{'nom', 'Sara'}",
        "('nom' -> 'Sara')",
      ],
      answer: 0,
      explanation: '=> relie chaque clé à sa valeur.',
    ),
    (
      ask: 'Quelle fonction démarre une session PHP ?',
      options: [
        'start_session()',
        'open_session()',
        'new_session()',
        'session_start()',
      ],
      answer: 3,
      explanation:
          r'Après session_start(), les données se lisent dans $_SESSION.',
    ),
    (
      ask: 'Que se passe-t-il si le fichier demandé n’existe pas ?',
      options: [
        'include et require continuent le script',
        'include arrête le script, require continue',
        'require arrête le script, include continue',
        'include et require arrêtent le script',
      ],
      answer: 2,
      explanation:
          'require provoque une erreur fatale ; include affiche seulement un avertissement.',
    ),
    (
      ask: 'Quelle fonction découpe "a,b,c" en tableau ?',
      options: ['implode()', 'explode()', 'join()', 'merge()'],
      answer: 1,
      explanation:
          'explode(",", "a,b,c") donne ["a", "b", "c"] ; implode() fait l’inverse.',
    ),
  ]),
  _Set('PHPX28', 'PHP', Level.advanced, [
    (
      ask: 'Comment éviter les injections SQL avec PDO ?',
      options: [
        'Avec addslashes()',
        'Avec des requêtes préparées',
        'Avec md5()',
        'En envoyant les données en GET',
      ],
      answer: 1,
      explanation:
          'prepare() et execute() séparent la requête SQL des valeurs de l’utilisateur.',
    ),
    (
      ask: 'Quelle fonction faut-il utiliser pour stocker un mot de passe ?',
      options: ['md5()', 'sha1()', 'password_hash()', 'base64_encode()'],
      answer: 2,
      explanation:
          'password_hash() crée un hachage lent et salé, vérifié avec password_verify().',
    ),
    (
      ask: 'À quoi sert un trait en PHP ?',
      options: [
        'À réutiliser des méthodes dans plusieurs classes',
        'À créer une base de données',
        'À déclarer une constante',
        'À gérer les erreurs',
      ],
      answer: 0,
      explanation:
          'use NomDuTrait; ajoute ses méthodes à la classe, sans héritage.',
    ),
    (
      ask: 'Que vaut 1 <=> 2 en PHP ?',
      options: ['0', '1', 'true', '-1'],
      answer: 3,
      explanation:
          '<=> renvoie -1, 0 ou 1 selon que la gauche est plus petite, égale ou plus grande.',
    ),
    (
      ask: 'Que fait declare(strict_types=1) ?',
      options: [
        'Elle refuse les conversions automatiques de types dans les appels',
        'Elle rend toutes les variables constantes',
        'Elle oblige à typer toutes les variables',
        'Elle affiche toutes les erreurs',
      ],
      answer: 0,
      explanation:
          'Passer "5" à un paramètre int provoque alors une TypeError. Seul un int est encore accepté comme float.',
    ),
  ]),
  _Set('SQLX26', 'SQL', Level.beginner, [
    (
      ask: 'Quelle commande SQL lit des données ?',
      options: ['SELECT', 'GET', 'READ', 'OPEN'],
      answer: 0,
      explanation: 'SELECT choisit les colonnes à lire dans une table.',
    ),
    (
      ask: 'Quelle clause garde les lignes qui respectent une condition ?',
      options: ['ORDER BY', 'FILTER BY', 'FROM', 'WHERE'],
      answer: 3,
      explanation:
          'WHERE age > 18 garde seulement les lignes où age dépasse 18.',
    ),
    (
      ask: 'Quelle commande ajoute une ligne dans une table ?',
      options: ['ADD ROW', 'INSERT INTO', 'UPDATE', 'CREATE'],
      answer: 1,
      explanation:
          'INSERT INTO table (colonnes) VALUES (valeurs) ajoute une ligne.',
    ),
    (
      ask: 'Que signifie * dans SELECT * FROM clients ?',
      options: [
        'Toutes les tables',
        'La première ligne',
        'Toutes les colonnes',
        'Une multiplication',
      ],
      answer: 2,
      explanation: 'L’étoile demande toutes les colonnes de la table.',
    ),
    (
      ask: 'Quelle clause trie le résultat ?',
      options: ['SORT BY', 'ORDER BY', 'GROUP BY', 'ARRANGE BY'],
      answer: 1,
      explanation: 'ORDER BY nom trie par nom ; ajouter DESC inverse l’ordre.',
    ),
  ]),
  _Set('SQLX27', 'SQL', Level.intermediate, [
    (
      ask:
          'Quelle jointure garde toutes les lignes de gauche, même sans correspondance ?',
      options: ['INNER JOIN', 'NATURAL JOIN', 'RIGHT JOIN', 'LEFT JOIN'],
      answer: 3,
      explanation: 'Sans correspondance, les colonnes de droite valent NULL.',
    ),
    (
      ask: 'Quelle clause filtre les groupes créés par GROUP BY ?',
      options: ['WHERE', 'HAVING', 'ORDER BY', 'DISTINCT'],
      answer: 1,
      explanation:
          'WHERE filtre les lignes avant le regroupement, HAVING filtre les groupes après.',
    ),
    (
      ask: 'Quelle fonction compte les lignes ?',
      options: ['SUM(*)', 'TOTAL(*)', 'COUNT(*)', 'NUMBER(*)'],
      answer: 2,
      explanation:
          'COUNT(*) renvoie le nombre de lignes, y compris celles avec des NULL.',
    ),
    (
      ask: 'Comment trouver les lignes où ville n’a pas de valeur ?',
      options: [
        'WHERE ville IS NULL',
        'WHERE ville = NULL',
        'WHERE ville = 0',
        'WHERE ville EMPTY',
      ],
      answer: 0,
      explanation:
          'Une comparaison = NULL n’est jamais vraie : il faut utiliser IS NULL.',
    ),
    (
      ask: 'Quel mot-clé retire les doublons d’un SELECT ?',
      options: ['NODUP', 'SINGLE', 'DISTINCT', 'ONLY'],
      answer: 2,
      explanation: 'SELECT DISTINCT ville renvoie chaque ville une seule fois.',
    ),
  ]),
  _Set('SQLX28', 'SQL', Level.advanced, [
    (
      ask: 'Que garantit l’atomicité d’une transaction ?',
      options: [
        'Elle est toujours rapide',
        'Toutes ses opérations sont appliquées, ou aucune',
        'Elle ne touche qu’une seule ligne',
        'Elle ne peut pas être annulée',
      ],
      answer: 1,
      explanation:
          'C’est le A de ACID : une transaction n’est jamais appliquée à moitié.',
    ),
    (
      ask: 'À quoi sert surtout un index ?',
      options: [
        'À accélérer la recherche de lignes',
        'À chiffrer une table',
        'À sauvegarder la base',
        'À limiter le nombre de lignes',
      ],
      answer: 0,
      explanation:
          'Un index accélère les lectures, mais ralentit un peu les écritures.',
    ),
    (
      ask: 'Quelle commande annule une transaction en cours ?',
      options: ['COMMIT', 'UNDO', 'CANCEL', 'ROLLBACK'],
      answer: 3,
      explanation: 'ROLLBACK annule les changements ; COMMIT les valide.',
    ),
    (
      ask:
          'Les notes sont 18, 18 et 15.\n'
          'Que donne RANK() OVER (ORDER BY note DESC) ?',
      options: ['1, 2, 3', '1, 1, 2', '1, 1, 3', '3, 3, 1'],
      answer: 2,
      explanation:
          'RANK() saute un rang après une égalité ; DENSE_RANK() donnerait 1, 1, 2.',
    ),
    (
      ask: 'Que renvoie WHERE id NOT IN (1, NULL) ?',
      options: [
        'Toutes les lignes sauf id = 1',
        'Aucune ligne',
        'Toutes les lignes',
        'Seulement la ligne id = 1',
      ],
      answer: 1,
      explanation:
          'La comparaison avec NULL est inconnue, donc la condition n’est jamais vraie.',
    ),
  ]),
];
