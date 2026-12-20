enum Level { beginner, intermediate, advanced }

extension LevelLabel on Level {
  String get label {
    switch (this) {
      case Level.beginner:
        return 'Débutant';
      case Level.intermediate:
        return 'Intermédiaire';
      case Level.advanced:
        return 'Avancé';
    }
  }

  String get apiValue {
    switch (this) {
      case Level.beginner:
        return 'beginner';
      case Level.intermediate:
        return 'intermediate';
      case Level.advanced:
        return 'advanced';
    }
  }
}
