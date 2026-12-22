import 'dart:js_interop';
import 'package:web/web.dart' as web;

web.HTMLAudioElement? _a;

void play() {
  final a = _a ??= (web.document.createElement('audio') as web.HTMLAudioElement)
    ..src = 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/1dbf07be-1761-46ee-a890-e949ab01c12d.mp3'
    ..loop = true
    ..preload = 'auto';
  if (!a.paused) return;
  // Tarayıcı izin vermezse sessiz kalır; sonraki dokunuşta yeniden denenir.
  a.play().toDart.then((_) {}, onError: (Object _) {});
}

void pause() => _a?.pause();
