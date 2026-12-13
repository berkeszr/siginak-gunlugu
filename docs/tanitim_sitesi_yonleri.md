# Hold the Hatch — tanıtım sitesi için 3 yön

Dec 13, 2026 · @Berke

## Sitenin söyleyebileceği gerçekler

Üç yön de yalnızca aşağıdaki doğrulanmış özellikleri kullanır. Kaynak: oyunun kodu (`main`, 13 Aralık) ve yayındaki web sürümü.

| Konu | Gerçek | Kaynak |
| --- | --- | --- |
| Ad | Hold the Hatch (EN), Sığınak Günlüğü (TR) | 15.18 kararı |
| Hikâye | Gri Ateş havaya karışıyor; Aydın ailesi dedenin bahçe sığınağında 20 gün dayanmaya çalışıyor | `story.dart`, tanıtım metni |
| Aile | Kemal (elektrikçi), Selin (hemşire), Defne (16), Jan (8) ve pelüş tavşan Havuç | `content.dart` |
| Gün 0 | 5 odadan toplam 10 eşya taşınır; oda içerikleri her oyunda farklı | `scavenge.dart` |
| Her gün | Sabah paylaştırma, bir hikâye olayı ve A/B seçimi, akşam moral/tedavi/keşif/tezgâh, gece raporu | oyun akışı |
| İçerik | 20 günlük sabit hikâye, 80'den fazla akşam olayı, 10 son, 4 gizli sahne, zor mod | paywall listesi, `texts.dart`, `secrets.dart` |
| Tema | Günler ilerledikçe ekran koyulaşıyor | `Gloom`, 15.19 |
| Dil | İngilizce ve Türkçe | dil seçici |
| Nerede | Tarayıcıda oynanıyor: berkeszr.github.io/siginak-gunlugu | GitHub Pages |
| Ücret | İlk 3 gün ücretsiz, sonra tam sürüm kilidi. Gerçek ödeme henüz yok (test modu), fiyat kararı verilmedi | `premium.dart` |

**Siteye yazılmayacaklar:**

- App Store / Google Play rozeti ve "şimdi indir": uygulama mağazada yok.
- Fiyat, indirme sayısı, puan, kullanıcı yorumu, basın alıntısı: hiçbiri yok.
- "Her günün videosu var": şu an yalnızca Gün 0 ve Gün 1 videoları hazır. Videolar üretilince eklenir.
- "Yapay zekâ her oyunda yeni hikâye yazıyor": olayların hepsi elle yazıldı, oyunda AI üretimi yok.
- "60 seconds", geri sayım ya da referans oyunun herhangi bir ifadesi (Bölüm 0 kuralı 5, 15.9).

**Üç yönün ortak kuralları:** görseller oyunun elle çizilmiş stil kilidiyle üretilir (beceri fotoğrafik dünya ister, ama bu marka gerçekten illustrasyon olduğu için istisna). Videolar Higgsfield'dan gelir, kie.ai kullanılmaz. Her video için masaüstü 16:9 ve telefon 9:16 iki ayrı kare kompozisyonu üretilir; telefona masaüstü görüntüsünün kırpılmışı verilmez. Görsel prompt'larının başına Bölüm 4'teki STYLE bloğu aynen eklenir; aşağıdaki prompt'larda yalnızca sahne kısmı yazılıdır. Videolar önce seedream ile kare, sonra o kareden image-to-video olarak üretilir; fiyat her üretimden önce sorulur.

## Yön 1 — Yukarısı / Aşağısı

**Ana fikir:** Ekran baştan sona kapak çizgisiyle ikiye bölünüyor. Üstte dış dünya var: gri sis, bahçe, kapıya gelenler. Altta sığınak ve aile var. Oyunun asıl gerilimi de bu: yukarıdaki içeri girmek istiyor, aşağıdakiler karar vermek zorunda. Kapak çizgisi aynı zamanda menü işi görüyor: üzerinde "Gün 1 … Gün 20" yazıyor ve kaydırdıkça ilerliyor.

