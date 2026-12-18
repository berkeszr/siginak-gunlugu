import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../srt.dart';
import '../widgets/choice_cards.dart';
import '../widgets/common.dart';

/// Bunker bölümü: oyuncunun önceki seçimine göre sürüm seçer, sonunda oyun karar anı açılır.
class EpisodeScreen extends StatelessWidget {
  final Episode episode;
  final String? heroTag;
  const EpisodeScreen({super.key, required this.episode, this.heroTag});
  @override
  Widget build(BuildContext context) {
    final m = api.mediaFor(episode);
    return PlayerScreen(
      titleTr: episode.titleTr,
      titleEn: episode.titleEn,
      media: m,
      heroTag: heroTag,
      decision: (_) => DecisionLayer(episode: episode),
    );
  }
}

/// Oynatıcı: tam ekran dikey video, üstte ince ilerleme çubuğu, köşede TR/EN.
/// Altyazıyı uygulama çizer (SRT). Dokununca duraklar. Bitince [decision] katmanı açılır.
/// Bunker ve diğer diziler aynı oynatıcıyı kullanır.
class PlayerScreen extends StatefulWidget {
  final String titleTr, titleEn;
  final EpisodeMedia media;
  final String? heroTag;
  /// Kapak: varsayılan Bunker kapağı; diğer diziler ağ adresi verebilir.
  final String? coverUrl;
  final WidgetBuilder decision;
  const PlayerScreen({super.key, required this.titleTr, required this.titleEn, required this.media, required this.decision, this.heroTag, this.coverUrl});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  EpisodeMedia get _media => widget.media;
  VideoPlayerController? _vc;
  Map<String, List<Cue>> _subs = {'tr': [], 'en': []};
  bool _subsOn = true, _finished = false, _failed = false;
  /// Hatanın kısa açıklaması (ekranda küçük yazıyla gösterilir, sorun bildirmek için).
  String? _errorText;
  String? _ignoredError;

  @override
  void initState() {
    super.initState();
    _load();
    Future.wait([loadSrt(_media.srtTr), loadSrt(_media.srtEn)])
        .then((r) { if (mounted) setState(() => _subs = {'tr': r[0], 'en': r[1]}); })
        .catchError((_) {});
  }

  void _load() {
    final url = _media.video;
    if (url == null) {
      _failed = true;
      return;
    }
    final vc = VideoPlayerController.networkUrl(Uri.parse(url));
    _vc = vc;
    vc.addListener(_tick);
    // Adres hiç yanıt vermezse sonsuza kadar "yükleniyor"da kalmasın.
    Future.delayed(const Duration(seconds: 20), () {
      if (mounted && identical(_vc, vc) && !vc.value.isInitialized && !_failed) {
        setState(() { _failed = true; _errorText = lang.pick('Zaman aşımı: video adresine ulaşılamadı.', 'Timed out: could not reach the video address.'); });
      }
    });
    vc.initialize().then((_) {
      if (mounted) {
        setState(() {});
        vc.play();
      }
    }).catchError((Object e) {
      if (mounted) setState(() { _failed = true; _errorText ??= '$e'; });
    });
  }

  /// Hata ekranındaki "Tekrar dene": oynatıcıyı baştan kurar.
  void _retry() {
    _vc?.removeListener(_tick);
    _vc?.dispose();
    setState(() {
      _vc = null;
      _failed = false;
      _errorText = null;
      _ignoredError = null;
    });
    _load();
  }

  void _tick() {
    final v = _vc!.value;
    if (v.hasError && v.errorDescription != _ignoredError && !_failed) {
      final d = v.errorDescription ?? '';
      // Oynatma izni yok (otomatik oynatma engeli): video yüklü, duraklatılmış görünür, dokununca başlar.
      if (v.isInitialized && d.contains('NotAllowed')) {
        setState(() => _ignoredError = d);
        return;
      }
      setState(() { _failed = true; _errorText = d; });
      return;
    }
    if (!_finished && v.isInitialized && v.duration > Duration.zero && v.position >= v.duration - const Duration(milliseconds: 300)) {
      setState(() => _finished = true);
    } else {
      setState(() {});
    }
  }

