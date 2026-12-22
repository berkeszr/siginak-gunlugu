import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

bool get canShareImage => true;

void shareImage(Uint8List png, String fileName, String text) {
  final file = web.File([png.toJS].toJS, fileName, web.FilePropertyBag(type: 'image/png'));
  final data = web.ShareData(files: [file].toJS, text: text);
  final nav = web.window.navigator;
  // Bilgisayarda paylaşma menüsü çoğunlukla işe yaramıyor: yalnızca dokunmatik cihazda kullan.
  final touch = web.window.matchMedia('(pointer: coarse)').matches;
  if (touch && (nav as JSObject).has('canShare') && nav.canShare(data)) {
    nav.share(data).toDart.then((_) {}, onError: (Object _) {}); // vazgeçmek hata sayılmaz
    return;
  }
  final url = web.URL.createObjectURL(file);
  final a = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName;
  web.document.body!.append(a);
  a.click();
  a.remove();
  web.window.setTimeout((() => web.URL.revokeObjectURL(url)).toJS, 10000.toJS);
}