Yapı: *bölünmüş sahne* (split stage). İki yarı sayfa boyunca hep görünür ve ikisi de gerçek içerik taşır. Sayfa, kapağın açılmasıyla tek yarıya iner.

**Kaydırma akışı:**

1. **Açılış (tanıma):** Ekran yarı yarıya bölünmüş. Üstte sisli bahçe ve kulübe, uzakta ilaçlama dronu. Altta beton sığınak, ampul altında kasanın başında Kemal, Selin, Defne, Jan ve Havuç. İki başlık aynı anda okunuyor: "Up there: Grey Fever." / "Down here: twenty days." Gerçek `<h1>`: Hold the Hatch.
2. **Vuruş (gerilim):** Kaydırınca kapak çizgisi üç kez sarsılıyor ve alt yarıya toz dökülüyor. Üst yarıda Yabancı beliriyor: "Please… just a light." (oyundaki Gün 1 metni).
3. **Karar (dönüm):** Site ziyaretçiye gerçekten soruyor: A Give the light / B Keep it. Ziyaretçi seçince alt yarıda o seçeneğin oyundaki olası sonuçları kart olarak açılıyor ve biri gerçek zar mantığıyla seçiliyor. Sonuç metinleri `story.dart`'tan alınıyor, yeni metin uydurulmuyor.
4. **Bir gün nasıl geçer (içerik):** Alt yarıda dört durum geçiyor: sabah paylaştırma, olay, akşam, gece raporu. Bunlar uygulamanın gerçek ekran görüntüleri. Üst yarıda aynı sırada kapıya gelenler geçiyor: Hurdacının çanları, radyodaki Gece Kuşu, uzaktaki farlar.
5. **Koyulaşma (genişlik):** Gün sayacı 20'ye ilerledikçe alt yarı oyundaki gibi koyulaşıyor. Kapak çizgisinde "10 endings · 4 secret scenes · hard mode" yazıyor.
6. **Kapanış (zirve):** Kapak çizgisi ekranın üst kenarına kayıyor, kapak açılıyor ve tek bir yarı tüm ekranı kaplıyor: incelmiş sis, solgun gökyüzü, merdiven ışığa çıkıyor. Düğme bu yarıda: "Play Day 0 in your browser".

**Akılda kalacak an:** "Ekrandaki kapak çizgisi gerçekten çalınıyor ve açıp açmamaya sen karar veriyorsun."

**İmza hareketi:** Kapak çizgisinin kendisi. Sayfanın navigasyonu da, vuruşları da, karar düğmesi de, kapanıştaki açılma da aynı çizgi.

**Telefonda:** Yatay bölme dik ekrana zaten uygun; her yarı yaklaşık 50vh. Katman sayısı 4'ten 3'e iniyor, kapak çizgisi ince bir şerit olarak kalıyor. Dokunma alanları en az 44 px.

**Gereken görsel ve videolar (sahne kısmı; STYLE bloğu başa eklenir):**

