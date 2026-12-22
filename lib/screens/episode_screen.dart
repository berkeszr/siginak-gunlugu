import 'package:flutter/material.dart';
import '../content.dart';
import '../i18n.dart';
import '../main.dart';
import '../models.dart';
import '../music.dart';
import '../srt.dart';
import '../video_backend.dart';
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
  /// Geç'e basınca karar katmanı yerine oynatıcı doğrudan kapansın (oyundaki "Bölümü izle" düğmeleri).
  final bool skipCloses;
  /// Video bitince karar katmanı göstermeden kapanır.
  final bool autoClose;
  const PlayerScreen({super.key, required this.titleTr, required this.titleEn, required this.media, required this.decision, this.heroTag, this.coverUrl, this.skipCloses = false, this.autoClose = false});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  EpisodeMedia get _media => widget.media;
  VideoBackend? _vb;
  Map<String, List<Cue>> _subs = {'tr': [], 'en': []};
  bool _subsOn = true, _finished = false, _failed = false, _started = false;
  /// Hatanın kısa açıklaması (ekranda küçük yazıyla gösterilir, sorun bildirmek için).
  String? _errorText;

  @override
  void initState() {
    super.initState();
    music.hold();
    _load();
    Future.wait([loadSrt(_media.srtTr), loadSrt(_media.srtEn)])
        .then((r) {
          if (!mounted) return;
          setState(() => _subs = {'tr': r[0], 'en': r[1]});
          _applySubs();
        })
        .catchError((_) {});
    lang.addListener(_onLang);
  }

  /// Altyazıyı videonun kendisi çiziyorsa (web) satırları ve dili ona ver.
  void _applySubs() {
    final vb = _vb;
    if (vb == null) return;
    vb.setSubtitles(_subs);
    vb.showSubtitles(_subsOn ? lang.value : null);
  }

  void _onLang() {
    _vb?.showSubtitles(_subsOn ? lang.value : null);
    if (mounted) setState(() {});
  }

  void _load() {
    final url = _media.video;
    if (url == null) {
      _failed = true;
      return;
    }
    final vb = VideoBackend.create(url);
    _vb = vb;
    vb.addListener(_tick);
    _applySubs();
    // Adres hiç yanıt vermezse sonsuza kadar "yükleniyor"da kalmasın (dokunuş bekleyen video hariç).
    Future.delayed(const Duration(seconds: 20), () {
      if (mounted && identical(_vb, vb) && !vb.ready && !vb.needsTap && !_failed) {
        setState(() { _failed = true; _errorText = lang.pick('Zaman aşımı: video adresine ulaşılamadı.', 'Timed out: could not reach the video address.'); });
      }
    });
  }

  /// Hata ekranındaki "Tekrar dene": oynatıcıyı baştan kurar.
  void _retry() {
    _vb?.removeListener(_tick);
    _vb?.dispose();
    setState(() {
      _vb = null;
      _failed = false;
      _errorText = null;
      _started = false;
    });
    _load();
  }

  void _tick() {
    final vb = _vb!;
    if (vb.error != null && !_failed) {
      setState(() { _failed = true; _errorText = vb.error; });
      return;
    }
    if (vb.playing) _started = true;
    if (!_finished && vb.ready && vb.ended) {
      setState(() => _finished = true);
      if (widget.autoClose) Navigator.of(context).maybePop();
    } else {
      setState(() {});
    }
  }

  void _skip() {
    _vb?.pause();
    if (widget.skipCloses) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _finished = true);
  }

  void _togglePlay() {
    final vb = _vb;
    if (vb == null || _finished) return;
    vb.playing ? vb.pause() : vb.play();
  }

  @override
  void dispose() {
    lang.removeListener(_onLang);
    _vb?.removeListener(_tick);
    _vb?.dispose();
    music.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vb = _vb;
    final ready = (vb?.ready ?? false) && !_failed;
    // Web'de video öğesi baştan ekranda durur; kapak ilk oynatmaya kadar üstünde kalır.
    final showView = vb != null && !_failed && (ready || vb.showBeforeReady);
    final covered = !_started || !ready;
    final cue = _subsOn && ready && !_finished && !(vb?.nativeSubs ?? false) ? cueAt(_subs[lang.value] ?? const [], vb!.position) : null;
    final progress = ready && vb!.duration.inMilliseconds > 0 ? vb.position.inMilliseconds / vb.duration.inMilliseconds : 0.0;
    final tapToStart = vb != null && !_failed && !_finished && vb.needsTap && !vb.playing;
    final paused = ready && _started && !vb!.playing && !_finished;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        // Video
        if (showView)
          Center(child: AspectRatio(aspectRatio: ready ? vb.aspectRatio : 9 / 16, child: vb.view())),

        // Kapak (Hero): video oynamaya başlayana kadar
        if (covered)
          widget.heroTag == null
              ? _cover()
              : Hero(tag: widget.heroTag!, child: _cover()),
        if (covered) ColoredBox(color: Colors.black.withValues(alpha: 0.55)),

        // Dokununca oynat/duraklat (platform görünümünün üstünde)
        if (showView && !covered)
          GestureDetector(behavior: HitTestBehavior.opaque, onTap: _togglePlay, child: const SizedBox.expand()),

        // Tarayıcı otomatik başlatmaya izin vermedi: büyük "Oynat" düğmesi
        if (tapToStart)
          Center(
            child: GestureDetector(
              onTap: () => vb.play(),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: Palette.ochre, shape: BoxShape.circle, boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x88000000))]),
                child: Icon(Icons.play_arrow_rounded, size: 64, color: Palette.ink, semanticLabel: lang.pick('Oynat', 'Play')),
              ),
            ),
          ),

        // Yükleniyor / hata
        if (_failed || (covered && !tapToStart))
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
                    onPressed: () {
                      setState(() => _subsOn = !_subsOn);
                      _vb?.showSubtitles(_subsOn ? lang.value : null);
                    },
                  ),
                  const LangToggle(),
                  const SizedBox(width: 8),
                ]),
              ]),
            ),
          ),
        ),

        // Durdur / başlat (videoya dokunmak da aynı işi yapar)
        if (ready && !_finished && !_failed && !tapToStart)
          Positioned(
            left: 12,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: const CircleBorder(side: BorderSide(color: Color(0x66EDE6D6), width: 1.5)),
                  child: IconButton(
                    tooltip: vb!.playing ? lang.pick('Durdur', 'Pause') : lang.pick('Oynat', 'Play'),
                    iconSize: 30,
                    icon: Icon(vb.playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Palette.paper),
                    onPressed: _togglePlay,
                  ),
                ),
              ),
            ),
          ),

        // Geç: videoyu bitmiş say, karar anına geç
        if (!_finished && !_failed)
          Positioned(
            right: 12,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: Palette.ochre,
                  shape: const StadiumBorder(side: BorderSide(color: Color(0xFF121110), width: 2)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: _skip,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(lang.pick('Geç', 'Skip'), style: TextStyles.label.copyWith(color: Palette.ink, fontSize: 16, fontWeight: FontWeight.w800)),
                        const Icon(Icons.chevron_right_rounded, color: Palette.ink, size: 24),
                      ]),
                    ),
                  ),
                ),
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
