// Sabah notları, moral metinleri, sonlar. Ton: kuru, kara mizah; kan ve şiddet yok.
import 'engine.dart';
import 'story.dart';

const _diary = <T>[
  T('Kemal buna "tatil" demeye devam ediyor. Kimse gülmüyor. O gülüyor.', 'Dad keeps calling this "a holiday". Nobody laughs. He does.'),
  T('Bugün tavandaki lekeye bir isim verdik: Nuri. Nuri büyüyor.', 'We named the stain on the ceiling today: Nuri. Nuri is growing.'),
  T('Can, Havuç\'a alfabeyi öğretiyor. Havuç "C"de takıldı.', 'Jan is teaching Carrot the alphabet. Carrot is stuck on "C".'),
  T('Annem her şeyi iki kez sayıyor. Sonra bir kez daha.', 'Mum counts everything twice. Then once more.'),
  T('Dışarısı sessiz. Bu sessizlik, gürültüden daha gürültülü.', 'It\'s quiet outside. The quiet is louder than noise.'),
  T('Rüyamda pizza gördüm. Uyandığımda konserve fasulye vardı. İkisi de soğuktu.', 'I dreamed of pizza. I woke up to canned beans. Both were cold.'),
  T('Babam ampulle konuşuyordu. "Sen de dayan," diyordu.', 'Dad was talking to the light bulb. "You hang in there too," he said.'),
  T('Kendime söz verdim: yarın daha az şikâyet edeceğim. Bu bir şikâyet değil.', 'I promised myself to complain less tomorrow. This isn\'t a complaint.'),
  T('Gri sis kapağın kenarından sızmaya çalışıyor. Babam bantla cevap verdi.', 'The grey fog keeps trying to creep around the hatch. Dad answered with tape.'),
  T('Can sordu: "Yirmi gün çok mu?" Kimse cevap vermedi. Sonra annem "Hayır," dedi.', 'Jan asked, "Is twenty days a lot?" Nobody answered. Then Mum said, "No."'),
  T('Bugün kimse kavga etmedi. Not etmek istedim.', 'Nobody fought today. Wanted to write that down.'),
  T('Havalandırma borusu bazen şarkı söylüyor gibi. Babam katılıyor.', 'The vent pipe sometimes sounds like it\'s singing. Dad joins in.'),
];

// Perde 2 (Gün 6–10): yorgun mizah.
const _diary2 = <T>[
  T('Can, Havuç\'un da ateşlenip ateşlenemeyeceğini sordu. Annem "Hayır," dedi. Sonra Havuç\'u yine de yıkadı.', 'Jan asked if Carrot could catch the fever. Mum said no. Then she washed Carrot anyway.'),
  T('Babam bugün radyoyu iki kez tamir etti. Bozuk değildi.', 'Dad fixed the radio twice today. It wasn\'t broken.'),
  T('Tavandaki Nuri\'nin artık bir kardeşi var.', 'Nuri the ceiling stain has a little brother now.'),
  T('Hangi gün olduğunu konservelerin ne kadar yankı yaptığından anlıyorum.', 'I can tell what day it is by how much the cans echo.'),
  T('Annem bugün gülümsedi. Saatini not ettim.', 'Mum smiled today. I wrote down the time.'),
  T('Şakalar azaldı. Babam hâlâ deniyor. Biz hâlâ gülüyormuş gibi yapıyoruz.', 'Fewer jokes now. Dad still tries. We still pretend to laugh.'),
];

// Perde 3 (Gün 11–15): umut inceliyor.
const _diary3 = <T>[
  T('"Çıkınca" demeyi bıraktık. Artık "çıkarsak" diyoruz. Sonra onu da demiyoruz.', 'We stopped saying "when we get out". Now we say "if". Then we stop saying it.'),
  T('Babam artık ampulle konuşmuyor. Özledim.', 'Dad doesn\'t talk to the light bulb anymore. I miss it.'),
  T('Can evimizi çizdi. Pencereleri unuttu. Kimse söylemedi.', 'Jan drew our house. He forgot the windows. Nobody told him.'),
  T('Duvardaki çatlakları saydım. Sonra bizi saydım.', 'I counted the cracks in the wall. Then I counted us.'),
  T('Sis dün gece kapağa daha da yaklaştı. Ya da rüyamda gördüm. Artık ayırt etmek zor.', 'The fog crept closer to the hatch last night. Or I dreamed it. Hard to tell now.'),
  T('Annem uyurken bile bir şeyleri sayıyor. Dudakları kıpırdıyor.', 'Mum counts things even in her sleep. Her lips keep moving.'),
];

