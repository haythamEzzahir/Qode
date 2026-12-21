import 'dart:convert';
import 'dart:io';

import 'ai_client.dart';
import 'generation_service.dart';
import 'request.dart';

class ApiHandler {
  ApiHandler({required this.generationService});

  static const String generatePath = '/api/generate';

  final GenerationService generationService;

  Future<void> handle(HttpRequest request) async {
    try {
      if (request.uri.path != generatePath) {
        await _respond(request.response, HttpStatus.notFound, <String, dynamic>{
          'error': 'Route inconnue.',
        });
        return;
      }
      if (request.method != 'POST') {
        request.response.headers.add('Allow', 'POST');
        await _respond(
          request.response,
          HttpStatus.methodNotAllowed,
          <String, dynamic>{'error': 'Méthode non autorisée.'},
        );
        return;
      }

      final body = await utf8.decoder.bind(request).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        await _respond(
          request.response,
          HttpStatus.badRequest,
          <String, dynamic>{'error': 'Requête invalide.'},
        );
        return;
      }
      final generationRequest = GenerationRequest.fromJson(decoded);
      final questions = await generationService.generate(generationRequest);
      await _respond(request.response, HttpStatus.ok, <String, dynamic>{
        'questions': <Map<String, dynamic>>[
          for (final question in questions) question.toJson(),
        ],
      });
    } on RequestValidationException catch (error) {
      await _respondSafely(
        request.response,
        HttpStatus.badRequest,
        error.message,
      );
    } on GenerationException catch (error) {
      await _respondSafely(
        request.response,
        HttpStatus.badGateway,
        error.message,
      );
    } on AiClientException catch (error) {
      await _respondSafely(
        request.response,
        HttpStatus.badGateway,
        error.message,
      );
    } on FormatException {
      await _respondSafely(
        request.response,
        HttpStatus.badRequest,
        'Requête invalide.',
      );
    } catch (_) {
      await _respondSafely(
        request.response,
        HttpStatus.internalServerError,
        'Erreur interne du serveur.',
      );
    }
  }

  Future<void> _respondSafely(
    HttpResponse response,
    int status,
    String message,
  ) {
    return _respond(response, status, <String, dynamic>{'error': message});
  }

  Future<void> _respond(
    HttpResponse response,
    int status,
    Map<String, dynamic> payload,
  ) async {
    response.statusCode = status;
    response.headers.contentType = ContentType(
      'application',
      'json',
      charset: 'utf-8',
    );
    response.write(jsonEncode(payload));
    await response.close();
  }
}
