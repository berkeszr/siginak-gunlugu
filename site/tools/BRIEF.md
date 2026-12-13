# BRIEF — Hold the Hatch, tanıtım sitesi

Kaynak: 13 Aralık 2026 sohbeti. Kullanıcı cevapları kendi sözleriyle; yazarın verdiği kararlar "Yazar kararı" diye işaretli. Kullanıcı üç yön arasından **Yön 3 · Son Dakikalar**'ı seçti (https://claude.ai/artifact/HuzHuSnbURDiosUwUrrWN8). Görüşme beceri sırasıyla tek tek yapılmadı; yön belgesi ve kullanıcının cevapları onun yerine geçiyor.

## Kullanıcı cevapları
- **Amaç:** "amacımız uygulama içinden para kazanmak ama biz sadece içeriğini yapıyoruz şu anda". Sitenin bugünkü işi: ziyaretçiyi oyuna sokmak.
- **Hedef kitle:** "ABD de 14-30 mobil oyun oynayanlar".
- **Dil:** "ana dil ingilizce ama isteyen türkçeye de çevirebilsin".
- **Yön:** 3 · Son Dakikalar.
- **Görseller:** "videolardan referans istiyosan verelim de higgsfield yerine sen üret." Oda sahneleri burada çiziliyor (SVG, elle çizilmiş görünüm). Videoları ekip verecek; site videosuz da tam çalışmalı.
- **Envanter:** sitede seçilen eşyalar oyuna taşınsın (oyuna `?carry=` eklendi, `dev` 673e975).
- **Yayın:** önce önizleme.
- **Uydurma yasak:** uygulamada olmayan özellik, sayı, yorum yok.

## Sekiz konu
1. **Vibe (yazar kararı, oyundan):** kara mizah, panik, el çizimi, toz ve gri sis. Referans: oyunun kendi stil kilidi (beton gri, zeytin, okr, pas; kalın mürekkep çizgi).
2. **Akış (yön belgesinden):** mutfak → koridor (banyo, salon) → Defne'nin odası → garaj → kapak → devam.
3. **Enerji:** başta sakin ama tedirgin; odalar ilerledikçe yükselir; kapakta tek sert vuruş; sonra sessiz kararlılık.
4. **His ve tek an:** aşağıdaki eğri. Tek an: kapak kapanınca kendi seçtiğin eşyaların karanlıkta tek tek yazılması.
5. **Hiçbir sitenin yapmadığı:** sayfanın sonunu ziyaretçinin kendi seçimleri yazıyor ve o seçim oyuna taşınıyor.
6. **Estetik aralık (yazar kararı):** oyun arayüzünün dili; minimal değil, dokulu ve oyunsu.
7. **Tek dünya mı, sahneler mi:** ayrı sahneler (odalar).
8. **Varlıklar:** oyunun yazı tipleri (Special Elite, Inter), paleti, oda ve eşya verisi (`scavenge.dart`, `items.dart`), anlatıcı satırları. Videolar sonra.

## Yapı
Canlı yüzey (live surface). Uygulamanın kendi çubuğu menü; pazarlama başlığı yok; metinler oyunun dilinde; sayfa kendini demo olarak tanıtıyor. Oda verisi ve 10 eşya kuralı oyunun kodundan.

## His eğrisi
| Perde | His | Ekranda ne yapıyor |
| --- | --- | --- |
| Mutfak | Tedirgin merak | Uzakta siren satırı, pencereye dayanan sis, dokunulabilen ilk eşyalar |
| Koridor (banyo, salon) | Yükselen acele, küçük bir sızı | İlaç mı albüm mü; anlatıcı satırı sayıya göre sertleşiyor |
| Defne'nin odası | İzinsiz girmenin tuhaflığı | Kapı açılarak beliren oda, "ilk kez izinsiz girdi" satırı |
| Garaj | Baskı | Kapının altından giren sis kaydırdıkça yayılıyor |
| Kapak (zirve) | Önce sessizlik, sonra kesinlik | Sessiz kulübe; düğmeye basınca kapak çarpıyor, ekran kararıyor, liste yazılıyor |
| Devam | Kararlılık | "Continue to Day 1" düğmesi ve dil seçimi |

**Zirve:** "Sitede eve dalıp 10 eşya seçiyorsun; kapak kapanınca elindekiler karanlıkta tek tek yazılıyor." (Kapak perdesi.)

**Anlatılacak cümle:** "It's the site where you raid the house before the hatch closes, and whatever you grab is what you start the game with."

**Bilinçli sessizlik:** garaj ile kapak düğmesi arasındaki kulübe ekranı; anlatıcı yok, yalnızca açık kapak ve düğme.