// Perde 4 (Gün 16–19): sessizlik.
const _diary4 = <T>[
  T('Artık kimse konserveleri saymıyor. Annem sayıyı biliyor. Söylemiyor.', 'Nobody counts the cans anymore. Mum knows the number. She won\'t say it.'),
  T('Can gökyüzünün ne renk olduğunu sordu. Mavi dedim. Artık emin değilim.', 'Jan asked what colour the sky is. I said blue. I\'m not sure anymore.'),
  T('Ampul titriyor. Durana kadar hepimiz nefesimizi tutuyoruz.', 'The bulb flickers. We all hold our breath until it stops.'),
  T('İlk sayfamı yeniden okudum. O kız pizzadan şikâyet ediyordu. Onu özledim.', 'I read my first page again. That girl was complaining about pizza. I miss her.'),
  T('Havuç bile yorgun görünüyor.', 'Even Carrot looks tired.'),
  T('Babam kapağın çarkını her saat kontrol ediyor. Kimse nedenini sormuyor.', 'Dad checks the hatch wheel every hour. Nobody asks why.'),
];

const _diaryByAct = <List<T>>[_diary, _diary, _diary2, _diary3, _diary4];

// Perde 3–4 radyosu: daha seyrek, daha soğuk.
const _radioLate = <T>[
  T('Radyo: uzun bir sokak adları listesi. Bizimki yoktu. Babam kapattı.', 'Radio: a long list of street names. Ours wasn\'t on it. Dad switched it off.'),
  T('Radyo: hafif müzik istasyonu da sustu.', 'Radio: the soft music station has gone silent too.'),
  T('Radyo: "…olduğunuz yerde kalın. Yardım…" Gerisi cızırtı.', 'Radio: "…stay where you are. Help is…" The rest was static.'),
];

void morningLines(Game g) {
  final s = g.s;
  final d = s.day;
  final defne = s.here('defne');
  T line;
  if (d == 1) {
    line = const T('Gün bir. Hepimiz buradayız.', 'Day one. We\'re all here.');
  } else if (s.chars.values.any((c) => c.present && c.level >= 2)) {
    line = const T('Annem bütün gece uyumadı. Ben de uyumuş gibi yaptım.', 'Mum didn\'t sleep all night. I pretended to.');
  } else if (s.n('canned') + (s.flags['meals'] as int? ?? 0) <= 3) {
    line = const T('Raflara bakmamaya çalışıyoruz. Raflar bize bakıyor.', 'We try not to look at the shelves. The shelves look back.');
  } else if (d == 10) {
    line = const T('Yarı yoldayız. Babam bunu bir pasta gibi duyurdu. Pasta yoktu.', 'Halfway there. Dad announced it like a cake. There was no cake.');
  } else if (d >= 18) {
    line = const T('Son günleri sayıyoruz. Parmaklarımız yetiyor artık.', 'We\'re counting the last days. Our fingers are enough now.');
  } else {
    final pool = _diaryByAct[actOf(d)];
    line = pool[(d * 7 + (s.flags['zula'] as int)) % pool.length];
  }
  if (defne != null && s.n('diary') > 0) {
    g.say(T('Defne\'nin günlüğü: "${line.tr}"', 'Defne\'s diary: "${line.en}"'));
  } else {
    g.say(T('Sığınakta Gün $d.', 'Day $d in the bunker.'));
  }
  if (g.radioOn) {
    final radio = actOf(d) >= 3 ? const [..._radio, ..._radioLate, ..._radioLate] : _radio;
    g.say(radio[d % radio.length]);
    g.sanity('kemal', 5);
  }
}

const _radio = <T>[
  T('Radyo: "Dış hava tehlikeli olmaya devam ediyor. Kapınızı kimseye açmayın."', 'Radio: "Outside air remains dangerous. Open your door to no one."'),
  T('Radyo: "Belediye dronları bu hafta da ilaçlama yapacak."', 'Radio: "Municipal drones will keep spraying this week."'),
  T('Radyo: cızırtı… "…konvoy…" …cızırtı.', 'Radio: static… "…convoy…" …static.'),
  T('Radyo: Hafif müzik. Kimse kapatmadı.', 'Radio: soft music. Nobody switched it off.'),
  T('Radyo: "Hastalık belirtileri: ateş, öksürük, dudaklarda grileşme."', 'Radio: "Symptoms: fever, cough, greying lips."'),
];

