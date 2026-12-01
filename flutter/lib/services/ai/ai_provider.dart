/// One turn in a chat exchange, as sent to the provider API.
class AiChatTurn {
  const AiChatTurn({required this.role, required this.content});
  final String role; // 'user' | 'assistant'
  final String content;
}

class AiRequest {
  const AiRequest({
    required this.systemPrompt,
    required this.messages,
    required this.model,
    required this.temperature,
    required this.maxTokens,
    required this.timeoutSeconds,
  });
  final String systemPrompt;
  final List<AiChatTurn> messages;
  final String model;
  final double temperature;
  final int maxTokens;
  final int timeoutSeconds;
}

class AiResponse {
  const AiResponse({required this.content});
  final String content;
}

sealed class AiProviderException implements Exception {
  const AiProviderException(this.message);
  final String message;
}

final class AiAuthException extends AiProviderException {
  const AiAuthException(super.message);
}

final class AiNetworkException extends AiProviderException {
  const AiNetworkException(super.message);
}

final class AiRateLimitException extends AiProviderException {
  const AiRateLimitException(super.message);
}

final class AiUnknownException extends AiProviderException {
  const AiUnknownException(super.message);
}

/// Every implementation must take the API key as a call-time parameter,
/// never store it, and never log request/response bodies or headers.
abstract interface class AiProvider {
  Future<AiResponse> sendMessage(AiRequest request, {required String apiKey, required String? baseUrl});
  Future<bool> testConnection({required String apiKey, required String? baseUrl, required String model});
}
