import 'package:dio/dio.dart';
import 'package:norevya/services/ai/ai_provider.dart';

/// Talks to any OpenAI-compatible /chat/completions endpoint. Deliberately
/// uses a plain Dio instance with no logging interceptor attached — the
/// Authorization header (which carries the API key) must never be printed.
class OpenAiCompatibleProvider implements AiProvider {
  OpenAiCompatibleProvider(this._dio);
  final Dio _dio;

  String _resolveBaseUrl(String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) return 'https://api.openai.com/v1';
    return baseUrl.trim();
  }

  @override
  Future<AiResponse> sendMessage(AiRequest request, {required String apiKey, required String? baseUrl}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '${_resolveBaseUrl(baseUrl)}/chat/completions',
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey', 'Content-Type': 'application/json'},
          sendTimeout: Duration(seconds: request.timeoutSeconds),
          receiveTimeout: Duration(seconds: request.timeoutSeconds),
        ),
        data: {
          'model': request.model,
          'temperature': request.temperature,
          'max_tokens': request.maxTokens,
          'messages': [
            {'role': 'system', 'content': request.systemPrompt},
            for (final turn in request.messages) {'role': turn.role, 'content': turn.content},
          ],
        },
      );
      final choices = response.data?['choices'] as List<dynamic>?;
      final content = (choices?.isNotEmpty ?? false) ? choices![0]['message']?['content'] as String? : null;
      if (content == null) throw const AiUnknownException('No response content was returned.');
      return AiResponse(content: content);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        throw const AiAuthException('The API key was rejected by the provider.');
      }
      if (status == 429) {
        throw const AiRateLimitException('Rate limit reached — try again shortly.');
      }
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw const AiNetworkException('The request timed out.');
      }
      throw AiNetworkException(e.message ?? 'A network error occurred.');
    } on AiProviderException {
      rethrow;
    } catch (e) {
      throw AiUnknownException('Something went wrong contacting the provider.');
    }
  }

  @override
  Future<bool> testConnection({required String apiKey, required String? baseUrl, required String model}) async {
    try {
      await sendMessage(
        AiRequest(
          systemPrompt: 'You are a connectivity test.',
          messages: const [AiChatTurn(role: 'user', content: 'Reply with OK.')],
          model: model,
          temperature: 0,
          maxTokens: 5,
          timeoutSeconds: 15,
        ),
        apiKey: apiKey,
        baseUrl: baseUrl,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