| # | Sahne | Tür | Süre | En-boy (masaüstü / telefon) | Higgsfield prompt (sahne + hareket) |
| --- | --- | --- | --- | --- | --- |
| 1 | Üst yarı açılış: sisli bahçe | Kare + video (döngü) | 6 sn | 21:9 / 1:1 | Wide view of a small-town back garden at dusk under thick grey disinfectant fog. A weathered wooden garden shed sits low in frame, door ajar. An old two-storey house with dark windows behind. Far away a small municipal drone sprays grey mist over the rooftops. No people. · Motion: grey fog drifts slowly left to right, the distant drone crosses the sky, camera static, seamless loop. |
| 2 | Alt yarı açılış: aile | Kare, katmanlara ayrılır (duvar / aile / merdiven) | — | 21:9 / 1:1 | Cross-section of a cramped 1970s concrete bunker: KEMAL, SELIN, DEFNE and JAN around a wooden crate under a single bare bulb, rusty bunk bed and metal shelves behind, a ladder to a round steel hatch on the right. Exactly four people. JAN hugs a one-eyed grey plush rabbit. |
| 3 | Vuruş | Video (kaydırmayla oynar) | 5 sn | 21:9 / 1:1 | Low angle inside the bunker looking up the metal ladder at the round steel hatch with a wheel; a bare bulb on a wire. · Motion: three heavy knocks from above; with each knock a puff of dust falls from the hatch rim and the bulb swings a little more; camera static. |
| 4 | Yabancı | Kare + kısa video | 5 sn | 21:9 / 1:1 | Exterior shot from outside the shed looking down at the floor hatch. STRANGER kneels by the hatch in the grey fog, gloved hands raised and empty. · Motion: fog swirls around him, he slowly lowers his head toward the gap, camera slowly pushes in. |
| 5 | Kapanış: kapak açılıyor | Kare + video (kaydırmayla oynar) | 6 sn | 16:9 / 9:16 | View from inside the bunker looking straight up through the open round hatch: the fog above has thinned and a pale sky shows through; ladder rungs lead up into soft light. · Motion: the hatch swings fully open, light floods down the ladder, dust glitters, camera slowly rises up the ladder toward the sky. |

Kaydırmayla oynayan video 2 tane (3 ve 5). Karakterli karelerde referans görseller (master, Kemal, Selin, Defne, Can) `image_references` olarak verilir. STRANGER token'ı 10b'deki gibi. 21:9'un Higgsfield'da desteklendiği üretimden önce kontrol edilir; desteklenmiyorsa 16:9 üretilip kırpılır.

## Yön 2 — Defne'nin Günlüğü

**Ana fikir:** Site, Defne'nin sığınakta tuttuğu günlük. Oyunda da her sabah Defne'nin günlüğünden bir satır çıkıyor ve bu satırlar perdeden perdeye kararan bir tonla yazılmış. Sayfa basılı bir defter gibi okunuyor. Bölümler oyunun dört perdesi (Gün 1–5, 6–10, 11–15, 16–20). Kenarda bir sayfa numarası yerine "Day 7" gibi gün yazıyor ve okudukça ilerliyor.

Yapı: *bölümlü dergi sayfası* (chaptered editorial). Bölümler arasında yumuşak geçiş yok, sert kesme var. Görseller yazının altına girmiyor, kendi sütunlarında alt yazıyla duruyor.

**Kaydırma akışı:**

1. **Kapak sayfası (tanıma):** Defter sayfası üst üste katmanlardan oluşuyor: kağıt, bantla yapıştırılmış bir aile fotoğrafı, kenarda bir Havuç çizimi, bir kurşun kalem. Fare ya da kaydırma katmanları farklı hızda oynatıyor. Başlık: Hold the Hatch. Altında: "Twenty days. One hatch. A choice every day."
2. **Bölüm 1 — Gün 1–5:** Hazır Gün 0 videosu (yeni üretim gerekmez) bir sütunda. Yanında Gün 0'ın kuralı: beş oda, on eşya, oda içerikleri her oyunda farklı. Sonra ilk vuruş.
3. **Bölüm 2 — Gün 6–10:** Gece Kuşu, Hurdacı, Defne'nin doğum günü. A/B mekaniği el yazısıyla iki seçenek ve işaretlenmiş bir kutu olarak gösteriliyor.
4. **Bölüm 3 — Gün 11–15:** Dedenin günlüğü ve duvarın arkası. Bazı sayfalar yırtılmış gibi boş: "Some pages only exist if you choose a certain way." (4 gizli sahne, gerçek).
5. **Bölüm 4 — Gün 16–20 (zirve):** Sert kesme. Sayfa neredeyse siyah, tek satır: "Day sixteen." Sonra uzun bir boşluk. Satırlar azalıyor, sesler kesiliyor.
6. **Kapanış:** Künye sayfası. 10 son, oyundaki koleksiyon gibi bir dizin olarak listeleniyor: bir tanesi açık, diğerleri "???". Davet düğme değil, metnin içinde bir satır: "Start on day zero, in your browser."

