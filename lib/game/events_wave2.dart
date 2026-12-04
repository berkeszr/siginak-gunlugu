// Olay dalgası 2 (E63–E81): Gece Kuşu zinciri, Nermin teyze zinciri, Emir/kedi/köpek olayları, sığınak hayatı.
import 'engine.dart';

bool _p(Game g, String id) => g.s.here(id) != null;
bool _between(Game g, int a, int b) => g.day >= a && g.day <= b;
void _rescueUp(Game g) => g.s.flags['rescue'] = (g.s.flags['rescue'] as int) + 1;

final wave2 = <Ev>[
  // ---------------------------------------------------------------- Zincir 6: Gece Kuşu
  Ev('E63', const T('Gece Kuşu', 'The Night Bird'),
      (g) => const T('Gece yarısı radyoda bilinmeyen bir frekans: "İyi geceler sığınaklar, ben Gece Kuşu. İstek parçalarınızı telsizden bekliyorum."', 'Midnight, an unknown frequency: "Good night, bunkers, this is the Night Bird. Send your song requests by walkie."'),
      (g) => [
            Opt('A', const T('Telsizle istek gönder', 'Send a request by walkie'), (g) {
              g.sanityAll(10);
              g.say(const T('Defne bir şarkı istedi. Gece Kuşu çaldı ve "Aydın ailesine, sığınağın en havalı ailesine" dedi.', 'Defne requested a song. The Night Bird played it: "for the Aydıns, the coolest family underground."'));
              g.chain('E64', 5);
            }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('B', const T('Sadece dinle', 'Just listen'), (g) { g.sanityAll(4); g.say(const T('Eski şarkılar, kötü espriler. Kemal espri yerlerinde güldü.', 'Old songs, bad jokes. Kemal laughed at all the jokes.')); }),
          ],
      when: (g) => g.radioOn && g.day >= 6, maxUses: 1, image: 'e06'),

  Ev('E64', const T('Gece Kuşu Susuyor', 'The Night Bird Goes Quiet'),
      (g) => const T('Gece Kuşu\'nun yayını kesik kesik: "Jeneratör… kablo… kimse var mı?" Telsizden yardım istiyor.', 'The Night Bird\'s broadcast keeps cutting out: "Generator… cable… anyone there?" He\'s asking for help on the walkie.'),
      (g) => [
            Opt('A', const T('Kemal telsizden tarif etsin', 'Kemal talks him through it'), (g) {
              _rescueUp(g); g.sanity('kemal', 12);
              g.say(const T('Yirmi dakika, üç yanlış kablo. Sonra yayın geri geldi: "Elektrikçi Kemal\'e teşekkürler! Konvoy kuzeyden geçecek, bunu herkes bilsin."', 'Twenty minutes, three wrong wires. Then the show came back: "Thanks to Kemal the electrician! The convoy takes the north road, everyone."'));
            }, req: (g) => g.able('kemal') != null && g.working('walkie'), hint: const T('Kemal ve telsiz', 'Kemal and walkie')),
            Opt('B', const T('Dinlemeye devam et', 'Keep listening'), (g) { g.sanityAll(-3); g.say(const T('Yayın bir daha gelmedi. Radyoda yalnızca cızırtı kaldı.', 'The show never came back. Only static.')); }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e06'),

  // ---------------------------------------------------------------- Zincir 7: Nermin teyze
  Ev('E76', const T('Nermin Teyze', 'Auntie Nermin'),
      (g) => const T('Yan evin penceresinden Nermin teyze sesleniyor: "Yavrum, tansiyon ilacım bitti. Ateşli de değilim ama başım dönüyor. Bir şeyiniz var mı?"', 'Auntie Nermin calls from next door\'s window: "Dear, my blood pressure pills ran out. I\'m dizzy. Do you have anything?"'),
      (g) => [
            Opt('A', const T('Söz ver, bakalım', 'Promise to look'), (g) {
              g.say(const T('Selin "Birkaç gün içinde," dedi. Nermin teyze pencerede el salladı.', 'Selin said, "In a few days." Auntie Nermin waved from the window.'));
              g.chain('E77', 3);
            }),
            Opt('B', const T('Yapamayız', 'We can\'t'), (g) { g.sanity('selin', -10); g.say(const T('Pencere kapandı. Selin bir süre oraya baktı.', 'The window closed. Selin kept looking at it.')); }),
          ],
      when: (g) => _between(g, 5, 22) && _p(g, 'selin'), maxUses: 1, image: 'e24'),

  Ev('E77', const T('Nermin Teyze\'nin Sepeti', 'Auntie Nermin\'s Basket'),
      (g) => const T('Nermin teyze ipe bağlı bir sepeti pencereden sarkıttı: "İlaç varsa koyun, karşılığı benden."', 'Auntie Nermin lowered a basket on a rope from her window: "If you have pills, put them in. I\'ll pay you back."'),
      (g) => [
            Opt('A', const T('Ateş düşürücü koy', 'Put in fever pills'), (g) {
              g.lose('fever_pills', 1);
              g.gain('canned', 4); g.gain('candles', 2);
              g.sanityAll(8);
              g.say(const T('Sepet geri geldi: konserve, mum ve bir kâğıt: "Allah razı olsun. Torunlarıma sizi anlatacağım."', 'The basket came back: cans, candles and a note: "Bless you. I\'ll tell my grandchildren about you."'));
            }, req: (g) => g.s.n('fever_pills') > 0, hint: const T('Ateş düşürücü', 'Fever pills')),
            Opt('B', const T('Vitamin koy', 'Put in vitamins'), (g) {
              g.lose('vitamins', 1); g.gain('canned', 2); g.sanityAll(5);
              g.say(const T('"Bu da iyidir," dedi. Sepette iki konserve vardı.', '"These help too," she said. Two cans in the basket.'));
            }, req: (g) => g.s.n('vitamins') > 0, hint: const T('Vitamin', 'Vitamins')),
            Opt('C', const T('Elimizde yok', 'We have none'), (g) { g.sanity('selin', -10); g.say(const T('Sepet boş yukarı çekildi.', 'The basket went back up empty.')); }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e24'),

  // ---------------------------------------------------------------- Evcil hayvanlar
  Ev('E65', const T('Pilot\'un Sürprizi', 'Pilot\'s Surprise'),
      (g) => const T('Kedi Pilot sabah ranzanın altında üç yavruyla bekliyordu. Can\'ın çığlığı bütün sığınağı uyandırdı.', 'In the morning, Pilot the cat was waiting under the bunk with three kittens. Can\'s shriek woke the whole bunker.'),
      (g) => [
            Opt('A', const T('Hepsi kalsın', 'They all stay'), (g) { g.sanityAll(8); g.sanity('can', 10); g.lose('canned', 1); g.say(const T('Yavrulara isim kondu: Vida, Somun, Pul. Kemal seçti.', 'The kittens were named Screw, Nut and Washer. Kemal chose.')); }),
            Opt('B', const T('Yavrular Nermin teyzeye', 'Kittens go to Auntie Nermin'), (g) { g.sanityAll(4); g.sanity('can', -5); g.say(const T('Sepetle yukarı çıktılar. Can sepete el salladı.', 'Up they went in the basket. Can waved at it.')); }),
          ],
      when: (g) => g.s.flags['cat'] == true && g.day >= 10, maxUses: 1, image: 'e15'),

  Ev('E66', const T('Pilot Nerede?', 'Where\'s Pilot?'),
      (g) => const T('Pilot iki gündür yok. Can her saat havalandırma borusuna "Pisi pisi" diye fısıldıyor.', 'Pilot\'s been gone two days. Every hour Can whispers "Here, kitty" into the vent pipe.'),
      (g) => [
            Opt('A', const T('Konserve kokusuyla çağır', 'Lure her with an open can'), (g) {
              g.lose('canned', 1);
              if (g.r.chance(0.7)) { g.sanity('can', 15); g.say(const T('On dakika sonra borudan bir miyav. Pilot ağzında bir fareyle döndü. Hediye.', 'Ten minutes later, a meow from the pipe. Pilot returned with a mouse. A gift.')); }
              else { g.s.flags['cat'] = false; g.sanity('can', -15); g.say(const T('Pilot gelmedi. Can konserveyi borunun ağzında bıraktı, her ihtimale karşı.', 'Pilot didn\'t come. Can left the can by the pipe, just in case.')); }
            }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Kediler döner', 'Cats come back'), (g) {
              if (g.r.chance(0.5)) { g.say(const T('Ertesi sabah Pilot yerindeydi, hiçbir şey olmamış gibi.', 'Next morning Pilot was back, as if nothing happened.')); }
              else { g.s.flags['cat'] = false; g.sanity('can', -15); g.say(const T('Dönmedi. Can, Havuç\'a "O özgür artık," dedi.', 'She didn\'t. Can told Carrot, "She\'s free now."')); }
            }),
          ],
      when: (g) => g.s.flags['cat'] == true && g.day >= 14 && _p(g, 'can'), maxUses: 1, image: 'e15'),

  Ev('E70', const T('Bekçi Havlıyor', 'Guard Is Barking'),
      (g) => const T('Gece yarısı Bekçi deli gibi havlıyor ve kapağın yanındaki toprağı eşeliyor.', 'At midnight Guard barks like mad and digs at the soil by the hatch.'),
      (g) => [
            Opt('A', const T('Kemal baksın', 'Kemal checks'), (g) {
              if (g.r.chance(0.5)) { g.gain('canned', 2); g.say(const T('Bekçi gömülü bir çanta çıkarmıştı. İçinde konserve. Kimin olduğunu kimse sormadı.', 'Guard had dug up a buried bag. Cans inside. Nobody asked whose.')); }
              else { g.say(const T('Bir hırsız kaçıyordu. Bekçi\'nin havlaması onu bahçe duvarından aşırdı.', 'A thief, running. Guard\'s barking chased him over the garden wall.')); }
              g.sanity('kemal', 5);
            }, req: (g) => g.able('kemal') != null, hint: const T('Kemal', 'Kemal')),
            Opt('B', const T('Bekçi\'ye güven', 'Trust Guard'), (g) { g.sanityAll(3); g.say(const T('Havlama kesildi. Bekçi kapağın üstüne kıvrılıp uyudu.', 'The barking stopped. Guard curled up on the hatch and slept.')); }),
          ],
      when: (g) => g.s.flags['dog'] == true, maxUses: 2, cooldown: 7, image: 'e11'),

  // ---------------------------------------------------------------- Emir olayları
  Ev('E67', const T('Emir\'in Kâbusu', 'Emir\'s Nightmare'),
      (g) => const T('Emir uykusunda annesini çağırdı. Uyandığında kimseye bakamadı.', 'Emir called for his mother in his sleep. When he woke he couldn\'t look at anyone.'),
      (g) => [
            Opt('A', const T('Can, Havuç\'u bir geceliğine versin', 'Can lends Carrot for a night'), (g) { g.s.chars['emir']?.addSanity(20); g.sanity('can', -5); g.say(const T('"Sadece bu gece," dedi Can. Ve bütün gece Emir\'in ranzasının ucunda oturdu.', '"Only tonight," said Can. Then sat at the end of Emir\'s bunk all night.')); }, req: (g) => _p(g, 'can') && g.s.n('havuc') > 0, hint: const T('Can ve Havuç', 'Can and Carrot')),
            Opt('B', const T('Selin ninni söylesin', 'Selin sings a lullaby'), (g) { g.s.chars['emir']?.addSanity(10); g.sanity('selin', -3); g.say(const T('Selin\'in bildiği tek ninni, Defne\'ye söylediği ninniydi. Defne de dinledi.', 'The only lullaby Selin knew was the one she sang to Defne. Defne listened too.')); }, req: (g) => _p(g, 'selin'), hint: const T('Selin', 'Selin')),
            Opt('C', const T('Kendi geçer', 'It\'ll pass'), (g) { g.s.chars['emir']?.addSanity(-10); g.say(const T('Emir sabaha kadar tavana baktı.', 'Emir stared at the ceiling till morning.')); }),
          ],
      when: (g) => _p(g, 'emir'), maxUses: 1, image: 'e27'),

  Ev('E68', const T('Gizli Kulüp', 'The Secret Club'),
      (g) => const T('Can ve Emir ranzanın altında bir "kulüp" kurdu. Kural 1: Büyükler giremez. Kural 2: Havuç başkan.', 'Can and Emir founded a "club" under the bunk. Rule 1: no grown-ups. Rule 2: Carrot is president.'),
      (g) => [
            Opt('A', const T('Kulübü tanı', 'Recognise the club'), (g) { g.sanity('can', 10); g.s.chars['emir']?.addSanity(10); g.sanityAll(3); g.say(const T('Kemal resmî bir başvuru yazdı. Reddedildi.', 'Kemal filed an official application. Rejected.')); }),
            Opt('B', const T('Ranza altı yasak', 'Under-bunk is off limits'), (g) { g.sanity('can', -10); g.s.chars['emir']?.addSanity(-10); g.say(const T('Kulüp yeraltına indi. Daha da yeraltına.', 'The club went underground. Further underground.')); }),
          ],
      when: (g) => _p(g, 'emir') && _p(g, 'can'), maxUses: 1, image: 'e18'),

  Ev('E69', const T('Yatağın Altındaki Konserve', 'The Can Under the Mattress'),
      (g) => const T('Selin yatakları düzeltirken Emir\'in yatağının altında bir konserve buldu. Emir kıpkırmızı oldu.', 'Making the beds, Selin found a can under Emir\'s mattress. Emir turned bright red.'),
      (g) => [
            Opt('A', const T('Anla ve affet', 'Understand and forgive'), (g) { g.gain('canned', 1); g.s.chars['emir']?.addSanity(5); g.sanity('selin', 3); g.say(const T('"Bir daha aç kalırsam diye…" Selin onu kucakladı. Konserve rafa döndü.', '"In case I\'m hungry again…" Selin hugged him. The can went back on the shelf.')); }),
            Opt('B', const T('Ceza ver', 'Punish him'), (g) { g.gain('canned', 1); g.s.chars['emir']?.addSanity(-15); g.sanity('selin', -5); g.sanity('kemal', 3); g.say(const T('Emir bir gün bulaşık nöbeti tuttu. Bulaşık yoktu. Yine de tuttu.', 'Emir got a day of dish duty. There were no dishes. He did it anyway.')); }),
          ],
      when: (g) => _p(g, 'emir') && g.day >= 10, maxUses: 1, image: 'e09'),

  // ---------------------------------------------------------------- Sığınak hayatı
  Ev('E71', const T('Defne\'nin Kaseti', 'Defne\'s Tape Player'),
      (g) => const T('Defne dışarıdan gizlice bir kaset çalar getirmiş. İçinde tek kaset: annesinin lise yıllarından bir derleme.', 'Defne smuggled a tape player back from outside. One tape inside: a mix from her mum\'s high school days.'),
      (g) => [
            Opt('A', const T('Kalsın, dinlensin', 'Keep it, play it'), (g) { g.sanity('defne', 10); g.sanity('selin', 12); g.sanityAll(3); g.say(const T('Selin bütün şarkıların sözlerini biliyordu. Kimse bunu beklemiyordu.', 'Selin knew every lyric. Nobody expected that.')); }),
            Opt('B', const T('Pilini fenere al', 'Take its batteries for the flashlight'), (g) { g.gain('batteries', 3); g.sanity('defne', -10); g.say(const T('Kaset çalar sustu. Fener üç gece daha yanacak.', 'The player went silent. The flashlight gets three more nights.')); }),
          ],
      when: (g) => _p(g, 'defne') && g.day >= 8, maxUses: 1, image: 'e28'),

  Ev('E72', const T('Kemal\'in Yağmur Toplayıcısı', 'Kemal\'s Rain Catcher'),
      (g) => const T('Kemal bir kâğıda çizim yaptı: havalandırma borusuna bantlanmış bir huni, kovaya inen bir hortum. "Yağmur yağınca kendiliğinden dolar."', 'Kemal sketched it out: a funnel taped to the vent pipe, a hose down to the bucket. "Fills itself when it rains."'),
      (g) => [
            Opt('A', const T('Yap', 'Build it'), (g) { g.lose('duct_tape', 1); g.s.flags['collector'] = true; g.gain('water', 1); g.sanity('kemal', 10); g.say(const T('İlk test: bir şişe. Kemal şişeyi kupa gibi kaldırdı. Bundan sonra her yağmur daha çok su getirecek.', 'First test: one bottle. Kemal raised it like a trophy. Every rain will bring more water now.')); }, req: (g) => g.s.n('duct_tape') > 0 && g.s.n('bucket') > 0, hint: const T('Koli bandı ve kova', 'Duct tape and bucket')),
            Opt('B', const T('Bant başka işe lazım', 'We need the tape elsewhere'), (g) { g.sanity('kemal', -5); g.say(const T('Çizim duvara asıldı. "Bir gün," dedi Kemal.', 'The sketch went on the wall. "Some day," said Kemal.')); }),
          ],
      when: (g) => _p(g, 'kemal') && g.s.flags['collector'] != true && g.day >= 6, maxUses: 1, image: 'e13'),

  Ev('E73', const T('İlk Yardım Dersi', 'First Aid Lesson'),
      (g) => const T('Selin, Defne\'ye ilk yardım öğretmeyi teklif etti. "Ben bir gün yanınızda olmazsam diye." Bu cümle havada asılı kaldı.', 'Selin offered to teach Defne first aid. "In case one day I\'m not with you." The sentence hung in the air.'),
      (g) => [
            Opt('A', const T('Ders başlasın', 'Start the lesson'), (g) { g.s.flags['defneMedic'] = true; g.sanity('defne', 5); g.sanity('selin', 5); g.say(const T('Defne bandajı Kemal\'in kafasına sardı. Gereksizdi ama kusursuzdu. Artık Selin yokken Defne bakım yapabilir.', 'Defne bandaged Kemal\'s head. Unnecessary, but perfect. Now Defne can give care when Selin can\'t.')); }),
            Opt('B', const T('Böyle konuşma', 'Don\'t talk like that'), (g) { g.sanity('selin', -3); g.say(const T('Selin gülümsedi ve konuyu değiştirdi.', 'Selin smiled and changed the subject.')); }),
          ],
      when: (g) => _p(g, 'selin') && _p(g, 'defne') && g.day >= 8, maxUses: 1, image: 'e24'),

  Ev('E74', const T('Duvar Resimleri', 'Wall Paintings'),
      (g) => const T('Can kömürle bütün duvarı çizdi: ev, deniz, kocaman bir güneş ve beş çöp adam. Biri tavşan kulaklı.', 'Can covered a whole wall in charcoal: a house, the sea, a huge sun and five stick figures. One has rabbit ears.'),
      (g) => [
            Opt('A', const T('Sergi açalım', 'Hold an exhibition'), (g) { g.sanityAll(5); g.sanity('can', 10); g.say(const T('Kemal bilet sattı (bedava). Defne eleştirmenlik yaptı. Can her soruya "Bu soyut" dedi.', 'Kemal sold tickets (free). Defne played critic. Can answered every question: "It\'s abstract."')); }),
            Opt('B', const T('Temizle', 'Clean it off'), (g) { g.sanity('can', -10); g.sanity('selin', 3); g.say(const T('Duvar temizlendi. Güneş biraz kaldı.', 'The wall was scrubbed. A bit of the sun stayed.')); }),
          ],
      when: (g) => _p(g, 'can') && g.day >= 5, maxUses: 1, image: 'e27'),

  Ev('E75', const T('Kayıp Anahtar', 'The Lost Key'),
      (g) => const T('Asma kilidin anahtarı kayıp. Kapak kilitli kaldı; içeriden de dışarıdan da açılmıyor.', 'The padlock key is gone. The hatch is locked, from both sides.'),
      (g) => [
            Opt('A', const T('Kemal kilidi açsın', 'Kemal picks the lock'), (g) { g.sanity('kemal', 10); g.say(const T('İki tel, bir firkete, yarım saat. "Elektrikçiler kilitçidir de," dedi Kemal. Değildir.', 'Two wires, a hairpin, half an hour. "Electricians are locksmiths too," said Kemal. They aren\'t.')); }, req: (g) => g.able('kemal') != null && g.working('toolbox'), hint: const T('Kemal ve alet çantası', 'Kemal and toolbox')),
            Opt('B', const T('Kilidi kır', 'Break the lock'), (g) { g.lose('padlock', 1); g.say(const T('Balta iki kez indi. Kilit gitti, kapak serbest.', 'Two blows. The lock\'s gone, the hatch is free.')); }),
          ],
      when: (g) => g.s.n('padlock') > 0 && g.day >= 6, maxUses: 1, image: 'e01'),

  Ev('E78', const T('Hurdacının Çırağı', 'The Junkman\'s Apprentice'),
      (g) => const T('Çıngıraklı arabayı bu sefer bir çocuk itiyor. "Usta hasta. Bugün ben bakıyorum. Tek fırsat: iki konserveye bir pil."', 'This time a kid pushes the jingling cart. "The boss is sick. I\'m in charge today. One deal: a battery for two cans."'),
      (g) => [
            Opt('A', const T('Takas', 'Trade'), (g) { g.lose('canned', 2); g.gain('batteries', 3); g.say(const T('Çocuk konserveleri sayıp kontrol etti. Ustasından iyi öğrenmiş.', 'The kid counted the cans twice. Learned from the best.')); }, req: (g) => g.s.n('canned') >= 2, hint: const T('2 konserve', '2 cans')),
            Opt('B', const T('Ustasına bir konserve gönder', 'Send a can to his boss'), (g) { g.lose('canned', 1); g.sanityAll(5); g.say(const T('"Ustam bunu unutmaz," dedi çocuk. Gerçekten de unutmayacak.', '"The boss won\'t forget this," said the kid. He won\'t.')); }, req: (g) => g.s.n('canned') >= 1, hint: const T('Konserve', 'Canned food')),
            Opt('C', const T('Geri gönder', 'Send him off'), (g) => g.say(const T('Çıngıraklar uzaklaştı, her zamankinden yavaş.', 'The bells faded, slower than usual.'))),
          ],
      when: (g) => (g.s.eventUses['E14'] ?? 0) >= 1 && g.day >= 10, maxUses: 1, image: 'e14'),

  Ev('E79', const T('Kemal\'in Gözlüğü', 'Kemal\'s Glasses'),
      (g) => const T('Kemal\'in gözlüğü ranzadan düştü ve ortadan ikiye ayrıldı. Kemal etrafa bulanık bakıyor.', 'Kemal\'s glasses fell off the bunk and snapped in half. Kemal squints at a blurry world.'),
      (g) => [
            Opt('A', const T('Bantla', 'Tape them'), (g) { g.lose('duct_tape', 1); g.sanity('kemal', 3); g.say(const T('Ortada kocaman gri bir bant. Kemal şimdi bir mucit gibi görünüyor. Kendisi de öyle düşünüyor.', 'A big grey tape lump in the middle. Kemal looks like an inventor now. He thinks so too.')); }, req: (g) => g.s.n('duct_tape') > 0, hint: const T('Koli bandı', 'Duct tape')),
            Opt('B', const T('Can dedektif gözlüğü yapsın', 'Can turns them into detective specs'), (g) { g.sanity('can', 10); g.sanity('kemal', -8); g.say(const T('Can tek camla her şeyi inceledi. Kemal iki hafta boyunca konserve etiketlerini Defne\'ye okuttu.', 'Can inspected everything through one lens. Kemal had Defne read him can labels for two weeks.')); }, req: (g) => _p(g, 'can'), hint: const T('Can', 'Can')),
            Opt('C', const T('Böyle idare etsin', 'He\'ll manage'), (g) { g.sanity('kemal', -10); g.say(const T('Kemal Selin\'e "Defne" dedi. İki kez.', 'Kemal called Selin "Defne". Twice.')); }),
          ],
      when: (g) => _p(g, 'kemal') && g.day >= 7, maxUses: 1, image: 'e29'),

  Ev('E80', const T('Bayram Sabahı', 'Holiday Morning'),
      (g) => const T('Radyo "Bayramınız mübarek olsun" dedi. Sığınakta bayram. Kimsenin elini öpecek bir büyüğü yok; Can, Kemal\'in elini öptü.', 'The radio wished everyone a happy holiday. A holiday in the bunker. No elders to visit; Can kissed Kemal\'s hand anyway.'),
      (g) => [
            Opt('A', const T('Bayram sofrası', 'Holiday table'), (g) { g.lose('canned', 1); g.sanityAll(10); g.say(const T('Bir konserve, dört çatal, bir de Selin\'in "Bayram şekeri" dediği iki kesme şeker.', 'One can, four forks, and two sugar cubes Selin called "holiday sweets".')); }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Telefon yerine telsizle bayramlaş', 'Holiday greetings by walkie'), (g) { g.sanityAll(8); g.say(const T('Telsizde on iki aile birbirine bayram diledi. Hiçbiri birbirini tanımıyordu.', 'Twelve families wished each other happy holidays on the walkie. None of them knew each other.')); }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('C', const T('Sıradan bir gün', 'Just another day'), (g) { g.sanityAll(-3); g.say(const T('Bayram, radyonun içinde kaldı.', 'The holiday stayed inside the radio.')); }),
          ],
      when: (g) => g.radioOn && _between(g, 14, 26), maxUses: 1, image: 'e06'),

  Ev('E81', const T('Su Baskını', 'Flood'),
      (g) => const T('Sağanaktan sonra sığınağın zemininde iki parmak su birikti. Kilim yüzüyor. Can sevinçten havaya sıçradı. Kimse katılmadı.', 'After a downpour, two fingers of water pooled on the floor. The rug is floating. Can jumped for joy. Nobody joined him.'),
      (g) => [
            Opt('A', const T('Bütün gece kovayla boşaltın', 'Bail all night with the bucket'), (g) { g.sanityAll(-3); g.s.flags['noToiletUntil'] = g.day; g.say(const T('Sabaha karşı zemin kurudu. Herkesin kolları ağrıyordu.', 'By dawn the floor was dry. Everyone\'s arms ached.')); }, req: (g) => g.s.n('bucket') > 0, hint: const T('Kova', 'Bucket')),
            Opt('B', const T('Eşyaları yukarı rafa', 'Move everything up'), (g) {
              final soft = ['magazine', 'blanket', 'storybook', 'playing_cards'].where((x) => g.s.n(x) > 0).toList();
              if (soft.isNotEmpty) { final x = g.r.pick(soft); g.lose(x, unitOf(x)); g.say(const T('Bir şey yine de ıslandı ve kullanılmaz oldu.', 'Something got soaked anyway and was ruined.')); }
              else { g.say(const T('Islanacak bir şey kalmamıştı zaten.', 'There was nothing left to soak.')); }
            }),
          ],
      when: (g) => _between(g, 10, 36), maxUses: 1, image: 'e13'),
];
