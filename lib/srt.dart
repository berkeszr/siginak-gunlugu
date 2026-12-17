import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

class Cue {
  final Duration start, end;
  final String text;
  const Cue(this.start, this.end, this.text);
}

/// Basit SRT ayrıştırıcı (00:00:01,500 --> 00:00:03,000)
List<Cue> parseSrt(String src) {
  final cues = <Cue>[];
  final blocks = src.replaceAll('\r', '').split(RegExp(r'\n\s*\n'));
  final re = RegExp(r'(\d+):(\d+):(\d+)[,.](\d+)\s*-->\s*(\d+):(\d+):(\d+)[,.](\d+)');
  Duration d(List<String?> g, int o) => Duration(
      hours: int.parse(g[o]!), minutes: int.parse(g[o + 1]!), seconds: int.parse(g[o + 2]!), milliseconds: int.parse(g[o + 3]!));
  for (final b in blocks) {
    final lines = b.trim().split('\n');
    final i = lines.indexWhere((l) => re.hasMatch(l));
    if (i < 0) continue;
    final m = re.firstMatch(lines[i])!;
    final g = List<String?>.generate(9, (k) => m.group(k));
    cues.add(Cue(d(g, 1), d(g, 5), lines.sublist(i + 1).join('\n')));
  }
  return cues;
}

Future<List<Cue>> loadSrt(String? url) async {
  if (url == null) return [];
  // Uygulamayla gelen altyazı: "asset:assets/subs/d03_ep_A_tr.srt"
  if (url.startsWith('asset:')) return parseSrt(await rootBundle.loadString(url.substring(6)));
  final r = await http.get(Uri.parse(url));
  return r.statusCode == 200 ? parseSrt(r.body) : [];
}

String? cueAt(List<Cue> cues, Duration t) {
  for (final c in cues) {
    if (t >= c.start && t <= c.end) return c.text;
  }
  return null;
}
