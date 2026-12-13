// Gizli sahneler: yalnızca belirli seçim kombinasyonlarıyla, akşam olayı olarak açılır.
// Video yok, yazılı. Ana ekrandaki "Gizli sahneler" sayacı bunları sayar (progress.dart).
//
// Her biri A ve B'yi karıştıran bir yol ister; hep A seçen oyuncu hiçbirini bulamaz.
// H01 Mina'nın resmi       : Gün 1 B (ışığı verme) + Gün 5 A (yine de yardım et)          → Gün 12 akşamı
// H02 Dedenin teneke kutusu: Gün 11 B (günlüğü oku) + Gün 14 A (duvarı aç)                → Gün 16 akşamı
// H03 Gece Kuşu kapıda     : Gün 6 A (bütün gece dinle) + Gün 16 B (cevap verme)          → Gün 18 akşamı
// H04 Emir'in kâğıt uçağı  : Gün 3 A (Emir içeride) + Gün 10 B (bekle) + Gün 13 A (uğurla) → Gün 17 akşamı
import 'engine.dart';
import 'story.dart';

const secretIds = ['H01', 'H02', 'H03', 'H04'];

final secretEvents = <Ev>[
  Ev('H01', const T('Mina\'nın Resmi', 'Mina\'s Drawing'),
      (g) => const T('Aralıktan küçük katlanmış bir kâğıt kaydı. Bir çocuk resmi: çöp adamlardan bir aile ve tek gözlü bir tavşan. Arkasına bantla iki ateş düşürücü yapıştırılmış. Altında tek kelime: Mina.',
          'A small folded sheet slid through the gap. A child\'s drawing: a family of stick figures and a one-eyed rabbit. Two fever pills are taped to the back. Underneath, one word: Mina.'),
      (g) => [
            Opt('A', const T('Duvara as', 'Pin it on the wall'), (g) {
              g.gain('fever_pills', 1);
              g.sanityAll(8);
              g.say(const T('Kemal resmi ranzanın üstüne astı. Herkes ona itiraf ettiğinden daha sık baktı.', 'Kemal pinned it above the bunk. Everyone looked at it more often than they admitted.'));
            }),
            Opt('B', const T('Jan da bir resim çizsin', 'Let Jan draw one back'), (g) {
              g.gain('fever_pills', 1);
              g.sanity('can', 15);
              g.say(const T('Can, pelerinli bir Havuç çizip aralıktan itti. Havuç artık doktordu, dedi.', 'Jan drew Carrot in a cape and pushed it through the gap. Carrot, he explained, was a doctor now.'));
            }),
          ],
      when: (g) => g.s.flags['minaHelped'] == true, forcedOnly: true, maxUses: 1, image: 'stranger_girl'),

  Ev('H02', const T('Dedenin Teneke Kutusu', 'Grandpa\'s Tin'),
      (g) => const T('Selin günlüğü yeniden okurken durdu: "Yerden üçüncü tuğla. O gece korkan kimse, onun için." Duvarın arkasındaki küçük odada gevşek bir tuğlanın ardında paslı bir teneke kutu vardı.',
          'Selin was reading the diary again when she stopped: "Third brick from the floor. For whoever is scared tonight." In the little room behind the wall, a loose brick hid a rusty tin.'),
      (g) => [
            Opt('A', const T('Jan\'a ver', 'Give it to Jan'), (g) {
              g.gain('batteries', 2);
              g.sanity('can', 20);
              g.say(const T('İçinde teneke bir madalya, iki pil ve oyuncak bir pusula. Can madalyayla uyudu.', 'Inside: a tin medal, two batteries and a toy compass. Jan slept with the medal on.'));
            }),
            Opt('B', const T('Kemal saklasın', 'Let Kemal keep it'), (g) {
              g.gain('batteries', 2);
              g.sanity('kemal', 20);
              g.say(const T('Kemal madalyayı uzun süre evirip çevirdi. Sonra yıllardır titreyen ampulü sonunda düzeltti.', 'Kemal turned the medal over for a long time. Then, at last, he fixed the bulb that had flickered for years.'));
            }),
          ],
      when: (g) => g.s.flags['wallOpened'] == true, forcedOnly: true, maxUses: 1, image: 'grandpa'),

  Ev('H03', const T('Gece Kuşu Kapıda', 'Night Owl, In Person'),
      (g) => const T('Üç hafif vuruş ve tanıdık bir ses, bu kez cızırtısız: "Geçen gece onlara cevap vermediniz. Akıllıca. Burası Gece Kuşu. Bizzat." Sırtına radyo bağlamış yaşlı bir kadın, elinde bir termos.',
          'Three light knocks and a familiar voice, this time without the static: "You didn\'t answer them the other night. Smart. This is Night Owl. In person." An old woman with a radio strapped to her back, holding a thermos.'),
      (g) => [
            Opt('A', const T('Çaya davet et', 'Invite her down for tea'), (g) {
              if (g.s.n('water') > 0) g.lose('water', 1);
              g.sanityAll(10);
              rescueUp(g);
              g.say(const T('Bir saat kaldı. Konvoyun şoförünü adıyla tanıyordu. Kemal o adı da duvara yazdı.', 'She stayed an hour. She knew the convoy driver by name. Kemal wrote that on the wall too.'));
            }),
            Opt('B', const T('Aralıktan teşekkür et', 'Thank her through the gap'), (g) {
              g.gain('batteries', 2);
              rescueUp(g);
              g.say(const T('İki pil ve bir söz bıraktı: "Adınızı yayında okuyacağım."', 'She left two batteries and a promise: "I\'ll read your name on air."'));
            }),
          ],
      when: (g) => g.s.flags['owlListened'] == true, forcedOnly: true, maxUses: 1, image: 'radio'),

  Ev('H04', const T('Emir\'in Kâğıt Uçağı', 'Emir\'s Paper Plane'),
      (g) => const T('Kapağın yanına bir kâğıt uçak kondu. Kanatlarında kurşun kalemle bir yol, bir kilise, pelerinli bir tavşan. Ve birkaç kelime: "Vardık. Emir."',
          'A paper plane landed by the hatch. On its wings, in pencil: a road, a church, a rabbit in a cape. And a few words: "We made it. Emir."'),
      (g) => [
            Opt('A', const T('Jan yastığının altına koysun', 'Jan keeps it under his pillow'), (g) {
              g.sanity('can', 20);
              g.say(const T('Can uçağı her gece bir kez açıp yeniden katladı.', 'Every night Jan unfolded the plane once and folded it again.'));
            }),
            Opt('B', const T('Duvardaki tarihin yanına as', 'Pin it by the date on the wall'), (g) {
              g.sanityAll(6);
              g.say(const T('Kanattaki yol kuzeye gidiyordu. Kimse bunu yüksek sesle söylemedi.', 'The road on the wing ran north. Nobody said it out loud.'));
            }),
          ],
      when: (g) => g.s.flags['emirLeft'] == true && g.s.chars['can']?.alive == true, forcedOnly: true, maxUses: 1, image: 'wall_art'),
];
