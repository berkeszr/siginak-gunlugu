import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';
import 'srt.dart';
import 'video_backend_stub.dart' if (dart.library.js_interop) 'video_backend_web.dart' as platform;

/// Oynatıcının kullandığı en küçük video arayüzü.
/// Web'de tarayıcının kendi <video> öğesi kullanılır (iPhone Safari'de video_player
/// "yükleniyor"da kalabiliyor); diğer platformlarda video_player.
abstract class VideoBackend extends ChangeNotifier {
  /// Süre ve boyut biliniyor.
  bool get ready;
  bool get playing;
  bool get ended;
  Duration get position;
  Duration get duration;
  double get aspectRatio;
  /// Yükleme hatası (yoksa null).
  String? get error;
  /// Tarayıcı kendiliğinden oynatmaya izin vermedi: kullanıcının dokunması gerekiyor.
  bool get needsTap;
  /// Web'de video öğesi hazır olmadan da ekranda olmalı (dokununca yüklenir).
  bool get showBeforeReady;
  void play();
  void pause();
  Widget view();

  /// Altyazıyı videonun kendisi çiziyor (web: <track>, iPhone'da tam ekranda da görünür).
  /// O zaman oynatıcı ekranı altyazıyı ayrıca çizmez.
  bool get nativeSubs => false;
  /// Dil → altyazı satırları (bir kez verilir).
  void setSubtitles(Map<String, List<Cue>> subs) {}
  /// Gösterilecek dil; null = altyazı kapalı.
  void showSubtitles(String? lang) {}

  static VideoBackend create(String url) => kIsWeb ? platform.createWebBackend(url) : _NativeBackend(url);
}

class _NativeBackend extends VideoBackend {
  final VideoPlayerController _vc;
  String? _error;
  _NativeBackend(String url) : _vc = VideoPlayerController.networkUrl(Uri.parse(url)) {
    _vc.addListener(notifyListeners);
    _vc.initialize().then((_) => _vc.play()).catchError((Object e) {
      _error = '$e';
      notifyListeners();
    });
  }
  VideoPlayerValue get _v => _vc.value;
  @override
  bool get ready => _v.isInitialized;
  @override
  bool get playing => _v.isPlaying;
  @override
  bool get ended => _v.isInitialized && _v.duration > Duration.zero && _v.position >= _v.duration - const Duration(milliseconds: 300);
  @override
  Duration get position => _v.position;
  @override
  Duration get duration => _v.duration;
  @override
  double get aspectRatio => _v.aspectRatio;
  @override
  String? get error => _error ?? (_v.hasError ? _v.errorDescription : null);
  @override
  bool get needsTap => false;
  @override
  bool get showBeforeReady => false;
  @override
  void play() => _vc.play();
  @override
  void pause() => _vc.pause();
  @override
  Widget view() => VideoPlayer(_vc);
  @override
  void dispose() {
    _vc.removeListener(notifyListeners);
    _vc.dispose();
    super.dispose();
  }
}
