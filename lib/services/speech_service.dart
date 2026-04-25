import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;
  String _lastWords = '';
  String _detectedLocale = 'en_IN';

  String get lastWords => _lastWords;
  bool get isInitialized => _isInitialized;

  // Supported locales for India
  static const Map<String, String> supportedLocales = {
    'English (India)': 'en_IN',
    'Tamil': 'ta_IN',
    'Hindi': 'hi_IN',
    'Telugu': 'te_IN',
    'Kannada': 'kn_IN',
  };

  Future<bool> initialize() async {
    _isInitialized = await _speech.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => print('Speech status: $status'),
    );
    return _isInitialized;
  }

  /// Start listening. Pass `localeId` for language-specific STT.
  Future<void> startListening({
    required Function(String text) onResult,
    required Function() onDone,
    String localeId = 'en_IN',
  }) async {
    if (!_isInitialized) await initialize();
    _detectedLocale = localeId;

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        _lastWords = result.recognizedWords;
        onResult(_lastWords);
      },
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );
  }

  Future<void> stopListening({required Function() onDone}) async {
    await _speech.stop();
    onDone();
  }

  bool get isListening => _speech.isListening;
}