T moraleFlavor(String item) => switch (item) {
      'chess_set' => const T('Satranç tahtası kurulunca sığınak bir an kütüphane gibi sessizleşti.', 'Once the chessboard was out, the bunker went library-quiet.'),
      'playing_cards' => const T('İskambil çıktı. Kemal hile yaptı. Herkes gördü. Kimse bir şey demedi.', 'Out came the cards. Kemal cheated. Everyone saw. Nobody said a thing.'),
      'magazine' => const T('Aynı dergi, aynı sayfalar. Yine de iyi geldi.', 'Same magazine, same pages. Still helped.'),
      'storybook' => const T('Selin masalı okurken Can, kötü kurdun da aslında aç olduğuna karar verdi.', 'As Selin read, Jan decided the big bad wolf was really just hungry.'),
      'survival_guide' => const T('Kemal bir bölümün altını çizdi: "Panik yapmayın." İki kez.', 'Kemal underlined one section: "Do not panic." Twice.'),
      'guitar' => const T('Defne üç akor biliyordu. Üçü de yetti.', 'Defne knew three chords. All three were enough.'),
      'photo_album' => const T('Albümde deniz vardı, bayram vardı, saçları daha az beyaz bir Kemal vardı.', 'The album had the sea, holidays, and a Kemal with less grey hair.'),
      _ => const T('', ''),
    };

/// Ölümler ekran dışı ve imayla anlatılır.
T goneLine(String id) => switch (id) {
      'kemal' => const T('Sabah alet çantası açık duruyordu. Kemal bu sefer tamir edemediği tek şeyi bıraktı geride.', 'In the morning the toolbox stood open. This time Kemal left behind the one thing he couldn\'t fix.'),
      'selin' => const T('Selin\'in hırkası ranzanın ucunda katlı duruyordu. Kimse onu kaldırmaya cesaret edemedi.', 'Selin\'s cardigan lay folded at the end of the bunk. Nobody dared move it.'),
      'defne' => const T('Defne\'nin günlüğü bu sabah yeni bir sayfa açmadı.', 'Defne\'s diary didn\'t turn a new page this morning.'),
      'can' => const T('Sabah Havuç, yastığın üstünde tek başına bekliyordu.', 'In the morning, Carrot was waiting on the pillow alone.'),
      _ => const T('Bir yatak daha boş kaldı.', 'One more bunk sat empty.'),
    };

const zulaLines = <T>[
  T('Can ranzanın arkasındaki gevşek tuğlayı çekti: dedenin zulası! İki konserve.', 'Jan pulled a loose brick behind the bunk: Grandpa\'s stash! Two cans.'),
  T('Zulanın içinde katlanmış eski bir kasaba haritası vardı.', 'Folded inside the stash: an old town map.'),
  T('Can tuğlanın arkasında bir işaret fişeği buldu. "Havai fişek mi?" Hayır.', 'Behind the brick Jan found a signal flare. "Fireworks?" No.'),
  T('Zuladan bir fişek kutusu çıktı. Dede her şeye hazırlıklıymış.', 'An ammo box came out of the stash. Grandpa was ready for anything.'),
  T('En dipte dedenin 1970\'ler günlüğü: frekanslar, buluşma noktaları, bir de "Kızım, bu sığınak boşuna değil" notu.', 'At the very bottom, Grandpa\'s 1970s diary: frequencies, meeting points, and a note: "My girl, this bunker is not for nothing."'),
];

class Ending {
  final T title, text;
  final bool good;
  const Ending(this.title, this.text, {this.good = false});
}

