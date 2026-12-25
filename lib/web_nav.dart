// Web'de sitenin Gün 0 sayfasına (ev baskını) gitme ve açılış adresini temizleme.
// Telefonda (yerel uygulama) bunların karşılığı yok.
import 'web_nav_stub.dart' if (dart.library.js_interop) 'web_nav_web.dart' as impl;

/// Oyun sitenin play/ klasöründen mi açıldı (yanında Gün 0 sayfası var mı)?
bool get canOpenHouseRaid => impl.canOpenHouseRaid;

/// Sitenin Gün 0 sayfasını (5 oda, 10 eşya) aynı pencerede açar.
void openHouseRaid(String lang) => impl.openHouseRaid(lang);

/// ?carry=... gibi tek seferlik parametreleri adresten siler (sayfa yenilenince oyun baştan başlamasın).
void clearLaunchQuery() => impl.clearLaunchQuery();

/// Canlı oylamanın sunan ekranını (site/live) yeni sekmede açar.
void openLiveShow(String lang) => impl.openLiveShow(lang);
