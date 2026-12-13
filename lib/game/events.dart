// Olay kütüphanesi: Bölüm 7 (E01–E16) + yeni olaylar (E17–E32). Olasılıklar dosyadaki gibi.
import 'engine.dart';
import 'events_wave1.dart';
import 'events_wave2.dart';
import 'events_wave3.dart';
import 'events_wave4.dart';
import 'secrets.dart';
import 'story.dart';



T _n(String id) => nameOf(id);
bool _p(Game g, String id) => g.s.here(id) != null;

final events = <String, Ev>{
  for (final e in [..._all, ...wave1, ...wave2, ...wave3, ...wave4, ...storyEvents, ...secretEvents]) e.id: e,
};

final _all = <Ev>[
  Ev('E00', const T('Sakin bir gün', 'A quiet day'),
      (g) => const T('Bugün kimse kapağı çalmadı. Havalandırma vızıldadı, Nuri tavanda biraz daha büyüdü. Sakinlik, burada bir lüks.', 'Nobody knocked today. The vent hummed, the ceiling stain grew a little. Quiet is a luxury down here.'),
      (g) => [
            Opt('A', const T('Herkes dinlensin', 'Everyone rests'), (g) { g.sanityAll(3); g.say(const T('Uyudular. Uzun zamandır ilk kez rüyasız.', 'They slept. Dreamless, for the first time in ages.')); }),
            Opt('B', const T('Kemal sığınağı elden geçirsin', 'Kemal goes over the bunker'), (g) {
              if (g.s.broken.isNotEmpty) {
                final it = g.s.broken.removeAt(0);
                g.say(T('Kemal ${itemName(it).tr.toLowerCase()} için bütün gün uğraştı. Çalışıyor.', 'Kemal spent all day on the ${itemName(it).en.toLowerCase()}. It works.'));
                g.sanity('kemal', 10);
              } else {
                g.say(const T('Kemal her vidayı bir tur sıktı. Hiçbiri gevşek değildi. Yine de iyi hissetti.', 'Kemal tightened every screw a quarter turn. None were loose. He felt better anyway.'));
                g.sanity('kemal', 5);
              }
            }, req: (g) => g.able('kemal') != null, hint: const T('Kemal gerekir', 'Needs Kemal')),
          ],
      forcedOnly: true, image: 'e00'),

  Ev('E01', const T('Kapıdaki Yabancı', 'The Stranger at the Hatch'),
      (g) => const T('Üç vuruş. Kapağın aralığında gaz maskeli, yamalı yağmurluklu bir adam. "Lütfen… sadece bir ışık. Bana bir fener verin, karşılığında yemek getiririm. Söz." Elinde boş bir çuvaldan başka bir şey yok.', 'Three knocks. Through the gap: a man in a gas mask and a patched raincoat. "Please… just a light. Give me a flashlight and I\'ll bring you food. I promise." He holds nothing but an empty sack.'),
      (g) {
        void give(Game g) {
          g.lose('flashlight', 1);
          final x = g.r.next();
          if (x < 0.45) {
            g.say(const T('Adam feneri göğsüne bastırdı ve sise karıştı.', 'He pressed the flashlight to his chest and vanished into the fog.'));
            g.pend(g.day + 2, 'stranger_gift');
            g.chain('E33', 6);
          } else if (x < 0.80) {
            g.say(const T('Adam teşekkür etti ve gitti. Bir daha gelmedi.', 'He thanked them and left. He never came back.'));
          } else {
            g.say(const T('Giderken kapağın aralığından bir kâğıt attı: bir radyo frekansı. "Konvoyu dinleyin."', 'On his way out he slipped a note through the gap: a radio frequency. "Listen for the convoy."'));
            g.chain('E33', 6);
            g.s.flags['rescue'] = (g.s.flags['rescue'] as int) + 1;
          }
        }
        return [
          Opt('A', const T('Feneri ver', 'Give the flashlight'), give),
          Opt('B', const T('Verme', 'Keep it'), (g) {
            final d = g.s.here('defne');
            if (d != null && (d.band == 'breaking' || d.band == 'crisis') && g.r.chance(0.5)) {
              g.say(const T('Kemal "Hayır," dedi. Ama gece Defne feneri gizlice kapağın aralığından uzattı.', 'Kemal said no. But that night, Defne quietly passed the flashlight through the gap.'));
              give(g);
              return;
            }
            if (g.r.chance(0.7)) {
              g.say(const T('Adam bir süre bekledi. Sonra sisin içine yürüdü.', 'He waited a while. Then he walked into the fog.'));
            } else {
              g.say(const T('Adam kapağa bir kez daha vurdu. Sert. "Unutmayacağım." Kemal o gece kapağın altında uyudu.', 'He hit the hatch once more. Hard. "I won\'t forget this." Kemal slept under the hatch that night.'));
              g.s.flags['strangerHostile'] = true;
              g.pend(g.day + 1, 'break_in');
            }
          }),
        ];
      },
      when: (g) => g.s.n('flashlight') > 0, maxUses: 1, image: 'e01'),

  Ev('E02', const T('Mermi Karşılığı Yemek', 'Food for Bullets'),
      (g) => const T('Kapağın önünde konserve dolu bir çuval sallanıyor. Sahibi pazarlık sever bir sesle konuşuyor: "Fişeğiniz var mı? Dört konserve veririm."', 'A sack full of cans swings outside the hatch. Its owner sounds like he enjoys haggling: "Got any ammo? I\'ll give you four cans."'),
      (g) => g.s.n('ammo_box') > 0
          ? [
              Opt('A', const T('Fişek kutusunu ver', 'Hand over the ammo'), (g) {
                g.lose('ammo_box', 1);
                final x = g.r.next();
                if (x < 0.55) {
                  g.gain('canned', 4);
                } else if (x < 0.85) {
                  g.gain('canned', 4);
                  g.say(const T('Kutuların birkaçı biraz şişkin görünüyordu.', 'A few of the cans looked slightly swollen.'));
                  g.s.flags['spoiled'] = 4;
                } else {
                  g.gain('canned', 4);
                  g.say(const T('Adam fişekleri tarttı ve gülümsedi. Fazla geniş bir gülümsemeyle.', 'He weighed the ammo and smiled. Too widely.'));
                  g.pend(g.day + 1, 'break_in');
                }
              }),
              Opt('B', const T('Verme', 'Refuse'), (g) { g.sanity('kemal', -5); g.say(const T('Çuval uzaklaştı. Kemal arkasından uzun süre baktı.', 'The sack drifted away. Kemal watched it go for a long time.')); }),
            ]
          : [
              Opt('A', const T('Blöf yap', 'Bluff'), (g) {
                if (g.r.chance(g.s.n('rifle') > 0 ? 0.6 : 0.4)) {
                  g.say(const T('"Önce konserveler." Adam iki kutu bıraktı. Fişek gelmeyince küfrederek gitti.', '"Cans first." He left two. When no ammo came, he left cursing.'));
                  g.gain('canned', 2);
                  if (g.r.chance(0.5)) g.pend(g.day + 1, 'break_in');
                } else {
                  g.say(const T('Adam güldü. "Fişeğiniz yok." Çuvalını omzuna attı.', 'He laughed. "You\'ve got no ammo." He shouldered his sack.'));
                }
              }),
              Opt('B', const T('Kapağı açma', 'Keep the hatch shut'), (g) => g.say(const T('Bir süre bekledi, sonra gitti.', 'He waited a while, then left.'))),
            ],
      when: (g) => g.day >= 4, image: 'e02'),

  Ev('E03', const T('Fareler', 'Rats'),
      (g) => const T('Gece rafların arkasından tıkırtılar. Sabah bir konservenin kenarı kemirilmişti. Can farelerden birine isim bile verdi.', 'Scratching behind the shelves at night. In the morning, a can had been gnawed. Jan has already named one of the rats.'),
      (g) => [
            Opt('A', const T('Kemal kapan kursun', 'Kemal builds a trap'), (g) {
              if (g.r.chance(0.8)) {
                g.say(const T('Tel, bir kapak ve biraz peynir kokusu. Fareler gitti.', 'Wire, a lid and a whiff of cheese. The rats are gone.'));
                g.sanity('kemal', 10);
              } else {
                g.say(const T('Kapan çalıştı. Kemal\'in parmağında.', 'The trap worked. On Kemal\'s finger.'));
                g.sicken(g.s.chars['kemal']!, ail: 'injured');
              }
            }, req: (g) => g.able('kemal') != null && g.working('toolbox'), hint: const T('Kemal ve alet çantası', 'Kemal and toolbox')),
            Opt('B', const T('Görmezden gel', 'Ignore it'), (g) { g.say(const T('Fareler de aç.', 'The rats are hungry too.')); g.lose('canned', 2); }),
          ],
      when: (g) => g.s.n('rat_trap') == 0 && g.s.flags['cat'] != true && g.s.n('canned') >= 2, image: 'e03'),

  Ev('E04', const T('Havalandırma Tıkandı', 'The Vent Is Blocked'),
      (g) => const T('Hava ağırlaştı. Kol dönmüyor. Kemal kulağını boruya dayadı: "Bir şey sıkışmış."', 'The air is heavy. The crank won\'t turn. Kemal puts his ear to the pipe: "Something\'s stuck."'),
      (g) => [
            Opt('A', const T('Alet çantasıyla tamir', 'Fix it with the toolbox'), (g) {
              final k = g.able('kemal') != null;
              if (g.r.chance(k ? 0.9 : 0.5)) {
                g.say(const T('Bir kuş yuvası, iki yaprak ve bir tenis topu. Hava yeniden aktı.', 'A bird\'s nest, two leaves and a tennis ball. The air flows again.'));
                if (k) g.sanity('kemal', 10);
              } else {
                g.say(const T('Boru inatçı çıktı. Bezle bantla idare edecekler.', 'The pipe won. They\'ll make do with rags and tape.'));
                g.s.flags['ventBadUntil'] = g.day + 3;
                g.sanity('kemal', -10);
              }
            }, req: (g) => g.working('toolbox'), hint: const T('Alet çantası', 'Toolbox')),
            Opt('B', const T('Bez ve koli bandı', 'Rags and duct tape'), (g) {
              g.say(const T('Geçici bir çözüm. Üç gün boyunca herkes birbirinin nefesini soluyacak.', 'A stopgap. For three days they\'ll breathe each other\'s air.'));
              g.s.flags['ventBadUntil'] = g.day + 3;
            }),
          ],
      maxUses: 3, image: 'e04'),

  Ev('E05', const T('Can\'ın Ateşi', 'Jan\'s Fever'),
      (g) => const T('Can sabah kalkmadı. Alnı sıcak, yanakları kırmızı. Havuç\'u bırakmıyor. Selin\'in eli çantaya gitti.', 'Jan didn\'t get up this morning. Hot forehead, red cheeks. He won\'t let go of Carrot. Selin\'s hand goes to the bag.'),
      (g) => [
            Opt('A', const T('İlk yardım çantası', 'First aid kit'), (g) {
              g.s.take('first_aid_kit');
              final c = g.s.chars['can']!;
              if (g.selinCanTreat || g.r.chance(0.7)) {
                c..level = 0..ailment = null;
                g.say(const T('Akşama ateş düştü. Can, Havuç\'a da ilaç verdi.', 'By evening the fever was gone. Jan gave Carrot some medicine too.'));
              } else {
                g.say(const T('İlaç işe yaramadı. Can hâlâ ateşli.', 'The medicine didn\'t take. Jan is still burning up.'));
              }
            }, req: (g) => g.s.n('first_aid_kit') > 0, hint: const T('İlk yardım çantası', 'First aid kit')),
            Opt('B', const T('Bekle', 'Wait it out'), (g) {
              final c = g.s.chars['can']!;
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
            if (g.s.n('fever_pills') > 0)
              Opt('C', const T('Ateş düşürücü', 'Fever pills'), (g) {
                g.s.take('fever_pills');
                g.s.chars['can']!..level = 1..ailment = null;
                g.say(const T('Bir tablet, yarım bardak su. Can uyudu.', 'One tablet, half a glass of water. Jan slept.'));
              }),
          ],
      prepare: (g) => g.s.chars['can']!..level = 2..ailment = 'sick',
      when: (g) => g.s.here('can') != null && g.s.chars['can']!.level < 2 && g.day >= 4, maxUses: 1, image: 'e05'),

  Ev('E06', const T('Radyo Yayını', 'Radio Broadcast'),
      (g) => const T('Radyo cızırdadı: "…kurtarma konvoyu… kuzey yolu… işaret verin…" Ses kesik kesik. Pil göstergesi titriyor.', 'The radio crackles: "…rescue convoy… north road… give a signal…" The voice cuts in and out. The battery light flickers.'),
      (g) => [
            Opt('A', const T('Pili radyoya sakla', 'Save the battery for the radio'), (g) {
              g.s.take('batteries');
              g.s.flags['rescue'] = (g.s.flags['rescue'] as int) + 1;
              g.s.flags['convoyKnown'] = true;
              g.say(const T('Bütün gece dinlediler. Sabaha karşı net duydular: konvoy 32. gün kuzey yolundan geçecek.', 'They listened all night. Towards dawn it came through clearly: the convoy passes the north road on day 32.'));
            }, req: (g) => g.s.n('batteries') > 0, hint: const T('Pil', 'Batteries')),
            Opt('B', const T('Pili fenere ver', 'Give it to the flashlight'), (g) {
              g.s.flags['lightTonight'] = g.day;
              g.say(const T('Bu gece ışık var. Konvoyun günü belirsiz kaldı.', 'There\'s light tonight. The convoy\'s day stays a mystery.'));
            }),
          ],
      when: (g) => g.radioOn && (g.s.flags['rescue'] as int) < 3, cooldown: 6, weight: 14, image: 'e06'),

  Ev('E07', const T('Defne Dışarı Çıkmak İstiyor', 'Defne Wants to Go Out'),
      (g) => const T('Rüzgârda bir kapı çarpıyor. Defne kulaklığını çıkardı: "Bu Yılmazların kapısı. Açık kalmış. Kilerleri doluydu, gördüm. Üç ev ötede." Kemal kollarını kavuşturdu. Çividen tek bir maske sarkıyor.', 'A door bangs in the wind. Defne pulls out her earbuds: "That\'s the Yılmaz house. Their door\'s open. Their pantry was full, I\'ve seen it. Three houses away." Kemal folds his arms. One mask hangs from a nail.'),
      (g) => [
            Opt('A', const T('İzin ver', 'Let her go'), (g) {
              g.say(const T('Can, Havuç\'u uzattı. Defne gülümsedi: "Sende kalsın. Birinin seni koruması lazım."', 'Jan held out Carrot. Defne smiled: "You keep him. Someone has to guard you."'));
              g.startTrip('defne', 'houses', bonus: 20);
            }),
            Opt('B', const T('Yasakla', 'Forbid it'), (g) {
              g.sanity('defne', -15);
              g.say(const T('Defne bir şey demedi. Bu daha kötüydü.', 'Defne said nothing. That was worse.'));
              if (g.r.chance(0.25)) {
                g.say(const T('Gece yarısı ranzası boştu. Maske de.', 'At midnight her bunk was empty. So was the nail.'));
                g.startTrip('defne', 'houses');
              }
            }),
          ],
      when: (g) => g.cannotSend('defne') == null, maxUses: 1, image: 'e07'),

  Ev('E08', const T('Satranç Gecesi', 'Chess Night'),
      (g) => const T('Biri satranç kutusunu açtı. Taşlar, sığınağın en düzenli şeyi.', 'Someone opened the chess box. The pieces are the tidiest thing in the bunker.'),
      (g) => [
            Opt('A', const T('Kemal ve Defne oynasın', 'Kemal and Defne play'), (g) {
              g.sanity('kemal', 15); g.sanity('defne', 15);
              if (g.r.chance(0.2)) {
                final loser = g.r.chance(0.5) ? 'kemal' : 'defne';
                g.sanity(loser, -5);
                g.say(T('Oyun bir piyon yüzünden tartışmaya döndü. ${_n(loser).tr} kaybetti ve bunu bir süre unutmayacak.', 'The game turned into an argument over a pawn. ${_n(loser).en} lost and won\'t forget it soon.'));
              } else {
                g.say(const T('Üç oyun. Bir beraberlik. Bir de kahkaha.', 'Three games. One draw. And a laugh.'));
              }
            }, req: (g) => _p(g, 'kemal') && _p(g, 'defne'), hint: const T('Kemal ve Defne', 'Kemal and Defne')),
            Opt('B', const T('Can\'a öğretin', 'Teach Jan'), (g) {
              g.sanity('can', 10); g.sanity('selin', 5);
              g.s.flags['pawnLost'] = true;
              g.say(const T('Can atın neden "L" çizdiğini sordu. Sabah bir piyon eksikti.', 'Jan asked why the knight walks in an "L". In the morning a pawn was missing.'));
            }, req: (g) => _p(g, 'can'), hint: const T('Can', 'Jan')),
          ],
      when: (g) => g.working('chess_set'), cooldown: 12, image: 'e08'),

  Ev('E09', const T('Komşu Çocuğu', 'The Neighbour\'s Boy'),
      (g) => const T('Kapakta küçük, çekingen vuruşlar. "Ben Emir. Yılmazların oğlu. Annemler… dönmedi." On yaşında, elinde iki şişe su ve bir harita.', 'Small, timid knocks. "I\'m Emir. The Yılmaz boy. My parents… didn\'t come back." He\'s ten, holding two bottles of water and a map.'),
      (g) => [
            Opt('A', const T('İçeri al', 'Let him in'), (g) {
              g.s.chars['emir'] = Char('emir', sanity: 50);
              g.say(const T('Emir merdivenden indi. Can hemen Havuç\'u tanıştırdı.', 'Emir climbed down. Jan introduced Carrot at once.'));
              g.gain('water', 2); g.gain('map', 1);
              g.chain('E35', 4);
            }),
            Opt('B', const T('Alma', 'Turn him away'), (g) {
              g.sanityAll(-15);
              g.sanity('selin', -10);
              final c = g.s.chars['can']!;
              c.noTalkUntil = g.day + 2;
              g.say(const T('Kapak kapandı. Can iki gün kimseyle konuşmadı.', 'The hatch closed. Jan didn\'t speak to anyone for two days.'));
            }),
          ],
      when: (g) => g.day >= 6 && !g.s.chars.containsKey('emir'), maxUses: 1, weight: 14, image: 'e09'),

  Ev('E10', const T('Su Sızıntısı', 'The Leak'),
      (g) => const T('Evin patlak borusundan duvara bulanık su sızıyor. Kova kova toplanabilir. Ama rengi pek iç açıcı değil.', 'Murky water seeps down the wall from the house\'s burst pipe. It can be collected. Its colour isn\'t encouraging.'),
      (g) => [
            Opt('A', const T('Kamp ocağında kaynat', 'Boil it on the stove'), (g) {
              if (!g.s.has('lighter')) g.s.take('matches');
              g.gain('water', 3);
              g.say(const T('Kaynadı, soğudu, şişelendi.', 'Boiled, cooled, bottled.'));
            }, req: (g) => g.working('camp_stove') && (g.working('lighter') || g.s.n('matches') > 0), hint: const T('Kamp ocağı ve ateş', 'Stove and a light')),
            Opt('B', const T('Olduğu gibi iç', 'Drink it as is'), (g) {
              g.gain('water', 3);
              final ppl = g.s.present..shuffle();
              for (final c in ppl.take(3)) {
                if (g.r.chance(0.25)) g.sicken(c);
              }
            }),
            Opt('C', const T('Dokunma, aksın', 'Leave it'), (g) => g.say(const T('Su duvardan süzülüp kilimde bir harita çizdi. Kimse içmedi.', 'The water trickled down and drew a map on the rug. Nobody drank it.'))),
          ],
      when: (g) => g.day >= 5, image: 'e10'),

  Ev('E11', const T('Gece Kazma Sesleri', 'Digging in the Night'),
      (g) => g.vary('E11', const [
            T('Gece yarısı, kapağın hemen yanında toprak eşeleniyor. Bir şey, ya da biri, kazıyor.', 'Midnight. Right by the hatch, something is digging. Something, or someone.'),
            T('Yine o ses. Kazıma. Durma. Kazıma. Kemal botlarını giydi.', 'That sound again. Scrape. Pause. Scrape. Kemal put his boots on.'),
            T('Can uyandı: "Biri tünel kazıyor!" Herkes nefesini tuttu.', 'Jan woke up: "Someone\'s digging a tunnel!" Everyone held their breath.'),
          ]),
      (g) {
        void thief(Game g) {
          if (g.working('padlock')) {
            g.say(const T('Bir hırsız! Asma kilidi görünce vazgeçti.', 'A thief! He saw the padlock and gave up.'));
          } else {
            g.say(const T('Bir hırsız! Kapağın kenarından uzanıp ne bulduysa aldı.', 'A thief! He reached around the hatch and took what he could.'));
            g.loseRandom(2);
          }
        }
        return [
          Opt('A', const T('Kemal baltayla baksın', 'Kemal checks with the axe'), (g) {
            final x = g.r.next();
            if (x < 0.6) {
              g.say(const T('Bir köpek. Kemal baltayı indirdi. Köpek kuyruğunu salladı.', 'A dog. Kemal lowered the axe. The dog wagged its tail.'));
            } else if (x < 0.9) {
              g.say(const T('Bir hırsız. Kemal\'in gölgesini görünce koşarak kaçtı.', 'A thief. He saw Kemal\'s shadow and ran.'));
            } else {
              g.say(const T('Karanlıkta merdivenden kaydı.', 'He slipped on the ladder in the dark.'));
              g.sicken(g.s.chars['kemal']!, ail: 'injured');
            }
          }, req: (g) => g.able('kemal') != null && g.s.n('axe') > 0, hint: const T('Kemal ve balta', 'Kemal and axe')),
          Opt('B', const T('Fenerle bak', 'Shine the flashlight'), (g) {
            g.s.take('batteries');
            if (g.r.chance(0.6)) {
              g.say(const T('Işıkta bir köpek. Gözleri parladı, sonra gitti.', 'A dog in the beam. Its eyes flashed, then it was gone.'));
            } else {
              thief(g);
            }
          }, req: (g) => g.lightAvailable, hint: const T('Fener ve pil', 'Flashlight and batteries')),
          Opt('C', const T('Sessiz kal', 'Stay quiet'), (g) {
            if (g.r.chance(0.6)) {
              g.say(const T('Ses kesildi. Sabah toprakta pati izleri vardı.', 'The noise stopped. In the morning there were paw prints.'));
            } else {
              thief(g);
            }
          }),
        ];
      },
      when: (g) => g.day >= 3, maxUses: 3, image: 'e11'),

  Ev('E12', const T('Öksüren Dönüş', 'The Coughing Return'),
      (g) => T('${_n(g.s.eventData['char'] as String? ?? 'kemal').tr} öksürüyor. Dudakları biraz gri mi, yoksa ampul mü öyle gösteriyor?', '${_n(g.s.eventData['char'] as String? ?? 'kemal').en} is coughing. Are those lips a little grey, or is it the bulb?'),
      (g) => [
            Opt('A', const T('Karantina', 'Quarantine'), (g) {
              final id = g.s.eventData['char'] as String;
              g.s.chars[id]?.quarantineUntil = g.day + 3;
              g.say(const T('Battaniyeden bir perde gerildi. Üç gün boyunca kimse o köşeye geçmeyecek.', 'A blanket was strung up as a curtain. For three days nobody crosses to that corner.'));
              final others = g.s.present.where((c) => c.id != id && c.level < 2).toList();
              if (others.isNotEmpty && g.r.chance(0.05)) g.sicken(g.r.pick(others));
            }),
            Opt('B', const T('Karantina yapma', 'No quarantine'), (g) {
              g.s.flags['spreadUntil'] = g.day + 5;
              g.say(const T('"Aileyiz, ayrı duramayız." Herkes aynı havayı solumaya devam etti.', '"We\'re family, we stay together." Everyone kept breathing the same air.'));
            }),
          ],
      forcedOnly: true, maxUses: 9, image: 'e12'),

  Ev('E13', const T('Yağmur', 'Rain'),
      (g) => g.vary('E13', const [
            T('Kapağın üstünde tıpırtılar. Yağmur! Selin kovaya baktı. Kova da Selin\'e.', 'Pattering on the hatch. Rain! Selin looked at the bucket. The bucket looked back.'),
            T('Yine yağmur. Can, damlaları saymaya çalıştı, 212\'de vazgeçti. Kova köşede bekliyor.', 'Rain again. Jan tried to count the drops and gave up at 212. The bucket waits in the corner.'),
            T('Gök gürledi, Havuç\'un kulakları titredi. Su kapaktan süzülüyor. Toplamak mı, toplamamak mı?', 'Thunder. Carrot\'s ears trembled. Water trickles off the hatch. Collect it or not?'),
          ]),
      (g) => [
            Opt('A', const T('Kovayı temizle, yağmur suyu topla', 'Clean the bucket, collect rain'), (g) {
              g.gain('water', g.s.flags['collector'] == true ? 6 : 4);
              g.s.flags['noToiletUntil'] = g.day;
              g.say(const T('Dört şişe temiz su. Bugün tuvalet yok. Kimse bundan bahsetmesin.', 'Four bottles of clean water. No toilet today. Let\'s not talk about it.'));
            }, req: (g) => g.s.n('bucket') > 0, hint: const T('Kova', 'Bucket')),
            Opt('B', const T('Gerek yok', 'Not worth it'), (g) => g.say(const T('Yağmur kapağı yıkadı, o kadar.', 'The rain washed the hatch. That\'s all.'))),
          ],
      when: (g) => g.day >= 3, maxUses: 5, cooldown: 5, weight: 14, image: 'e13'),

  Ev('E14', const T('Gezgin Hurdacı', 'The Wandering Junkman'),
      (g) => g.vary('E14', const [
            T('Çıngıraklı bir el arabası. Kapağın aralığından altın dişli bir gülümseme: "İyi günler, komşular! Bugün üç fırsatım var. Sadece bugün."', 'A cart with jingling bells. A gold-toothed grin through the gap: "Good day, neighbours! Three deals today. Today only."'),
            T('Çıngıraklar yine geldi. "Beni özlediniz mi? Ben sizi özledim. Daha doğrusu konservelerinizi."', 'The bells are back. "Did you miss me? I missed you. Well, your cans."'),
            T('Hurdacı bu sefer bir şemsiye ve bir trafik konisiyle geldi. "Moda," dedi. "Ama asıl mallar arabada."', 'This time the junkman came with an umbrella and a traffic cone. "Fashion," he said. "The real goods are in the cart."'),
            T('"Sadık müşterilerime özel!" Hurdacı sanki dün ayrılmışız gibi el salladı.', '"Special for my loyal customers!" The junkman waved like we\'d parted yesterday.'),
          ]),
      (g) {
        final picks = List<int>.from(g.s.eventData['trades'] as List? ?? const [0, 1, 2]);
        const keys = ['A', 'B', 'C'];
        return [
          for (var i = 0; i < picks.length; i++)
            Opt(keys[i], _tradeLabel(_trades[picks[i]]), (g) {
              final t = _trades[picks[i]];
              t.give.forEach((k, v) => g.lose(k, v));
              t.get.forEach((k, v) => g.gain(k, v));
              g.say(const T('"Pişman olmayacaksınız!" Muhtemelen.', '"You won\'t regret it!" Probably.'));
            }, req: (g) => _trades[picks[i]].give.entries.every((e) => g.s.n(e.key) >= e.value), hint: const T('Elinizde yok', 'You don\'t have it')),
          Opt('D', const T('Hiçbiri', 'No deal'), (g) => g.say(const T('"Başka zaman!" Çıngıraklar uzaklaştı.', '"Another time!" The bells faded away.'))),
        ];
      },
      prepare: (g) {
        final idx = List<int>.generate(_trades.length, (i) => i);
        final out = <int>[];
        while (out.length < 3) {
          final x = g.r.pick(idx);
          idx.remove(x);
          out.add(x);
        }
        g.s.eventData['trades'] = out;
      },
      forcedOnly: true, maxUses: 99, image: 'e14'),

  Ev('E15', const T('Kapıdaki Kedi', 'The Cat at the Hatch'),
      (g) => const T('Kapağın aralığından bir miyav. Sıska, gri, tek kulağı yırtık bir kedi. Can\'ın gözleri büyüdü.', 'A meow through the gap. A skinny grey cat with one torn ear. Jan\'s eyes went wide.'),
      (g) => [
            Opt('A', g.s.n('cat_food') > 0 ? const T('Mama ver', 'Give it cat food') : const T('Bir konserve paylaş', 'Share a can'), (g) {
              final sure = g.s.take('cat_food');
              if (!sure) g.lose('canned', 1);
              if (sure || g.r.chance(0.6)) {
                g.s.flags['cat'] = true;
                g.say(const T('Kedi kaldı. Can ona "Pilot" adını verdi. Fareler bu haberi beğenmedi.', 'The cat stayed. Jan named it "Pilot". The rats didn\'t like the news.'));
              } else {
                g.say(const T('Kedi yedi, yalandı ve gitti. Kediler böyledir.', 'The cat ate, licked its lips and left. Cats.'));
              }
            }, req: (g) => g.s.n('cat_food') > 0 || g.s.n('canned') > 0),
            Opt('B', const T('Kovala', 'Shoo it away'), (g) { g.sanity('can', -5); g.say(const T('Can kapağa uzun süre baktı.', 'Jan stared at the hatch for a long time.')); }),
          ],
      when: (g) => g.s.flags['cat'] != true && g.day >= 4, image: 'e15'),

  Ev('E16', const T('Drone Kutusu', 'The Drone Drop'),
      (g) => const T('Radyo: "Bu gece yardım kutuları bırakılacak." Gece yarısı bir vızıltı ve bahçede bir pat. Bir kutu, kapağa on adım uzakta.', 'Radio: "Aid boxes will be dropped tonight." At midnight, a buzz and a thump in the garden. A box, ten steps from the hatch.'),
      (g) => [
            Opt('A', const T('Maskeyle gidip al', 'Fetch it with the mask'), (g) {
              g.gain('water', 3); g.gain('fever_pills', 1);
              final who = ['kemal', 'selin', 'defne'].map((id) => g.able(id)).whereType<Char>().firstOrNull;
              if (who != null && g.r.chance(0.1)) {
                g.say(T('${_n(who.id).tr} dönüşte merdivende ayağını burktu.', '${_n(who.id).en} twisted an ankle on the ladder.'));
                g.sicken(who, ail: 'injured');
              }
            }, req: (g) => g.working('gas_mask'), hint: const T('Gaz maskesi', 'Gas mask')),
            Opt('B', const T('Bırak', 'Leave it'), (g) => g.say(const T('Sabah kutu yoktu. Birisi daha cesurdu.', 'By morning the box was gone. Someone else was braver.'))),
          ],
      forcedOnly: true, maxUses: 3, image: 'e16'),

  Ev('E17', const T('Soğuk Gece', 'A Cold Night'),
      (g) => const T('Beton gece boyunca soğuğu içine çekti. Nefesler buhar oldu. Can, Havuç\'u montunun içine soktu.', 'The concrete drank in the cold all night. Breath turned to mist. Jan tucked Carrot inside his jacket.'),
      (g) => [
            Opt('A', const T('Battaniyeleri paylaş', 'Share the blankets'), (g) { g.sanityAll(3); g.say(const T('Herkes bir köşesinden tuttu. Isındılar.', 'Everyone held a corner. They warmed up.')); }, req: (g) => g.s.n('blanket') > 0, hint: const T('Battaniye', 'Blankets')),
            Opt('B', const T('Sarılıp uyuyun', 'Huddle together'), (g) {
              g.sanityAll(2);
              for (final c in g.s.present) {
                if (g.r.chance(c.id == 'can' ? 0.15 : 0.1)) g.sicken(c);
              }
              g.say(const T('Bir yığın halinde uyudular. Kemal horladı.', 'They slept in one big pile. Kemal snored.'));
            }),
          ],
      when: (g) => g.day >= 8, image: 'e17'),

  Ev('E18', const T('Havuç Kayboldu', 'Carrot Is Missing'),
      (g) => const T('Can her yeri aradı. Ranzanın altını, kasanın içini, Kemal\'in botunu. Havuç yok. Alt dudağı titriyor.', 'Jan searched everywhere. Under the bunk, inside the crate, in Kemal\'s boot. No Carrot. His lower lip is trembling.'),
      (g) => [
            Opt('A', const T('Herkes arasın', 'Everyone searches'), (g) {
              g.sanityAll(-3); g.sanity('can', 13);
              g.say(const T('Dört saat sonra: havalandırma borusunun ağzında. "Hava alıyormuş."', 'Four hours later: in the mouth of the vent pipe. "He wanted some air."'));
            }),
            Opt('B', const T('Çoraptan yeni bir Havuç', 'Make a new Carrot from a sock'), (g) {
              g.s.take('havuc');
              if (g.r.chance(0.6)) {
                g.sanity('can', -5);
                g.say(const T('Can çorap tavşana "Havuç İki" dedi. Kabul etti. Şimdilik.', 'Jan called the sock rabbit "Carrot Two". He accepted it. For now.'));
                g.pend(g.day + 3, 'havuc_back');
              } else {
                g.sanity('can', -15);
                g.say(const T('"O Havuç değil." Can çorabı fırlattı.', '"That\'s not Carrot." Jan threw the sock.'));
                g.pend(g.day + 1, 'havuc_back');
              }
            }),
          ],
      when: (g) => _p(g, 'can') && g.s.n('havuc') > 0 && g.day >= 5, maxUses: 1, image: 'e18'),

  Ev('E19', const T('Tayın Tartışması', 'The Ration Row'),
      (g) => const T('Kemal: "Kural kural, gün aşırı." Selin: "Çocuklar her gün yemeli." Sesler yükseliyor. Can, Havuç\'un kulaklarını kapattı.', 'Kemal: "Rules are rules, every other day." Selin: "The kids need to eat daily." Voices rise. Jan covers Carrot\'s ears.'),
      (g) => [
            Opt('A', const T('Kemal haklı', 'Kemal is right'), (g) { g.sanity('selin', -10); g.sanity('kemal', 5); g.say(const T('Selin sustu. Ama tabakları biraz daha sert koydu.', 'Selin went quiet. But she set the bowls down a bit harder.')); }),
            Opt('B', const T('Selin haklı', 'Selin is right'), (g) { g.sanity('kemal', -10); g.sanity('selin', 5); g.say(const T('Kemal gözlüğünü sildi. Uzun uzun.', 'Kemal cleaned his glasses. For a long time.')); }),
            Opt('C', const T('Defne araya girsin', 'Defne steps in'), (g) {
              if (g.r.chance(0.5)) { g.sanityAll(5); g.say(const T('Defne ikisinin taklidini yaptı. Önce Can güldü, sonra herkes.', 'Defne did an impression of both. Jan laughed first, then everyone.')); }
              else { g.sanityAll(-5); g.say(const T('"Siz ikiniz hep böylesiniz!" Şimdi üç kişi kavga ediyor.', '"You two are always like this!" Now three people are fighting.')); }
            }, req: (g) => (g.s.here('defne')?.sanity ?? 0) >= 40, hint: const T('Defne sakin olmalı', 'Defne must be calm')),
          ],
      when: (g) => _p(g, 'kemal') && _p(g, 'selin') && (g.s.chars['kemal']!.sanity < 70 || g.s.chars['selin']!.sanity < 70), maxUses: 3, cooldown: 8, image: 'e19'),

  Ev('E20', const T('Defne\'nin Doğum Günü', 'Defne\'s Birthday'),
      (g) => const T('Selin takvime çizik atarken durdu. Bugün Defne on yedi oluyor. Defne bunu kimsenin hatırlamadığını sanıyor.', 'Selin stopped while marking the calendar. Today Defne turns seventeen. Defne thinks nobody remembered.'),
      (g) => [
            Opt('A', const T('Konserveden pasta yap', 'Make a cake from a can'), (g) {
              g.lose('canned', 1);
              g.sanity('defne', 20); g.sanityAll(5, except: 'defne');
              g.say(const T('Konserve şeftali, üstünde tek mum. Defne ağlamadı. Neredeyse.', 'Canned peaches with a single candle. Defne didn\'t cry. Almost.'));
            }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Çıkınca kutlarız', 'Celebrate when we\'re out'), (g) { g.sanity('defne', -10); g.say(const T('"Tabii," dedi Defne. "Çıkınca."', '"Sure," said Defne. "When we\'re out."')); }),
          ],
      when: (g) => g.day >= 10 && _p(g, 'defne'), maxUses: 1, image: 'e20'),

  Ev('E21', const T('Telsizdeki Ses', 'A Voice on the Walkie'),
      (g) => const T('Telsiz kendi kendine cızırdadı: "Orada kimse var mı? Biz… Çınar Sokak\'tayız."', 'The walkie crackled by itself: "Anyone out there? We\'re… on Çınar Street."'),
      (g) => [
            Opt('A', const T('Cevap ver', 'Answer'), (g) {
              final x = g.r.next();
              if (x < 0.5) {
                g.s.flags['rescue'] = (g.s.flags['rescue'] as int) + 1;
                g.say(const T('Başka bir aile. Konvoyun kuzey yolunu kullanacağını duymuşlar.', 'Another family. They heard the convoy will use the north road.'));
              } else if (x < 0.8) {
                g.say(const T('Sinyal gitti geldi, sonra hiç gelmedi.', 'The signal came and went, then never came back.'));
              } else {
                g.say(const T('"Neredesiniz? Adresinizi söyleyin." Kemal telsizi kapattı. Geç kaldı mı?', '"Where are you? Tell us your address." Kemal switched off. Too late?'));
                g.pend(g.day + 2, 'break_in');
              }
            }),
            Opt('B', const T('Sessiz kal', 'Stay silent'), (g) { g.sanity('kemal', -3); g.say(const T('Kemal bütün gece telsize baktı.', 'Kemal stared at the walkie all night.')); }),
          ],
      when: (g) => g.working('walkie'), image: 'e21'),

  Ev('E22', const T('Kapı Önünde Paket', 'A Parcel at the Hatch'),
      (g) => const T('Sabah kapağın üstünde naylona sarılı bir paket. Not yok, isim yok.', 'In the morning, a parcel wrapped in plastic sits on the hatch. No note, no name.'),
      (g) => [
            Opt('A', const T('İçeri al', 'Bring it in'), (g) {
              final x = g.r.next();
              if (x < 0.5) { g.gain('canned', 3); g.gain('water', 2); g.say(const T('Biri iyilik yapmış.', 'Someone did a good deed.')); }
              else if (x < 0.8) { g.say(const T('İçinde taş vardı. Ve bir gülen yüz çizimi.', 'Inside: rocks. And a smiley face drawing.')); }
              else {
                g.say(const T('Naylon gri tozla kaplıydı.', 'The plastic was coated in grey dust.'));
                final c = g.able('kemal') ?? (g.s.present.isEmpty ? null : g.s.present.first);
                if (c != null && g.r.chance(0.4)) g.sicken(c);
              }
            }),
            Opt('B', const T('Dokunma', 'Leave it'), (g) { g.sanity('defne', -5); g.say(const T('Ertesi sabah paket yoktu. Defne "Kesin pizzaydı," dedi.', 'Next morning it was gone. Defne said, "It was definitely pizza."')); }),
          ],
      when: (g) => g.day >= 4, maxUses: 2, image: 'e22'),

  Ev('E23', const T('Dede Kimdi?', 'Who Was Grandpa?'),
      (g) => const T('Can yatmadan sordu: "Dede bu sığınağı neden yaptı? Herkes ona güldü mü?"', 'At bedtime Jan asked, "Why did Grandpa build this bunker? Did everyone laugh at him?"'),
      (g) => [
            Opt('A', const T('Dedeyi anlat', 'Tell him about Grandpa'), (g) {
              g.sanity('can', 10);
              g.s.flags['zulaBoost'] = g.day;
              g.say(const T('Selin anlattı: dede her şeyi saklardı, "bir gün lazım olur" diye. Can ranzanın arkasındaki duvara uzun uzun baktı.', 'Selin told him: Grandpa hid everything, "it\'ll come in handy one day". Jan stared at the wall behind the bunk for a long time.'));
            }),
            Opt('B', const T('"Uyu artık"', '"Go to sleep"'), (g) { g.sanity('can', -5); g.say(const T('Can uyudu. Rüyasında dede vardı.', 'Jan slept. Grandpa was in his dream.')); }),
          ],
      when: (g) => _p(g, 'can') && (g.s.flags['zula'] as int) < 5 && g.day >= 5, maxUses: 2, image: 'e23'),

  Ev('E24', const T('Hastane Çağrısı', 'The Hospital Call'),
      (g) => const T('Radyo: "Devlet hastanesi gönüllü hemşire arıyor." Selin radyoyu kapatmadı. Kemal de kapatmasını söylemedi.', 'Radio: "The state hospital needs volunteer nurses." Selin didn\'t switch it off. Kemal didn\'t ask her to.'),
      (g) => [
            Opt('A', const T('Selin gitsin', 'Selin goes'), (g) {
              g.say(const T('"Malzeme de getiririm." Selin hırkasını ilikledi.', '"I\'ll bring supplies too." Selin buttoned her cardigan.'));
              g.startTrip('selin', 'hospital');
            }),
            Opt('B', const T('Burada kalsın', 'She stays'), (g) { g.sanity('selin', -10); g.say(const T('Selin o gece meslektaşlarını düşündü.', 'Selin thought about her colleagues all night.')); }),
          ],
      when: (g) => g.radioOn && g.cannotSend('selin') == null && g.day >= 8, maxUses: 1, image: 'e24'),

  Ev('E25', const T('Kontrol Ekibi', 'The Inspection Team'),
      (g) => const T('Kapakta resmî vuruşlar. Beyaz tulumlu iki kişi: "Belediye kontrolü. Açın lütfen."', 'Official knocks on the hatch. Two people in white suits: "Municipal inspection. Please open up."'),
      (g) => [
            Opt('A', const T('Kapağı aç', 'Open up'), (g) {
              final x = g.r.next();
              if (x < 0.6) { g.gain('water', 2); g.gain('vitamins', 1); g.say(const T('Kontrol bitti, yardım bıraktılar.', 'They checked everyone and left supplies.')); }
              else if (x < 0.85) { g.say(const T('Bir şeyler not alıp gittiler.', 'They took notes and left.')); }
              else {
                final weapon = ['rifle', 'axe', 'ammo_box'].where((x) => g.s.n(x) > 0).toList();
                if (weapon.isEmpty) { g.say(const T('Etrafa bakıp gittiler.', 'They looked around and left.')); }
                else { g.say(const T('"Bunu almamız gerekiyor." Yönetmelik.', '"We have to take this." Regulations.')); g.lose(g.r.pick(weapon), 1); }
              }
            }),
            Opt('B', const T('Açma', 'Don\'t open'), (g) { g.sanity('selin', -5); g.say(const T('Vuruşlar bir süre sürdü, sonra kesildi.', 'The knocking went on for a while, then stopped.')); }),
          ],
      when: (g) => g.day >= 10, maxUses: 2, image: 'e25'),

  Ev('E26', const T('Kova Taştı', 'The Bucket Overflows'),
      (g) => const T('Kova doldu. Bu cümlenin devamına gerek yok.', 'The bucket is full. No need to finish that sentence.'),
      (g) => [
            Opt('A', const T('Kemal maskeyle dışarı boşaltsın', 'Kemal empties it outside'), (g) {
              g.say(const T('Kemal kahraman gibi çıktı, kahraman gibi döndü. Kokusu kahraman gibi değildi.', 'Kemal went out a hero and came back a hero. He didn\'t smell like one.'));
              if (g.r.chance(0.1)) g.sicken(g.s.chars['kemal']!);
            }, req: (g) => g.able('kemal') != null && g.working('gas_mask'), hint: const T('Kemal ve gaz maskesi', 'Kemal and gas mask')),
            Opt('B', const T('Bekleyin', 'Wait'), (g) {
              g.s.flags['noToiletUntil'] = g.day + 1;
              g.say(const T('İki gün boyunca kimse derin nefes almadı.', 'For two days nobody took a deep breath.'));
            }),
          ],
      when: (g) => g.s.n('bucket') > 0 && g.day >= 6, maxUses: 2, image: 'e26'),

  Ev('E27', const T('Can\'ın Kâbusu', 'Jan\'s Nightmare'),
      (g) => const T('Can gece çığlıkla uyandı. "Gri adam kapıdaydı!" Havuç\'u o kadar sıkı tutuyor ki tavşanın tek gözü daha da büyüdü.', 'Jan woke up screaming. "The grey man was at the hatch!" He\'s holding Carrot so tight its one eye looks bigger.'),
      (g) => [
            Opt('A', const T('Masal kitabını oku', 'Read the storybook'), (g) { g.sanity('can', 15); g.sanity('selin', 5); g.say(const T('Üçüncü masalda Can uyudu. Selin dördüncüyü kendine okudu.', 'Jan fell asleep during the third story. Selin read the fourth to herself.')); }, req: (g) => g.working('storybook'), hint: const T('Masal kitabı', 'Storybook')),
            Opt('B', const T('Selin yanında uyusun', 'Selin sleeps beside him'), (g) {
              g.sanity('can', 5);
              final s = g.s.here('selin');
              if (s != null && s.level == 0) s.level = 1;
              g.say(const T('Can uyudu. Selin uyumadı.', 'Jan slept. Selin didn\'t.'));
            }, req: (g) => _p(g, 'selin'), hint: const T('Selin', 'Selin')),
            Opt('C', const T('Havuç nöbet tutsun', 'Carrot keeps watch'), (g) {
              if (g.r.chance(0.5)) { g.sanity('can', 10); g.say(const T('Havuç kapağa bakacak şekilde oturtuldu. İşe yaradı.', 'Carrot was set to face the hatch. It worked.')); }
              else { g.sanity('can', -5); g.say(const T('"Havuç da korkuyor." İşe yaramadı.', '"Carrot is scared too." It didn\'t work.')); }
            }, req: (g) => g.s.n('havuc') > 0, hint: const T('Havuç', 'Carrot')),
          ],
      when: (g) => _p(g, 'can') && g.day >= 3, maxUses: 2, image: 'e27'),

  Ev('E28', const T('Gece Müziği', 'Night Music'),
      (g) => const T('Defne gitarı kucağına aldı. "Bir tane çalabilir miyim? Sessizce?" Gitarın sessizi yoktur.', 'Defne picked up the guitar. "Can I play one? Quietly?" Guitars don\'t do quiet.'),
      (g) => [
            Opt('A', const T('Çalsın', 'Let her play'), (g) {
              g.sanityAll(10, except: 'defne'); g.sanity('defne', 15);
              g.s.flags['guitarNight'] = g.day;
              g.say(const T('Üç akor, bir şarkı. Kemal bile mırıldandı. Dışarıda biri duymuş olabilir.', 'Three chords, one song. Even Kemal hummed. Someone outside may have heard.'));
            }),
            Opt('B', const T('Bu gece değil', 'Not tonight'), (g) { g.sanity('defne', -10); g.say(const T('Defne gitarı yatağın altına itti.', 'Defne shoved the guitar under the bunk.')); }),
          ],
      when: (g) => g.working('guitar') && _p(g, 'defne'), maxUses: 2, image: 'e28'),

  Ev('E29', const T('Kemal\'in Sessizliği', 'Kemal\'s Silence'),
      (g) => const T('Kemal bütün sabah aynı vidayı söküp taktı. Kimseye bakmıyor. Gözlüğü cebinde.', 'Kemal has been unscrewing and screwing the same screw all morning. He won\'t look at anyone. His glasses are in his pocket.'),
      (g) => [
            Opt('A', const T('Selin konuşsun', 'Selin talks to him'), (g) { g.sanity('kemal', 15); g.sanity('selin', -5); g.say(const T('Fısıltıyla konuştular. Kemal ilk kez "Korkuyorum," dedi.', 'They talked in whispers. For the first time Kemal said, "I\'m scared."')); }, req: (g) => _p(g, 'selin'), hint: const T('Selin', 'Selin')),
            Opt('B', const T('Kendi hâline bırak', 'Leave him be'), (g) { g.sanity('kemal', -10); g.say(const T('Vida o gün kırk kez söküldü.', 'The screw came out forty times that day.')); }),
            Opt('C', const T('Can\'la tamircilik oynasın', 'Play repairman with Jan'), (g) { g.sanity('kemal', 10); g.sanity('can', 5); g.say(const T('Can usta, Kemal çırak. Havuç müşteri.', 'Jan the master, Kemal the apprentice. Carrot the customer.')); }, req: (g) => _p(g, 'can'), hint: const T('Can', 'Jan')),
          ],
      when: (g) => _p(g, 'kemal') && g.s.chars['kemal']!.sanity < 60, maxUses: 2, image: 'e29'),

  Ev('E30', const T('Kayıp Piyon', 'The Lost Pawn'),
      (g) => const T('Can avucunu açtı: kayıp piyon. "Havalandırmada buldum. Orada bir sürü şey var."', 'Jan opened his hand: the lost pawn. "Found it in the vent. There\'s loads of stuff in there."'),
      (g) => [
            Opt('A', const T('Ödül: ekstra yarım konserve', 'Reward: an extra half can'), (g) { g.lose('canned', 1); g.sanity('can', 10); g.s.flags['pawnLost'] = false; g.say(const T('Can konservenin yarısını Havuç\'la paylaştı.', 'Jan shared his half with Carrot.')); }, req: (g) => g.s.n('canned') > 0, hint: const T('Konserve', 'Canned food')),
            Opt('B', const T('Teşekkür et', 'Say thanks'), (g) { g.sanity('can', 3); g.s.flags['pawnLost'] = false; g.say(const T('Can piyonu tahtaya koydu, sonra onu vezir ilan etti.', 'Jan put the pawn back, then declared it a queen.')); }),
          ],
      when: (g) => g.s.flags['pawnLost'] == true && _p(g, 'can'), maxUses: 1, cooldown: 0, image: 'e30'),

  Ev('E31', const T('Konvoy', 'The Convoy'),
      (g) => const T('Uzaktan motor sesleri. Kuzey yolu. Radyonun söylediği gün. Kemal kapağın çarkına uzandı: "Ya şimdi, ya hiç."', 'Engines in the distance. The north road. The day the radio promised. Kemal reached for the hatch wheel: "Now or never."'),
      (g) => [
            Opt('A', const T('İşaret fişeğini at', 'Fire the flare'), (g) {
              g.s.take('flare');
              g.s.ending = g.rescueEnding();
              g.say(const T('Kırmızı bir ışık sisi yırttı. Motorlar durdu.', 'A red light tore through the fog. The engines stopped.'));
            }, req: (g) => g.s.n('flare') > 0, hint: const T('İşaret fişeği', 'Signal flare')),
            Opt('B', const T('Fenerle işaret ver', 'Signal with the flashlight'), (g) {
              g.s.take('batteries');
              g.s.ending = g.rescueEnding();
              g.say(const T('Kısa, uzun, kısa. Bir far iki kez yanıp söndü.', 'Short, long, short. A headlight blinked twice.'));
            }, req: (g) => g.lightAvailable, hint: const T('Fener ve pil', 'Flashlight and batteries')),
            Opt('C', const T('Saklan', 'Stay hidden'), (g) { g.sanityAll(-10); g.say(const T('Motor sesleri uzaklaştı. Kimse konuşmadı.', 'The engines faded. Nobody spoke.')); }),
          ],
      forcedOnly: true, maxUses: 1, image: 'e31'),

  Ev('E32', const T('İçerideki Yabancı', 'A Stranger Inside'),
      (g) => const T('Selin birini içeri almış: ıslak, titreyen bir kadın. "Sadece bir gece," diyor Selin. Kimse ona karşı çıkacak durumda değil.', 'Selin has let someone in: a wet, shivering woman. "Just one night," Selin says. Nobody has the strength to argue.'),
      (g) => [
            Opt('A', const T('Bir gece kalsın', 'She stays one night'), (g) {
              g.lose('canned', 2); g.lose('water', 2);
              if (g.r.chance(0.5)) {
                const gifts = ['candles', 'duct_tape', 'playing_cards', 'vitamins', 'batteries'];
                final it = g.r.pick(gifts);
                g.pend(g.day + 1, 'gift_item', {'item': it});
                g.say(const T('Sabah gitmişti. Yatağın üstüne bir şey bırakmıştı.', 'By morning she was gone. She\'d left something on the bunk.'));
              } else {
                g.say(const T('Sabah gitmişti. Teşekkür bile etmeden.', 'By morning she was gone. Without a thank you.'));
              }
              g.sanity('selin', 10);
            }),
            Opt('B', const T('Gitmesini söyle', 'Ask her to leave'), (g) { g.sanity('selin', -10); g.say(const T('Kadın gitti. Selin kapağın altında oturdu.', 'The woman left. Selin sat under the hatch.')); }),
          ],
      forcedOnly: true, maxUses: 3, image: 'e32'),
];

class _Trade {
  final Map<String, int> give, get;
  const _Trade(this.give, this.get);
}

const _trades = <_Trade>[
  _Trade({'canned': 2}, {'batteries': 3}),
  _Trade({'ammo_box': 1}, {'first_aid_kit': 3}),
  _Trade({'water': 2}, {'mask_filter': 3}),
  _Trade({'magazine': 3}, {'candles': 2}),
  _Trade({'rope': 1}, {'canned': 2}),
  _Trade({'guitar': 1}, {'walkie': 1}),
  _Trade({'canned': 3}, {'vitamins': 1}),
  _Trade({'playing_cards': 1}, {'matches': 5}),
  _Trade({'canned': 2}, {'radio_parts': 1}),
  _Trade({'batteries': 3}, {'canned': 2}),
];

T _tradeLabel(_Trade t) {
  String side(Map<String, int> m, bool tr) => m.entries.map((e) {
        final u = unitOf(e.key);
        final k = u > 1 ? (e.value / u).ceil() : e.value;
        return '$k ${tr ? itemName(e.key).tr : itemName(e.key).en}';
      }).join(' + ');
  return T('${side(t.give, true)} → ${side(t.get, true)}', '${side(t.give, false)} → ${side(t.get, false)}');
}
