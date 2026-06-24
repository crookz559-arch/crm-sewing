import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';

class TranscriptionService {
  final Ref _ref;
  TranscriptionService(this._ref);

  Future<String> transcribeAudio(File audioFile, {String language = 'ru'}) async {
    final client = _ref.read(supabaseClientProvider);
    final bytes = await audioFile.readAsBytes();
    final audioBase64 = base64Encode(bytes);

    final response = await client.functions.invoke(
      'transcribe-audio',
      body: {'audio_base64': audioBase64, 'language': language},
    );

    final data = response.data as Map<String, dynamic>?;
    if (data == null || data['text'] == null) {
      throw Exception(data?['error'] ?? 'Transcription failed');
    }
    return data['text'] as String;
  }
}

final transcriptionServiceProvider =
    Provider<TranscriptionService>((ref) => TranscriptionService(ref));