const endings = <String, Ending>{
  'rescued': Ending(T('Kurtarılış', 'Rescued'), T('Konvoyun farları kapağın aralığından içeri doldu. Kemal "Dedeme söyleyin, sığınağı işe yaradı," dedi. Can, Havuç\'u ilk araca bindirdi.', 'The convoy\'s headlights poured through the hatch. Kemal said, "Tell Grandpa his bunker worked." Jan put Carrot on the first truck.'), good: true),
  'rescued_losses': Ending(T('Geç Gelen Işık', 'Late Light'), T('Konvoyun farları kapağın aralığından içeri doldu. Araca binerken biri dönüp boş ranzaya son bir kez baktı. Kurtulmuşlardı. Hepsi değil.', 'The convoy\'s headlights poured through the hatch. Climbing aboard, someone turned for one last look at the empty bunk. They were saved. Not all of them.')),
  'our_way': Ending(T('Kendi Yolumuz', 'Our Own Way'), T('Yirminci gün kapak açıldı. Sis inceydi. Aydın ailesi merdivenden tek tek çıktı; herkes biraz daha zayıf, biraz daha garip, ama hepsi aklı başında.', 'On day twenty the hatch opened. The fog was thin. The Aydıns climbed out one by one: thinner, stranger, but all of them still themselves.'), good: true),
  'all_scarred': Ending(T('Hepimiz, Bir Şekilde', 'All of Us, Somehow'), T('Yirminci gün kapak açıldı. Sayım tuttu: kimse eksik değildi. Ama biri hâlâ havalandırma borusuyla konuşuyordu ve kimse sözünü kesmeye cesaret edemedi.', 'On day twenty the hatch opened. The headcount was right: nobody missing. But one of them was still chatting with the vent pipe, and nobody dared interrupt.'), good: true),
  'our_way_losses': Ending(T('Boş Sandalye', 'The Empty Chair'), T('Yirmi gün doldu. Kapak açıldı. Merdivende herkes alışkanlıkla birini bekledi. O gelmedi. Ötekiler gün ışığına birbirine tutunarak çıktı.', 'Twenty days passed. The hatch opened. On the ladder, out of habit, everyone waited for one more. They didn\'t come. The rest stepped into the daylight holding on to each other.')),
  'few': Ending(T('Yirmi Gün', 'Twenty Days'), T('Yirmi gün doldu. Kapak açıldı. Sığınaktan çıkanlar, girenlerden çok azdı. Kimse güneşe bakmadı; birbirlerine baktılar.', 'Twenty days passed. The hatch opened. Far fewer came out than went in. Nobody looked at the sun; they looked at each other.')),
  'last_one': Ending(T('Tek Kalan', 'The Last One'), T('Yirminci gün kapak açıldı. Merdivenden tek bir kişi çıktı. Havalandırma borusu arkasından şarkı söyledi; bu sefer katılan olmadı.', 'On day twenty the hatch opened. One person climbed out. Behind them the vent pipe sang; this time nobody joined in.')),
  'separation': Ending(T('Ayrılık', 'Separation'), T('Defne bir sabah yoktu. Günlüğün son sayfası yırtılmıştı. Belki bir gün, başka bir sığınakta, o sayfayı okuruz.', 'One morning Defne was gone. The last page of her diary was torn out. Maybe one day, in another bunker, we\'ll read that page.')),
  'silence': Ending(T('Sessizlik', 'Silence'), T('Aylar sonra kapağı açan biri boş bir sığınak buldu: bir ranza, bir satranç tahtası, bir günlük ve tek gözlü bir tavşan.', 'Months later someone opened the hatch and found an empty bunker: a bunk, a chessboard, a diary, and a one-eyed rabbit.')),
  'crisis': Ending(T('Kriz', 'Breakdown'), T('Bir konserve yüzünden başladı, kimin sırasının olduğu yüzünden devam etti. Sabaha karşı herkes başka bir köşedeydi ve kimse kimseyle konuşmuyordu. Sığınak hâlâ ayaktaydı. Aile değil.', 'It started over a can and carried on over whose turn it was. By dawn everyone sat in a different corner, speaking to no one. The bunker still stood. The family didn\'t.')),
};

/// Tek Kalan sonunda, kalan kişiye özel kapanış cümlesi.
T lastOneLine(String id) => switch (id) {
      'kemal' => const T('Kemal alet çantasını da yanına aldı. Dışarıda tamir edilecek çok şey vardı.', 'Kemal took the toolbox with him. There was a lot to fix out there.'),
      'selin' => const T('Selin hırkasını düzeltti ve hastanenin yolunu tuttu. Birilerinin ona ihtiyacı vardı.', 'Selin straightened her cardigan and set off for the hospital. Someone out there needed her.'),
      'defne' => const T('Defne günlüğün yeni bir sayfasını açtı ve yazdı: "Gün yirmi bir."', 'Defne opened a fresh page of the diary and wrote: "Day twenty-one."'),
      'can' => const T('Can, Havuç\'u sıkıca tuttu. Bahçe kapısında bir komşu ona elini uzattı.', 'Jan held Carrot tight. At the garden gate a neighbour reached out a hand to him.'),
      'emir' => const T('Emir belediye binasına doğru yürüdü. Babası hâlâ orada bekliyordu.', 'Emir walked towards the town hall. His father was still waiting there.'),
      _ => const T('', ''),
    };

/// Son ekranındaki metin; Tek Kalan'da kalan kişinin cümlesi eklenir.
T endingText(Game g) {
  final e = endings[g.s.ending] ?? endings['silence']!;
  if (g.s.ending == 'last_one') {
    final a = g.s.alive.toList();
    if (a.isNotEmpty) {
      final x = lastOneLine(a.first.id);
      return T('${e.text.tr} ${x.tr}', '${e.text.en} ${x.en}');
    }
  }
  return e.text;
}
