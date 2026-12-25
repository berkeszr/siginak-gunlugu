import 'package:web/web.dart' as web;

bool get canOpenHouseRaid => Uri.base.path.contains('/play/');

void openHouseRaid(String lang) {
  final p = Uri.base.path;
  final root = p.substring(0, p.indexOf('/play/') + 1);
  web.window.location.assign('$root?lang=$lang');
}

void openLiveShow(String lang) {
  final p = Uri.base.path;
  web.window.open('${p.substring(0, p.indexOf('/play/') + 1)}live/?lang=$lang', '_blank');
}

void clearLaunchQuery() {
  if (Uri.base.query.isEmpty) return;
  web.window.history.replaceState(null, '', Uri.base.path);
}