**Akılda kalacak an:** "Okudukça günlük karıyor; 16. günde sayfa neredeyse siyah ve tek bir satır kalıyor."

**İmza hareketi:** Kağıt kaydırdıkça yaşlanıyor. Lekeler, bant, kıvırımlar birikiyor, kağıt sararmaktan griye dönüyor. Bu, oyunun koyulaşan temasının (`Gloom`) sayfaya taşınmış hâli. Kenardaki gün satırı oyundaki gerçek günlük satırlarından seçiliyor.

**Telefonda:** Tek sütun. Gün sayacı üstte ince bir satır. Görseller paragrafların arasında tam genişlik. Kapak sayfasında 4 katman 3'e iniyor.

**Gereken görsel ve videolar (sahne kısmı; STYLE bloğu başa eklenir):**

| # | Sahne | Tür | Süre | En-boy (masaüstü / telefon) | Higgsfield prompt (sahne + hareket) |
| --- | --- | --- | --- | --- | --- |
| 1 | Kapak: aile fotoğrafı | Kare (arka planı silinip katman yapılır) | — | 1:1 / 1:1 | A faded instant photo of the family posing in front of the old garden shed on a sunny afternoon before the outbreak: KEMAL, SELIN, DEFNE and JAN holding a one-eyed grey plush rabbit. Exactly four people. Warm light, slightly overexposed edges, white photo border. |
| 2 | Bölüm 1 | Hazır Gün 0 videosu | \~77 sn (sessiz, döngü) | 9:16 / 9:16 | Yeni üretim yok. |
| 3 | Bölüm 2 | Kare | — | 3:4 / 3:4 | Night in the bunker: KEMAL hunched over a small radio on the wooden crate, a green dial glow on his face, SELIN asleep sitting up on the lower bunk. |
| 4 | Bölüm 3 | Kare | — | 3:4 / 3:4 | Candlelight: KEMAL chiselling bricks out of the wall behind the bunk bed, brick dust in the air, JAN watching with the plush rabbit pressed to his chest. |
| 5 | Bölüm 4 | Kare + video (döngü) | 5 sn | 4:5 / 4:5 | Near darkness in the bunker: only the dim orange filament of the bare bulb and four tired faces barely visible around the crate. Exactly four people. · Motion: the bulb flickers twice and steadies, faces fade in and out of the dark, camera static, seamless loop. |

Yeni video yalnızca 1 tane (5). Bu yapı kaydırmayla oynayan videoyu bir bölümle sınırlıyor, bu yüzden video döngü olarak oynuyor. Kağıt dokusu ve lekeler görsel üretimi gerektirmiyor, CSS ve tek bir taranmış kağıt dokusuyla yapılıyor.

## Yön 3 — Son Dakikalar

