// Sabit hikâye: 20 günün her birinin ana olayı (S01–S20).
// Kurallar:
// - Her gün tam iki seçenek (A/B); videolardaki A/B sonuç klipleriyle birebir eşleşir.
// - Seçenekler hiçbir durumda kilitlenmez: eşya yoksa seçenek bir yedek yola geçer
//   (fener yoksa mum, ilaç yoksa Selin'in doğaçlaması ...). Böylece bölüm videosu her oyunda geçerli kalır.
// - Metinler önceki seçimlere göre küçük farklar içerebilir; video bunları kapsayacak kadar nötr yazılır.
// - Kurtarma bilgisi (flags['rescue']) 20. gün konvoyun aileyi görüp görmeyeceğini belirler (≥ 2).
import 'engine.dart';

/// Gün → hikâye olayı.
const storyDays = <int, String>{
  1: 'S01', 2: 'S02', 3: 'S03', 4: 'S04', 5: 'S05', 6: 'S06', 7: 'S07', 8: 'S08', 9: 'S09', 10: 'S10',
  11: 'S11', 12: 'S12', 13: 'S13', 14: 'S14', 15: 'S15', 16: 'S16', 17: 'S17', 18: 'S18', 19: 'S19', 20: 'S20',
};

/// Konvoy yakınken (bilgi yeterliyse) işaretin görülme ihtimali: fişek, fener, ayna, bağırmak.
const convoyOdds = [0.8, 0.65, 0.4, 0.2];
/// Konvoyun sokağa girmesi için gereken kurtarma bilgisi.
const convoyNeed = 4;
/// Bu oyunda konvoy için gereken bilgi (zor modda bir fazla).
int convoyNeedOf(Game g) => convoyNeed + (g.hard ? 1 : 0);

/// Kapıya hikâyeden bir ziyaretçinin geldiği günler: o akşam takasçı gelmez.
const visitorDays = {1, 3, 5, 8, 12, 13, 15, 16, 17, 20};

/// Hikâyenin kullandığı eski olaylar: akşam yan olayı olarak çıkmazlar.
const storySources = {
  'E00',
  'E01', 'E07', 'E09', 'E05', 'E33', 'E34', 'E63', 'E64', 'E06', 'E16', 'E14', 'E39', 'E20', 'E35', 'E36',
  'E37', 'E38', 'E84', 'E95', 'E96', 'E114', 'E88', 'E119', 'E31', 'E87', 'E109', 'E55', 'E99', 'E115', 'E116',
};

/// Perde (1–4): zorluk eğrisi bunu kullanır.
int actOf(int day) => day <= 5 ? 1 : day <= 10 ? 2 : day <= 15 ? 3 : 4;

T _n(String id) => nameOf(id);
bool _in(Game g, String id) => g.s.here(id) != null;
int rescue(Game g) => g.s.flags['rescue'] as int;
void rescueUp(Game g) => g.s.flags['rescue'] = rescue(g) + 1;

/// Hastaya ilaç: önce ateş düşürücü, sonra ilk yardım çantası. Kullandıysa true.
bool _useMedicine(Game g) {
  if (g.s.n('fever_pills') > 0) {
    g.lose('fever_pills', 1);
    return true;
  }
  if (g.s.n('first_aid_kit') > 0) {
    g.lose('first_aid_kit', 1);
    return true;
  }
  return false;
}

/// Dışarı çıkacak sağlıklı biri (Kemal, Selin, Defne sırasıyla).
Char? _runner(Game g) => ['kemal', 'defne', 'selin'].map((id) => g.able(id)).whereType<Char>().firstOrNull;

/// Maskesiz dışarı çıkan kişi [p] ihtimalle hastalanır.
void _exposure(Game g, Char c, double p) {
  if (!g.s.has('gas_mask') && g.r.chance(p)) {
    g.sicken(c);
    g.say(T('Maske yoktu. Gri sis ${_n(c.id).tr} üzerinde iz bıraktı: akşama ateşi çıktı.', 'No mask. The grey fog left its mark on ${_n(c.id).en}: a fever by evening.'));
  }
}

