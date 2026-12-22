import 'dart:typed_data';
import 'share_image_stub.dart' if (dart.library.js_interop) 'share_image_web.dart' as impl;

/// Görsel paylaşılabiliyor mu (yalnızca web)?
bool get canShareImage => impl.canShareImage;

/// Telefonda paylaşma menüsünü açar; desteklemeyen tarayıcıda görseli indirir.
void shareImage(Uint8List png, String fileName, String text) => impl.shareImage(png, fileName, text);
