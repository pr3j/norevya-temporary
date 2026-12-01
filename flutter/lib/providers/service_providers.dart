import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/data/local/secure/secure_key_store.dart';
import 'package:norevya/services/ai/ai_provider.dart';
import 'package:norevya/services/ai/openai_compatible_provider.dart';
import 'package:norevya/services/connectivity_service.dart';
import 'package:norevya/services/external_link_service.dart';
import 'package:norevya/services/file_storage_service.dart';
import 'package:norevya/services/onboarding_service.dart';

part 'service_providers.g.dart';

@Riverpod(keepAlive: true)
FileStorageService fileStorageService(Ref ref) => FileStorageService();

@Riverpod(keepAlive: true)
ExternalLinkService externalLinkService(Ref ref) => ExternalLinkService();

@Riverpod(keepAlive: true)
Dio dio(Ref ref) => Dio();

@Riverpod(keepAlive: true)
SecureKeyStore secureKeyStore(Ref ref) => SecureKeyStore();

@Riverpod(keepAlive: true)
AiProvider aiProvider(Ref ref) => OpenAiCompatibleProvider(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) => ConnectivityService();

@riverpod
Stream<bool> isOnline(Ref ref) => ref.watch(connectivityServiceProvider).watchIsOnline();

@riverpod
Future<PackageInfo> packageInfo(Ref ref) => PackageInfo.fromPlatform();

@Riverpod(keepAlive: true)
OnboardingService onboardingService(Ref ref) => OnboardingService();
