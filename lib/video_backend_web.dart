import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;
import 'srt.dart';
import 'video_backend.dart';

VideoBackend createWebBackend(String url) => _WebBackend(url);

/// Tarayıcının kendi <video> öğesi. iPhone Safari'de de çalışır:
/// otomatik oynatma reddedilirse [needsTap] açılır, dokunuşla play() çağrılır.
class _WebBackend extends VideoBackend {
  static int _n = 0;
  final web.HTMLVideoElement _el;
  final String _type;
  bool _ready = false, _needsTap = false;
  String? _error;

  _WebBackend(String url)
      : _el = web.document.createElement('video') as web.HTMLVideoElement,
        _type = 'bd-video-${_n++}' {
    _el
      ..playsInline = true
      ..controls = false
      ..autoplay = false
      ..preload = 'auto';
    _el.setAttribute('playsinline', '');
    _el.setAttribute('webkit-playsinline', '');
    _el.style
      ..width = '100%'
      ..height = '100%'
      ..objectFit = 'contain'
      ..backgroundColor = 'black';
    void on(String type, void Function() f) => _el.addEventListener(type, ((web.Event _) => f()).toJS);
    on('loadedmetadata', () {
      _ready = true;
      notifyListeners();
    });
    for (final t in ['timeupdate', 'play', 'playing', 'pause', 'ended', 'durationchange']) {
      on(t, notifyListeners);
    }
    on('error', () {
      final c = _el.error?.code;
      _error = 'MEDIA_ERR ${c ?? '?'}${_el.error?.message.isNotEmpty == true ? ': ${_el.error!.message}' : ''}';
      notifyListeners();
    });
    ui_web.platformViewRegistry.registerViewFactory(_type, (int _) => _el);
    _el.src = url;
    // Otomatik başlatmayı dene; tarayıcı izin vermezse dokunuş beklenir.
    play();
  }

  @override
  bool get ready => _ready;
  @override
  bool get playing => !_el.paused && !_el.ended;
  @override
  bool get ended => _el.ended;
  Duration _d(double s) => s.isFinite ? Duration(milliseconds: (s * 1000).round()) : Duration.zero;
  @override
  Duration get position => _d(_el.currentTime);
  @override
  Duration get duration => _d(_el.duration);
  @override
  double get aspectRatio => _el.videoWidth > 0 && _el.videoHeight > 0 ? _el.videoWidth / _el.videoHeight : 9 / 16;
  @override
  String? get error => _error;
  @override
  bool get needsTap => _needsTap;
  @override
  bool get showBeforeReady => true;

  @override
  void play() {
    _el.play().toDart.then((_) {
      _needsTap = false;
      notifyListeners();
    }, onError: (Object e) {
      // NotAllowedError: kullanıcı dokunana kadar bekle. Diğer hatalar 'error' olayıyla gelir.
      _needsTap = true;
      notifyListeners();
    });
  }

  @override
  void pause() => _el.pause();

  // Altyazı: <video> öğesinin kendi metin izleri. Flutter'ın çizdiği yazı iPhone Safari'de
  // video katmanının arkasında kalabiliyor; iz ise videonun içinde (tam ekranda da) görünür.
  final Map<String, web.TextTrack> _tracks = {};
  String? _shown;

  @override
  bool get nativeSubs => true;

  @override
  void setSubtitles(Map<String, List<Cue>> subs) {
    subs.forEach((code, cues) {
      if (cues.isEmpty || _tracks.containsKey(code)) return;
      final tr = _el.addTextTrack('subtitles', code == 'tr' ? 'Türkçe' : 'English', code);
      tr.mode = 'hidden';
      for (final c in cues) {
        tr.addCue(web.VTTCue(c.start.inMilliseconds / 1000, c.end.inMilliseconds / 1000, c.text));
      }
      _tracks[code] = tr;
    });
    showSubtitles(_shown);
  }

  @override
  void showSubtitles(String? lang) {
    _shown = lang;
    _tracks.forEach((code, t) => t.mode = code == lang ? 'showing' : 'disabled');
  }

  @override
  Widget view() => HtmlElementView(viewType: _type);

  @override
  void dispose() {
    _el.pause();
    _el.removeAttribute('src');
    _el.load();
    super.dispose();
  }
}
