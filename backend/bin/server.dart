import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:qode_backend/ai_client.dart';
import 'package:qode_backend/api_handler.dart';
import 'package:qode_backend/course_service.dart';
import 'package:qode_backend/generation_service.dart';

Future<void> main() async {
  final apiKey = Platform.environment['AI_API_KEY'] ?? '';
  if (apiKey.isEmpty) {
    stderr.writeln('AI_API_KEY is required.');
    exitCode = 1;
    return;
  }

  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final httpClient = http.Client();
  final aiClient = HttpAiClient(
    apiKey: apiKey,
    client: httpClient,
    endpoint: Platform.environment['AI_API_URL'],
    model: Platform.environment['AI_MODEL'],
    reasoningEffort: Platform.environment['AI_REASONING_EFFORT'],
  );
  final handler = ApiHandler(
    generationService: GenerationService(aiClient: aiClient),
    courseService: CourseService(aiClient: aiClient),
  );

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  await for (final request in server) {
    await handler.handle(request);
  }
  httpClient.close();
}
