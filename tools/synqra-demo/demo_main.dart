// Portfolio offline showcase entrypoint for SYNQRA Scholar.
// Runs 100% client-side with zero Firebase init and zero external HTTP calls.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/services/otel_telemetry_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/scholar_theme.dart';
import 'data/services/synqra_scholar_api_client.dart';
import 'domain/models/scholar_models.dart';
import 'presentation/providers/scholar_studio_provider.dart';
import 'presentation/screens/scholar/adaptive_scholar_shell.dart';
import 'presentation/screens/scholar/scholar_auth_screen.dart';
import 'presentation/widgets/scholar_brand_motion.dart';

class _OfflineShowcaseHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return Future<http.StreamedResponse>.error(
      http.ClientException('Offline portfolio showcase mode', request.url),
    );
  }
}

/// Pre-seeded W3C Trace Context ring buffer for the offline portfolio studio.
/// Filters out synthetic offline `/health` port-probe noise while keeping
/// interactive user traces, `Clear spans`, and `Copy OTLP JSON` live.
class ShowcaseOtelTelemetryService extends OtelTelemetryService {
  ShowcaseOtelTelemetryService() {
    seedShowcaseSpans();
  }

  void seedShowcaseSpans() {
    const initialSpans = <({
      String traceId,
      String spanId,
      String operation,
      String method,
      String path,
      int statusCode,
      int durationMs,
      String provider,
      String model,
      bool isByok,
    })>[
      (
        traceId: '3e61a90c42d748b19c0572e81a4f6309',
        spanId: '1d74c802e5a93f18',
        operation: 'sources.evidence',
        method: 'GET',
        path: '/api/v1/research/sources/src-nature-qec-2024/evidence',
        statusCode: 200,
        durationMs: 19,
        provider: 'pgvector',
        model: 'hnsw-768d',
        isByok: false,
      ),
      (
        traceId: 'c1805b74e92a41d3a8470f2196e3c805',
        spanId: '8a31f07c24e91b60',
        operation: 'runs.submit',
        method: 'POST',
        path: '/api/v1/research/runs',
        statusCode: 200,
        durationMs: 214,
        provider: 'groq',
        model: 'llama-3.3-70b-versatile',
        isByok: false,
      ),
      (
        traceId: '9d2e48a16f0347c885e2109bc74a31f0',
        spanId: '5e82a4019dc37b21',
        operation: 'chat.stream',
        method: 'POST',
        path: '/api/v1/chat/threads/thr-quantum/messages/stream',
        statusCode: 200,
        durationMs: 38,
        provider: 'gemini',
        model: 'gemini-2.5-flash',
        isByok: true,
      ),
      (
        traceId: '7a3c91e204b84f1992d16e58c3a04b12',
        spanId: 'b49102f83c7d19a4',
        operation: 'discovery.search',
        method: 'POST',
        path: '/api/v1/discovery/search',
        statusCode: 200,
        durationMs: 182,
        provider: 'openalex+arxiv',
        model: 'rrf-k60',
        isByok: false,
      ),
      (
        traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
        spanId: '00f067aa0ba902b7',
        operation: 'public.orchestrator_health',
        method: 'GET',
        path: '/api/v1/public/orchestrator-health',
        statusCode: 200,
        durationMs: 14,
        provider: 'pool',
        model: '4-slot-ewma',
        isByok: false,
      ),
    ];

    for (final item in initialSpans) {
      super.recordSpan(
        traceId: item.traceId,
        spanId: item.spanId,
        traceparent: '00-${item.traceId}-${item.spanId}-01',
        operation: item.operation,
        method: item.method,
        path: item.path,
        statusCode: item.statusCode,
        durationMs: item.durationMs,
        providerUsed: item.provider,
        modelUsed: item.model,
        isByok: item.isByok,
      );
    }
  }

  @override
  void recordSpan({
    required String traceId,
    required String spanId,
    required String traceparent,
    required String operation,
    required String method,
    required String path,
    required int statusCode,
    required int durationMs,
    String? providerUsed,
    String? modelUsed,
    bool isByok = false,
    String? error,
  }) {
    if (statusCode == 0 && operation == 'health.check') {
      return;
    }
    super.recordSpan(
      traceId: traceId,
      spanId: spanId,
      traceparent: traceparent,
      operation: operation,
      method: method,
      path: path,
      statusCode: statusCode,
      durationMs: durationMs,
      providerUsed: providerUsed,
      modelUsed: modelUsed,
      isByok: isByok,
      error: error,
    );
  }
}

ScholarStudioProvider createShowcaseStudioProvider({
  required OtelTelemetryService otel,
}) {
  final scholarApiClient = SynqraScholarApiClient(
    client: _OfflineShowcaseHttpClient(),
    otel: otel,
  );
  final studio = ScholarStudioProvider(
    api: scholarApiClient,
    otel: otel,
    startSignedIn: true,
  );
  _seedShowcaseCustodyKeys(studio);
  return studio;
}

void _seedShowcaseCustodyKeys(ScholarStudioProvider studio) {
  var seeded = false;
  Future<void> applySeed() async {
    if (seeded || !studio.isInitialized) return;
    seeded = true;
    if (!studio.ephemeralByok.hasAnyKeys) {
      studio.setEphemeralKey(
        ByokProviderId.gemini,
        'AIzaSyShowcaseKey0009Q2',
      );
    }
    if (studio.vaultKeys.isEmpty) {
      await studio.verifyAndSaveKey(
        provider: ByokProviderId.cerebras,
        apiKey: 'csk-showcaseVaultKey4Mx',
        saveToServerVault: true,
        label: 'Fast Synthesis Slot',
      );
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await studio.verifyAndSaveKey(
        provider: ByokProviderId.groq,
        apiKey: 'gsk_showcaseVaultKey7Kp',
        saveToServerVault: true,
        label: 'Research Lab Vault',
      );
    }
  }

  if (studio.isInitialized) {
    unawaited(Future<void>.microtask(applySeed));
  } else {
    void onInit() {
      if (studio.isInitialized) {
        studio.removeListener(onInit);
        unawaited(Future<void>.microtask(applySeed));
      }
    }

    studio.addListener(onInit);
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  final otelService = ShowcaseOtelTelemetryService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<OtelTelemetryService>.value(value: otelService),
        ChangeNotifierProvider<ScholarStudioProvider>(
          create: (_) => createShowcaseStudioProvider(otel: otelService),
        ),
      ],
      child: const SynqraScholarPortfolioDemo(),
    ),
  );
}

class SynqraScholarPortfolioDemo extends StatelessWidget {
  const SynqraScholarPortfolioDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ScholarStudioProvider>(
      builder: (context, studio, _) {
        return MaterialApp(
          title: 'SYNQRA Scholar · Interactive Studio',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const SynqraScrollBehavior(),
          theme: ScholarTheme.build(isDark: false),
          darkTheme: ScholarTheme.build(isDark: true),
          themeMode: studio.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: ScholarBootOverlay(
            isAppInitialized: studio.isInitialized,
            child: studio.isSignedIn
                ? AdaptiveScholarShell(onSignedOut: () {})
                : ScholarAuthScreen(onAuthenticated: () {}),
          ),
        );
      },
    );
  }
}
