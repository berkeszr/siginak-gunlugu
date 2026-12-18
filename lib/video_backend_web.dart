import 'dart:async';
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
  final web.HTMLDivElement _box, _cap, _capText;
  final String _type;
  bool _ready = false, _needsTap = false;
  String? _error;

  _WebBackend(String url)
      : _el = web.document.createElement('video') as web.HTMLVideoElement,
        _box = web.document.createElement('div') as web.HTMLDivElement,
        _cap = web.document.createElement('div') as web.HTMLDivElement,
        _capText = web.document.createElement('div') as web.HTMLDivElement,
        _type = 'bd-video-${_n++}' {
    _el
      ..playsInline = true
      ..controls = false
      ..autoplay = false
      ..preload = 'auto';
    _el.setAttribute('playsinline', '');
    _el.setAttribute('webkit-playsinline', '');
    _el.style
      ..position = 'absolute'
      ..left = '0'
      ..top = '0'
      ..width = '100%'
      ..height = '100%'
      ..objectFit = 'contain'
      ..backgroundColor = 'black';
    _box.style
      ..position = 'relative'
      ..width = '100%'
      ..height = '100%'
      ..overflow = 'hidden'
      ..backgroundColor = 'black';
    _cap.style.cssText = 'position:absolute;left:5%;right:5%;bottom:9%;display:none;text-align:center;pointer-events:none;';
    _capText.style.cssText = 'display:inline;color:#fff;background:rgba(0,0,0,0.62);padding:2px 8px;border-radius:6px;'
        'font:700 clamp(15px,2.4vh,22px)/1.35 -apple-system,system-ui,"Segoe UI",Roboto,sans-serif;'
        'white-space:pre-line;-webkit-box-decoration-break:clone;box-decoration-break:clone;';
    _cap.append(_capText);
    _box
      ..append(_el)
      ..append(_cap);
    _subTimer = Timer.periodic(const Duration(milliseconds: 120), (_) => _renderCue());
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
    ui_web.platformViewRegistry.registerViewFactory(_type, (int _) => _box);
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

  // Altyazı: videonun hemen üstünde, aynı HTML kutusunun içinde duran bir yazı katmanı.
  // Flutter'ın çizdiği yazı tarayıcıda video katmanının arkasında kalabiliyor (telefonda görünmüyordu);
  // bu katman videoyla aynı yerde olduğu için her tarayıcıda görünür.
  Map<String, List<Cue>> _subs = const {};
  String? _shown, _lastText;
  Timer? _subTimer;

  @override
  bool get nativeSubs => true;

  @override
  void setSubtitles(Map<String, List<Cue>> subs) {
    _subs = subs;
    _renderCue();
  }

  @override
  void showSubtitles(String? lang) {
    _shown = lang;
    _renderCue();
  }

  void _renderCue() {
    final list = _shown == null ? null : _subs[_shown];
    final text = list == null || list.isEmpty || _el.ended ? null : cueAt(list, position);
    if (text == _lastText) return;
    _lastText = text;
    _capText.textContent = text ?? '';
    _cap.style.display = text == null ? 'none' : 'block';
  }

  @override
  Widget view() => HtmlElementView(viewType: _type);

  @override
  void dispose() {
    _subTimer?.cancel();
    _el.pause();
    _el.removeAttribute('src');
    _el.load();
    super.dispose();
  }
}
