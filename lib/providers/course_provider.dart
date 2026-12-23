import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/auth_storage.dart';
import '../services/course_service.dart';
import '../services/pdf_reader.dart';

/// The courses of the user, kept on the phone, and the import of a new PDF.
class CourseProvider extends ChangeNotifier {
  CourseProvider({
    required CourseService service,
    AuthStorage? storage,
    this.pickFile = pickPdf,
    this.readPages = readPdfPages,
  }) : _service = service,
       _storage = storage ?? SharedPrefsAuthStorage() {
    _loaded = _load();
  }

  static const String idsKey = 'qode.courses';

  static String keyOf(String courseId) => 'qode.course.$courseId';

  final CourseService _service;
  final AuthStorage _storage;

  /// Replaced in tests: there is no file picker there.
  final Future<Uint8List?> Function() pickFile;
  final Future<List<String>> Function(Uint8List bytes) readPages;

  final List<Course> _courses = [];
  late final Future<void> _loaded;
  bool _isImporting = false;
  String? _error;
  bool _disposed = false;

  /// Number of the latest import. [cancel] increases it, so an older response
  /// can be recognised and ignored.
  int _importNumber = 0;

  /// Newest first.
  List<Course> get courses => List.unmodifiable(_courses);
  bool get isImporting => _isImporting;

  /// French message to show to the user, or null when there is no error.
  String? get error => _error;

  Course? findById(String id) {
    for (final course in _courses) {
      if (course.id == id) {
        return course;
      }
    }
    return null;
  }

  /// Lets the user choose a PDF and splits it into parts. Returns null when
  /// the user cancels or when there is an [error].
  Future<Course?> importPdf() async {
    if (_isImporting) {
      return null;
    }
    final importNumber = ++_importNumber;
    _error = null;

    Course? course;
    String? error;
    try {
      final bytes = await pickFile();
      if (bytes == null || importNumber != _importNumber || _isImporting) {
        _notify();
        return null;
      }
      _isImporting = true;
      _notify();
      course = await _service.analyze(await readPages(bytes));
    } on PdfException catch (exception) {
      error = exception.message;
    } on CourseException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Une erreur inattendue est survenue. Réessayez.';
    }

    if (importNumber != _importNumber) {
      return null;
    }
    if (course != null) {
      // The saved courses must be there before the list is saved again.
      await _loaded;
      _courses.insert(0, course);
      if (!await _save(course)) {
        error = 'Le cours n’a pas pu être enregistré sur le téléphone.';
      }
    }
    _isImporting = false;
    _error = error;
    _notify();
    return course;
  }

  /// Stops waiting for the import. If it finishes later, it is ignored.
  void cancel() {
    _importNumber++;
    _isImporting = false;
    _error = null;
    _notify();
  }

  Future<void> remove(String id) async {
    _courses.removeWhere((course) => course.id == id);
    _notify();
    try {
      await _saveIds();
      await _storage.delete(keyOf(id));
    } catch (_) {
      _error = 'Le cours n’a pas pu être supprimé du téléphone.';
      _notify();
    }
  }

  Future<void> _load() async {
    try {
      final ids = jsonDecode(await _storage.read(idsKey) ?? '[]') as List;
      for (final id in ids.cast<String>()) {
        try {
          final json = await _storage.read(keyOf(id));
          if (json != null) {
            _courses.add(
              Course.fromJson(jsonDecode(json) as Map<String, dynamic>),
            );
          }
        } catch (_) {
          // One damaged course must not hide the others.
        }
      }
    } catch (_) {
      _error = 'Vos cours n’ont pas pu être chargés.';
    }
    _notify();
  }

  Future<bool> _save(Course course) async {
    try {
      await _storage.write(keyOf(course.id), jsonEncode(course.toJson()));
      await _saveIds();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _saveIds() => _storage.write(
    idsKey,
    jsonEncode([for (final course in _courses) course.id]),
  );

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _importNumber++;
    super.dispose();
  }
}