final storyEvents = <Ev>[
  // ------------------------------------------------------------ Perde 1: Kapak kapanıyor
  Ev('S01', const T('Kapıdaki Yabancı', 'The Stranger at the Hatch'),
      (g) => const T('Üç vuruş. Kapağın aralığında gaz maskeli, yamalı yağmurluklu bir adam. "Lütfen… sadece bir ışık. Karşılığında yemek getiririm. Söz." Elinde boş bir çuvaldan başka bir şey yok.',
          'Three knocks. Through the gap: a man in a gas mask and a patched raincoat. "Please… just a light. I\'ll bring you food for it. I promise." He holds nothing but an empty sack.'),
      (g) => [
            Opt('A', const T('Ona ışık ver', 'Give him a light'), (g) {
              g.s.flags['strangerHelped'] = true;
              if (g.s.n('flashlight') > 0) {
                g.lose('flashlight', 1);
                g.say(const T('Kemal feneri aralıktan uzattı.', 'Kemal passed the flashlight through the gap.'));
              } else if (g.s.n('candles') > 0) {
                g.lose('candles', 1);
                g.say(const T('Fener yoktu. Selin bir mum ve iki kibrit sardı.', 'There was no flashlight. Selin wrapped up a candle and two matches.'));
              } else {
                g.say(const T('Verecek ışık yoktu. Defne kendi kulaklığının küçük lambasını söküp verdi.', 'There was no light to give. Defne pulled the little lamp off her headphones and handed it over.'));
              }
              final x = g.r.next();
              if (x < 0.45) {
                g.say(const T('Adam ışığı göğsüne bastırdı ve sise karıştı.', 'He pressed the light to his chest and vanished into the fog.'));
                g.pend(g.day + 2, 'stranger_gift');
              } else if (x < 0.8) {
                g.say(const T('Adam teşekkür etti ve gitti.', 'He thanked them and left.'));
              } else {
                g.say(const T('Giderken aralıktan bir kâğıt attı: bir radyo frekansı. "Konvoyu dinleyin."', 'On his way out he slipped a note through the gap: a radio frequency. "Listen for the convoy."'));
                rescueUp(g);
              }
            }),
            Opt('B', const T('Verme', 'Keep it'), (g) {
              g.s.flags['keptLight'] = true;
              if (g.r.chance(0.7)) {
                g.say(const T('Adam bir süre bekledi. Sonra sisin içine yürüdü.', 'He waited a while. Then he walked into the fog.'));
              } else {
                g.say(const T('Adam kapağa bir kez daha vurdu. Sert. "Unutmayacağım." Kemal o gece kapağın altında uyudu.', 'He hit the hatch once more. Hard. "I won\'t forget this." Kemal slept under the hatch that night.'));
                g.s.flags['strangerHostile'] = true;
                g.pend(g.day + 1, 'break_in');
              }
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e01'),

  Ev('S02', const T('Dışarısı', 'Outside'),
      (g) => const T('Rüzgârda bir kapı çarpıyor. Defne kulaklığını çıkardı: "Bu Yılmazların kapısı. Açık kalmış. Kilerleri doluydu, gördüm. Üç ev ötede." Kemal kollarını kavuşturdu.',
          'A door bangs in the wind. Defne pulls out her earbuds: "That\'s the Yılmaz house. Their door\'s open. Their pantry was full, I\'ve seen it. Three houses away." Kemal folds his arms.'),
      (g) => [
            Opt('A', const T('İzin ver', 'Let her go'), (g) {
              g.say(const T('Can, Havuç\'u uzattı. Defne gülümsedi: "Sende kalsın. Birinin seni koruması lazım."', 'Jan held out Carrot. Defne smiled: "You keep him. Someone has to guard you."'));
              if (g.cannotSend('defne') == null) {
                g.startTrip('defne', 'houses', bonus: 20);
                g.s.flags['sawFootprints'] = true;
              } else {
                g.sanity('defne', -5);
                g.say(const T('Ama Defne bugün merdiveni çıkacak hâlde değildi.', 'But Defne wasn\'t fit to climb the ladder today.'));
              }
            }),
            Opt('B', const T('Yasakla', 'Forbid it'), (g) {
              g.sanity('defne', -15);
              g.say(const T('Defne bir şey demedi. Bu daha kötüydü. Gece, Yılmaz evinin penceresinde küçük bir ışık yanıp söndü.', 'Defne said nothing. That was worse. That night a small light blinked in the Yılmaz window.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'defne_ladder'),

  Ev('S03', const T('Komşu Çocuğu', 'The Neighbour\'s Boy'),
      (g) => const T('Kapakta küçük, çekingen vuruşlar. "Ben Emir. Yılmazların oğlu. Annemler… dönmedi." On yaşında, elinde iki şişe su ve bir harita.',
          'Small, timid knocks. "I\'m Emir. The Yılmaz boy. My parents… didn\'t come back." He\'s ten, holding two bottles of water and a map.'),
      (g) {
        return [
          Opt('A', const T('İçeri al', 'Let him in'), (g) {
            g.s.chars['emir'] = Char('emir', sanity: 50);
            g.s.flags['emirIn'] = true;
            g.say(const T('Emir merdivenden indi. Can hemen Havuç\'u tanıştırdı.', 'Emir climbed down. Jan introduced Carrot at once.'));
            g.gain('water', 2);
            g.gain('map', 1);
          }),
          Opt('B', const T('Alma', 'Turn him away'), (g) {
            g.sanityAll(-15);
            g.sanity('selin', -10);
            g.say(const T('Kapak kapandı. Emir üç ev ötede tek başına kaldı. Can kimseyle konuşmadı.', 'The hatch closed. Emir stayed alone, three houses down. Jan didn\'t speak to anyone.'));
          }),
        ];
      },
      forcedOnly: true, maxUses: 1, image: 'emir'),

  Ev('S04', const T('Can\'ın Ateşi', 'Jan\'s Fever'),
      (g) => const T('Can sabah kalkmadı. Alnı sıcak, yanakları kırmızı. Havuç\'u bırakmıyor. Selin\'in eli çantaya gitti.',
          'Jan didn\'t get up this morning. Hot forehead, red cheeks. He won\'t let go of Carrot. Selin\'s hand goes to the bag.'),
      (g) => [
            Opt('A', const T('İlaç ver', 'Give him medicine'), (g) {
              final c = _patient(g);
              if (c == null) return;
              if (_useMedicine(g)) {
                c..level = 0..ailment = null;
                g.say(T('Akşama ateş düştü. ${_n(c.id).tr}, Havuç\'a da ilaç verdi.', 'By evening the fever was gone. ${_n(c.id).en} gave Carrot some medicine too.'));
              } else if (g.r.chance(g.selinCanTreat ? 0.6 : 0.4)) {
                c..level = 1..ailment = null;
                g.say(const T('İlaç yoktu. Islak bezler, ılık su ve bütün gece nöbet. Sabaha ateş düştü.', 'No medicine. Wet cloths, warm water and a whole night\'s watch. By morning the fever broke.'));
              } else {
                g.say(const T('İlaç yoktu. Islak bezler ateşi düşürmedi.', 'No medicine. The wet cloths didn\'t bring the fever down.'));
              }
            }),
            Opt('B', const T('Bekle', 'Wait it out'), (g) {
              final c = _patient(g);
              if (c == null) return;
              final x = g.r.next();
              if (x < 0.4) {
                c..level = 1..ailment = null;
                g.say(const T('Gece yarısı ter içinde uyandı ve su istedi. Geçti.', 'At midnight he woke up sweating and asked for water. It passed.'));
              } else if (x < 0.8) {
                g.say(const T('Ateş inmedi, çıkmadı da. Selin bütün gece başında bekledi.', 'The fever neither rose nor fell. Selin sat with him all night.'));
              } else {
                c.level = 3;
                g.say(const T('Ateş yükseldi. Selin yüzünü kimseye göstermedi.', 'The fever climbed. Selin kept her face turned away.'));
              }
            }),
          ],
      prepare: (g) {
        final c = _patient(g);
        if (c != null && c.level < 2) c..level = 2..ailment = 'sick';
      },
      forcedOnly: true, maxUses: 1, image: 'e05'),

  Ev('S05', const T('Yabancı Geri Döndü', 'The Stranger Returns'),
      (g) => g.s.flags['strangerHelped'] == true
          ? const T('Aynı yağmurluk, aynı maske. Kucağında ateşler içinde küçük bir kız. "Adı Mina. Işığınızla kiliseyi bulduk. Şimdi… ilaç var mı?"', 'Same raincoat, same mask. In his arms, a little girl burning with fever. "Her name is Mina. Your light got us to the church. Now… do you have medicine?"')
          : const T('Aynı yağmurluk, aynı maske. Bu sefer ışık istemiyor. Kucağında ateşler içinde küçük bir kız. "Adı Mina. Ne olur. Ateşi için bir şey."', 'Same raincoat, same mask. He isn\'t asking for light this time. In his arms, a little girl burning with fever. "Her name is Mina. Please. Anything for the fever."'),
      (g) {
        void cliff(Game g) => g.say(const T('O gece, cızırtının arasından bilinmeyen bir ses: "Burası Gece Kuşu. Beni duyan var mı?"', 'That night, through the static, an unknown voice: "This is Night Owl. Is anybody out there?"'));
        return [
          Opt('A', const T('Elimizdekini ver', 'Give what we have'), (g) {
            g.sanity('selin', 10);
            g.s.flags['minaHelped'] = true;
            if (g.s.flags['keptLight'] == true) g.chain('H01', 7); // gizli sahne: Mina'nın resmi (Gün 12)
            if (_useMedicine(g)) {
              g.say(const T('Selin dozu anlattı, adam iki kez tekrar etti. "Borcumu ödeyeceğim." Giderken kapağa bir harita çizdi: kuzey yolu.', 'Selin explained the dose; he repeated it twice. "I\'ll repay you." On his way out he scratched a map on the hatch: the north road.'));
              rescueUp(g);
            } else {
              g.lose('canned', 2);
              g.lose('water', 1);
              g.say(const T('İlaç yoktu. İki konserve, bir şişe su ve Selin\'in tarif ettiği soğuk bez. Adam yine de teşekkür etti.', 'No medicine. Two cans, a bottle of water and Selin\'s instructions for cold cloths. He thanked them anyway.'));
              if (g.r.chance(0.5)) {
                rescueUp(g);
                g.say(const T('Giderken fısıldadı: "Konvoy kuzey yolunu kullanacak."', 'Leaving, he whispered: "The convoy will use the north road."'));
              }
            }
            cliff(g);
          }),
          Opt('B', const T('Verecek bir şeyimiz yok', 'We have nothing to give'), (g) {
            g.sanityAll(-5);
            g.sanity('selin', -10);
            g.say(const T('Adam başını salladı. Anlayışla. Bu daha kötüydü.', 'He nodded. Understandingly. That was worse.'));
            cliff(g);
          }),
        ];
      },
      forcedOnly: true, maxUses: 1, image: 'stranger_girl'),

  // ------------------------------------------------------------ Perde 2: Dış dünya
  Ev('S06', const T('Gece Kuşu', 'Night Owl'),
      (g) => g.s.has('radio')
          ? const T('Gece yarısı radyoda o ses: "Burası Gece Kuşu. Konvoyun söylentisini duydum. Yayın bütün gece sürecek."', 'Midnight, that voice on the radio: "This is Night Owl. I\'ve heard about the convoy. I\'ll be on the air all night."')
          : const T('Radyo yok ama ses karşı evin hoparlöründen geliyor: "Burası Gece Kuşu. Konvoyun söylentisini duydum. Yayın bütün gece sürecek."', 'No radio here, but the voice carries from a speaker across the street: "This is Night Owl. I\'ve heard about the convoy. I\'ll be on the air all night."'),
      (g) => [
            Opt('A', const T('Bütün gece dinle', 'Listen all night'), (g) {
              g.s.flags['owlListened'] = true;
              if (g.s.has('radio')) {
                if (g.s.n('batteries') > 0) g.lose('batteries', 1);
              } else {
                g.sanity('kemal', -10);
              }
              rescueUp(g);
              g.say(const T('Sabaha karşı Gece Kuşu bir tarih okudu: "Yirminci gün, karanlık çökünce." Kemal duvara yazdı.', 'Towards dawn Night Owl read out a date: "Day twenty, after dark." Kemal wrote it on the wall.'));
            }),
            Opt('B', const T('Uyuyun, pili saklayın', 'Sleep, save the batteries'), (g) {
              g.sanityAll(5);
              g.say(const T('Herkes uyudu. Gece Kuşu sabaha kadar kimseye konuştu.', 'Everyone slept. Night Owl talked to nobody until morning.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'radio'),

  Ev('S07', const T('Drone Kutusu', 'The Drone Drop'),
      (g) => const T('Gece yarısı bir vızıltı ve bahçede bir pat. Belediyenin yardım kutusu, kapağa on adım uzakta.', 'At midnight, a buzz and a thump in the garden. A council aid box, ten steps from the hatch.'),
      (g) => [
            Opt('A', const T('Çıkıp al', 'Go and get it'), (g) {
              final c = _runner(g);
              if (c == null) {
                g.say(const T('Merdiveni çıkacak hâlde kimse yoktu.', 'Nobody was fit to climb the ladder.'));
                return;
              }
              g.gain('water', 3);
              g.gain('fever_pills', 1);
              g.say(T('${_n(c.id).tr} kutuyu sürükleyerek getirdi. Dönerken sokağın ucunda üç gölge gördü: ellerinde levyeler.', '${_n(c.id).en} dragged the box back. On the way, three shadows at the end of the street: carrying crowbars.'));
              g.s.flags['sawCrowbars'] = true;
              _exposure(g, c, 0.4);
            }),
            Opt('B', const T('Bırak', 'Leave it'), (g) => g.say(const T('Sabah kutu yoktu. Birisi daha cesurdu.', 'By morning the box was gone. Someone else was braver.'))),
          ],
      forcedOnly: true, maxUses: 1, image: 'drone'),

  Ev('S08', const T('Gezgin Hurdacı', 'The Wandering Junkman'),
      (g) => const T('Çıngıraklı bir el arabası. Kapağın aralığından altın dişli bir gülümseme: "İyi günler, komşular! Bugün tek bir malım var: konvoyun güzergâhı. Beş konserveye."',
          'A cart with jingling bells. A gold-toothed grin through the gap: "Good day, neighbours! Just one item today: the convoy\'s route. Five cans."'),
      (g) => [
            Opt('A', const T('Bilgiyi satın al', 'Buy the route'), (g) {
              final pay = g.s.n('canned').clamp(0, 5);
              g.lose('canned', pay);
              if (pay < 5) g.say(T('Elde $pay konserve vardı. Hurdacı iç çekti ama kabul etti.', 'There were only $pay cans. The junkman sighed but took them.'));
              if (g.r.chance(pay >= 5 ? 0.75 : 0.5)) {
                rescueUp(g);
                g.say(const T('"Kuzey yolu, eski fabrikanın önü." Kemal ilk kez Hurdacı\'ya güvendi. Biraz.', '"North road, past the old factory." For the first time Kemal trusted the junkman. A little.'));
              } else {
                g.say(const T('Verdiği yol haritada bile yoktu. Can, Havuç\'a "Bize kazık attı," diye fısıldadı.', 'The road he gave wasn\'t even on the map. Jan whispered to Carrot, "We got swindled."'));
                g.sanity('kemal', -10);
              }
            }),
            Opt('B', const T('Sadece takas', 'Just trade'), (g) {
              if (g.s.n('canned') >= 2) {
                g.lose('canned', 2);
                g.gain('batteries', 3);
                g.gain('fever_pills', 1);
                g.say(const T('İki konserveye bir pil ve bir kutu ateş düşürücü. "Bilgiyi bir dahaki sefere," dedi.', 'Two cans for a battery and a box of fever pills. "The route next time," he said.'));
              } else {
                g.say(const T('"Elinizde bir şey yok ki," dedi ve çıngıraklarını sallayarak gitti.', '"You\'ve got nothing to trade," he said, and left with his bells jingling.'));
              }
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e14'),

  Ev('S09', const T('Defne\'nin Doğum Günü', 'Defne\'s Birthday'),
      (g) => const T('Selin takvime çizik atarken durdu. Bugün Defne on yedi oluyor. Defne bunu kimsenin hatırlamadığını sanıyor.', 'Selin stopped while marking the calendar. Today Defne turns seventeen. Defne thinks nobody remembered.'),
      (g) => [
            Opt('A', const T('Bir pasta uydur', 'Improvise a cake'), (g) {
              if (g.s.n('canned') > 0) g.lose('canned', 1);
              g.sanity('defne', 20);
              g.sanityAll(5, except: 'defne');
              g.say(const T('Konserve şeftali, üstünde tek mum. Defne ağlamadı. Neredeyse.', 'Canned peaches with a single candle. Defne didn\'t cry. Almost.'));
            }),
            Opt('B', const T('Çıkınca kutlarız', 'Celebrate when we\'re out'), (g) {
              g.sanity('defne', -10);
              g.say(const T('"Tabii," dedi Defne. "Çıkınca."', '"Sure," said Defne. "When we\'re out."'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'cake'),

  Ev('S10', const T('Emir\'e Haber', 'News for Emir'),
      (g) => _in(g, 'emir')
          ? const T('Kapağın aralığından katlanmış bir kâğıt düştü. Emir el yazısını hemen tanıdı: "Babam! Belediye binasındaymış. Beni arıyor."', 'A folded note fell through the gap. Emir recognised the handwriting at once: "My dad! He\'s at the town hall. He\'s looking for me."')
          : const T('Kapağın aralığından katlanmış bir kâğıt düştü: "Oğlum Emir\'i gören var mı? Murat Yılmaz, belediye binası." Üç ev ötedeki pencerede Emir hâlâ tek başına.', 'A folded note fell through the gap: "Has anyone seen my son Emir? Murat Yılmaz, town hall." Three houses down, Emir is still alone in the window.'),
      (g) => [
            Opt('A', const T('Cevap yaz, yeri söyle', 'Write back and tell him where'), (g) {
              g.s.flags['fatherComing'] = true;
              g.s.chars['emir']?.addSanity(20);
              g.sanity('can', 10);
              g.say(const T('Emir cevabı üç kez yeniden yazdı. Kemal notu kapağın önüne taşla sabitledi.', 'The reply was rewritten three times. Kemal weighted it down with a stone by the hatch.'));
            }),
            Opt('B', const T('Şimdilik bekleyelim', 'Let\'s wait for now'), (g) {
              g.s.flags['waitedNote'] = true;
              g.s.chars['emir']?.addSanity(-15);
              g.sanityAll(-3);
              g.say(const T('"Ya kötü adamlar okursa?" Kemal\'in sorusunun cevabı yoktu.', '"What if the wrong people read it?" Kemal\'s question had no answer.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'emir'),

  // ------------------------------------------------------------ Perde 3: Çatlaklar
  Ev('S11', const T('Dedenin Günlüğü', 'Grandpa\'s Diary'),
      (g) => const T('Can zulanın en dibinde dedenin 1974 günlüğünü buldu. Arka kapakta bir kroki: bahçe kulübesi, bir çarpı. Son sayfada tek cümle: "Duvarın arkası."',
          'At the very bottom of the stash, Jan found Grandpa\'s 1974 diary. On the back cover, a sketch: the garden shed, an X. On the last page, one line: "Behind the wall."'),
      (g) => [
            Opt('A', const T('Gece kulübeye git', 'Go to the shed tonight'), (g) {
              final c = _runner(g);
              if (c == null) {
                g.say(const T('Gidecek hâlde kimse yoktu. Kroki bekleyecek.', 'Nobody was fit to go. The sketch will have to wait.'));
                return;
              }
              final x = g.r.next();
              if (x < 0.55) {
                g.gain('canned', 3);
                g.gain('first_aid_kit', 3);
                g.say(const T('Kulübenin tahtası kalktı: dedenin ikinci zulası.', 'A floorboard came up: Grandpa\'s second stash.'));
              } else if (x < 0.85) {
                g.gain('candles', 3);
                g.gain('batteries', 3);
                g.say(const T('Zulada mum ve pil vardı. Dede karanlığı sevmezdi.', 'Candles and batteries. Grandpa never liked the dark.'));
              } else {
                g.say(T('Kulübede bir şey yoktu ve ${_n(c.id).tr} dönüşte merdivenden kaydı.', 'Nothing in the shed, and ${_n(c.id).en} slipped on the ladder on the way back.'));
                g.sicken(c, ail: 'injured');
              }
              _exposure(g, c, 0.3);
            }),
            Opt('B', const T('Günlüğü okumaya devam et', 'Keep reading the diary'), (g) {
              g.s.flags['diaryRead'] = true;
              g.sanityAll(6);
              g.say(const T('Selin günlüğü yüksek sesle okudu. Dede 1974\'te de bu sığınakta üç gece geçirmiş. "Korkmadım," yazmış. Altını iki kez çizmiş.', 'Selin read the diary aloud. In 1974 Grandpa spent three nights in this bunker. "I wasn\'t scared," he wrote. Underlined twice.'));
            }),
          ],
      prepare: (g) {
        if (g.s.n('grandpa_diary') == 0) g.s.add('grandpa_diary', 1);
      },
      forcedOnly: true, maxUses: 1, image: 'grandpa'),

  Ev('S12', const T('Levyeli Üçlü', 'Three with Crowbars'),
      (g) => g.s.flags['sawCrowbars'] == true
          ? const T('Bahçede gördükleri üç gölge geri geldi. Kapağın üstünde ayak sesleri ve metal sürtünmesi. "Burada biri var, çorba kokusu geliyor."', 'The three shadows from the garden are back. Footsteps above, metal scraping. "Someone\'s down there. I can smell the soup."')
          : const T('Kapağın üstünde ayak sesleri ve metal sürtünmesi. Üç kişi, levyelerle kapağı yokluyor. "Burada biri var, çorba kokusu geliyor."', 'Footsteps above, metal scraping. Three people testing the hatch with crowbars. "Someone\'s down there. I can smell the soup."'),
      (g) => [
            Opt('A', const T('Blöf yap', 'Bluff'), (g) {
              final odds = g.s.n('rifle') > 0 ? 0.85 : g.s.has('padlock') ? 0.7 : 0.5;
              if (g.r.chance(odds)) {
                g.say(const T('Kemal sesini kalınlaştırdı: "Üçe kadar sayıyorum." İkiye gelmeden ayak sesleri koşarak uzaklaştı.', 'Kemal deepened his voice: "I\'m counting to three." Before two, the footsteps ran off.'));
                g.sanity('kemal', 5);
              } else {
                g.say(const T('Blöf tutmadı. Kapak bir karış açıldı, bir kol uzandı ve ne bulduysa aldı.', 'The bluff failed. The hatch opened a hand\'s width; an arm reached in and took what it found.'));
                g.loseRandom(3);
                g.sanityAll(-5);
              }
            }),
            Opt('B', const T('"Geçiş ücreti" öde', 'Pay the toll'), (g) {
              final pay = g.s.n('canned').clamp(0, 3);
              g.lose('canned', pay);
              if (pay < 3) g.loseRandom(1);
              g.say(const T('Konserveler aralıktan çıktı. Levyeler gitti. Şimdilik.', 'The cans went out through the gap. The crowbars left. For now.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'knock'),

  Ev('S13', const T('Emir\'in Babası', 'Emir\'s Father'),
      (g) => _in(g, 'emir')
          ? const T('Kapakta nazik vuruşlar. "Ben Murat Yılmaz. Oğlumu koruduğunuz için…" Sesi çatladı. Emir merdivenin dibinde donup kaldı.', 'Gentle knocks. "I\'m Murat Yılmaz. For keeping my son safe…" His voice cracked. Emir froze at the foot of the ladder.')
          : const T('Kapakta nazik vuruşlar. "Ben Murat Yılmaz. Emir\'i buldum. Üç ev ötedeymiş." Yanında Emir, Can\'a el sallıyor.', 'Gentle knocks. "I\'m Murat Yılmaz. I found Emir. He was three houses down." Emir is beside him, waving at Jan.'),
      (g) => [
            Opt('A', const T('Uğurla, yollarına gitsinler', 'Let them go on their way'), (g) {
              if (_in(g, 'emir')) {
                g.s.chars['emir']?.gone = true;
                g.s.flags['emirLeft'] = true;
                if (g.s.flags['waitedNote'] == true) g.chain('H04', 4); // gizli sahne: Emir'in kâğıt uçağı (Gün 17)
                g.sanity('can', -5);
              }
              g.sanityAll(8);
              g.gain('canned', 4);
              g.gain('first_aid_kit', 3);
              g.say(const T('Emir, Can\'a sarıldı ve kulağına bir şey fısıldadı. Can kimseye söylemedi. Murat bey kapağın önüne bir çanta bıraktı.', 'Emir hugged Jan and whispered something. Jan never told anyone what. Mr Yılmaz left a bag by the hatch.'));
            }),
            Opt('B', const T('Bir gece kalsınlar', 'Ask them to stay the night'), (g) {
              g.gain('water', 4);
              g.gain('map', 1);
              g.lose('canned', 2);
              g.sanityAll(5);
              g.say(const T('Murat bey bir gece kaldı, yedi, uyumadı. Sabah haritaya bir yol çizdi: "Konvoy buradan geçerse, burada bekleyin."', 'Mr Yılmaz stayed the night, ate, didn\'t sleep. In the morning he drew a route on the map: "If the convoy comes this way, wait here."'));
              if (g.s.flags['fatherComing'] == true) rescueUp(g);
              if (!_in(g, 'emir')) {
                g.s.chars['emir'] = Char('emir', sanity: 60);
                g.s.flags['emirIn'] = true;
                g.say(const T('Emir babasıyla gitmedi. "Konvoya kadar Can\'la kalayım," dedi.', 'Emir didn\'t leave with his dad. "I\'ll stay with Jan till the convoy," he said.'));
              }
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'emir'),

  Ev('S14', const T('Duvarın Arkası', 'Behind the Wall'),
      (g) => const T('Günlüğün son sayfası: "Ranzanın arkasındaki duvar tek sıra tuğla." Kemal duvara vurdu. Boş bir ses geldi.', 'The diary\'s last page: "The wall behind the bunk is a single row of bricks." Kemal knocked on it. It sounded hollow.'),
      (g) => [
            Opt('A', const T('Duvarı aç', 'Open the wall'), (g) {
              g.s.flags['wallOpened'] = true;
              if (g.s.flags['diaryRead'] == true) g.chain('H02', 2); // gizli sahne: dedenin teneke kutusu (Gün 16)
              final tools = g.able('kemal') != null && g.working('toolbox');
              if (!tools && g.r.chance(0.3)) {
                final c = _runner(g);
                if (c != null) g.sicken(c, ail: 'injured');
                g.say(const T('Alet çantası olmadan tuğlalar zor söküldü; biri elini kesti.', 'Without the toolbox the bricks came out hard; someone cut a hand.'));
              }
              g.gain('water', 4);
              g.gain('candles', 2);
              g.gain('flare', 1);
              rescueUp(g);
              g.sanityAll(10);
              g.say(const T('Arkada küçük bir oda: tozlu şişeler, bir işaret fişeği ve dedenin mektubu. "Tahliye olursa kuzey yolunda bekleyin. 1974."', 'Behind it, a tiny room: dusty bottles, a signal flare and a letter from Grandpa. "If there\'s an evacuation, wait on the north road. 1974."'));
            }),
            Opt('B', const T('Kapalı kalsın', 'Leave it shut'), (g) {
              g.sanity('kemal', -5);
              g.sanity('selin', -5);
              g.say(const T('Kemal ile Selin bu konuda ilk kez kavga etti. Can bir hafta o duvara kulağını dayadı.', 'Kemal and Selin had their first real fight about it. For a week Jan kept his ear to that wall.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'grandpa'),

  Ev('S15', const T('Yaralı Hurdacı', 'The Injured Junkman'),
      (g) => const T('Çıngıraklar geldi ama araba devrik. Hurdacı kapağın yanına yığılmış, bacağı onu taşımıyor. "Bu sefer satış yok, komşular."', 'The bells came, but the cart is tipped over. The junkman is slumped by the hatch; his leg won\'t hold him. "No sales today, neighbours."'),
      (g) => [
            Opt('A', const T('Yarasını sar', 'Patch him up'), (g) {
              g.s.flags['junkmanHelped'] = true;
              final medic = _in(g, 'selin') ? 'Selin' : 'Defne';
              if (g.s.n('first_aid_kit') > 0) {
                g.lose('first_aid_kit', 1);
              } else if (g.s.n('blanket') > 0) {
                g.lose('blanket', 1);
              } else {
                g.lose('water', 1);
              }
              g.sanity('selin', 10);
              g.say(T('$medic aralıktan uzanıp bacağı sardı. Hurdacı ilk kez gülümsemeden teşekkür etti.', '$medic reached through the gap and bandaged the leg. For the first time the junkman said thanks without a grin.'));
            }),
            Opt('B', const T('Kapağı kapat', 'Close the hatch'), (g) {
              g.sanity('selin', -10);
              g.sanity('kemal', -5);
              g.say(const T('Çıngıraklar yavaşça uzaklaştı. Kimse yemekte konuşmadı.', 'The bells faded slowly. Nobody spoke at dinner.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e14'),

  // ------------------------------------------------------------ Perde 4: Kurtuluş
  Ev('S16', const T('Üniformalı Adamlar', 'Men in Uniform'),
      (g) => const T('"Polis! Silahlarınızı teslim edin." Kapağın üstünde iki ses. Üniforma var mı, görünmüyor.', '"Police! Hand over your weapons." Two voices above. Whether there are uniforms, nobody can see.'),
      (g) => [
            Opt('A', const T('Kimlik sor', 'Ask for ID'), (g) {
              if (g.s.has('walkie') || g.s.has('radio')) {
                rescueUp(g);
                g.say(const T('Kemal frekansta Gece Kuşu\'na sordu. Cevap anında geldi: "Polis o sokakta değil. Ama konvoy hâlâ yirminci günde." Ayak sesleri uzaklaştı.', 'Kemal asked Night Owl on the air. The answer came at once: "No police on that street. But the convoy\'s still on day twenty." The footsteps left.'));
              } else if (g.r.chance(0.6)) {
                g.say(const T('"Rozet numarası?" Sessizlik. Sonra uzaklaşan ayak sesleri.', '"Badge number?" Silence. Then footsteps walking away.'));
              } else {
                g.say(const T('"Fazla soru soruyorsun," dedi biri. Gece biri kapağı zorladı.', '"You ask too many questions," one said. That night someone forced the hatch.'));
                g.pend(g.day + 1, 'break_in');
              }
            }),
            Opt('B', const T('Cevap verme', 'Don\'t answer'), (g) {
              if (g.s.flags['owlListened'] == true) g.chain('H03', 2); // gizli sahne: Gece Kuşu kapıda (Gün 18)
              if (g.r.chance(0.5)) {
                g.pend(g.day + 1, 'break_in');
                g.say(const T('"Peki," dedi biri. Fazla sakin.', '"Fine," one said. Too calmly.'));
              } else {
                g.say(const T('Bir süre beklediler, sonra gittiler.', 'They waited, then left.'));
              }
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'knock'),

  Ev('S17', const T('Hurdacının Borcu', 'The Junkman\'s Debt'),
      (g) => g.s.flags['junkmanHelped'] == true
          ? const T('Çıngıraklar, her zamankinden neşeli. Hurdacı bastonla geldi ve arabadan bir sandık indirdi. "Borcumu ödemeye geldim. Fazlasıyla."', 'The bells, merrier than ever. The junkman arrived with a cane and lowered a crate. "Here to pay my debt. With interest."')
          : const T('Çıngıraklar ama tanıdık olmayan bir ses: Hurdacı\'nın çırağı Tayfun. "Ustam iyileşiyor. Size bir şey söylememi istedi."', 'Bells, but an unfamiliar voice: the junkman\'s apprentice, Tayfun. "My boss is on the mend. He wanted me to tell you something."'),
      (g) {
        final helped = g.s.flags['junkmanHelped'] == true;
        return [
          Opt('A', const T('Teşekkür et', 'Thank him'), (g) {
            if (helped) {
              g.gain('batteries', 6);
              g.gain('canned', 3);
              g.gain('flare', 1);
              rescueUp(g);
              g.sanityAll(8);
              g.say(const T('Sandıkta pil, konserve ve bir işaret fişeği. "Bir de bilgi: konvoy kuzey yolunda, fabrikanın önünde duracak."', 'Batteries, cans and a signal flare in the crate. "And a tip: the convoy stops on the north road, by the factory."'));
            } else {
              g.lose('canned', 1);
              g.say(const T('Tayfun bir konserve aldı ve fısıldadı: "Kuzey yolu. Işık yakın, görürler." Ustasının mesajı bu kadardı.', 'Tayfun took a can and whispered: "North road. Show a light and they\'ll see you." That was his boss\'s whole message.'));
              if (g.r.chance(0.5)) rescueUp(g);
            }
          }),
          Opt('B', helped ? const T('Yarısını geri ver', 'Give half back') : const T('Kapağı kapat', 'Close the hatch'), (g) {
            if (helped) {
              g.gain('batteries', 3);
              g.gain('flare', 1);
              rescueUp(g);
              g.sanityAll(12);
              g.say(const T('"Sizin de ihtiyacınız var," dedi Selin. Hurdacı ilk kez sustu. Sonra fişeği bıraktı ve konvoyun yerini fısıldadı.', '"You need it too," said Selin. For the first time the junkman was speechless. Then he left the flare and whispered where the convoy stops.'));
            } else {
              g.say(const T('Tayfun omuz silkti ve gitti.', 'Tayfun shrugged and left.'));
            }
          }),
        ];
      },
      forcedOnly: true, maxUses: 1, image: 'e14'),

  Ev('S18', const T('Sis İnceliyor', 'The Fog Thins'),
      (g) => const T('Kapağın aralığından ilk kez mavi bir şey görünüyor. Gökyüzü. Defne merdivenin üst basamağında: "Sadece yarım saat. Lütfen."', 'Through the gap, for the first time, something blue. Sky. Defne is on the top rung: "Just half an hour. Please."'),
      (g) => [
            Opt('A', const T('Kapağı yarım saat aç', 'Open the hatch for half an hour'), (g) {
              g.sanityAll(15);
              g.say(const T('Kimse konuşmadı. Herkes yukarı baktı. Can gökyüzünü Havuç\'a anlattı.', 'Nobody spoke. Everyone looked up. Jan described the sky to Carrot.'));
              final ppl = g.s.present.where((c) => c.level < 2).toList();
              if (ppl.isNotEmpty && g.r.chance(0.3)) {
                final c = g.r.pick(ppl);
                g.sicken(c);
                g.say(T('Gece ${_n(c.id).tr} öksürmeye başladı.', 'That night ${_n(c.id).en} started coughing.'));
              }
            }),
            Opt('B', const T('Kapalı kalsın', 'Keep it shut'), (g) {
              g.sanityAll(-5);
              g.sanity('defne', -10);
              g.say(const T('"İki gün kaldı," dedi Kemal. Defne merdivenden inmedi.', '"Two more days," said Kemal. Defne didn\'t come down from the ladder.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'sky'),

  Ev('S19', const T('Son Gece', 'The Last Night'),
      (g) => const T('Yarın yirminci gün. Kimse uyuyamıyor. Kemal ışığı söndürmedi.', 'Tomorrow is day twenty. Nobody can sleep. Kemal leaves the light on.'),
      (g) => [
            Opt('A', const T('Kalan her şeyle ziyafet', 'Feast on whatever\'s left'), (g) {
              final n = g.s.present.length;
              g.lose('canned', n.clamp(0, g.s.n('canned')));
              g.lose('water', n.clamp(0, g.s.n('water')));
              g.sanityAll(20);
              for (final c in g.s.present) {
                c..hunger = 0..thirst = 0;
              }
              g.say(const T('Son konserveler, son şişeler. Kemal bir şarkı söyledi, Selin güldü, Can Havuç\'la dans etti.', 'The last cans, the last bottles. Kemal sang, Selin laughed, Jan danced with Carrot.'));
            }),
            Opt('B', const T('Çantaları hazırla', 'Pack the bags'), (g) {
              g.s.flags['packed'] = true;
              g.sanityAll(5);
              g.say(const T('Herkes bir çanta. Kemal fener, fişek ve aynayı kapağın dibine dizdi. "Gelirlerse hazırız."', 'A bag each. Kemal lined up the flashlight, the flare and a mirror at the foot of the ladder. "If they come, we\'re ready."'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'last_night'),

  Ev('S20', const T('Konvoy', 'The Convoy'),
      (g) => rescue(g) >= convoyNeedOf(g)
          ? const T('Karanlık çöktü. Uzaktan motor sesleri, kuzey yolundan. Gece Kuşu\'nun söylediği gün. Farlar sokağın başında yavaşladı. Kemal kapağın çarkına uzandı: "Ya şimdi, ya hiç."', 'Dark falls. Engines in the distance, on the north road. The day Night Owl promised. Headlights slow at the end of the street. Kemal reaches for the hatch wheel: "Now or never."')
          : const T('Karanlık çöktü. Çok uzaklardan motor sesleri. Bir konvoy mu? Hangi yolda? Kimse bilmiyor. Kemal kapağın çarkına uzandı.', 'Dark falls. Engines, very far away. A convoy? Which road? Nobody knows. Kemal reaches for the hatch wheel.'),
      (g) => [
            Opt('A', const T('İşaret ver', 'Signal them'), (g) {
              final near = rescue(g) >= convoyNeedOf(g);
              double odds;
              if (g.s.n('flare') > 0) {
                g.lose('flare', 1);
                odds = near ? convoyOdds[0] : 0.35;
                g.say(const T('Kırmızı bir ışık sisi yırttı.', 'A red light tore through the fog.'));
              } else if (g.lightAvailable) {
                g.s.take('batteries');
                odds = near ? convoyOdds[1] : 0.2;
                g.say(const T('Kısa, uzun, kısa. Fener sise üç kez yazdı.', 'Short, long, short. The flashlight wrote three times on the fog.'));
              } else if (g.s.flags['packed'] == true) {
                odds = near ? convoyOdds[2] : 0.1;
                g.say(const T('Fener yoktu. Kemal aynayla son ışığı yakaladı ve yola çevirdi.', 'No flashlight. Kemal caught the last light in the mirror and aimed it at the road.'));
              } else {
                odds = near ? convoyOdds[3] : 0.05;
                g.say(const T('Işık yoktu. Herkes kapaktan bağırdı.', 'No light at all. Everyone shouted from the hatch.'));
              }
              if (g.r.chance(odds)) {
                g.s.ending = g.rescueEnding();
                g.say(const T('Motorlar durdu. Bir far iki kez yanıp söndü.', 'The engines stopped. A headlight blinked twice.'));
              } else {
                g.sanityAll(-10);
                g.say(const T('Motorlar durmadı. Sesler uzaklaştı.', 'The engines didn\'t stop. The sound faded away.'));
              }
            }),
            Opt('B', const T('Saklan', 'Stay hidden'), (g) {
              g.say(const T('Kemal çarkı bıraktı. Motor sesleri uzaklaştı. "Kendi yolumuzu buluruz," dedi Selin.', 'Kemal let go of the wheel. The engines faded. "We\'ll find our own way," said Selin.'));
            }),
          ],
      forcedOnly: true, maxUses: 1, image: 'convoy'),
];

/// Hastalanan çocuk: Can; yoksa Emir; yoksa en genç hayatta kalan.
Char? _patient(Game g) {
  for (final id in ['can', 'emir', 'defne', 'selin', 'kemal']) {
    final c = g.s.here(id);
    if (c != null) return c;
  }
  return null;
}
