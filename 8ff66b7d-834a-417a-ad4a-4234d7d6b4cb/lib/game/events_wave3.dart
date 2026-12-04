// Olay dalgası 3 (E82–E100): dış dünya, Hurdacı'nın borcu zinciri, orta-geç dönem gerilimleri.
import 'engine.dart';

bool _p(Game g, String id) => g.s.here(id) != null;
bool _between(Game g, int a, int b) => g.day >= a && g.day <= b;
int _rescue(Game g) => g.s.flags['rescue'] as int;
void _rescueUp(Game g, [int k = 1]) => g.s.flags['rescue'] = _rescue(g) + k;

final wave3 = <Ev>[
  Ev('E82', const T('Okulda Maske Dağıtımı', 'Masks at the School'),
      (g) => const T('Radyo: "Yarın okul bahçesinde maske filtresi dağıtılacak. Aile başına bir kişi gelsin."', 'Radio: "Mask filters will be handed out in the school yard tomorrow. One person per family."'),
      (g) => [
            Opt('A', const T('Birini gönder', 'Send someone'), (g) {
              final who = ['defne', 'kemal', 'selin'].firstWhere((id) => g.cannotSend(id) == null);
              g.startTrip(who, 'school');
              g.pend(g.day + 2, 'gift_item', {'item': 'mask_filter'});
            }, req: (g) => ['defne', 'kemal', 'selin'].any((id) => g.cannotSend(id) == null), hint: const T('Keşfe çıkabilecek biri ve maske', 'Someone fit to go, and a mask')),
            Opt('B', const T('Risk almayalım', 'Not worth the risk'), (g) => g.say(const T('Ertesi gün radyo kuyruğun bir kilometre olduğunu söyledi.', 'Next day the radio said the queue was a kilometre long.'))),
          ],
      when: (g) => g.radioOn && _between(g, 8, 30), maxUses: 1, image: 'e06'),

  Ev('E83', const T('Kayıp Çocuk Anonsu', 'Missing Child Announcement'),
      (g) => const T('Radyo: "Mina Demir, 6 yaşında, kilise sığınağından ayrıldı. Gören telsiz kanal 7\'ye bildirsin."', 'Radio: "Mina Demir, age 6, left the church shelter. Anyone who sees her, report on walkie channel 7."'),
      (g) => [
            Opt('A', const T('Telsizden bildir', 'Report on the walkie'), (g) {
              _rescueUp(g); g.sanityAll(5);
              g.say(const T('Defne, Yabancı\'nın kilisesini ve geçen haftaki ışıkları anlattı. Karşı taraf teşekkür etti ve bir frekans verdi.', 'Defne described the stranger\'s church and last week\'s lights. They thanked her and gave a frequency.'));
            }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('B', const T('Dua et', 'Hope for the best'), (g) { g.sanity('selin', -5); g.say(const T('Selin radyonun yanından ayrılmadı.', 'Selin didn\'t leave the radio\'s side.')); }),
          ],
      when: (g) => g.radioOn && (g.s.eventUses['E33'] ?? 0) > 0, maxUses: 1, image: 'e06'),

  Ev('E84', const T('Levyeli Üçlü', 'Three with Crowbars'),
      (g) => const T('Kapağın üstünde ayak sesleri ve metal sürtünmesi. Üç kişi, levyelerle kapağı yokluyor. "Burada biri var, kokusu geliyor."', 'Footsteps above, metal scraping. Three people testing the hatch with crowbars. "Someone\'s down there, I can smell it."'),
      (g) => [
            Opt('A', const T('Tüfekle blöf', 'Bluff with the rifle'), (g) { g.sanity('kemal', -5); g.say(const T('Kemal namluyu aralıktan çıkardı ve sesini kalınlaştırdı. Ayak sesleri koşarak uzaklaştı. Tüfek boştu.', 'Kemal poked the barrel through the gap and deepened his voice. The footsteps ran off. The rifle was empty.')); }, req: (g) => g.s.n('rifle') > 0, hint: const T('Av tüfeği', 'Hunting rifle')),
            Opt('B', const T('Üç konserve "geçiş ücreti" ver', 'Pay a three-can toll'), (g) { g.lose('canned', 3); g.say(const T('Konserveler aralıktan çıktı. Levyeler gitti. Şimdilik.', 'The cans went out through the gap. The crowbars left. For now.')); }, req: (g) => g.s.n('canned') >= 3, hint: const T('3 konserve', '3 cans')),
            Opt('C', const T('Sessiz kal', 'Stay silent'), (g) {
              if (g.s.has('padlock') || g.s.flags['dog'] == true || g.r.chance(0.5)) { g.say(const T('Bir süre uğraştılar, sonra küfrederek gittiler.', 'They tried a while, then left swearing.')); }
              else { g.say(const T('Kapak bir karış açıldı. Bir kol uzandı ve ne bulduysa aldı.', 'The hatch opened a hand\'s width. An arm reached in and took what it found.')); g.loseRandom(3); }
            }),
          ],
      when: (g) => _between(g, 14, 36), maxUses: 1, image: 'e11'),

  Ev('E85', const T('Kemal\'in Ateşi', 'Kemal\'s Fever'),
      (g) => const T('Kemal sabah titreyerek uyandı ama kalkmaya çalıştı: "Bir şeyim yok." Alnından ter damlıyor.', 'Kemal woke up shivering and tried to get up anyway: "I\'m fine." Sweat drips from his forehead.'),
      (g) => [
            Opt('A', const T('İlk yardım çantası', 'First aid kit'), (g) { g.s.take('first_aid_kit'); final k = g.s.chars['kemal']!; if (g.selinCanTreat || g.r.chance(0.7)) { k..level = 0..ailment = null; g.say(const T('İki gün sonra Kemal yine her şeyi tamir etmeye çalışıyordu.', 'Two days later Kemal was trying to fix everything again.')); } else { g.say(const T('İlaç yetmedi. Kemal hâlâ ateşli.', 'Not enough. Kemal is still burning up.')); } }, req: (g) => g.s.n('first_aid_kit') > 0, hint: const T('İlk yardım çantası', 'First aid kit')),
            Opt('B', const T('Ateş düşürücü', 'Fever pills'), (g) { g.s.take('fever_pills'); g.s.chars['kemal']!..level = 1..ailment = null; g.say(const T('Kemal ilacı içti ve "Gereksizdi" dedi. Sonra on iki saat uyudu.', 'Kemal took the pill and said "Unnecessary." Then slept twelve hours.')); }, req: (g) => g.s.n('fever_pills') > 0, hint: const T('Ateş düşürücü', 'Fever pills')),
            Opt('C', const T('Dinlensin', 'Rest it off'), (g) { final k = g.s.chars['kemal']!; final x = g.r.next(); if (x < 0.45) { k..level = 1..ailment = null; g.say(const T('Ateş gece düştü.', 'The fever broke overnight.')); } else if (x < 0.85) { g.say(const T('Ateş inmedi. Selin başında bekledi.', 'The fever held. Selin sat beside him.')); } else { k.level = 3; g.say(const T('Kemal sayıklamaya başladı. Durum ağır.', 'Kemal started mumbling in his sleep. It\'s serious.')); } }),
          ],
      prepare: (g) => g.s.chars['kemal']!..level = 2..ailment = 'sick',
      when: (g) => _p(g, 'kemal') && g.s.chars['kemal']!.level < 2 && g.day >= 9, maxUses: 1, image: 'e29'),

  Ev('E86', const T('Defne Bağırmak İstiyor', 'Defne Needs to Scream'),
      (g) => const T('Defne ranzanın köşesinde dizlerini kucaklamış. "Bağırmazsam patlayacağım. Gerçekten."', 'Defne sits hugging her knees in the corner of the bunk. "If I don\'t scream I\'ll explode. Seriously."'),
      (g) => [
            Opt('A', const T('Yastığa bağırsın', 'Scream into a pillow'), (g) { g.sanity('defne', 15); g.sanityAll(-2, except: 'defne'); g.say(const T('Uzun, boğuk bir çığlık. Sonra Defne güldü. Can da bağırmak istedi.', 'A long, muffled scream. Then Defne laughed. Can wanted a turn.')); }),
            Opt('B', const T('Kapağa çıkıp bir dakika gökyüzüne baksın', 'One minute of sky at the hatch'), (g) { g.sanity('defne', 25); if (g.r.chance(0.1)) { final d = g.s.here('defne'); if (d != null) g.sicken(d); } g.say(const T('Maskeyle, kapağın aralığından, bir dakika. Gökyüzü griydi ama gökyüzüydü.', 'Masked, through the gap, one minute. The sky was grey, but it was sky.')); }, req: (g) => g.working('gas_mask'), hint: const T('Gaz maskesi', 'Gas mask')),
            Opt('C', const T('"Sessiz ol!"', '"Keep it down!"'), (g) { g.sanity('defne', -10); g.say(const T('Defne sustu. Bu sefer gerçekten.', 'Defne went quiet. Properly quiet.')); }),
          ],
      when: (g) => _p(g, 'defne') && g.s.chars['defne']!.sanity < 45, maxUses: 2, cooldown: 8, image: 'e20'),

  Ev('E87', const T('Helikopter', 'Helicopter'),
      (g) => const T('Gök gürültüsüne benzemeyen bir uğultu: helikopter! Alçaktan, ağır ağır geçiyor.', 'A rumble that isn\'t thunder: a helicopter! Low and slow.'),
      (g) => [
            Opt('A', const T('İşaret fişeğini at', 'Fire the flare'), (g) { g.s.take('flare'); _rescueUp(g, 2); g.say(const T('Helikopter tur attı ve bir kutu bıraktı. İçinde not: "Sizi gördük. Konvoy listesine eklendiniz."', 'The helicopter circled and dropped a tin. A note inside: "We see you. You\'re on the convoy list."')); }, req: (g) => g.s.n('flare') > 0, hint: const T('İşaret fişeği', 'Signal flare')),
            Opt('B', const T('Aynayla parlat', 'Flash a mirror'), (g) { if (g.r.chance(0.3)) { _rescueUp(g); g.say(const T('Helikopter bir an durakladı, sonra devam etti. Görmüşler mi? Telsizden bir onay geldi.', 'The helicopter hesitated, then moved on. Did they see? A confirmation came on the radio.')); } else { g.say(const T('Gri havada ayna parlamadı.', 'The mirror didn\'t catch any light in the grey.')); } }),
          ],
      when: (g) => _between(g, 20, 38) && _rescue(g) >= 1, maxUses: 1, image: 'e31'),

  Ev('E88', const T('Sis İnceliyor', 'The Fog Thins'),
      (g) => const T('Kapağın aralığından bakan Kemal ilk kez karşı evin çatısını gördü. Sis inceliyor.', 'Peeking through the gap, Kemal saw the roof across the street for the first time. The fog is thinning.'),
      (g) => [
            Opt('A', const T('Herkes sırayla baksın', 'Everyone takes a look'), (g) { g.sanityAll(10); g.say(const T('Sırayla, maskeyle, on saniye. Can çatıdaki kediyi gördü. Kemal anteni. Selin çamaşırları.', 'One by one, masked, ten seconds each. Can saw a cat on the roof. Kemal, an antenna. Selin, laundry.')); }, req: (g) => g.working('gas_mask'), hint: const T('Gaz maskesi', 'Gas mask')),
            Opt('B', const T('Kapağı yarım saat açık bırak', 'Leave the hatch open half an hour'), (g) { g.sanityAll(15); for (final c in g.s.present) { if (g.r.chance(0.08)) g.sicken(c); } g.say(const T('Temiz hava. Gerçek hava. Can derin derin nefes aldı ve hapşırdı.', 'Fresh air. Real air. Can breathed deep and sneezed.')); }),
            Opt('C', const T('Erken, kapalı kalsın', 'Too early, keep it shut'), (g) { g.sanity('kemal', 3); g.say(const T('Kemal çatıyı aklına kazıdı ve kapağı kapattı.', 'Kemal memorised the roof and shut the hatch.')); }),
          ],
      when: (g) => _between(g, 27, 40), maxUses: 1, image: 'e00'),

  Ev('E89', const T('Sığınağın Doğum Günü', 'The Bunker\'s Birthday'),
      (g) => const T('Can bugünü "Sığınağın doğum günü" ilan etti. 20 gün. Pasta istiyor. Sığınak için.', 'Can declared today "the bunker\'s birthday". Day 20. He wants cake. For the bunker.'),
      (g) => [
            Opt('A', const T('Parti!', 'Party!'), (g) { g.lose('canned', 1); g.sanityAll(8); g.say(const T('Sığınağa bir şarkı söylendi. Havalandırma borusu eşlik etti.', 'They sang to the bunker. The vent pipe joined in.')); }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Sığınaklar doğum günü kutlamaz', 'Bunkers don\'t have birthdays'), (g) { g.sanity('can', -5); g.say(const T('Can sığınağa fısıltıyla "İyi ki doğdun" dedi.', 'Can whispered "Happy birthday" to the wall.')); }),
          ],
      when: (g) => g.day == 20 && _p(g, 'can'), maxUses: 1, cooldown: 0, weight: 100, image: 'e00'),

  Ev('E90', const T('Satranç Turnuvası', 'Chess Tournament'),
      (g) => const T('Kemal bir fikstür çizdi: "Sığınak Satranç Şampiyonası". Ödül: bir gün bulaşık yok. Bulaşık zaten yok.', 'Kemal drew up brackets: "Bunker Chess Championship". Prize: a day off dishes. There are no dishes.'),
      (g) => [
            Opt('A', const T('Turnuva başlasın', 'Let the games begin'), (g) {
              final w = g.r.pick(g.s.present);
              w.addSanity(10); g.sanityAll(5);
              g.say(T('Şampiyon: ${nameOf(w.id).tr}! Havuç dördüncü oldu.', 'Champion: ${nameOf(w.id).en}! Carrot came fourth.'));
            }),
            Opt('B', const T('Herkes kendi oynasın', 'Casual games only'), (g) { g.sanityAll(3); g.say(const T('Sessiz, sakin, hiç kimse kazanmadı.', 'Quiet, calm, nobody won.')); }),
          ],
      when: (g) => g.working('chess_set') && g.s.present.length >= 3 && g.day >= 12, maxUses: 1, image: 'e08'),

  Ev('E91', const T('Tavan Damlıyor', 'The Ceiling Drips'),
      (g) => const T('Ranzanın tam üstünde tavandan su damlıyor. Tıp. Tıp. Tıp. Selin\'in alnına.', 'Water drips from the ceiling right above the bunk. Drip. Drip. Drip. On Selin\'s forehead.'),
      (g) => [
            Opt('A', const T('Bantla', 'Tape it'), (g) { g.lose('duct_tape', 1); g.sanity('selin', 5); g.say(const T('Damla durdu. Selin ilk kez deliksiz uyudu.', 'The drip stopped. Selin slept through for the first time.')); }, req: (g) => g.s.n('duct_tape') > 0, hint: const T('Koli bandı', 'Duct tape')),
            Opt('B', const T('Altına şişe koy', 'Put a bottle under it'), (g) { g.gain('water', 1); g.sanity('selin', -3); g.say(const T('Bir gecede bir şişe doldu. Selin\'in uykusu doldu mu, belli değil.', 'One bottle filled overnight. Whether Selin got any sleep is unclear.')); }),
            Opt('C', const T('Yatakları kaydırın', 'Shuffle the beds'), (g) { g.sanityAll(-2); g.say(const T('Herkes yer değiştirdi. Kimse yerini beğenmedi.', 'Everyone moved. Nobody liked their new spot.')); }),
          ],
      when: (g) => _between(g, 10, 36), maxUses: 1, image: 'e04'),

  Ev('E92', const T('Can Hastaymış Gibi', 'Can Plays Sick'),
      (g) => const T('Can "Çok hastayım" diyerek yattı. Ateşi yok. Gözü kapalıyken bile gülümsüyor.', 'Can lay down: "I\'m very sick." No fever. He\'s smiling even with his eyes shut.'),
      (g) => [
            Opt('A', const T('Oyuna katıl', 'Play along'), (g) { g.sanity('can', 10); g.sanity('selin', -3); g.say(const T('Selin "hasta"ya çorba (su) ve masal getirdi. Can çabucak iyileşti.', 'Selin brought the "patient" soup (water) and a story. Can made a speedy recovery.')); }),
            Opt('B', const T('Blöfünü boz', 'Call his bluff'), (g) { g.sanity('can', -8); g.say(const T('"Ateş yok, Can." Can yorganın altından çıkmadı.', '"No fever, Can." He stayed under the blanket.')); }),
          ],
      when: (g) => _p(g, 'can') && g.s.chars['can']!.level == 0 && g.day >= 7, maxUses: 1, image: 'e05'),

  Ev('E93', const T('Hırkanın İpliği', 'The Cardigan Thread'),
      (g) => const T('Selin\'in uzun bej hırkası bir çiviye takıldı ve sökülmeye başladı. İplik metrelerce uzuyor.', 'Selin\'s long beige cardigan caught on a nail and started to unravel. Metres of yarn.'),
      (g) => [
            Opt('A', const T('Defne örmeyi öğrensin', 'Defne learns to knit'), (g) { g.sanity('defne', 10); g.sanity('selin', 5); g.say(const T('İki kalemle örgü. İlk ürün: Havuç için bir atkı.', 'Knitting with two pencils. First product: a scarf for Carrot.')); }, req: (g) => _p(g, 'defne'), hint: const T('Defne', 'Defne')),
            Opt('B', const T('İpi bağla, geç', 'Knot it and move on'), (g) { g.sanity('selin', -5); g.say(const T('Hırka kısaldı. Selin ona eskisi gibi bakmadı.', 'The cardigan got shorter. Selin never looked at it the same.')); }),
          ],
      when: (g) => _p(g, 'selin') && g.day >= 9, maxUses: 1, image: 'e24'),

  Ev('E94', const T('Havalandırma Şarkısı', 'The Vent Song'),
      (g) => const T('Kemal havalandırma kolunu çevirirken bir şarkı uydurdu. Dört kıta. Hepsi havalandırma hakkında.', 'Cranking the vent, Kemal made up a song. Four verses. All about the vent.'),
      (g) => [
            Opt('A', const T('Herkes katılsın', 'Everyone joins in'), (g) { g.sanityAll(7); g.say(const T('"Çevir kolu, gelsin hava, sen olmasan olmaz baba!" Can bunu bir hafta söyledi.', '"Turn the crank, here comes the air, without you, Dad, we\'d not be there!" Can sang it for a week.')); }),
            Opt('B', const T('Lütfen sus', 'Please stop'), (g) { g.sanity('kemal', -8); g.sanityAll(2, except: 'kemal'); g.say(const T('Kemal mırıldanarak devam etti. Daha sessiz. Ama devam etti.', 'Kemal kept humming. Quieter. But kept going.')); }),
          ],
      when: (g) => _p(g, 'kemal') && g.day >= 5, maxUses: 1, image: 'e04'),

  // ---------------------------------------------------------------- Zincir 8: Hurdacı'nın borcu
  Ev('E95', const T('Yaralı Hurdacı', 'The Injured Junkman'),
      (g) => const T('Çıngıraklar geldi ama araba devrik. Hurdacı kapağın yanına yığılmış, bacağı kanamıyor ama tutmuyor. "Bu sefer satış yok, komşular."', 'The bells came, but the cart is tipped over. The junkman is slumped by the hatch, his leg won\'t hold him. "No sales today, neighbours."'),
      (g) => [
            Opt('A', const T('Selin sarsın', 'Selin patches him up'), (g) { g.lose('first_aid_kit', 1); g.sanity('selin', 10); g.say(const T('Selin aralıktan uzanıp bacağı sardı. Hurdacı ilk kez gülümsemeden teşekkür etti.', 'Selin reached through the gap and bandaged the leg. For the first time the junkman said thanks without a grin.')); g.chain('E96', 4); }, req: (g) => g.s.n('first_aid_kit') > 0, hint: const T('İlk yardım çantası', 'First aid kit')),
            Opt('B', const T('Su ver', 'Give him water'), (g) { g.lose('water', 1); g.sanityAll(3); g.say(const T('Hurdacı suyu içti, arabasını topladı ve topallayarak gitti.', 'He drank, gathered his cart and limped off.')); }, req: (g) => g.s.n('water') > 0, hint: const T('Su', 'Water')),
            Opt('C', const T('Kapağı kapat', 'Close the hatch'), (g) { g.sanity('selin', -10); g.say(const T('Çıngıraklar bir daha hiç gelmedi.', 'The bells never came again.')); g.s.flags['nextTrader'] = 999; }),
          ],
      when: (g) => (g.s.eventUses['E14'] ?? 0) >= 2 && g.day >= 15, maxUses: 1, image: 'e14'),

  Ev('E96', const T('Hurdacının Borcu', 'The Junkman\'s Debt'),
      (g) => const T('Çıngıraklar, her zamankinden neşeli. Hurdacı bastonla geldi ve arabadan bir sandık indirdi. "Borcumu ödemeye geldim. Fazlasıyla."', 'The bells, merrier than ever. The junkman arrived with a cane and lowered a crate. "Here to pay my debt. With interest."'),
      (g) => [
            Opt('A', const T('Teşekkür et', 'Thank him'), (g) { g.gain('batteries', 6); g.gain('canned', 3); g.gain('walkie', 1); g.sanityAll(8); g.say(const T('"Bir de bilgi: konvoy kuzey yolunda." Ve göz kırptı.', '"And a tip: the convoy\'s on the north road." He winked.')); _rescueUp(g); }),
            Opt('B', const T('Yarısını geri ver', 'Give half back'), (g) { g.gain('batteries', 3); g.gain('canned', 1); g.sanityAll(10); g.say(const T('"Siz tuhaf insanlarsınız," dedi Hurdacı. "Sevdim."', '"You\'re strange people," said the junkman. "I like it."')); }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e14'),

  Ev('E97', const T('Nöbet Çizelgesi', 'The Watch Rota'),
      (g) => const T('Son günlerde kapağın etrafında ayak izleri artıyor. Kemal bir nöbet çizelgesi önerdi: geceleri sırayla iki saat.', 'More footprints around the hatch lately. Kemal proposed a rota: two-hour night watches, in turns.'),
      (g) => [
            Opt('A', const T('Nöbet tutulsun', 'Set the watch'), (g) { g.s.flags['watchUntil'] = g.day + 6; g.sanityAll(-3); g.say(const T('Altı gece boyunca biri hep uyanık. Hırsızlar bunu sevmeyecek.', 'For six nights someone\'s always awake. Thieves won\'t like that.')); }),
            Opt('B', const T('Uyku daha önemli', 'Sleep matters more'), (g) { g.sanityAll(2); g.say(const T('Herkes uyudu. Kemal yarım uyudu.', 'Everyone slept. Kemal half-slept.')); }),
          ],
      when: (g) => _between(g, 12, 38) && g.s.present.where((c) => !c.isKid).length >= 2, maxUses: 2, cooldown: 10, image: 'e11'),

  Ev('E98', const T('Telsiz Arkadaşları', 'Walkie Friends'),
      (g) => const T('Defne gece telsizden yabancılarla sohbet ediyor. Gülüyor. Uzun zamandır ilk kez.', 'At night Defne chats with strangers on the walkie. She\'s laughing. First time in ages.'),
      (g) => [
            Opt('A', const T('İzin ver', 'Let her'), (g) { g.sanity('defne', 12); if (g.r.chance(0.2)) { g.pend(g.day + 1, 'break_in'); g.say(const T('Defne bir ara sokağın adını söyledi. Sonra fark etti.', 'At some point Defne mentioned the street name. Then realised.')); } else { g.say(const T('Kimseye adres vermedi. Kural bir.', 'She never gave the address. Rule one.')); } }),
            Opt('B', const T('Yasakla', 'Forbid it'), (g) { g.sanity('defne', -10); g.say(const T('Telsiz Kemal\'in yastığının altına girdi.', 'The walkie went under Kemal\'s pillow.')); }),
          ],
      when: (g) => g.working('walkie') && _p(g, 'defne'), maxUses: 1, image: 'e21'),

  Ev('E99', const T('Kaçış Planı', 'The Escape Plan'),
      (g) => const T('Kemal haritayı yere serdi: "Konvoy günü kuzey yoluna nasıl gideriz?" Herkes eğildi.', 'Kemal spread the map on the floor: "On convoy day, how do we reach the north road?" Everyone leaned in.'),
      (g) => [
            Opt('A', const T('Rotayı çiz', 'Plot the route'), (g) { _rescueUp(g); g.sanityAll(5); g.say(const T('Üç sokak, iki bahçe, bir kestirme. Can kestirmeye "Havuç Yolu" adını verdi.', 'Three streets, two gardens, one shortcut. Can named the shortcut "Carrot Road".')); }),
            Opt('B', const T('Erken, sonra', 'Too early, later'), (g) => g.say(const T('Harita katlandı. Kemal\'in aklında kaldı.', 'The map was folded up. Kemal kept it in his head.'))),
          ],
      when: (g) => g.s.n('map') > 0 && _rescue(g) >= 1 && _rescue(g) < 3 && g.day >= 15, maxUses: 1, image: 'e31'),

  Ev('E100', const T('Kemal\'in Mektubu', 'Kemal\'s Letter'),
      (g) => const T('Kemal gece bir şey yazdı ve zarfa koydu. Üstünde: "Lazım olursa açın." Selin zarfı gördü.', 'At night Kemal wrote something and sealed it. On the envelope: "Open if needed." Selin saw it.'),
      (g) => [
            Opt('A', const T('Şimdi açalım', 'Open it now'), (g) { g.sanityAll(6); g.sanity('kemal', -5); g.say(const T('Mektupta bir liste vardı: alet çantasının nerede durduğu, sigortaların hangisi ne işe yarar, bir de en sonda: "Hepinizi çok seviyorum, bunu ben söyleyemiyorum diye yazdım."', 'A list: where the toolbox goes, which fuse does what, and at the end: "I love you all very much, I wrote it because I can\'t say it."')); }),
            Opt('B', const T('Kapalı kalsın', 'Leave it sealed'), (g) { g.sanity('kemal', 5); g.say(const T('Zarf rafın en üstüne kondu. Kimse ona dokunmadı.', 'The envelope went on the top shelf. Nobody touched it.')); }),
          ],
      when: (g) => _p(g, 'kemal') && _between(g, 22, 40), maxUses: 1, image: 'e29'),
];