  void _togglePlay() {
    final vc = _vc;
    if (vc == null || !vc.value.isInitialized || _finished) return;
    vc.value.isPlaying ? vc.pause() : vc.play();
  }

  @override
  void dispose() {
    _vc?.removeListener(_tick);
    _vc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _vc?.value;
    final ready = v?.isInitialized ?? false;
    final cue = _subsOn && ready && !_finished ? cueAt(_subs[lang.value] ?? const [], v!.position) : null;
    final progress = ready && v!.duration.inMilliseconds > 0 ? v.position.inMilliseconds / v.duration.inMilliseconds : 0.0;
    final paused = ready && !v!.isPlaying && !_finished;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        // Kapak (Hero) — video hazır olana kadar
        if (!ready)
          widget.heroTag == null
              ? _cover()
              : Hero(tag: widget.heroTag!, child: _cover()),
        if (!ready) ColoredBox(color: Colors.black.withValues(alpha: 0.55)),

        // Video
        if (ready)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _togglePlay,
            child: Center(child: AspectRatio(aspectRatio: v!.aspectRatio, child: VideoPlayer(_vc!))),
          ),

        // Yükleniyor / hata
        if (!ready)
          Center(
            child: _failed
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.videocam_off_outlined, size: 40, color: Palette.paperDim),
                      const SizedBox(height: 10),
                      Text(lang.t('video_error'), style: TextStyles.heading),
                      if (_errorText != null && _errorText!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(_errorText!, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyles.bodyDim.copyWith(fontSize: 11)),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(width: 220, child: PrimaryButton(lang.pick('Tekrar dene', 'Try again'), icon: Icons.refresh, onPressed: _retry)),
                      const SizedBox(height: 10),
                      SizedBox(width: 220, child: SecondaryButton(lang.t('continue'), onPressed: () => Navigator.of(context).pop())),
                    ]),
                  )
                : const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2.5)),
          ),

        // Duraklatıldı işareti
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: paused ? 1 : 0,
            duration: Motion.of(context, Motion.fast),
            child: Center(
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), shape: BoxShape.circle),
                child: Icon(Icons.play_arrow_rounded, size: 52, color: Palette.paper, semanticLabel: lang.t('paused')),
              ),
            ),
          ),
        ),

        // Altyazı
        if (cue != null)
          Positioned(
            left: 20,
            right: 20,
            bottom: size.height * 0.14,
            child: IgnorePointer(
              child: Text(cue, textAlign: TextAlign.center, style: const TextStyle(
                fontFamily: Fonts.body,
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 4), Shadow(blurRadius: 10), Shadow(blurRadius: 2, offset: Offset(0, 1))],
              )),
            ),
          ),

        // Üst çubuk: ilerleme + geri + altyazı + dil
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x99000000), Color(0x00000000)])),
            child: SafeArea(
              bottom: false,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(value: progress.clamp(0, 1).toDouble(), minHeight: 3, color: Palette.ochre, backgroundColor: Palette.paper.withValues(alpha: 0.2)),
                  ),
                ),
                Row(children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    icon: const Icon(Icons.close, color: Palette.paper),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(lang.pick(widget.titleTr, widget.titleEn),
                        style: TextStyles.label.copyWith(color: Palette.paper, letterSpacing: 0.4), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  IconButton(
                    tooltip: lang.t('subtitles'),
                    icon: Icon(_subsOn ? Icons.closed_caption : Icons.closed_caption_disabled, color: Palette.paper),
                    onPressed: () => setState(() => _subsOn = !_subsOn),
                  ),
                  const LangToggle(),
                  const SizedBox(width: 8),
                ]),
              ]),
            ),
          ),
        ),

        // Karar anı
        if (_finished) widget.decision(context),
      ]),
    );
  }

  Widget _cover() => widget.coverUrl == null ? const BdImage(Images.cover) : BdNetImage(widget.coverUrl!);
}
