// Olay dalgası 1 (E33–E62): hikâye zincirleri, karakter olayları, döneme göre olaylar, nadir olaylar.
import 'engine.dart';

T _n(String id) => nameOf(id);
bool _p(Game g, String id) => g.s.here(id) != null;
bool _between(Game g, int a, int b) => g.day >= a && g.day <= b;
int _rescue(Game g) => g.s.flags['rescue'] as int;
void _rescueUp(Game g) => g.s.flags['rescue'] = _rescue(g) + 1;

final wave1 = <Ev>[
  // ---------------------------------------------------------------- Zincir 1: Yabancı'nın dönüşü
  Ev('E33', const T('Yabancı Geri Döndü', 'The Stranger Returns'),
      (g) => const T('Aynı yağmurluk, aynı maske. Ama bu sefer kucağında biri var: ateşler içinde küçük bir kız. "Adı Mina. Fenerinizle kiliseyi bulduk. Şimdi… ilaç var mı?"', 'Same raincoat, same mask. But this time he carries someone: a little girl, burning with fever. "Her name is Mina. We found the church with your light. Now… do you have medicine?"'),
      (g) => [
            Opt('A', const T('Ateş düşürücü ver', 'Give fever pills'), (g) {
              g.lose('fever_pills', 1);
              g.sanity('selin', 10);
              g.say(const T('Selin dozu anlattı, adam iki kez tekrar etti. "Borcumu ödeyeceğim."', 'Selin explained the dose; he repeated it twice. "I\'ll repay you."'));
              g.chain('E34', 4, {'helped': true});
            }, req: (g) => g.s.n('fever_pills') > 0, hint: const T('Ateş düşürücü', 'Fever pills')),
            Opt('B', const T('İlk yardım çantasından ver', 'Use the first aid kit'), (g) {
              g.lose('first_aid_kit', 1);
              g.sanity('selin', 10);
              g.say(const T('Sargı, ilaç, iki temiz bez. Adam çantayı kapatırken ellerinin titrediğini gördüler.', 'Bandages, pills, two clean cloths. They saw his hands shaking as he closed the bag.'));
              g.chain('E34', 4, {'helped': true});
            }, req: (g) => g.s.n('first_aid_kit') > 0, hint: const T('İlk yardım çantası', 'First aid kit')),
            Opt('C', const T('Verecek bir şeyimiz yok', 'We have nothing to give'), (g) {
              g.sanityAll(-5); g.sanity('selin', -10);
              g.say(const T('Adam başını salladı. Anlayışla. Bu daha kötüydü.', 'He nodded. Understandingly. That was worse.'));
              g.chain('E34', 4, {'helped': false});
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e01'),

  Ev('E34', const T('Kilisedeki Işık', 'Light at the Church'),
      (g) => g.s.eventData['helped'] == true
          ? const T('Gece, uzaktaki kilisenin çan kulesinde bir ışık yanıp söndü: üç kısa, üç uzun. Sabah kapağın önünde bir paket vardı. Üstünde çocuk eliyle çizilmiş bir güneş.', 'At night a light blinked in the distant church tower: three short, three long. In the morning there was a parcel by the hatch, with a child\'s drawing of a sun on it.')
          : const T('Gece, uzaktaki kilisenin kulesinde bir ışık yanıp söndü. Kimse kime işaret verildiğini bilmiyordu.', 'At night a light blinked in the distant church tower. Nobody knew who it was signalling to.'),
      (g) => [
            Opt('A', const T('Işıkla cevap ver', 'Signal back'), (g) {
              g.s.take('batteries');
              _rescueUp(g);
              g.say(const T('Fener üç kez yandı. Kuleden cevap geldi. Sabaha karşı telsizden bir frekans okundu: konvoyun yolu.', 'The flashlight blinked three times. The tower answered. Before dawn a frequency was read out: the convoy\'s route.'));
              if (g.s.eventData['helped'] == true) { g.gain('water', 3); g.gain('canned', 2); }
            }, req: (g) => g.lightAvailable, hint: const T('Fener ve pil', 'Flashlight and batteries')),
            Opt('B', const T('Sadece izle', 'Just watch'), (g) {
              if (g.s.eventData['helped'] == true) { g.gain('water', 3); g.gain('canned', 2); }
              g.sanityAll(3);
              g.say(const T('Işık bir süre daha yandı, sonra söndü. Can "Bize el sallıyorlar," dedi.', 'The light blinked a while longer, then went out. Can said, "They\'re waving at us."'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e31'),

  // ---------------------------------------------------------------- Zincir 2: Emir'in ailesi
  Ev('E35', const T('Emir\'e Haber', 'News for Emir'),
      (g) => const T('Kapağın aralığından katlanmış bir kâğıt düştü. Emir el yazısını hemen tanıdı: "Babam! Belediye binasındaymış. Beni arıyor."', 'A folded note fell through the gap. Emir recognised the handwriting at once: "My dad! He\'s at the town hall. He\'s looking for me."'),
      (g) => [
            Opt('A', const T('Cevap yaz, yerimizi söyle', 'Write back with our location'), (g) {
              g.s.chars['emir']?.addSanity(20);
              g.say(const T('Emir cevabı üç kez yeniden yazdı. Kemal notu kapağın önüne taşla sabitledi.', 'Emir rewrote the reply three times. Kemal weighted it down with a stone by the hatch.'));
              g.chain('E36', 5);
            }, req: (g) => g.s.n('diary') > 0, hint: const T('Defter ve kalem', 'Diary & pen')),
            Opt('B', const T('Şimdilik bekleyelim', 'Let\'s wait for now'), (g) {
              g.s.chars['emir']?.addSanity(-15);
              g.say(const T('"Ya kötü adamlar okursa?" Kemal\'in sorusunun cevabı yoktu. Emir bütün gece notu elinde tuttu.', '"What if the wrong people read it?" Kemal\'s question had no answer. Emir held the note all night.'));
            }),
          ],
      when: (g) => _p(g, 'emir'), forcedOnly: true, maxUses: 1, image: 'e09'),

  Ev('E36', const T('Emir\'in Babası', 'Emir\'s Father'),
      (g) => const T('Kapakta tanıdık olmayan ama nazik vuruşlar. "Ben Murat Yılmaz. Oğlumu koruduğunuz için…" Sesi çatladı. Emir merdivenin dibinde donup kaldı.', 'Unfamiliar but gentle knocks. "I\'m Murat Yılmaz. For keeping my son safe…" His voice cracked. Emir froze at the foot of the ladder.'),
      (g) => [
            Opt('A', const T('Emir babasıyla gitsin', 'Emir goes with his father'), (g) {
              g.s.chars['emir']?.gone = true;
              g.s.flags['emirLeft'] = true;
              g.sanityAll(10);
              g.sanity('can', -5);
              g.gain('canned', 4); g.gain('first_aid_kit', 3);
              g.say(const T('Emir, Can\'a sarıldı ve kulağına bir şey fısıldadı. Can kimseye söylemedi. Murat bey kapağın önüne bir çanta bıraktı.', 'Emir hugged Can and whispered something. Can never told anyone what. Mr Yılmaz left a bag by the hatch.'));
            }),
            Opt('B', const T('Babası da yanımıza insin', 'His father joins us'), (g) {
              g.s.chars['emir']?.addSanity(30);
              g.gain('water', 4); g.gain('map', 1);
              g.lose('canned', 2);
              g.say(const T('Murat bey bir gece kaldı, yedi, uyumadı, sabah haritaya bir yol çizdi ve "Ben dışarıda daha işe yararım," deyip gitti. Emir bu sefer ağlamadı.', 'Mr Yılmaz stayed one night, ate, didn\'t sleep, drew a route on the map and left: "I\'m more use out there." Emir didn\'t cry this time.'));
            }),
          ],
      when: (g) => _p(g, 'emir'), forcedOnly: true, maxUses: 1, image: 'e09'),

  // ---------------------------------------------------------------- Zincir 3: Dedenin günlüğü
  Ev('E37', const T('Dedenin Haritası', 'Grandpa\'s Map'),
      (g) => const T('Dedenin günlüğünün arka kapağında bir kroki: bahçe kulübesi, bir çarpı, bir de not: "Kötü günler için ikinci zula."', 'On the back cover of Grandpa\'s diary, a sketch: the garden shed, an X, and a note: "Second stash, for bad days."'),
      (g) => [
            Opt('A', const T('Gece maskeyle kulübeye git', 'Go to the shed at night'), (g) {
              final x = g.r.next();
              if (x < 0.5) { g.gain('canned', 3); g.gain('first_aid_kit', 3); g.say(const T('Kulübenin tahtası kalktı: dedenin ikinci zulası.', 'A floorboard came up: Grandpa\'s second stash.')); }
              else if (x < 0.8) { g.gain('ammo_box', 1); g.gain('candles', 3); g.say(const T('Zulada fişek ve mum vardı. Dede ışıksız kalmayı sevmezdi.', 'Ammo and candles. Grandpa never liked the dark.')); }
              else {
                g.say(const T('Kulübede bir şey bulunamadı ama dönüşte merdivenden kayıldı.', 'Nothing in the shed, and a slip on the ladder on the way back.'));
                final c = g.able('kemal') ?? g.able('defne');
                if (c != null) g.sicken(c, ail: 'injured');
              }
              g.s.flags['diaryMap'] = true;
            }, req: (g) => g.working('gas_mask'), hint: const T('Gaz maskesi', 'Gas mask')),
            Opt('B', const T('Günlüğü okumaya devam et', 'Keep reading the diary'), (g) {
              g.sanityAll(5);
              g.s.flags['diaryMap'] = true;
              g.say(const T('Selin günlüğü yüksek sesle okudu. Dede 1974\'te de bu sığınakta üç gece geçirmiş. "Korkmadım," yazmış. Altını çizmiş. İki kez.', 'Selin read the diary aloud. In 1974 Grandpa spent three nights in this bunker. "I wasn\'t scared," he wrote. Underlined. Twice.'));
            }),
          ],
      when: (g) => g.s.n('grandpa_diary') > 0, maxUses: 1, cooldown: 0, weight: 30, image: 'e23'),

  Ev('E38', const T('Duvarın Arkası', 'Behind the Wall'),
      (g) => const T('Günlükteki son sayfa: "Ranzanın arkasındaki duvar tek sıra tuğla." Kemal duvara vurdu. Boş bir ses geldi.', 'The diary\'s last page: "The wall behind the bunk is a single row of bricks." Kemal knocked on it. It sounded hollow.'),
      (g) => [
            Opt('A', const T('Kemal duvarı açsın', 'Kemal opens the wall'), (g) {
              g.gain('water', 4); g.gain('candles', 2);
              g.sanityAll(10);
              g.say(const T('Arkada küçük bir oda: eski bir sandalye, tozlu şişeler ve dedenin 1974\'ten kalma bir satranç problemi. Sığınak bir oda büyüdü.', 'Behind it, a tiny room: an old chair, dusty bottles and a chess puzzle Grandpa left in 1974. The bunker grew by one room.'));
              g.sanity('kemal', 10);
            }, req: (g) => g.able('kemal') != null && g.working('toolbox'), hint: const T('Kemal ve alet çantası', 'Kemal and toolbox')),
            Opt('B', const T('Bazı duvarlar kapalı kalmalı', 'Some walls should stay shut'), (g) {
              g.sanity('can', -5);
              g.say(const T('Can bir hafta boyunca o duvara kulağını dayadı.', 'For a week Can kept his ear pressed to that wall.'));
            }),
          ],
      when: (g) => g.s.flags['diaryMap'] == true, maxUses: 1, cooldown: 0, weight: 25, image: 'e23'),

  // ---------------------------------------------------------------- Zincir 4: Hurdacı'nın sırrı
  Ev('E39', const T('Hurdacının Fısıltısı', 'The Junkman\'s Whisper'),
      (g) => const T('Hurdacı bu sefer satış yapmadı. Sesini alçalttı: "Konvoyun gerçek frekansını biliyorum. Beş konserveye."', 'This time the junkman didn\'t sell anything. He lowered his voice: "I know the convoy\'s real frequency. Five cans."'),
      (g) => [
            Opt('A', const T('Beş konserve ver', 'Pay five cans'), (g) {
              g.lose('canned', 5);
              if (g.r.chance(0.7)) {
                _rescueUp(g);
                g.say(const T('Frekans doğru çıktı. Kemal ilk kez Hurdacı\'ya güvendi. Biraz.', 'The frequency was real. For the first time Kemal trusted the junkman. A little.'));
              } else {
                g.say(const T('Frekansta konvoy yoktu. Bir pizza dükkânının telesekreteri vardı.', 'No convoy on that frequency. Just a pizza place\'s answering machine.'));
                g.sanity('kemal', -10);
              }
            }, req: (g) => g.s.n('canned') >= 5, hint: const T('5 konserve', '5 cans')),
            Opt('B', const T('Pazarlık et: üç konserve', 'Haggle: three cans'), (g) {
              if (g.r.chance(0.4)) { g.lose('canned', 3); _rescueUp(g); g.say(const T('"Siz olmasanız aç kalırdım." Hurdacı frekansı fısıldadı.', '"Without you I\'d starve." He whispered the frequency.')); }
              else { g.say(const T('Hurdacı güldü ve çıngıraklarını sallayarak gitti.', 'The junkman laughed and left, bells jingling.')); }
            }, req: (g) => g.s.n('canned') >= 3, hint: const T('3 konserve', '3 cans')),
            Opt('C', const T('İlgilenmiyoruz', 'Not interested'), (g) => g.say(const T('"Pişman olursunuz," dedi. Belki.', '"You\'ll regret it," he said. Maybe.'))),
          ],
      when: (g) => (g.s.eventUses['E14'] ?? 0) >= 2 && g.day >= 12 && _rescue(g) < 3, maxUses: 1, cooldown: 0, image: 'e14'),

  // ---------------------------------------------------------------- Zincir 5: Defne'nin arkadaşı
  Ev('E40', const T('Zeynep\'in Sesi', 'Zeynep\'s Voice'),
      (g) => const T('Havalandırma borusundan zayıf bir ses: "Defne? Defne Aydın?" Defne yerinden fırladı. Sınıf arkadaşı Zeynep, iki sokak ötede, evde yalnız.', 'A faint voice through the vent pipe: "Defne? Defne Aydın?" Defne shot up. Her classmate Zeynep, two streets away, home alone.'),
      (g) => [
            Opt('A', const T('Defne gidip yardım etsin', 'Defne goes to help'), (g) {
              g.say(const T('"Kilerleri doluymuş ama açacak kimse yokmuş." Defne maskeyi aldı.', '"Their pantry is full but nobody to open it." Defne took the mask.'));
              g.startTrip('defne', 'houses', bonus: 20);
              g.chain('E41', 6, {'helped': true});
            }, req: (g) => g.cannotSend('defne') == null, hint: const T('Defne ve maske', 'Defne and the mask')),
            Opt('B', const T('Borudan konuşun, yerinde kalsın', 'Talk through the pipe, she stays put'), (g) {
              g.sanity('defne', 5);
              g.say(const T('İki kız bir saat boyunca boruya fısıldadı. Kemal bir kez bile "Yeter" demedi.', 'The two girls whispered into the pipe for an hour. Kemal didn\'t say "enough" once.'));
              g.chain('E41', 6, {'helped': false});
            }),
          ],
      when: (g) => _p(g, 'defne') && g.day >= 6, maxUses: 1, image: 'e07'),

  Ev('E41', const T('Zeynep\'in Mektubu', 'Zeynep\'s Letter'),
      (g) => const T('Kapağın önünde, poşete sarılmış bir defter sayfası. Zeynep\'in yuvarlak el yazısı.', 'By the hatch, a notebook page wrapped in plastic. Zeynep\'s round handwriting.'),
      (g) => [
            Opt('A', const T('Defne okusun', 'Defne reads it'), (g) {
              if (g.s.eventData['helped'] == true) {
                _rescueUp(g); g.sanity('defne', 20); g.gain('canned', 3);
                g.say(const T('"Kurtarma ekipleri kuzey yolunu kullanıyormuş. Sana borçluyum. Kilerden bunlar senin." Defne mektubu günlüğüne yapıştırdı.', '"Rescue teams use the north road. I owe you. These from the pantry are yours." Defne glued the letter into her diary.'));
              } else {
                g.sanity('defne', 5);
                g.say(const T('"Annemler döndü. Gidiyoruz. Seni hiç unutmayacağım." Defne mektubu üç kez okudu.', '"My parents came back. We\'re leaving. I\'ll never forget you." Defne read it three times.'));
              }
            }),
            Opt('B', const T('Herkes okusun', 'Read it aloud'), (g) {
              g.sanityAll(5);
              g.sanity('defne', -5);
              if (g.s.eventData['helped'] == true) { _rescueUp(g); g.gain('canned', 3); }
              g.say(const T('Kemal mektubu yüksek sesle okudu. Defne o gün babasıyla konuşmadı.', 'Kemal read it aloud. Defne didn\'t speak to her dad that day.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e07'),

  // ---------------------------------------------------------------- Karakter olayları
  Ev('E42', const T('Kemal\'in Projesi', 'Kemal\'s Project'),
      (g) => const T('Kemal el fenerine uzun uzun baktı. "Bunun içinde bir alıcı devresi yapacak kadar parça var. Belki."', 'Kemal stared at the flashlight for a long time. "There\'s enough in here to build a receiver. Maybe."'),
      (g) => [
            Opt('A', const T('Sök, dene', 'Take it apart, try'), (g) {
              g.lose('flashlight', 1);
              if (g.r.chance(0.5)) {
                g.gain('radio', 1); g.sanity('kemal', 15);
                g.say(const T('Bir hışırtı, sonra bir ses: "…dış hava…" Kemal bir radyo yapmıştı.', 'A hiss, then a voice: "…outside air…" Kemal had built a radio.'));
              } else {
                g.sanity('kemal', -10);
                g.say(const T('Ne radyo oldu ne fener. Masada küçük bir vida yığını kaldı.', 'Neither radio nor flashlight. A small pile of screws remained.'));
              }
            }, req: (g) => g.working('flashlight') && g.working('toolbox'), hint: const T('El feneri ve alet çantası', 'Flashlight and toolbox')),
            Opt('B', const T('Fener fener olarak kalsın', 'A flashlight stays a flashlight'), (g) { g.sanity('kemal', -5); g.say(const T('Kemal feneri yerine koydu. Gözü üstünde kaldı.', 'Kemal put it back. His eyes stayed on it.')); }),
          ],
      when: (g) => _p(g, 'kemal') && !g.radioOn && g.day >= 4, maxUses: 1, image: 'e29'),

  Ev('E43', const T('Selin\'in Nöbeti', 'Selin\'s Watch'),
      (g) => const T('Selin üç gecedir uyumuyor. Herkesin nefesini dinliyor, ateşini ölçüyor, sonra yeniden. Gözlerinin altı mor.', 'Selin hasn\'t slept in three nights. She listens to everyone\'s breathing, checks foreheads, then again. Dark circles under her eyes.'),
      (g) => [
            Opt('A', const T('Zorla uyusun', 'Make her sleep'), (g) {
              g.sanity('selin', 15);
              g.s.flags['careDay'] = g.day;
              g.say(const T('Kemal nöbeti devraldı. Selin on dört saat uyudu. Kemal\'in nöbet defterinde "herkes nefes alıyor" yazıyordu, 40 kez.', 'Kemal took the watch. Selin slept fourteen hours. Kemal\'s log read "everyone breathing", forty times.'));
            }, req: (g) => _p(g, 'kemal') || _p(g, 'defne'), hint: const T('Nöbeti devralacak biri', 'Someone to take over')),
            Opt('B', const T('Bırak, o böyle', 'Let her be'), (g) {
              final s = g.s.here('selin');
              if (s != null && s.level == 0) s.level = 1;
              g.sanity('selin', -5);
              g.say(const T('Selin "İyiyim," dedi. Bunu bir kez daha söylerse kimse inanmayacak.', 'Selin said, "I\'m fine." One more time and nobody will believe it.'));
            }),
          ],
      when: (g) => _p(g, 'selin') && g.s.chars['selin']!.sanity < 65, maxUses: 2, image: 'e24'),

  Ev('E44', const T('Mutfak Makası', 'The Kitchen Scissors'),
      (g) => const T('Defne mutfak makasıyla saçını kesti. Kısa. Çok kısa. Mavi tutam yerde. Kemal ağzını açtı, kapattı, yeniden açtı.', 'Defne cut her hair with the kitchen scissors. Short. Very short. The teal streak lies on the floor. Kemal opened his mouth, closed it, opened it again.'),
      (g) => [
            Opt('A', const T('Gül, iltifat et', 'Laugh it off, compliment her'), (g) { g.sanity('defne', 10); g.sanity('kemal', -3); g.say(const T('"Asker gibi olmuşsun." Defne bunu iltifat saydı.', '"You look like a soldier." Defne took it as a compliment.')); }),
            Opt('B', const T('Azar', 'Scold her'), (g) { g.sanity('defne', -10); g.sanity('kemal', 3); g.say(const T('Defne ranzanın üstüne çıktı ve perdeyi çekti. Perde yoktu. Battaniye vardı.', 'Defne climbed onto the bunk and pulled the curtain. There was no curtain. There was a blanket.')); }),
            Opt('C', const T('Can da kestirmek istesin', 'Can wants one too'), (g) { g.sanity('can', 8); g.sanity('defne', 8); g.sanity('selin', -5); g.say(const T('Akşama iki tane asker vardı. Selin fotoğraf çekemediği için üzüldü.', 'By evening there were two soldiers. Selin was sad she couldn\'t take a photo.')); }, req: (g) => _p(g, 'can'), hint: const T('Can', 'Can')),
          ],
      when: (g) => _p(g, 'defne') && g.day >= 5, maxUses: 1, image: 'e20'),

  Ev('E45', const T('Havuç Konuşuyor', 'Carrot Speaks'),
      (g) => const T('Can sabah ciddi bir yüzle anlattı: "Havuç gece konuştu. Dedi ki duvarın içinde bir şey var."', 'Can reported with a serious face: "Carrot talked last night. He said there\'s something inside the wall."'),
      (g) => [
            Opt('A', const T('Havuç\'a inan', 'Believe Carrot'), (g) { g.sanity('can', 10); g.s.flags['zulaBoost'] = g.day; g.say(const T('Kemal Havuç\'a "Hangi duvar?" diye sordu. Havuç sessiz kaldı. Can işaret etti.', 'Kemal asked Carrot, "Which wall?" Carrot stayed quiet. Can pointed.')); }),
            Opt('B', const T('"Tavşanlar konuşmaz"', '"Rabbits don\'t talk"'), (g) { g.sanity('can', -10); g.say(const T('"Sen öyle san," dedi Can. Havuç da öyle baktı.', '"That\'s what you think," said Can. Carrot looked the same.')); }),
          ],
      when: (g) => _p(g, 'can') && g.s.n('havuc') > 0 && (g.s.flags['zula'] as int) < 5, maxUses: 1, image: 'e18'),

  Ev('E46', const T('Yıldönümü', 'Anniversary'),
      (g) => const T('Defne takvime bakıp bağırdı: "Bugün sizin evlilik yıldönümünüz!" Kemal unuttuğunu saklamaya çalıştı. Beceremedi.', 'Defne checked the calendar and shouted: "It\'s your wedding anniversary!" Kemal tried to hide that he\'d forgotten. Failed.'),
      (g) => [
            Opt('A', const T('Mumlu akşam yemeği', 'Candlelit dinner'), (g) {
              g.lose('candles', 1);
              g.sanity('kemal', 15); g.sanity('selin', 15); g.sanityAll(5, except: 'kemal');
              g.say(const T('Bir mum, bir konserve fasulye, iki çatal. Çocuklar ranzadan "Öp! Öp!" diye bağırdı.', 'One candle, one can of beans, two forks. The kids chanted "Kiss! Kiss!" from the bunk.'));
            }, req: (g) => g.s.n('candles') > 0, hint: const T('Mum', 'Candles')),
            Opt('B', const T('Kemal bir şarkı söylesin', 'Kemal sings'), (g) { g.sanity('selin', 10); g.sanityAll(3); g.say(const T('Kemal\'in sesi kötüydü. Şarkı iyiydi. Selin güldü, sonra ağladı, sonra yine güldü.', 'Kemal\'s voice was bad. The song was good. Selin laughed, cried, laughed again.')); }),
          ],
      when: (g) => _p(g, 'kemal') && _p(g, 'selin') && g.day >= 8, maxUses: 1, image: 'e19'),

  Ev('E47', const T('Hastane Listesi', 'The Hospital List'),
      (g) => const T('Radyoda hastane personelinin listesi okundu. Selin bir ismi duyunca radyonun sesini kıstı. Sonra yeniden açtı.', 'The radio read out a list of hospital staff. Selin turned it down when she heard one name. Then turned it back up.'),
      (g) => [
            Opt('A', const T('Konuşmaya teşvik et', 'Get her to talk'), (g) { g.sanity('selin', 10); g.sanityAll(-3, except: 'selin'); g.say(const T('Selin, Ayşe hemşireyi anlattı: komik, inatçı, kahveyi tuzlu içen biri. Kimse nedenini sormadı.', 'Selin talked about Nurse Ayşe: funny, stubborn, took her coffee salty. Nobody asked why.')); }),
            Opt('B', const T('Radyoyu kapat', 'Switch the radio off'), (g) { g.sanity('selin', -10); g.say(const T('Sessizlik geldi. Selin\'in eli radyonun düğmesinde kaldı.', 'Silence. Selin\'s hand stayed on the knob.')); }),
          ],
      when: (g) => g.radioOn && _p(g, 'selin') && g.day >= 10, maxUses: 1, image: 'e24'),

  Ev('E48', const T('Diş Perisi', 'The Tooth Fairy'),
      (g) => const T('Can\'ın bir dişi daha düştü. Avucunda tutuyor. "Diş perisi sığınağa gelebilir mi? Maskesi var mı?"', 'Another of Can\'s teeth fell out. He holds it in his palm. "Can the tooth fairy come to a bunker? Does she have a mask?"'),
      (g) => [
            Opt('A', const T('Diş perisi gelsin', 'The tooth fairy comes'), (g) {
              final gift = g.s.n('playing_cards') > 0 ? 'playing_cards' : 'canned';
              g.lose(gift, 1);
              g.sanity('can', 15); g.sanity('defne', 5);
              g.say(const T('Sabah yastığın altında bir hediye ve Defne\'nin el yazısıyla bir not vardı: "Maskem var. —D.P."', 'In the morning there was a gift under his pillow and a note in Defne\'s handwriting: "I have a mask. —T.F."'));
            }, req: (g) => g.s.n('playing_cards') > 0 || g.s.n('canned') > 0),
            Opt('B', const T('Gerçeği söyle', 'Tell the truth'), (g) { g.sanity('can', -5); g.sanity('defne', 3); g.say(const T('Can dişi Havuç\'a verdi. "Sen sakla."', 'Can gave the tooth to Carrot. "You keep it."')); }),
          ],
      when: (g) => _p(g, 'can') && g.day >= 6, maxUses: 1, image: 'e27'),

  Ev('E49', const T('Okunan Günlük', 'The Diary, Read Aloud'),
      (g) => const T('Can, Defne\'nin günlüğünü buldu ve yüksek sesle okumaya başladı: "Bugün babam yine ampulle konuştu ve…" Defne ranzadan uçtu.', 'Can found Defne\'s diary and started reading it out loud: "Today Dad talked to the light bulb again and…" Defne flew off the bunk.'),
      (g) => [
            Opt('A', const T('Defne affetsin', 'Defne forgives'), (g) { g.sanity('defne', -5); g.sanity('can', 5); g.say(const T('Defne günlüğü geri aldı ve Can\'a bir sayfa verdi: "Kendi günlüğünü yaz."', 'Defne took it back and gave Can a page: "Write your own diary."')); }),
            Opt('B', const T('Kemal kendi utanç verici notunu okusun', 'Kemal reads his own embarrassing note'), (g) { g.sanity('kemal', -5); g.sanityAll(6, except: 'kemal'); g.say(const T('Kemal 1998\'de Selin\'e yazdığı şiiri ezbere okudu. Herkes güldü, Selin en çok.', 'Kemal recited the poem he wrote Selin in 1998. Everyone laughed, Selin hardest.')); }, req: (g) => _p(g, 'kemal'), hint: const T('Kemal', 'Kemal')),
            Opt('C', const T('Kavga etsinler', 'Let them fight it out'), (g) { g.sanity('defne', -12); g.sanity('can', -10); g.say(const T('Bağırış, gözyaşı, bir de yırtılan sayfa. Akşama kadar kimse konuşmadı.', 'Shouting, tears and a torn page. Nobody spoke till evening.')); }),
          ],
      when: (g) => _p(g, 'can') && _p(g, 'defne') && g.s.n('diary') > 0 && g.day >= 4, maxUses: 1, image: 'e18'),

  // ---------------------------------------------------------------- Erken dönem (2–12)
  Ev('E50', const T('Borudaki Nefes', 'Breathing in the Pipe'),
      (g) => g.vary('E50', const [
            T('Gece havalandırma borusundan bir nefes sesi geliyor. Düzenli. Sakin. Kimse uyuyamıyor.', 'At night, breathing comes through the vent pipe. Steady. Calm. Nobody can sleep.'),
            T('Borudaki nefes geri döndü. Can yorganını başına çekti.', 'The breathing in the pipe is back. Can pulled the blanket over his head.'),
          ]),
      (g) => [
            Opt('A', const T('Kemal baksın', 'Kemal checks'), (g) {
              if (g.r.chance(0.7)) { g.sanityAll(8); g.say(const T('Borunun ağzında bir kirpi. Can ona "Nuri" adını verdi. İki Nuri oldu.', 'A hedgehog in the pipe. Can named it "Nuri". Now there are two Nuris.')); }
              else { g.say(const T('Rüzgârmış. Yine de kimse rahatlamadı.', 'Just the wind. Nobody relaxed anyway.')); }
            }, req: (g) => g.able('kemal') != null, hint: const T('Kemal', 'Kemal')),
            Opt('B', const T('Duymazdan gel', 'Ignore it'), (g) { g.sanityAll(-3); g.say(const T('Sabaha kadar herkes nefesini o sese uydurdu.', 'Till dawn everyone breathed in time with it.')); }),
          ],
      when: (g) => _between(g, 2, 12), maxUses: 2, cooldown: 6, image: 'e04'),

  Ev('E51', const T('Komşunun Hoparlörü', 'The Neighbour\'s Speaker'),
      (g) => const T('Karşı evin penceresinden sabahtan beri yüksek sesle arabesk çalıyor. Bütün sokak duyuyor. Dışarıdaki herkes de.', 'Loud old ballads have been blaring from the house opposite since morning. The whole street can hear. So can everyone out there.'),
      (g) => [
            Opt('A', const T('Borulara vurup susturmayı dene', 'Bang the pipes to quiet them'), (g) {
              if (g.r.chance(0.5)) { g.say(const T('Müzik kesildi. Sonra pencerede bir el sallandı: özür.', 'The music stopped. A hand waved from the window: sorry.')); }
              else { g.sanityAll(-5); g.say(const T('Ses daha da açıldı. Nakarat başa döndü.', 'Louder. The chorus started over.')); }
            }),
            Opt('B', const T('Keyfini çıkar', 'Enjoy it'), (g) {
              g.sanityAll(6);
              if (g.r.chance(0.2)) g.pend(g.day + 1, 'break_in');
              g.say(const T('Kemal ve Selin eski bir düğün şarkısında dans etti. Sığınak küçüktü. Dans da.', 'Kemal and Selin danced to an old wedding song. The bunker was small. So was the dance.'));
            }),
          ],
      when: (g) => _between(g, 3, 14), maxUses: 1, image: 'e28'),

  Ev('E52', const T('Taşınabilir Şarj', 'The Power Bank'),
      (g) => const T('Defne cebinden bir taşınabilir şarj cihazı çıkardı. Yarı dolu. "Telefonumu bir kez açabilirim. Ya da bunu fenere bağlarız."', 'Defne pulled a power bank from her pocket. Half full. "I could turn my phone on once. Or we hook it up to the flashlight."'),
      (g) => [
            Opt('A', const T('Telefonu aç', 'Turn the phone on'), (g) { g.sanity('defne', 15); g.sanityAll(3, except: 'defne'); g.say(const T('Tek çizgi. Bir mesaj: babaanneden. "Hepimiz iyiyiz, siz de iyi olun." Telefon kapandı. Ama mesaj okunmuştu.', 'One bar. One message: from Grandma. "We\'re all fine, you be fine too." The phone died. But the message was read.')); }),
            Opt('B', const T('Fenere ver', 'Give it to the flashlight'), (g) { g.gain('batteries', 3); g.sanity('defne', -5); g.say(const T('Kemal kabloları birleştirdi. Üç gece daha ışık.', 'Kemal spliced the wires. Three more nights of light.')); }, req: (g) => g.s.n('flashlight') > 0, hint: const T('El feneri', 'Flashlight')),
          ],
      when: (g) => _p(g, 'defne') && _between(g, 2, 10), maxUses: 1, image: 'e20'),

  // ---------------------------------------------------------------- Orta dönem (11–25)
  Ev('E53', const T('Gri Yağmur', 'Grey Rain'),
      (g) => const T('Yağmur yağıyor ama damlalar gri. Kapağın kenarından sızan su küllü. Kova bekliyor, herkes tereddütte.', 'It\'s raining, but the drops are grey. The water seeping round the hatch looks ashy. The bucket waits; everyone hesitates.'),
      (g) => [
            Opt('A', const T('Topla ve kaynat', 'Collect and boil'), (g) { if (!g.s.has('lighter')) g.s.take('matches'); g.gain('water', 3); g.say(const T('İki kez kaynatıldı, bir kez süzüldü. İçilebilir. Muhtemelen.', 'Boiled twice, strained once. Drinkable. Probably.')); }, req: (g) => g.working('camp_stove') && (g.working('lighter') || g.s.n('matches') > 0), hint: const T('Kamp ocağı ve ateş', 'Stove and fire')),
            Opt('B', const T('Bezden süz', 'Strain through cloth'), (g) {
              g.gain('water', 3);
              for (final c in (g.s.present..shuffle()).take(2)) {
                if (g.r.chance(0.15)) g.sicken(c);
              }
            }),
            Opt('C', const T('Dokunma', 'Leave it'), (g) => g.say(const T('Gri su kilimin üstünde kurudu ve bir harita bıraktı.', 'The grey water dried on the rug and left a map.'))),
          ],
      when: (g) => _between(g, 11, 28), maxUses: 2, cooldown: 8, image: 'e13'),

  Ev('E54', const T('Aç Köpek', 'The Hungry Dog'),
      (g) => const T('Kapağın önünde zayıf, kara bir köpek. Havlamıyor. Sadece bekliyor. O geceki kazıyan köpek mi? Can öyle olduğuna emin.', 'A thin black dog sits by the hatch. Not barking. Just waiting. The dog from that night? Can is sure of it.'),
      (g) => [
            Opt('A', const T('Bir konserve ver', 'Give it a can'), (g) {
              g.lose('canned', 1);
              g.s.flags['dog'] = true;
              g.sanity('can', 10);
              g.say(const T('Köpek yedi ve kapağın yanına kıvrıldı. Artık gece birisi yaklaşırsa havlıyor. Can ona "Bekçi" adını verdi.', 'The dog ate and curled up by the hatch. Now it barks if anyone comes near at night. Can named it "Guard".'));
            }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Kovala', 'Shoo it'), (g) { g.sanity('can', -8); g.say(const T('Köpek gitti. Ertesi gün yine geldi. Sonra gelmedi.', 'The dog left. Came back next day. Then didn\'t.')); }),
          ],
      when: (g) => _between(g, 8, 28) && g.s.flags['dog'] != true, maxUses: 1, image: 'e15'),

  Ev('E55', const T('Tahliye Listesi', 'The Evacuation List'),
      (g) => const T('Radyo: "Çocuklu aileler telsiz kanal 7\'den kayıt yaptırabilir. Öncelikli tahliye listesi hazırlanıyor."', 'Radio: "Families with children may register on walkie channel 7. A priority evacuation list is being drawn up."'),
      (g) => [
            Opt('A', const T('Telsizle kayıt yaptır', 'Register by walkie'), (g) { _rescueUp(g); g.sanityAll(5); g.say(const T('"Aydın ailesi, dört kişi… artı bir tavşan." Karşı taraf güldü. Kayıt alındı.', '"Aydın family, four people… plus a rabbit." The other end laughed. Registered.')); }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('B', const T('Bir sonraki yayını bekle', 'Wait for the next broadcast'), (g) { g.sanity('kemal', -5); g.say(const T('Bir sonraki yayında aynı anons yoktu.', 'The next broadcast didn\'t repeat it.')); }),
          ],
      when: (g) => g.radioOn && _between(g, 10, 30), maxUses: 1, image: 'e06'),

  Ev('E56', const T('Duvardaki Çatlak', 'The Crack in the Wall'),
      (g) => const T('Köşedeki çatlak büyüdü. İçinden ince, gri bir sis sızıyor. Can parmağını yaklaştırdı; Selin elini yakaladı.', 'The crack in the corner has grown. A thin grey mist seeps through. Can reached for it; Selin caught his hand.'),
      (g) => [
            Opt('A', const T('Koli bandıyla kapat', 'Seal it with tape'), (g) { g.lose('duct_tape', 1); g.say(const T('Üç kat bant. Sis durdu.', 'Three layers of tape. The mist stopped.')); }, req: (g) => g.s.n('duct_tape') > 0, hint: const T('Koli bandı', 'Duct tape')),
            Opt('B', const T('Battaniye tıkıştır', 'Stuff a blanket in'), (g) { g.lose('blanket', 1); g.say(const T('Battaniye gitti, sis de.', 'The blanket\'s gone. So is the mist.')); }, req: (g) => g.s.n('blanket') > 0, hint: const T('Battaniye', 'Blankets')),
            Opt('C', const T('Uzak durun', 'Just keep away'), (g) { g.s.flags['ventBadUntil'] = g.day + 3; g.say(const T('Herkes o köşeden uzak uyudu. Hava ağırlaştı.', 'Everyone slept away from that corner. The air grew heavy.')); }),
          ],
      when: (g) => _between(g, 10, 32), maxUses: 2, cooldown: 9, image: 'e04'),

  // ---------------------------------------------------------------- Geç dönem (26–40)
  Ev('E57', const T('Büyük Sessizlik', 'The Great Silence'),
      (g) => const T('Bugün dışarıdan hiçbir ses gelmedi. Ne dron, ne öksürük, ne rüzgâr. Can fısıldayarak sordu: "Herkes gitti mi?"', 'Not a sound from outside today. No drones, no coughing, no wind. Can whispered: "Has everyone gone?"'),
      (g) => [
            Opt('A', const T('Kemal dede hikâyeleri anlatsın', 'Kemal tells Grandpa stories'), (g) { g.sanityAll(8); g.say(const T('Dede bir keresinde bir keçiyle iddiaya girip kaybetmiş. Detaylar her anlatımda değişti.', 'Grandpa once lost a bet to a goat. The details changed with every telling.')); }),
            Opt('B', const T('Dışarıdaki ilk günü planlayın', 'Plan the first day outside'), (g) { g.sanityAll(5); g.sanity('defne', 10); g.say(const T('Duvara kömürle bir liste: dondurma, deniz, Zeynep, gerçek bir duş. Can "Havuç\'a havuç" ekledi.', 'A charcoal list on the wall: ice cream, the sea, Zeynep, a real shower. Can added "a carrot for Carrot".')); }),
          ],
      when: (g) => _between(g, 24, 40), maxUses: 1, image: 'e00'),

  Ev('E58', const T('Son Konserve', 'The Last Can'),
      (g) => const T('Rafta tek bir konserve kaldı. Herkes ona bakıyor ve kimse bakmıyormuş gibi yapıyor.', 'One can left on the shelf. Everyone is looking at it and pretending not to.'),
      (g) => [
            Opt('A', const T('Çocuklara', 'For the kids'), (g) {
              for (final id in ['can', 'emir', 'defne']) { final c = g.s.here(id); if (c != null) { c.addSanity(5); } }
              g.sanity('kemal', -5); g.sanity('selin', -5);
              g.say(const T('Selin konserveyi açtı ve tabakları doldurdu. Kendi tabağını unutmuş gibi yaptı.', 'Selin opened the can and filled the plates. She pretended to forget her own.'));
            }),
            Opt('B', const T('Kura çekilsin', 'Draw lots'), (g) {
              final ppl = g.s.present;
              final w = g.r.pick(ppl);
              w.addSanity(10);
              g.sanityAll(-3, except: w.id);
              g.say(T('Kibrit çöpleri çekildi. ${_n(w.id).tr} kazandı ve konserveyi yine de paylaştı.', 'Matchsticks were drawn. ${_n(w.id).en} won, and shared it anyway.'));
            }),
            Opt('C', const T('Saklayın, yarına', 'Save it for tomorrow'), (g) { g.sanityAll(-2); g.sanity('kemal', 5); g.say(const T('"Yarın daha aç olacağız," dedi Kemal. Bu bir teselli değildi ama mantıklıydı.', '"We\'ll be hungrier tomorrow," said Kemal. Not comforting, but logical.')); }),
          ],
      when: (g) => _between(g, 18, 40) && g.s.n('canned') == 1, maxUses: 2, cooldown: 6, image: 'e00'),

  Ev('E59', const T('Dışarıdan Kahkaha', 'Laughter Outside'),
      (g) => const T('Kapağın üstünden çocuk kahkahaları. Maskeli çocuklar sokakta top oynuyor olabilir mi? Bu, havanın düzeldiği anlamına mı geliyor?', 'Children laughing above the hatch. Could masked kids be playing ball in the street? Does that mean the air is clearing?'),
      (g) => [
            Opt('A', const T('Defne maskeyle baksın', 'Defne looks with the mask'), (g) {
              g.sanityAll(10);
              if (g.r.chance(0.2)) { final d = g.s.here('defne'); if (d != null) g.sicken(d); }
              g.say(const T('Gerçekten çocuklardı. Maskeli, ama gülüyorlardı. Defne kapağı kapatırken gülümsüyordu.', 'They really were kids. Masked, but laughing. Defne was smiling as she closed the hatch.'));
            }, req: (g) => _p(g, 'defne') && g.working('gas_mask'), hint: const T('Defne ve maske', 'Defne and mask')),
            Opt('B', const T('Dinleyin, yeter', 'Just listen'), (g) { g.sanityAll(5); g.say(const T('Kahkahalar uzaklaşana kadar kimse konuşmadı.', 'Nobody spoke until the laughter faded.')); }),
          ],
      when: (g) => _between(g, 26, 40), maxUses: 1, image: 'e00'),

  Ev('E60', const T('Gece Motorları', 'Engines at Night'),
      (g) => const T('Gece yarısı motor sesleri ve bir megafon: "Yardım dağıtıyoruz! Herkes dışarı!" Ses tanıdık değil. Resmî mi, değil mi?', 'Midnight: engines and a megaphone. "Aid distribution! Everyone out!" The voice isn\'t familiar. Official or not?'),
      (g) => [
            Opt('A', const T('Kemal maskeyle çıksın', 'Kemal goes up with the mask'), (g) {
              if (g.r.chance(0.5)) { g.gain('canned', 4); g.gain('water', 4); g.say(const T('Gerçek bir yardım kamyonu! Kemal kucağı dolu döndü.', 'A real aid truck! Kemal came back with his arms full.')); }
              else { g.say(const T('Yağmacılardı. Kemal kaçarak döndü ama kapak bir süre açık kaldı.', 'Looters. Kemal ran back but the hatch stood open a while.')); g.loseRandom(2); }
            }, req: (g) => g.able('kemal') != null && g.working('gas_mask'), hint: const T('Kemal ve maske', 'Kemal and mask')),
            Opt('B', const T('Saklanın', 'Stay hidden'), (g) { g.sanity('kemal', -3); g.say(const T('Motorlar uzaklaştı. Hiçbir zaman bilemeyecekler.', 'The engines faded. They\'ll never know.')); }),
          ],
      when: (g) => _between(g, 18, 34), maxUses: 1, image: 'e31'),

  // ---------------------------------------------------------------- Nadir olaylar
  Ev('E61', const T('Çorap Gizemi', 'The Sock Mystery'),
      (g) => const T('Bir haftadır çoraplar teker teker kayboluyor. Kemal\'in üç, Selin\'in iki, Can\'ın hepsi. Sığınakta bir çorap hırsızı var.', 'For a week socks have been vanishing one by one. Three of Kemal\'s, two of Selin\'s, all of Can\'s. There\'s a sock thief in the bunker.'),
      (g) => [
            Opt('A', const T('Soruşturma başlat', 'Open an investigation'), (g) { g.sanityAll(10); g.gain('canned', 1); g.say(const T('Ranzanın arkasında bir yuva: bütün çoraplar, Havuç\'un "yatağı" olarak. Bir de unutulmuş bir konserve. Can suçu Havuç\'a attı.', 'Behind the bunk, a nest: every sock, arranged as Carrot\'s "bed". Plus a forgotten can. Can blamed Carrot.')); }),
            Opt('B', const T('Çoraplar gelir geçer', 'Socks come and go'), (g) { g.sanityAll(2); g.say(const T('Kemal çoraplarını ayakkabısında uyumaya başladı.', 'Kemal started sleeping with his socks in his shoes.')); }),
          ],
      when: (g) => g.day >= 7 && _p(g, 'can'), maxUses: 1, weight: 3, image: 'e18'),

  Ev('E62', const T('Posta Güvercini', 'The Carrier Pigeon'),
      (g) => const T('Havalandırma borusunun ağzına bir güvercin kondu. Bacağında küçük bir tüp: "Ahmet amca, 3 numara, hayattayız. Cevap yaz."', 'A pigeon landed on the vent pipe. A tiny tube on its leg: "Uncle Ahmet, number 3, we\'re alive. Write back."'),
      (g) => [
            Opt('A', const T('Cevap yaz', 'Write back'), (g) {
              g.sanityAll(10);
              if (g.r.chance(0.3)) { _rescueUp(g); g.say(const T('İki gün sonra güvercin yine geldi: "Biz Ahmet değiliz ama konvoy kuzeyden geçiyor. İyi şanslar."', 'Two days later the pigeon was back: "We\'re not Ahmet but the convoy takes the north road. Good luck."')); }
              else { g.say(const T('Can mektuba Havuç\'un resmini çizdi. Güvercin havalandı.', 'Can drew Carrot on the reply. The pigeon flew off.')); }
            }, req: (g) => g.s.n('diary') > 0, hint: const T('Defter ve kalem', 'Diary & pen')),
            Opt('B', const T('Uçup gitsin', 'Let it fly'), (g) { g.sanityAll(3); g.say(const T('Güvercin bir tur attı ve gitti. Kimse Ahmet amcayı tanımıyordu.', 'The pigeon circled once and left. Nobody knew any Uncle Ahmet.')); }),
          ],
      when: (g) => g.day >= 5, maxUses: 1, weight: 3, image: 'e00'),
];