**Ana fikir:** Site Gün 0'ı anlatmıyor, Gün 0'ın kendisi oluyor. Ziyaretçi kaydırdıkça evin beş odasından geçiyor (mutfak, banyo, salon, Defne'nin odası, garaj) ve dokunarak eşya alıyor. Kural oyundakiyle aynı: toplam 10 eşya. Odalardaki eşyalar da oyunun gerçek oda listelerinden her ziyarette yeniden seçiliyor. Sayfanın üstünde uygulamanın kendi çubuğu var: "Day 0 · The last minutes · 🎒 0/10" ve oda sekmeleri. Menü bu.

Yapı: *canlı yüzey* (live surface). Pazarlama başlığı, büyük slogan ya da görselin üstüne yazılmış iddia yok. Metinler oyunun kendi dilinde: anlatıcı satırları, sayaç, düğme etiketleri. Sayfa bunun bir demo olduğunu açıkça yazıyor.

**Kaydırma akışı:**

1. **Açılış (tanıma):** Mutfak zaten panik içinde: dolap kapakları açık, konserveler, su şişeleri, pencereye dayanmış gri sis. Katmanlar: arka duvar, dolap kapakları, önde konserveler, en önde sis. Anlatıcı: "The sirens are far off. For now."
2. **Odalar (gerilim):** Her oda ekranda sabit kalıyor, eşyalar dokunulabilir etiketler. Alınan sayısı arttıkça anlatıcı satırı oyundaki gibi değişiyor: "Coughing in the street…", "Selin is shouting from the hatch: Kemal, hurry!", "The fog is in the garden. One more thing, maybe two."
3. **Sis ilerliyor:** Oda oda sis katmanı kalınlaşıyor, garajda kapı aralığından içeri giriyor.
4. **Kapak kapanıyor (zirve):** Garajdan sonra kulübe ve kapak. Ziyaretçi oyundaki gibi "Go down to the bunker" düğmesine basıyor; kapak aşağıdan kapanıyor, toz dökülüyor, ekran kararıyor. Karanlıkta ziyaretçinin gerçekten aldığı eşyalar daktiloyla tek tek yazılıyor, sonra dededen kalanlar (kova, 2 mum, hayatta kalma kitabı, battaniye, Havuç, günlük) ekleniyor. Altında tek satır: "Whatever you carried is all you'll have for twenty days." Hiç su almadıysa bunu oyunun diliyle söylüyor.
5. **Kapanış:** Gerçek bir giriş noktası: "Continue to Day 1" düğmesi ve dil seçimi (EN/TR). Altında küçük yazıyla gerçekler: 20 gün, her gün bir karar, 10 son, tarayıcıda oynanır.

**Akılda kalacak an:** "Sitede eve dalıp 10 eşya seçiyorsun; kapak kapanınca elindekiler karşına yazılıyor ve 20 gün bununla idare edeceğini söylüyor."

**İmza hareketi:** Ziyaretçinin kendi seçimleri sayfanın sonunu yazıyor. Kapakta okunan envanter tamamen onun dokunduğu eşyalardan hesaplanıyor.

**Telefonda:** Odalar alt alta. Eşyalar büyük dokunma çipleri (en az 44 px). Sayaç üstte sabit. Bu yön telefonda en doğal olanı; oyunun kendisi de telefon için tasarlandı.

**Açık nokta:** Sitede seçilen eşyalar şu an oyuna taşınamıyor; "Continue to Day 1" oyunu baştan açar ve Gün 0 yeniden oynanır. Seçimin oyuna taşınması için oyuna küçük bir ekleme gerekir (adres satırından envanter okumak).

**Gereken görsel ve videolar (sahne kısmı; STYLE bloğu başa eklenir):**

| # | Sahne | Tür | Süre | En-boy (masaüstü / telefon) | Higgsfield prompt (sahne + hareket) |
| --- | --- | --- | --- | --- | --- |
| 1 | Mutfak (açılış) | Kare (katmanlara ayrılır) + sis videosu (döngü) | 5 sn | 16:9 / 9:16 | A small old Turkish town kitchen in a panic: cupboard doors flung open, canned food and water bottles on the counter, a grey fog pressing against the window. No people. · Motion: the fog outside the window slowly thickens and creeps along the glass, camera static, seamless loop. |
| 2 | Banyo | Kare | — | 16:9 / 9:16 | Cramped bathroom with an open medicine cabinet, a mirror, pill boxes and a small first aid kit, flat grey light through a frosted window. No people. |
| 3 | Salon | Kare | — | 16:9 / 9:16 | Living room with patterned wallpaper and curtains: the TV glows red with an emergency screen (no text), a chess set and a photo album on the coffee table, a small radio on the shelf. No people. |
| 4 | Defne'nin odası | Kare | — | 16:9 / 9:16 | A teenager's bedroom: posters (no text), a guitar against the bed, stacked magazines, a walkie-talkie and a map on the desk, clothes on the floor. No people. |
| 5 | Garaj | Kare + sis videosu (döngü) | 5 sn | 16:9 / 9:16 | A garage: a gas mask hanging on a nail, mask filters, a toolbox, a flashlight, a padlock, rope and a camp stove on a workbench; the garage door half open to grey fog. No people. · Motion: fog rolls in under the half-open door and spreads across the floor, camera static. |
| 6 | Kapak kapanıyor | Kare + video ("Go down" düğmesine basılınca bir kez oynar) | 4 sn | 16:9 / 9:16 | From inside the bunker looking up the ladder at the round steel hatch, grey light above. · Motion: the hatch slams shut from above, a burst of dust falls down the ladder, the bare bulb swings, light cuts to near dark, camera static. |

Kaydırmayla oynayan video yok: bu yapı (canlı yüzey) kaydırmayla oynayan videoyu yasaklıyor. Kapak videosu (6) oyundaki gibi "Go down to the bunker" düğmesine basılınca oynuyor; döngü 2 tane (1, 5). Odalarda insan yok; bu yüzden karakter referansı gerekmiyor ve tutarlılık riski en düşük yön bu.

## Kararlar (13 Aralık)

- **Seçilen yön:** 3 · Son Dakikalar.
- **Amaç:** uzun vadede uygulama içi satıştan gelir; şu an içerik aşaması. Sitenin bugünkü işi ziyaretçiyi oyuna sokmak: düğme web oyununu açar. Fiyat ve "ücretsiz" iddiası yazılmaz.
- **Hedef kitle:** ABD'de 14–30 yaş, mobil oyun oynayanlar.
- **Dil:** ana dil İngilizce, Türkçe seçilebilir.

## Karşılaştırma ve gereken cevaplar

|  | Yön 1 — Yukarısı / Aşağısı | Yön 2 — Defne'nin Günlüğü | Yön 3 — Son Dakikalar |
| --- | --- | --- | --- |
| Sayfa ne | İkiye bölünmüş bir sahne | Basılı bir günlük | Oyunun Gün 0'ı, çalışır hâlde |
| Hissettirdiği | Gerilim, karar | Okuma, yavaş kararma | Panik, sahiplenme |
| En güçlü an | Kapak çalınıyor, sen seçiyorsun | 16. günde siyah sayfa | Kapak kapanınca kendi envanterin |
| Yeni video | 4 (2'si kaydırmayla) | 1 | 3 (1'i kaydırmayla) |
| Yeni kare | 5 + katman kesimleri | 4 | 6 + katman kesimleri |
| Karakter tutarlılığı riski | Orta (aile ve Yabancı sahnede) | Orta (aile 3 karede) | Düşük (odalarda insan yok) |
| Kod işi | Orta | En az | En çok (oda verisi, seçim mantığı) |
| En uygun amaç | Tarayıcıda oynatmak, sosyal paylaşım | Bekleme listesi, basın/ders sunumu | Tarayıcıda oynatmak |

Fiyatlar üretimden önce Higgsfield'dan sorulacak; burada tahmin yazılmadı.

**Yön seçmeden önce gereken cevaplar:**

- [ ] **Sitenin amacı:** mesajdaki alan boş kalmış. Uygulama mağazada olmadığı için "indir" bugün mümkün değil. Gerçek seçenekler: tarayıcıda oynatmak (bugün çalışıyor), App Store için bekleme listesi (e-posta toplamak; Supabase'de tablo gerekir), satış (gerçek ödeme henüz bağlı değil).
- [ ] **Hedef kitle:** bu alan da boş.
- [ ] **Ekran görüntüleri:** mesajda ek yok. Benim elimde yalnızca bugün sandbox'ta aldığım ana ekran ve zorluk penceresi görüntüleri var. Göndermek istediklerin varsa ekle; yoksa yayındaki oyundan kendim çekerim.
- [ ] **Site dili ve adresi:** yalnız İngilizce mi, EN/TR mi? GitHub Pages'te ayrı bir adres mi (örn. ayrı depo), yoksa oyunun alt sayfası mı?
- [ ] **Yön:** 1, 2 ya da 3.
