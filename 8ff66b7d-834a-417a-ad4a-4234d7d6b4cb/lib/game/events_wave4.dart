// Olay dalgası 4 (E101–E119): geç dönem, aile ilişkileri, nadir olaylar, son gece.
import 'engine.dart';

bool _p(Game g, String id) => g.s.here(id) != null;
bool _between(Game g, int a, int b) => g.day >= a && g.day <= b;
int _rescue(Game g) => g.s.flags['rescue'] as int;
void _rescueUp(Game g) => g.s.flags['rescue'] = _rescue(g) + 1;

final wave4 = <Ev>[
  Ev('E101', const T('1974\'ten Bir Fotoğraf', 'A Photo from 1974'),
      (g) => const T('Albümün arka cebinden siyah beyaz bir fotoğraf düştü: genç bir adam, bu sığınağın merdiveninde, gülümsüyor. Arkasında: "İlk gece. Korkmadım."', 'A black-and-white photo fell from the back of the album: a young man on this very ladder, smiling. On the back: "First night. Not scared."'),
      (g) => [
            Opt('A', const T('Duvara as', 'Hang it on the wall'), (g) { g.sanityAll(6); g.sanity('can', 5); g.say(const T('Dede artık herkesi merdivenden izliyor. Can her sabah ona "Günaydın" diyor.', 'Grandpa watches over everyone from the ladder now. Can says good morning to him daily.')); }),
            Opt('B', const T('Albüme geri koy', 'Put it back in the album'), (g) { g.sanity('selin', 5); g.say(const T('Selin fotoğrafı kalbinin üstündeki cebe koydu. Albüme değil.', 'Selin put it in her breast pocket. Not the album.')); }),
          ],
      when: (g) => g.s.n('photo_album') > 0 && g.day >= 8, maxUses: 1, image: 'e23'),

  Ev('E102', const T('Koku', 'The Smell'),
      (g) => const T('Sığınak artık kokuyor. Herkes kokunun başkasından geldiğine emin. Can, Havuç\'u kokladı ve yüzünü buruşturdu.', 'The bunker smells now. Everyone is sure it\'s someone else. Can sniffed Carrot and made a face.'),
      (g) => [
            Opt('A', const T('İki şişe suyla yıkanma günü', 'Bath day with two bottles'), (g) { g.lose('water', 2); g.sanityAll(8); g.say(const T('Sırayla, bir bez, bir parça sabun. Kemal en sona kaldı. Su kalmadı. Kimse bundan bahsetmedi.', 'Turns, one cloth, a sliver of soap. Kemal went last. No water left for him. Nobody mentioned it.')); }, req: (g) => g.s.n('water') >= 4, hint: const T('En az 4 su', 'At least 4 water')),
            Opt('B', const T('Alışırız', 'We\'ll get used to it'), (g) { g.sanityAll(-4); g.say(const T('Alışmadılar.', 'They didn\'t.')); }),
          ],
      when: (g) => _between(g, 12, 38) && (g.s.flags['hygieneUntil'] as int? ?? -1) < g.day, maxUses: 2, cooldown: 10, image: 'e26'),

  Ev('E103', const T('Baba Kız', 'Father and Daughter'),
      (g) => const T('Kemal ve Defne merdivenin dibinde yan yana oturuyor. İkisi de konuşmuyor ama ikisi de kalkmıyor.', 'Kemal and Defne sit side by side at the foot of the ladder. Neither talks. Neither leaves.'),
      (g) => [
            Opt('A', const T('Onları yalnız bırak', 'Leave them alone'), (g) { g.sanity('kemal', 12); g.sanity('defne', 12); g.say(const T('Bir saat sonra Defne güldü. Kemal\'in neden güldüğünü kimse öğrenemedi.', 'An hour later Defne laughed. Nobody ever found out what Kemal said.')); }),
            Opt('B', const T('İş ver', 'Give them chores'), (g) { g.sanity('kemal', -3); g.sanity('defne', -3); g.say(const T('İkisi de kalktı. An kaçtı.', 'They both got up. The moment was gone.')); }),
          ],
      when: (g) => _p(g, 'kemal') && _p(g, 'defne') && (g.s.chars['kemal']!.sanity < 55 || g.s.chars['defne']!.sanity < 55), maxUses: 1, image: 'e29'),

  Ev('E104', const T('Selin\'in Doğum Günü', 'Selin\'s Birthday'),
      (g) => const T('Can ve Defne sabahtan beri fısıldaşıyor. Kemal bir şeyler saklıyor. Bugün Selin\'in doğum günü ve Selin bunu unutmuş.', 'Can and Defne have been whispering since morning. Kemal is hiding something. It\'s Selin\'s birthday, and Selin forgot.'),
      (g) => [
            Opt('A', const T('Sürpriz!', 'Surprise!'), (g) { g.sanity('selin', 20); g.sanityAll(4, except: 'selin'); g.say(const T('Kartonu katlanmış bir kart: dört çöp adam ve bir tavşan. "Dünyanın en iyi hemşiresi ve annesi." Selin kartı hırkasının cebine koydu.', 'A folded card: four stick figures and a rabbit. "World\'s best nurse and mum." Selin put it in her cardigan pocket.')); }),
            Opt('B', const T('Sakin bir kutlama', 'A quiet celebration'), (g) { g.sanity('selin', 8); g.say(const T('Kemal bir mumu yaktı ve söndürmesini istedi. Selin dilek tuttu ve söylemedi.', 'Kemal lit a candle and asked her to blow it out. She made a wish and kept it.')); }),
          ],
      when: (g) => _p(g, 'selin') && _between(g, 12, 35), maxUses: 1, image: 'e24'),

  Ev('E105', const T('Yapboz Harita', 'The Jigsaw Map'),
      (g) => const T('Can haritayı on altı parçaya kesmiş. "Yapboz yaptım!" Kemal\'in yüzü bembeyaz.', 'Can cut the map into sixteen pieces. "I made a jigsaw!" Kemal went white.'),
      (g) => [
            Opt('A', const T('Birlikte birleştirin', 'Put it back together'), (g) { g.sanity('can', 5); g.sanityAll(3); g.say(const T('Bantla birleştirildi. Bir sokak biraz kaydı ama okunuyor.', 'Taped back together. One street is a bit off, but it\'s readable.')); }),
            Opt('B', const T('Can\'a kızın', 'Tell Can off'), (g) { g.sanity('can', -10); g.lose('map', 1); g.say(const T('Parçalar kayboldu. Bir kısmı Havuç\'un yuvasında bulundu, haritaya yetmedi.', 'Pieces went missing. Some turned up in Carrot\'s nest. Not enough for a map.')); }),
          ],
      when: (g) => g.s.n('map') > 0 && _p(g, 'can') && g.day >= 8, maxUses: 1, image: 'e27'),

  Ev('E106', const T('Uzaktan Sesler', 'Sounds from Afar'),
      (g) => const T('Rüzgâr dönünce uzaktan hem kilisenin çanı hem caminin ezanı duyuldu. Haftalardır ilk kez. Kasaba hâlâ orada.', 'When the wind turned they heard both the church bell and the call to prayer. First time in weeks. The town is still there.'),
      (g) => [
            Opt('A', const T('Durup dinleyin', 'Stop and listen'), (g) { g.sanityAll(6); g.say(const T('Kimse konuşmadı. Ses bitince Selin "Hâlâ oradalar," dedi.', 'Nobody spoke. When it ended Selin said, "They\'re still there."')); }),
            Opt('B', const T('Günleri say', 'Count the days'), (g) { g.sanity('kemal', 5); g.sanityAll(2); g.say(const T('Kemal duvardaki çizgileri yeniden saydı. Doğru çıktı.', 'Kemal recounted the marks on the wall. Correct.')); }),
          ],
      when: (g) => _between(g, 15, 38), maxUses: 1, image: 'e00'),

  Ev('E107', const T('Kemal\'in Kemeri', 'Kemal\'s Belt'),
      (g) => const T('Kemal kemerine yeni bir delik açtı. Sonra bir tane daha. "Diyet programı," dedi. "Sığınak diyeti."', 'Kemal punched a new hole in his belt. Then another. "A diet plan," he said. "The bunker diet."'),
      (g) => [
            Opt('A', const T('Gül', 'Laugh'), (g) { g.sanityAll(5); g.say(const T('Kemal bir kitap yazacağını söyledi. Başlık: "Kırk Günde Elektrikçi."', 'Kemal said he\'d write a book. Title: "Electrician in Forty Days."')); }),
            Opt('B', const T('Kemal\'e fazladan pay', 'Give Kemal an extra share'), (g) { g.lose('canned', 1); g.sanity('kemal', 5); g.sanity('selin', 5); final k = g.s.here('kemal'); if (k != null) k.hunger = 0; g.say(const T('Kemal itiraz etti. Sonra yedi.', 'Kemal objected. Then ate.')); }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
          ],
      when: (g) => _p(g, 'kemal') && g.day >= 14, maxUses: 1, image: 'e29'),

  Ev('E108', const T('İlk Kar', 'First Snow'),
      (g) => const T('Kapağın aralığından beyaz bir şey süzüldü. Kar! Gri değil, beyaz. Can avucunu uzattı.', 'Something white drifted through the gap. Snow! Not grey, white. Can held out his hand.'),
      (g) => [
            Opt('A', const T('Kovaya kar topla', 'Collect snow in the bucket'), (g) { g.gain('water', 3); g.sanityAll(5); g.say(const T('Eriyen kar üç şişe etti. Can bir kartopu yapıp Kemal\'e attı.', 'Melted snow filled three bottles. Can made a snowball and threw it at Kemal.')); }, req: (g) => g.s.n('bucket') > 0, hint: const T('Kova', 'Bucket')),
            Opt('B', const T('Sadece izleyin', 'Just watch'), (g) { g.sanityAll(7); g.say(const T('Bir saat boyunca kimse kar dışında bir şey konuşmadı.', 'For an hour nobody talked about anything but snow.')); }),
          ],
      when: (g) => _between(g, 24, 40), maxUses: 1, image: 'e13'),

  Ev('E109', const T('Konvoy Söylentisi', 'Convoy Rumour'),
      (g) => const T('Radyoda kısa bir cümle: "…kuzey yolu kapandı, konvoy…" Sonra cızırtı. Rota mı değişti?', 'A fragment on the radio: "…north road closed, convoy…" Then static. Has the route changed?'),
      (g) => [
            Opt('A', const T('Telsizden sor', 'Ask on the walkie'), (g) { _rescueUp(g); g.say(const T('"Söylenti! Rota aynı, gün aynı." Kemal derin bir nefes verdi.', '"Rumour! Same route, same day." Kemal exhaled.')); }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('B', const T('Umut et', 'Hope'), (g) { g.sanityAll(-3); g.say(const T('Kimse emin değildi. Kemal bütün gece radyonun başında oturdu.', 'Nobody was sure. Kemal sat by the radio all night.')); }),
          ],
      when: (g) => g.radioOn && _between(g, 24, 31) && _rescue(g) < 3, maxUses: 1, image: 'e06'),

  Ev('E110', const T('Kaçan Sınavlar', 'Missed Exams'),
      (g) => const T('Defne takvime baktı: "Bugün kimya sınavım vardı." Yüzünde ne üzüntü ne sevinç. İkisi birden.', 'Defne looked at the calendar: "Today was my chemistry exam." Not sad, not glad. Both.'),
      (g) => [
            Opt('A', const T('Kemal sınav yapsın', 'Kemal sets a test'), (g) { g.sanity('defne', 5); g.sanityAll(2); g.say(const T('Soru 1: Bir konserve kaç gün yeter? Defne 100 aldı. Kemal 60.', 'Question 1: How long does a can last? Defne scored 100. Kemal, 60.')); }),
            Opt('B', const T('Sınavsız hayatı kutla', 'Celebrate exam-free life'), (g) { g.sanity('defne', 10); g.sanity('kemal', -3); g.say(const T('Defne ranzanın üstünde zafer dansı yaptı.', 'Defne did a victory dance on the bunk.')); }),
          ],
      when: (g) => _p(g, 'defne') && _between(g, 10, 30), maxUses: 1, image: 'e20'),

  Ev('E111', const T('Gökyüzü Operasyonu', 'Operation Sky'),
      (g) => const T('Gece Can ve Emir merdivenin tepesinde yakalandı. "Sadece gökyüzüne bakacaktık!"', 'At night Can and Emir were caught at the top of the ladder. "We just wanted to see the sky!"'),
      (g) => [
            Opt('A', const T('Azarla', 'Scold them'), (g) { g.sanity('can', -8); g.s.chars['emir']?.addSanity(-8); g.say(const T('İkisi de ranzaya gönderildi. Fısıltılar sabaha kadar sürdü.', 'Both sent to bed. The whispering lasted till dawn.')); }),
            Opt('B', const T('Birlikte, maskeyle, bir dakika', 'Together, masked, one minute'), (g) { g.sanityAll(12); if (g.r.chance(0.1)) { final c = g.s.here('can'); if (c != null) g.sicken(c); } g.say(const T('Kemal kapağı bir karış açtı. Bulutların arasında bir yıldız vardı. Bir tane. Yetti.', 'Kemal opened the hatch a hand\'s width. There was one star between the clouds. One. Enough.')); }, req: (g) => g.working('gas_mask'), hint: const T('Gaz maskesi', 'Gas mask')),
          ],
      when: (g) => _p(g, 'can') && _p(g, 'emir') && g.day >= 12, maxUses: 1, image: 'e27'),

  Ev('E112', const T('Uzak Patlama', 'A Distant Blast'),
      (g) => const T('Uzakta bir gümbürtü. Sığınak sarsıldı, raftan bir şey düştü. Muhtemelen bir gaz tüpü. Muhtemelen.', 'A boom in the distance. The bunker shook, something fell off a shelf. Probably a gas cylinder. Probably.'),
      (g) => [
            Opt('A', const T('Hasar kontrolü', 'Check for damage'), (g) {
              final pool = g.s.inv.keys.where((x) => wearable.contains(x) && !g.s.broken.contains(x)).toList();
              if (pool.isNotEmpty && g.r.chance(0.4)) { final it = g.r.pick(pool); g.s.broken.add(it); g.say(T('${itemName(it).tr} raftan düşüp bozulmuş.', 'The ${itemName(it).en.toLowerCase()} fell and broke.')); }
              else { g.say(const T('Hiçbir şey kırılmamış. Kemal iki kez kontrol etti.', 'Nothing broken. Kemal checked twice.')); }
            }),
            Opt('B', const T('Önce çocukları sakinleştir', 'Calm the kids first'), (g) { g.sanity('can', 5); g.sanity('selin', -3); g.say(const T('Selin, Can\'a sarıldı: "Uzaklarda, bize bir şey olmaz." Kendine de söyledi.', 'Selin hugged Can: "It\'s far away, we\'re fine." She said it to herself too.')); }),
          ],
      when: (g) => _between(g, 10, 36), maxUses: 1, image: 'e04'),

  Ev('E113', const T('Satılık Kedi', 'Cat for Sale'),
      (g) => const T('Hurdacı arabasından bir kedi çıkardı. "Fare avcısı, yarı fiyatına. İki konserve."', 'The junkman pulled a cat out of his cart. "Mouser, half price. Two cans."'),
      (g) => [
            Opt('A', const T('Al', 'Buy'), (g) { g.lose('canned', 2); g.s.flags['cat'] = true; g.sanity('can', 12); g.say(const T('Kedi aşağı atladı, sığınağı kokladı ve Kemal\'in yastığına yattı. Can ona "Pilot" dedi.', 'The cat leapt down, sniffed the bunker and lay on Kemal\'s pillow. Can named her "Pilot".')); }, req: (g) => g.s.n('canned') >= 2, hint: const T('2 konserve', '2 cans')),
            Opt('B', const T('Hayır', 'No'), (g) { g.sanity('can', -5); g.say(const T('Kedi arabadan Can\'a uzun uzun baktı.', 'The cat gave Can a long look from the cart.')); }),
          ],
      when: (g) => g.s.flags['cat'] != true && (g.s.eventUses['E14'] ?? 0) >= 1 && g.day >= 10, maxUses: 1, image: 'e15'),

  Ev('E114', const T('Üniformalı Adamlar', 'Men in Uniform'),
      (g) => const T('"Polis! Silahlarınızı teslim edin." Kapağın üstünde iki ses. Üniforma var mı, görünmüyor.', '"Police! Hand over your weapons." Two voices above. Whether there are uniforms, nobody can see.'),
      (g) => [
            Opt('A', const T('Baltayı ya da tüfeği ver', 'Hand over the axe or rifle'), (g) { final w = g.s.n('rifle') > 0 ? 'rifle' : 'axe'; g.lose(w, 1); g.gain('water', 2); g.say(const T('Bir tutanak, iki şişe su. Gerçek polis miydi? Tutanak gerçek gibi duruyordu.', 'A receipt, two bottles of water. Real police? The receipt looked real.')); }, req: (g) => g.s.n('rifle') > 0 || g.s.n('axe') > 0, hint: const T('Balta ya da tüfek', 'Axe or rifle')),
            Opt('B', const T('Telsizden kimlik sor', 'Ask for ID on the walkie'), (g) { g.say(const T('Kemal merkezi aradı. Ayak sesleri o anda uzaklaştı. Polis değillermiş.', 'Kemal called it in. The footsteps left at once. Not police.')); g.sanity('kemal', 8); }, req: (g) => g.working('walkie'), hint: const T('Telsiz', 'Walkie-talkie')),
            Opt('C', const T('Cevap verme', 'Don\'t answer'), (g) { if (g.r.chance(0.5)) { g.pend(g.day + 1, 'break_in'); g.say(const T('"Peki," dedi biri. Fazla sakin.', '"Fine," one said. Too calmly.')); } else { g.say(const T('Bir süre beklediler, sonra gittiler.', 'They waited, then left.')); } }),
          ],
      when: (g) => _between(g, 16, 36), maxUses: 1, image: 'e25'),

  Ev('E115', const T('Son Çizgiler', 'The Last Marks'),
      (g) => const T('Duvardaki çizgiler neredeyse kırka ulaştı. Can boşlukları parmağıyla sayıyor.', 'The marks on the wall have almost reached forty. Can counts the gaps with his finger.'),
      (g) => [
            Opt('A', const T('Kurtuluş partisi planla', 'Plan the liberation party'), (g) { g.sanityAll(6); g.say(const T('Menü: dondurma (hayal), pizza (hayal), Selin\'in mercimek çorbası (gerçek, bir gün).', 'Menu: ice cream (imaginary), pizza (imaginary), Selin\'s lentil soup (real, someday).')); }),
            Opt('B', const T('Saymayalım, uğursuzluk', 'Don\'t count, bad luck'), (g) { g.sanity('kemal', 3); g.sanity('can', -3); g.say(const T('Kemal duvarın o kısmını battaniyeyle örttü.', 'Kemal covered that part of the wall with a blanket.')); }),
          ],
      when: (g) => _between(g, 32, 39), maxUses: 1, image: 'e00'),

  // ---------------------------------------------------------------- Nadir olaylar
  Ev('E116', const T('Gizli Çikolata', 'The Secret Chocolate'),
      (g) => const T('Selin hırkasının iç cebinden bir şey çıkardı: bir tablet çikolata. "Acil durumlar için." Herkes durdu.', 'Selin pulled something from her cardigan\'s inner pocket: a bar of chocolate. "For emergencies." Everyone froze.'),
      (g) => [
            Opt('A', const T('Şimdi paylaşın', 'Share it now'), (g) { g.sanityAll(12); g.say(const T('On iki kare, eşit bölündü. Havuç\'a da bir kare. Can onunkini de yedi.', 'Twelve squares, divided fairly. One for Carrot too. Can ate it.')); }),
            Opt('B', const T('40. güne saklayın', 'Save it for day forty'), (g) { g.sanity('selin', 5); g.sanityAll(2); g.say(const T('Çikolata yeniden cebe girdi. Artık herkesin bir sırrı var.', 'Back in the pocket. Now everyone shares a secret.')); }),
          ],
      when: (g) => _p(g, 'selin') && g.day >= 10, maxUses: 1, weight: 3, image: 'e24'),

  Ev('E117', const T('Robot Süpürge', 'The Robot Vacuum'),
      (g) => const T('Bahçede bir şey kapağa çarpıp duruyor. Tık. Geri. Tık. Komşunun robot süpürgesi, aylardır şarjsız sanılan, bahçeye kaçmış.', 'Something keeps bumping the hatch. Tap. Back. Tap. The neighbour\'s robot vacuum, thought dead for months, has escaped into the garden.'),
      (g) => [
            Opt('A', const T('Pilini sök', 'Salvage its battery'), (g) { g.gain('batteries', 3); g.sanity('kemal', 5); g.say(const T('Kemal süpürgeyi içeri aldı, söktü ve onurlu bir cenaze töreni yaptı.', 'Kemal brought it in, took it apart and gave it a dignified funeral.')); }, req: (g) => g.able('kemal') != null && g.working('toolbox'), hint: const T('Kemal ve alet çantası', 'Kemal and toolbox')),
            Opt('B', const T('Ona isim ver, gitsin', 'Name it and let it go'), (g) { g.sanityAll(6); g.say(const T('Adı Hüsnü oldu. Hüsnü bahçeyi temizlemeye devam etti.', 'They named it Hüsnü. Hüsnü kept cleaning the garden.')); }),
          ],
      when: (g) => g.day >= 6, maxUses: 1, weight: 3, image: 'e01'),

  Ev('E118', const T('Ayna Parçası', 'A Shard of Mirror'),
      (g) => const T('Defne bir ayna parçası buldu ve haftalardır ilk kez yüzünü gördü. Uzun süre baktı.', 'Defne found a mirror shard and saw her face for the first time in weeks. She looked for a long time.'),
      (g) => [
            Opt('A', const T('Güzellik gecesi', 'Makeover night'), (g) { g.sanityAll(7); g.sanity('defne', 5); g.say(const T('Kömürle göz kalemi, pancar suyuyla allık (konserve). Kemal en güzel "model" seçildi.', 'Charcoal eyeliner, beet-juice blush (canned). Kemal was voted best model.')); }),
            Opt('B', const T('Aynayı kaldır', 'Put the mirror away'), (g) { g.sanity('defne', -5); g.say(const T('Ayna bir bezle sarılıp rafa kondu.', 'The shard was wrapped in cloth and shelved.')); }),
          ],
      when: (g) => _p(g, 'defne') && g.day >= 10, maxUses: 1, weight: 4, image: 'e20'),

  Ev('E119', const T('Son Gece', 'The Last Night'),
      (g) => const T('Yarın kırkıncı gün. Kimse uyuyamıyor. Kemal ışığı söndürmedi.', 'Tomorrow is day forty. Nobody can sleep. Kemal left the light on.'),
      (g) => [
            Opt('A', const T('Kalan her şeyle bir ziyafet', 'A feast with everything left'), (g) { g.lose('canned', 2); g.sanityAll(15); g.say(const T('Son iki konserve, son mum, son şarkı. Can masada uyuyakaldı.', 'The last two cans, the last candle, the last song. Can fell asleep at the table.')); }, req: (g) => g.s.n('canned') >= 2, hint: const T('2 konserve', '2 cans')),
            Opt('B', const T('Sessizce bekleyin', 'Wait quietly'), (g) { g.sanityAll(5); g.say(const T('Kimse konuşmadı. Herkes herkesin elini tuttu.', 'Nobody spoke. Everyone held everyone\'s hand.')); }),
            Opt('C', const T('Çantaları hazırla', 'Pack the bags'), (g) { g.sanityAll(3); g.sanity('kemal', 5); g.say(const T('Kemal her şeyi iki kez paketledi. Havuç\'a ayrı bir çanta.', 'Kemal packed everything twice. Carrot got his own bag.')); }),
          ],
      when: (g) => g.day == 39, maxUses: 1, cooldown: 0, weight: 100, image: 'e00'),
];
