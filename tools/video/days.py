# Shot list for Hold the Hatch Day 1-20 (from docs/video_senaryolari_20_gun.md)
# line: (speaker, EN text, TR subtitle)
# shot: dict(id, img (prompt key or reuse:<id>), refs [chars], lines, sfx, min)
STYLE = ("STYLE: hand-drawn 2D cartoon illustration in a dark-comedy graphic-novel style, slightly uneven thick black ink outlines, "
 "exaggerated proportions (large heads, lanky limbs, tired expressive eyes), flat cel shading with soft painted shadows, muted desaturated "
 "palette of concrete greys, olive greens, ochre and rust with occasional warm lamp light, subtle paper grain texture, cinematic vertical framing. "
 "No text, no letters, no logos, no watermark.")
BUNKER = ("Setting: cramped low-ceilinged 1970s concrete civil-defence bunker: two-tier rusty metal bunk bed, single bare hanging bulb, rusty ventilation pipe with a hand crank, "
 "metal shelves bolted to the wall, steel round hatch with a hand wheel in the ceiling and a metal ladder up to it, old rug, wooden crate.")
TOK = {
 'K': "KEMAL: tall thin slightly stooped man, 45, short salt-and-pepper hair with receding hairline, thick black mustache, thin rectangular glasses, olive-green work jacket over a grey t-shirt, leather tool belt, dark jeans, worn brown boots",
 'S': "SELIN: medium-height sturdy woman, 41, warm light-brown skin, dark brown curly hair in a messy bun with a pencil stuck in it, teal hospital scrubs top under a long beige knit cardigan, white sneakers, hospital ID lanyard",
 'D': "DEFNE: skinny teenage girl, 16, short choppy black bob with one dyed teal streak, freckles, oversized mustard-yellow hoodie with sleeves pulled over her hands, ripped black jeans, chunky white sneakers, wired earbuds hanging around her neck",
 'J': "JAN: small round-faced boy, 8, big curious eyes, messy light-brown hair with a cowlick, missing front tooth, green dinosaur-print t-shirt, red shorts, oversized yellow rain boots, always hugging a one-eyed grey plush rabbit",
 'ST': "STRANGER: tall gaunt man of unclear age, face hidden behind a battered rubber gas mask with round lenses, long dark-yellow rain poncho patched with duct tape, knitted grey beanie, fingerless gloves, never holding any weapon",
 'E': "EMIR: thin boy, 10, messy black hair, round black glasses, navy-blue puffer jacket, grey trousers, brown boots",
 'JU': "JUNKMAN: stocky middle-aged man with a huge grin and one gold tooth, grey stubble, red knitted beanie, olive military parka covered in pins and badges, fingerless gloves, wooden handcart piled with junk and tiny bells",
 'M': "MURAT: tired man in his forties, messy black hair greying at the temples, round black glasses, stubble, cloth mask pulled down under his chin, long dusty grey-brown coat",
 'T': "TAYFUN: lanky young man about 20, thin mustache, orange knitted beanie, patched denim jacket, scarf around his neck",
 'MI': "MINA: little girl, 6, asleep, wrapped in a patterned wool blanket, flushed cheeks",
}
ACT = {1: "Lighting: warm amber bulb light, cosy despite the concrete.",
       2: "Lighting: one step colder, tired bluish-grey shadows, weaker bulb.",
       3: "Lighting: cold desaturated palette, flickering dim bulb, deep shadows.",
       4: "Lighting: almost black, long silent shadows, only small pools of light."}
OUT = "Outside: grey disinfectant fog over a small-town street and garden, garden shed."
NOFAM = "No other people in the frame."

D = {}
# ---------------- Day 1 (clips only)
D[1] = dict(act=1, cast='KSDJ', episode=None, clips={
 'A': [dict(id='c1A', img="Close-up from inside the bunker looking up: Kemal's hand passes a small flashlight up through a narrow gap of the open round steel hatch into gloved hands of a stranger in a yellow poncho, grey fog above.", refs=['K','ST'],
      lines=[('N',"Kemal passed the light up through the gap. The stranger held it like something alive.","Kemal ışığı aralıktan yukarı uzattı. Yabancı onu canlı bir şeymiş gibi tuttu.")])],
 'B': [dict(id='c1B', img="Low angle close-up of the round steel ceiling hatch firmly shut, Kemal's hand turning the hand wheel, dust falling.", refs=['K'],
      lines=[('N',"Kemal turned the wheel. The knocking stopped. The waiting didn't.","Kemal çarkı çevirdi. Vuruşlar durdu. Bekleyiş durmadı.")])],
})

def sh(id, scene, refs, lines=(), sfx=(), var=None, inside=True, **kw):
    d = dict(id=id, scene=scene, refs=list(refs), lines=list(lines), sfx=list(sfx), var=var, inside=inside)
    d.update(kw); return d

# ---------------- Day 2 — Outside (cast K S D J)
D[2] = dict(act=1, title="Outside", shots=[
 sh('d02_01', "Morning inside the bunker seen from below: a thin blade of pale light leaks through the rim of the closed round ceiling hatch, quiet bunker, empty ladder.", [],
    [('N',"Day two. Whatever happened at the hatch last night, nobody mentioned it at breakfast.","Gün iki. Dün gece kapakta ne olduysa, kahvaltıda kimse ondan bahsetmedi.")]),
 sh('d02_02', "Breakfast on the wooden crate: Selin divides a single tin can of food into four small bowls with great care; Jan holds his spoon out to feed his one-eyed plush rabbit; Kemal watches deadpan; Defne slumped beside them.", ['S','J','K','D'],
    [('J',"Carrot says the soup is cold.","Havuç çorbanın soğuk olduğunu söylüyor."),('K',"Tell Carrot it isn't soup.","Havuç'a söyle, o çorba değil.")]),
 sh('d02_03', "Defne lying on the top bunk staring at the ceiling, wired earbuds in her ears, the cable running to a dead black phone on her chest, bored expression.", ['D'],
    [('N',"Defne's phone died on day one. Since then she'd been listening to nothing. Very loudly.","Defne'nin telefonu ilk gün öldü. O günden beri hiçbir şey dinliyordu. Çok yüksek sesle.")]),
 sh('d02_04', "Defne sitting up on the top bunk, one earbud pulled out, listening intently toward the ceiling, alert eyes.", ['D'],
    [('D',"That's the Yılmaz house. Their door's open.","Bu Yılmazların kapısı. Açık kalmış.")], sfx=['bang']),
 sh('d02_05', "Defne standing at the bottom of the ladder facing her parents Kemal and Selin, gesturing eagerly, pleading.", ['D','K','S'],
    [('D',"Their pantry was full, I've seen it. Blankets, books, water. Three houses away.","Kilerleri doluydu, gördüm. Battaniye, kitap, su. Üç ev ötede.")]),
 sh('d02_06', "Kemal with arms firmly crossed, stern; Selin beside him with her hand gently on his arm, persuading.", ['K','S'],
    [('K',"Absolutely not.","Kesinlikle hayır."),('S',"Kemal… she's the fastest of us.","Kemal… hepimizden hızlı."),('K',"That's exactly why she'd run straight into trouble.","İşte tam da bu yüzden belaya koşar.")]),
 sh('d02_07', "Defne crouched tying the laces of her chunky white sneakers, determined little smile.", ['D'],
    [('D',"I'll be back before the soup gets cold.","Çorba soğumadan dönerim."),('K',"It's not soup!","O çorba değil!")]),
 sh('d02_08', "Close-up of an open diary page with a hand-drawn ink map: three little houses, two fences and one empty street drawn as simple symbols, a pencil beside it, no writing.", [],
    [('N',"Three houses. Two fences. One empty street.","Üç ev. İki çit. Bir boş sokak.")]),
 sh('d02_09', "Choice moment: close-up of Defne's chunky white sneaker resting on the first rung of the metal ladder, the closed round hatch high above in a single beam of light.", [],
    [('N',"Everyone looked at the ladder, as if it might decide for them. A: Let her go. B: Forbid it. What would you do?","Herkes merdivene, karar verecekmiş gibi baktı. A: İzin ver. B: Yasakla. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d02_cA', "Jan holding out his one-eyed grey plush rabbit to Defne at the foot of the ladder; Defne, ready to go, gently pushes it back toward him with a soft smile.", ['J','D'],
    [('J',"Take Carrot. He's brave.","Havuç'u al. O cesurdur."),('D',"You keep him. Someone has to guard you.","Sende kalsın. Birinin seni koruması lazım."),('N',"And the hatch closed behind her.","Ve kapak arkasından kapandı.")])],
 'B': [sh('d02_cB', "Night exterior: grey fog over a quiet suburban street, three houses away a single small warm light glows in a dark window of a two-storey house.", [],
    [('N',"Defne said nothing. That was worse. That night, a small light blinked in the Yılmaz window.","Defne hiçbir şey demedi. Bu daha kötüydü. O gece Yılmazların penceresinde küçük bir ışık yanıp söndü.")], inside=False)],
})

D[3] = dict(act=1, title="The Neighbour's Boy", varname="Day 2 choice", shots=[
 sh('d03_0A', "Inside an abandoned neighbour's kitchen, open pantry doors with empty shelves, grey dust on the floor with a trail of small child's footprints leading to the door.", [],
    [('N',"The Yılmaz pantry was empty. But there were small footprints in the grey dust.","Yılmazların kileri boştu. Ama gri tozda küçük ayak izleri vardı.")], var='A', inside=False),
 sh('d03_0B', "reuse:d02_cB", [],
    [('N',"Nobody mentioned the light in the Yılmaz window. Everybody had seen it.","Yılmaz penceresindeki ışıktan kimse bahsetmedi. Herkes görmüştü.")], var='B'),
 sh('d03_01', "Kemal sweating as he turns the hand crank of the rusty ventilation pipe; Selin watches with arms folded, counting.", ['K','S'],
    [('N',"Day three. The family had a routine now. Mostly, they argued about the routine.","Gün üç. Ailenin artık bir düzeni vardı. Çoğunlukla bu düzen hakkında tartışıyorlardı."),('S',"That was eight turns.","Sekiz tur oldu."),('K',"Eight good ones.","Sekiz iyi tur.")]),
 sh('d03_02', "Kemal, Selin and Jan frozen mid-motion, all looking up at the round ceiling hatch, dust trickling from its rim.", ['K','S','J'],
    [('N',"Then came a knock. A small one.","Sonra bir vuruş geldi. Küçük bir vuruş.")], sfx=['soft_knock']),
 sh('d03_03', "View from inside looking up through the half-open round hatch: a thin boy, 10, with round glasses peers down from the grey fog, scared but brave.", ['E'],
    [('E',"I'm Emir. The Yılmaz boy. My parents… didn't come back.","Ben Emir. Yılmazların oğlu. Annemle babam… dönmedi.")]),
 sh('d03_04', "The boy at the hatch gap holding up two plastic water bottles and a folded paper map, hopeful.", ['E'],
    [('E',"I brought water. And a map. I can carry things.","Su getirdim. Bir de harita. Eşya taşıyabilirim.")]),
 sh('d03_05', "Kemal and Selin whispering close together at the foot of the ladder, worried faces, half in shadow.", ['K','S'],
    [('K',"Another mouth, Selin.","Bir boğaz daha, Selin."),('S',"He's ten, Kemal.","On yaşında, Kemal.")]),
 sh('d03_06', "Jan on tiptoe holding his one-eyed plush rabbit up toward the hatch, earnest face.", ['J'],
    [('J',"He can share Carrot. Carrot doesn't eat much.","Havuç'u paylaşabiliriz. Havuç pek yemez.")]),
 sh('d03_07', "Choice moment: close-up of Kemal's hand resting on the hatch hand wheel, hesitating, grey fog light leaking through the gap.", [],
    [('N',"Four could make it. Five, maybe not. Nobody wanted to be the one to say it. A: Let him in. B: Turn him away. What would you do?","Dört kişi dayanabilirdi. Beş, belki de değil. Bunu kimse söylemek istemedi. A: İçeri al. B: Geri çevir. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d03_cA', "The boy with round glasses climbing down the bunker ladder; at the bottom Jan proudly presents his one-eyed plush rabbit to him.", ['E','J'],
    [('N',"Emir climbed down. Jan introduced Carrot at once.","Emir aşağı indi. Jan hemen Havuç'u tanıttı."),('J',"He's in charge.","Burada o yönetir.")])],
 'B': [sh('d03_cB', "Close-up of Jan's sad face looking up as the round hatch above closes, a last sliver of grey light.", ['J'],
    [('N',"The hatch closed. Out in the fog, a small light stayed on all night. Jan didn't speak to anyone.","Kapak kapandı. Sisin içinde küçük bir ışık bütün gece yandı. Jan kimseyle konuşmadı.")])],
})

D[4] = dict(act=1, title="Jan's Fever", shots=[
 sh('d04_01', "Night, Jan in the lower bunk flushed red with fever, clutching his plush rabbit under his arm; Selin's hand on his forehead.", ['J','S'],
    [('N',"Day four. The fever came at midnight. Jan said Carrot had it first.","Gün dört. Ateş gece yarısı geldi. Jan, Havuç'un önce yakalandığını söyledi.")]),
 sh('d04_02', "Selin squinting at a thermometer under the bare bulb; Kemal leaning over her shoulder anxiously.", ['S','K'],
    [('S',"A hundred and three.","Otuz dokuz buçuk."),('K',"Is that bad?","Kötü mü?"),('S',"It's not good.","İyi değil.")]),
 sh('d04_03', "Selin at the open supply crate: empty boxes and one single small medicine box left.", ['S'],
    [('N',"Selin was a nurse. Which meant she knew exactly how much they didn't have.","Selin hemşireydi. Yani neyin eksik olduğunu tam olarak biliyordu.")]),
 sh('d04_04', "Kemal and Selin whispering over the supply crate, faces lit from below, tense.", ['K','S'],
    [('K',"If we use it now, what about next time?","Şimdi kullanırsak, bir dahaki sefere ne olacak?"),('S',"He's eight, Kemal. Next time is next time.","Sekiz yaşında, Kemal. Bir dahaki sefer, bir dahaki sefere.")]),
 sh('d04_05', "Kemal sitting on the edge of the bunk tucking the plush rabbit in beside sleepy feverish Jan, tender.", ['K','J'],
    [('K',"Carrot's on bed rest too. Doctor's orders.","Havuç da yatak istirahatinde. Doktor emri."),('J',"Carrot hates bed rest.","Havuç yatmaktan nefret eder.")]),
 sh('d04_06', "Choice moment: a single small medicine box on the wooden crate in one beam of light, darkness around.", [],
    [('N',"Medicine now, or medicine later. Both had a price. A: Give him medicine. B: Wait it out. What would you do?","İlaç şimdi ya da ilaç sonra. İkisinin de bedeli vardı. A: İlacı ver. B: Bekle. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d04_cA', "Selin bending over the bunk with a spoon of medicine; feverish Jan first holds up his plush rabbit to the spoon.", ['S','J'],
    [('J',"Carrot first.","Önce Havuç."),('S',"Carrot first.","Önce Havuç."),('N',"Selin did everything she could.","Selin elinden geleni yaptı.")])],
 'B': [sh('d04_cB', "Selin sitting awake beside the bunk in the dark, the bulb dimmed low, Jan asleep, long night.", ['S','J'],
    [('N',"They waited. Selin didn't sleep. Nobody else did either.","Beklediler. Selin uyumadı. Başka kimse de uyumadı.")])],
})

D[5] = dict(act=1, title="The Stranger Returns", varname="Day 1 choice", shots=[
 sh('d05_01', "Kemal, Selin and Jan frozen, all looking up at the round ceiling hatch, dust falling from it.", ['K','S','J'],
    [('N',"Day five. Three knocks. The same three knocks.","Gün beş. Üç vuruş. Aynı üç vuruş.")], sfx=['knock']),
 sh('d05_02', "View from inside up through the half-open round hatch: the masked stranger in the yellow poncho holds a small girl wrapped in a patterned blanket, grey fog behind.", ['STG','ST'],
    [], imgonly=True),
 sh('d05_02A', "reuse:d05_02", [], [('ST',"Your light got us to the church. Now… do you have medicine?","Işığın bizi kiliseye götürdü. Şimdi… ilacınız var mı?")], var='A'),
 sh('d05_02B', "reuse:d05_02", [], [('ST',"I'm not asking for light this time.","Bu sefer ışık istemiyorum.")], var='B'),
 sh('d05_03', "Close-up of a little girl's sleeping flushed face wrapped in a patterned wool blanket, cradled in gloved hands.", ['MI'],
    [('ST',"Her name is Mina. She's six. The fever won't come down.","Adı Mina. Altı yaşında. Ateşi düşmüyor.")]),
 sh('d05_04', "Selin on the ladder, one hand on a rung, looking back over her shoulder at the supply crate below.", ['S'],
    [('N',"Selin looked at the crate. Then at Jan. Then at the crate again.","Selin kasaya baktı. Sonra Jan'a. Sonra yine kasaya.")]),
 sh('d05_05', "Kemal and Selin face to face, close, tense argument in low voices.", ['K','S'],
    [('K',"We need it for us.","Bize lazım."),('S',"She needs it now.","Ona şimdi lazım.")]),
 sh('d05_06', "Jan looking up toward the hatch, holding his one-eyed plush rabbit out, hopeful.", ['J'],
    [('J',"Mina can borrow Carrot. Just for the fever.","Mina Havuç'u ödünç alabilir. Sadece ateşi için.")]),
 sh('d05_07', "Choice moment: an empty open gloved hand reaching down through the narrow gap of the round hatch, fog light.", [],
    [('N',"A: Give what we have. B: We have nothing to give. What would you do?","A: Elimizdekini ver. B: Verecek bir şeyimiz yok. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d05_cA', "Selin on the ladder passing a small cloth bundle up through the hatch gap into gloved hands.", ['S'],
    [('S',"Keep her cool. Water, every hour. Say it back.","Serin tut. Her saat su. Tekrarla."),('ST',"Every hour. I'll repay you.","Her saat. Borcumu ödeyeceğim.")])],
 'B': [sh('d05_cB', "Exterior: the stranger in the yellow poncho walking away into thick grey fog carrying the blanket-wrapped girl, seen from behind.", ['ST'],
    [('N',"He nodded. Understandingly. That was worse.","Anlayışla başını salladı. Bu daha kötüydü.")], inside=False)],
})

D[6] = dict(act=2, title="Night Owl", varname="radio", shots=[
 sh('d06_01', "Selin counting tin cans on the supply crate for the second time, lips moving; Kemal watching her worriedly from the bunk.", ['S','K'],
    [('N',"Day six. Selin started counting the cans twice. Kemal started counting Selin.","Gün altı. Selin konserveleri iki kez saymaya başladı. Kemal de Selin'i saymaya.")]),
 sh('d06_02A', "Midnight, Kemal hunched over an old portable radio on the crate, its small green dial light glowing on his face, others asleep in the dark.", ['K'],
    [('NO',"This is Night Owl. Is anybody out there? Anybody at all?","Burası Gece Kuşu. Orada kimse var mı? Herhangi biri?", {'fx':'radio','id':'no1'})], var='A'),
 sh('d06_02B', "Midnight, Kemal, Selin and Jan pressed close under the slightly opened round hatch, ears turned up, listening to a distant loudspeaker from the house across the foggy street.", ['K','S','J'],
    [('NO',"This is Night Owl. Is anybody out there? Anybody at all?","Burası Gece Kuşu. Orada kimse var mı? Herhangi biri?", {'fx':'far','ref':'no1'})], var='B'),
 sh('d06_03', "Extreme close-up of an old radio speaker grille with a faint green light, dust in the air, dark.", [],
    [('NO',"I've heard about a convoy. I'll be on the air all night. Stay with me.","Bir konvoy duydum. Bütün gece yayındayım. Benimle kalın.", {'fx':'radio'})]),
 sh('d06_04', "Kemal and Selin side by side in the dark on the lower bunk, faces barely lit, tired half-smiles.", ['K','S'],
    [('S',"Could be real.","Gerçek olabilir."),('K',"Could be a bored man with a microphone.","Mikrofonlu, canı sıkılmış bir adam da olabilir."),('S',"Then he's bored all night. So are we.","O zaman bütün gece sıkılacak. Biz de.")]),
 sh('d06_05', "Jan asleep hugging his one-eyed plush rabbit tightly; in the background Kemal and Selin sit awake in the gloom.", ['J','K','S'],
    [('N',"Sleep was the only thing they still had plenty of.","Bol bol sahip oldukları tek şey uykuydu.")]),
 sh('d06_06', "Choice moment: total darkness with one single small green radio light glowing in the middle.", [],
    [('N',"A: Listen all night. B: Sleep, save the batteries. What would you do?","A: Bütün gece dinle. B: Uyu, pilleri sakla. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d06_cA', "Dawn, Kemal with bleary eyes making a big chalk mark on the concrete wall, chalk scribbles that are not readable, old radio beside him.", ['K'],
    [('NO',"…day twenty. After dark.","…yirminci gün. Hava karardıktan sonra.", {'fx':'radio'}),('N',"Kemal wrote it on the wall. Then wrote it again, bigger.","Kemal bunu duvara yazdı. Sonra bir daha, daha büyük.")])],
 'B': [sh('d06_cB', "Everyone asleep in the bunks in the dark, Kemal, Selin and Jan, a tiny green radio light in the corner.", ['K','S','J'],
    [('N',"Everyone slept. Night Owl talked to nobody until morning.","Herkes uyudu. Gece Kuşu sabaha kadar kimseyle konuşmadı.")])],
})

D[7] = dict(act=2, title="The Drone Drop", shots=[
 sh('d07_01', "Jan proudly wearing a folded newspaper party hat, arms raised; Kemal and Selin slumped tired on the bunk behind him.", ['J','K','S'],
    [('N',"Day seven. A week underground. Jan declared it a holiday. Nobody had the energy to argue.","Gün yedi. Yer altında bir hafta. Jan bunu bayram ilan etti. Kimsenin tartışacak hali yoktu.")]),
 sh('d07_02', "Night exterior: a grey foggy back garden, a small parachute aid box has just landed on the grass about ten steps from a wooden garden shed.", [],
    [('N',"A buzz. A thump. A council aid box, ten steps from the hatch.","Bir vızıltı. Bir gümleme. Belediyenin yardım kutusu, kapaktan on adım ötede.")], sfx=['drone'], inside=False),
 sh('d07_03', "Kemal peering out through the narrow gap of the round hatch, only his glasses and mustache visible, eyes on something outside.", ['K'],
    [('K',"Water. Medicine. Maybe.","Su. İlaç. Belki.")]),
 sh('d07_04', "Selin standing below the hatch looking up at the gap toward the dark street, uneasy.", ['S'],
    [('S',"Maybe somebody else is watching it too.","Belki başka biri de onu izliyordur.")]),
 sh('d07_05', "Jan at the foot of the ladder, eyes shining with excitement, hugging his one-eyed plush rabbit.", ['J'],
    [('J',"It's a present. From the sky.","Bu bir hediye. Gökten.")]),
 sh('d07_06', "Choice moment: exterior night, the aid box alone under a single cone of light in thick grey fog.", [],
    [('N',"Ten steps out. Ten steps back. In the dark, that's a long way. A: Go and get it. B: Leave it. What would you do?","On adım gidiş. On adım dönüş. Karanlıkta bu uzun bir yol. A: Git, al. B: Bırak. Sen olsan ne yapardın?")], hold=1.2, inside=False),
], clips={
 'A': [sh('d07_cA', "Night exterior, from behind: a hooded silhouette drags a parachute aid box through the grey fog toward a garden shed; at the far end of the street three shadowy figures holding crowbars.", [],
    [('N',"The box came back. On the way, three shadows at the end of the street. Carrying crowbars.","Kutu geldi. Yolda, sokağın sonunda üç gölge. Ellerinde levyeler.")], inside=False)],
 'B': [sh('d07_cB', "Morning exterior: an empty flattened patch in the grey grass where the box had been, drag marks leading away into fog.", [],
    [('N',"By morning the box was gone. Someone else was braver.","Sabaha kutu gitmişti. Başka biri daha cesurdu.")], inside=False)],
})

D[8] = dict(act=2, title="The Wandering Junkman", shots=[
 sh('d08_01', "Kemal and Selin looking up at the round ceiling hatch, puzzled, heads tilted, listening.", ['K','S'],
    [('N',"Day eight. Bells. Little ones. Coming down the street.","Gün sekiz. Çanlar. Küçük çanlar. Sokaktan geliyor.")], sfx=['bells']),
 sh('d08_02', "View from inside looking up through the half-open round hatch: a grinning junkman with a gold tooth leans over the gap, his junk handcart with little bells behind him in the fog.", ['JU'],
    [('JU',"Good day, neighbours! Just one item on the menu today. The convoy's route.","İyi günler komşular! Bugün menüde tek bir şey var. Konvoyun güzergâhı.")]),
 sh('d08_03', "The grinning junkman at the hatch gap holding up five fingers, eyebrows raised.", ['JU'],
    [('JU',"Five cans. Cheaper than walking the wrong road.","Beş konserve. Yanlış yolda yürümekten ucuz.")]),
 sh('d08_04', "Kemal at the foot of the ladder, arms crossed, sceptical glare upward.", ['K'],
    [('K',"And if you're lying?","Ya yalan söylüyorsan?"),('JU',"Then I'm a liar with five cans. Everybody wins. Mostly me.","O zaman beş konservesi olan bir yalancıyım. Herkes kazanır. En çok da ben.")]),
 sh('d08_05', "Selin at the supply crate counting a short row of tin cans with her finger.", ['S'],
    [('N',"Five cans was five meals. A road was… a road.","Beş konserve beş öğündü. Bir yol ise… bir yoldu.")]),
 sh('d08_06', "Choice moment: five tin cans lined up side by side on the rim of the round hatch, fog behind.", [],
    [('N',"A: Buy the route. B: Just trade. What would you do?","A: Güzergâhı satın al. B: Sadece takas yap. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d08_cA', "Tin cans passing up through the hatch gap into the junkman's gloves; he leans down close and whispers with a hand cupped to his mouth.", ['JU'],
    [('N',"He leaned in and whispered a road. Whether it was real, only the convoy knew.","Eğildi ve bir yol fısıldadı. Gerçek olup olmadığını yalnızca konvoy biliyordu.")])],
 'B': [sh('d08_cB', "The grinning junkman passing batteries and a small medicine box down through the hatch gap.", ['JU'],
    [('JU',"The route? Next time, neighbours.","Güzergâh mı? Bir dahaki sefere, komşular.")], sfx_after=['bells_fade'])],
})

D[9] = dict(act=2, title="Defne's Birthday", shots=[
 sh('d09_01', "Selin at a paper wall calendar with a pencil, pausing halfway through marking a day, realisation on her face.", ['S'],
    [('N',"Day nine. Selin stopped halfway through marking the calendar.","Gün dokuz. Selin takvime çentik atarken yarıda durdu.")]),
 sh('d09_02', "Selin whispering into Kemal's ear, Kemal's eyebrows shooting up in surprise.", ['S','K'],
    [('S',"It's the ninth. She's seventeen today.","Bugün dokuzu. On yedi yaşına girdi."),('K',"Today? Down here?","Bugün mü? Burada mı?")]),
 sh('d09_03', "Defne lying on the top bunk with her back turned to the room, facing the wall, hood up.", ['D'],
    [('N',"Defne was pretending nobody remembered. She was very good at it.","Defne kimsenin hatırlamadığını varsayıyordu. Bunda çok iyiydi.")]),
 sh('d09_04', "Jan leaning in to whisper into the ear of his one-eyed plush rabbit, conspiratorial grin.", ['J'],
    [('J',"Carrot wants to sing. Carrot can't sing.","Havuç şarkı söylemek istiyor. Havuç şarkı söyleyemez.")]),
 sh('d09_05', "Kemal looking at the shelf where one last can of peaches stands alone, Selin beside him.", ['K','S'],
    [('K',"Peaches. The last good can.","Şeftali. Son güzel konserve."),('S',"Then it's a good day for it.","O zaman tam günü.")]),
 sh('d09_06', "Choice moment: an unopened can of peaches next to a single unlit candle on the wooden crate, one beam of light.", [],
    [('N',"A party in a bunker. Or a promise for later. A: Improvise a cake. B: Celebrate when we're out. What would you do?","Sığınakta bir parti. Ya da sonrası için bir söz. A: Doğaçlama bir pasta yap. B: Çıkınca kutlarız. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d09_cA', "Candlelight: an opened can of peaches with one lit candle stuck in it; Defne's face glowing, trying not to cry; Kemal, Selin and Jan singing around her.", ['D','K','S','J'],
    [('N',"Canned peaches. One candle. Defne didn't cry. Almost.","Konserve şeftali. Tek mum. Defne ağlamadı. Neredeyse.")])],
 'B': [sh('d09_cB', "Defne on the top bunk turning back to face the wall, shoulders hunched.", ['D'],
    [('D',"Sure. When we're out.","Tabii. Çıkınca.")])],
})

D[10] = dict(act=2, title="News for Emir", varname="Emir inside", shots=[
 sh('d10_01', "Chalk tally marks on the concrete wall, ten of them, the bare bulb flickering above.", [],
    [('N',"Day ten. Halfway. Kemal said it out loud once, then never again.","Gün on. Yarı yol. Kemal bunu bir kez yüksek sesle söyledi, sonra bir daha hiç.")]),
 sh('d10_02', "A folded paper note falling through the narrow gap of the round hatch, caught in a thin beam of light.", [],
    [('N',"A folded note fell through the gap.","Aralıktan katlanmış bir not düştü.")]),
 sh('d10_03A', "The boy with round glasses holding an unfolded paper note with both trembling hands, eyes wide with hope, inside the bunker.", ['E'],
    [('E',"That's my dad's handwriting. He's at the town hall. He's looking for me!","Bu babamın el yazısı. Belediyede. Beni arıyor!")], var='A'),
 sh('d10_03B', "Selin reading an unfolded paper note under the bulb, worried; behind her through the hatch gap far away in the fog, a small silhouette in a lit window.", ['S'],
    [('S',"\"Has anyone seen my son Emir? Murat Yılmaz. Town hall.\"","\"Oğlum Emir'i gören oldu mu? Murat Yılmaz. Belediye.\""),('N',"Three houses down, Emir was still alone.","Üç ev ötede, Emir hâlâ yalnızdı.")], var='B'),
 sh('d10_04', "Kemal and Selin bent over the paper note on the crate, serious, lit from below.", ['K','S'],
    [('K',"Anyone could have written that. And anyone could read our answer.","Bunu herkes yazmış olabilir. Cevabımızı da herkes okuyabilir."),('S',"Anyone could also be his father.","Herkes onun babası da olabilir.")]),
 sh('d10_05', "Choice moment: a pencil and a blank sheet of paper on the wooden crate in a single beam of light.", [],
    [('N',"A: Write back and tell him where. B: Let's wait for now. What would you do?","A: Cevap yaz ve yerini söyle. B: Şimdilik bekleyelim. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d10_cA', "Night: Kemal's arm reaching out of the hatch gap placing a folded paper under a stone on the ground beside the hatch.", ['K'],
    [('N',"The reply was rewritten three times. Kemal weighted it down with a stone.","Cevap üç kez yeniden yazıldı. Kemal üstüne bir taş koydu.")])],
 'B': [sh('d10_cB', "Kemal sitting at the crate staring at a blank sheet of paper, pencil untouched.", ['K'],
    [('K',"What if the wrong people read it?","Ya yanlış kişiler okursa?"),('N',"Nobody had an answer.","Kimsenin cevabı yoktu.")])],
})

D[11] = dict(act=3, title="Grandpa's Diary", shots=[
 sh('d11_01', "Jan squeezing out of a narrow gap behind the metal shelves, dusty, holding up an old leather-bound notebook triumphantly.", ['J'],
    [('N',"Day eleven. At the very bottom of Grandpa's stash, Jan found a diary. Nineteen seventy-four.","Gün on bir. Dedenin zulasının en dibinde Jan bir günlük buldu. Bin dokuz yüz yetmiş dört.")]),
 sh('d11_02', "Close-up of the back cover of an old open diary with a hand-drawn ink sketch of a garden shed and a big X mark, no writing.", [],
    [('N',"On the back cover, a sketch. The garden shed. And an X.","Arka kapakta bir kroki. Bahçe kulübesi. Ve bir çarpı.")]),
 sh('d11_03', "Selin holding the old diary open at the last page by candlelight, thoughtful.", ['S'],
    [('S',"The last page says one thing. \"Behind the wall.\"","Son sayfada tek bir şey yazıyor. \"Duvarın arkasında.\"")]),
 sh('d11_04', "Kemal looking up at the round ceiling hatch, rubbing his mustache, wry.", ['K'],
    [('K',"Grandpa hid things the way other people breathe.","Dede bir şeyleri, başkalarının nefes alması gibi saklardı.")]),
 sh('d11_05', "Selin and Kemal face to face in dim candlelight, serious.", ['S','K'],
    [('S',"The shed means going up. At night.","Kulübe, yukarı çıkmak demek. Gece."),('K',"Everything means going up now.","Artık her şey yukarı çıkmak demek.")]),
 sh('d11_06', "Choice moment: an open old diary on the wooden crate beside a candle, the round hatch dark above.", [],
    [('N',"One secret up there, in the dark. One right here, on paper. A: Go to the shed tonight. B: Keep reading the diary. What would you do?","Bir sır yukarıda, karanlıkta. Biri tam burada, kâğıtta. A: Bu gece kulübeye git. B: Günlüğü okumaya devam et. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d11_cA', "Night inside a wooden garden shed: a dim lamp-lit silhouette prying up a floorboard, old sketch paper beside it, fog at the window.", [],
    [('N',"Someone climbed out at midnight, with a lamp and Grandpa's sketch.","Biri gece yarısı bir lamba ve dedenin krokisiyle dışarı çıktı.")], inside=False)],
 'B': [sh('d11_cB', "Selin reading the old diary aloud by candlelight, Kemal and Jan gathered close around her listening.", ['S','K','J'],
    [('S',"\"Three nights down here. I wasn't scared.\" He underlined it twice.","\"Burada üç gece. Korkmadım.\" İki kez altını çizmiş."),('N',"Nobody believed him. Everybody needed to.","Kimse ona inanmadı. Herkesin inanmaya ihtiyacı vardı.")])],
})

D[12] = dict(act=3, title="Three with Crowbars", shots=[
 sh('d12_01', "Kemal, Selin and Jan staring up at the concrete ceiling in fear, dust trembling down.", ['K','S','J'],
    [('N',"Day twelve. Footsteps above. More than one pair.","Gün on iki. Yukarıda ayak sesleri. Birden fazla.")], sfx=['steps']),
 sh('d12_02', "View from below of the round steel hatch: the tip of a crowbar wedged into the narrow gap, grey light.", [],
    [('V',"Someone's down there. I can smell the soup.","Aşağıda biri var. Çorba kokusunu alıyorum.")], sfx=['scrape']),
 sh('d12_03', "Kemal, Selin and Jan pressed against the concrete wall, Kemal in front with arms out protectively.", ['K','S','J'],
    [('K',"Three of them. One of me.","Onlar üç kişi. Ben bir."),('S',"Two of us.","Biz iki.")]),
 sh('d12_04', "Jan squeezing his one-eyed plush rabbit tightly, scared eyes.", ['J'],
    [('J',"Carrot's scared.","Havuç korkuyor."),('K',"Carrot's allowed.","Havuç korkabilir.")]),
 sh('d12_05', "Kemal clearing his throat, fist to his mouth, puffing up his chest, comically trying to look big.", ['K'],
    [('N',"Kemal had a deep voice. He had never used it for anything but football.","Kemal'in kalın bir sesi vardı. Onu futbol dışında hiç kullanmamıştı.")]),
 sh('d12_06', "Choice moment: the crowbar tip in the hatch gap lit by a single cold beam.", [],
    [('N',"A: Bluff. B: Pay the toll. What would you do?","A: Blöf yap. B: Haracı öde. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d12_cA', "Kemal at the bottom of the ladder with his chest puffed out, shouting up at the hatch, veins on his neck, comically brave.", ['K'],
    [('K',"I'm counting to three. One…","Üçe kadar sayıyorum. Bir…")])],
 'B': [sh('d12_cB', "Tin cans being passed up through the narrow hatch gap into a rough gloved hand.", [],
    [('N',"The cans went out through the gap. The crowbars left. For now.","Konserveler aralıktan çıktı. Levyeler gitti. Şimdilik.")])],
})

D[13] = dict(act=3, title="Emir's Father", varname="Emir inside", shots=[
 sh('d13_01', "Kemal, Selin and Jan looking up warily at the round ceiling hatch, nobody moving.", ['K','S','J'],
    [('N',"Day thirteen. A gentle knock. Nobody trusted gentle anymore.","Gün on üç. Nazik bir vuruş. Artık kimse nazikliğe güvenmiyordu.")], sfx=['soft_knock']),
 sh('d13_02A', "View from inside: through the half-open round hatch a tired man in a dusty long coat with a cloth mask pulled down looks down; at the foot of the ladder the boy with round glasses stands frozen, staring up.", ['M','E'],
    [('M',"I'm Murat Yılmaz. For keeping my son safe…","Ben Murat Yılmaz. Oğlumu koruduğunuz için…")], var='A'),
 sh('d13_02B', "View from inside looking up through the half-open round hatch: a tired man in a dusty long coat, and beside him the boy with round glasses waving down happily, grey fog.", ['M','E'],
    [('M',"I'm Murat Yılmaz. I found Emir. Three houses down.","Ben Murat Yılmaz. Emir'i buldum. Üç ev ötede.")], var='B'),
 sh('d13_03', "The tired man in the dusty coat at the hatch gap pointing off to the north, determined.", ['M'],
    [('M',"There's a church shelter on the north side. We're going tonight.","Kuzeyde bir kilise sığınağı var. Bu gece gidiyoruz.")]),
 sh('d13_04', "Jan and the boy with round glasses on either side of the hatch gap, Jan offering his one-eyed plush rabbit up toward him.", ['J','E'],
    [('J',"You can take Carrot. For the road.","Havuç'u alabilirsin. Yol için."),('E',"Carrot belongs here.","Havuç'un yeri burası.")]),
 sh('d13_05', "Selin and Kemal at the bottom of the ladder, dusk light fading through the gap.", ['S','K'],
    [('S',"It's getting dark. The road won't be safer.","Hava kararıyor. Yol daha güvenli olmayacak."),('K',"Neither are we.","Biz de değiliz.")]),
 sh('d13_06', "Choice moment: two small hands, one on each side of the narrow hatch gap, almost touching.", [],
    [('N',"A: Let them go on their way. B: Ask them to stay the night. What would you do?","A: Yollarına gitsinler. B: Geceyi burada geçirmelerini iste. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d13_cA', "The boy with round glasses leaning down through the hatch gap whispering into Jan's ear; a small backpack resting on the hatch rim.", ['E','J'],
    [('N',"Emir whispered something to Jan. Jan never told anyone what.","Emir Jan'a bir şey fısıldadı. Jan ne olduğunu hiç kimseye söylemedi.")])],
 'B': [sh('d13_cB', "Candlelight inside the bunker: the tired man in the dusty coat drawing a route on a paper map with a pencil, Kemal watching.", ['M','K'],
    [('M',"If the convoy comes this way, wait here.","Konvoy bu yoldan gelirse, burada bekleyin.")])],
})

D[14] = dict(act=3, title="Behind the Wall", shots=[
 sh('d14_01', "Selin reading the old diary by candlelight, finger on a line.", ['S'],
    [('S',"\"The wall behind the bunk is a single row of bricks.\"","\"Ranzanın arkasındaki duvar tek sıra tuğla.\"")]),
 sh('d14_02', "Kemal knocking with his knuckles on the brick wall behind the bunk, ear close to it, surprised.", ['K'],
    [('N',"Day fourteen. Kemal knocked. The wall knocked back. Hollow.","Gün on dört. Kemal vurdu. Duvar karşılık verdi. Boş.")], sfx=['hollow']),
 sh('d14_03', "Kemal holding a chisel and hammer, looking at Selin; Selin pointing at the low ceiling.", ['K','S'],
    [('K',"Grandpa built it. Grandpa hid something in it.","Dede yaptı. Dede içine bir şey sakladı."),('S',"Grandpa also built it to hold the ceiling up.","Dede onu tavanı tutsun diye de yaptı.")]),
 sh('d14_04', "Jan with his ear pressed flat to the brick wall, eyes wide with imagination, plush rabbit too.", ['J'],
    [('J',"Carrot says there's a room in there. With a dragon.","Havuç orada bir oda olduğunu söylüyor. Ejderhalı.")]),
 sh('d14_05', "Wide shot of the cramped bunker, Kemal, Selin and Jan all standing staring at one brick wall.", ['K','S','J'],
    [('N',"Two weeks underground. Even a wall had started to look like a door.","Yer altında iki hafta. Bir duvar bile kapı gibi görünmeye başlamıştı.")]),
 sh('d14_06', "Choice moment: Kemal's open palm pressed against old bricks in a single beam of light.", [],
    [('N',"A: Open the wall. B: Leave it shut. What would you do?","A: Duvarı aç. B: Kapalı bırak. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d14_cA', "Bricks pulled out of a wall in a cloud of dust revealing a tiny hidden cubby: dusty old bottles, a red emergency flare and a sealed envelope, no writing.", [],
    [('N',"Behind it, a room the size of a wardrobe. And a letter, in Grandpa's handwriting.","Arkasında gardırop büyüklüğünde bir oda. Ve dedenin el yazısıyla bir mektup.")])],
 'B': [sh('d14_cB', "Night, Jan alone with his ear against the brick wall, hugging his plush rabbit, the bulb very dim.", ['J'],
    [('N',"Kemal and Selin had their first real fight. Jan kept his ear to that wall for a week.","Kemal ile Selin ilk gerçek kavgalarını ettiler. Jan bir hafta boyunca kulağını o duvardan ayırmadı.")])],
})

D[15] = dict(act=3, title="The Injured Junkman", shots=[
 sh('d15_01', "Kemal and Selin looking up at the hatch, worried, listening.", ['K','S'],
    [('N',"Day fifteen. The bells came. Slower than before.","Gün on beş. Çanlar geldi. Eskisinden yavaş.")], sfx=['bells_slow']),
 sh('d15_02', "Exterior by the garden shed hatch: the junkman slumped against the open hatch, one leg stretched out bandaged badly, his junk handcart tipped over in the grey fog.", ['JU'],
    [('JU',"No sales today, neighbours. The leg won't hold me.","Bugün satış yok, komşular. Bacağım beni taşımıyor.")], inside=False),
 sh('d15_03', "Close-up of the junkman's tired weak grin with the gold tooth, sweat on his brow.", ['JU'],
    [('JU',"Don't suppose you take IOUs.","Senet kabul etmiyorsunuzdur herhalde.")]),
 sh('d15_04', "Selin at the bottom of the ladder with a first-aid roll in hand, looking at Kemal for approval.", ['S','K'],
    [('S',"I can wrap that in five minutes.","Onu beş dakikada sarabilirim."),('K',"And if it's not just his leg?","Ya sorun yalnızca bacağı değilse?")]),
 sh('d15_05', "View through the narrow hatch gap: thick grey fog, faint silhouettes of houses far away.", [],
    [('N',"Half the town was sick. The other half was pretending not to be.","Kasabanın yarısı hastaydı. Diğer yarısı değilmiş gibi yapıyordu.")], sfx=['coughs']),
 sh('d15_06', "Choice moment: the junkman's face in the hatch gap, not smiling for once, cold light.", ['JU'],
    [('N',"A: Patch him up. B: Close the hatch. What would you do?","A: Yarasını sar. B: Kapağı kapat. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d15_cA', "Selin's arms reaching out through the hatch gap wrapping a clean bandage around the junkman's leg.", ['S','JU'],
    [('JU',"Thank you.","Teşekkürler."),('N',"For the first time, the junkman said it without a grin.","Hurdacı bunu ilk kez sırıtmadan söyledi.")])],
 'B': [sh('d15_cB', "Exterior: the tipped-over junk handcart and a limping silhouette moving away into thick grey fog.", [],
    [('N',"The bells faded slowly. Nobody spoke at dinner.","Çanlar yavaş yavaş kayboldu. Akşam yemeğinde kimse konuşmadı.")], sfx=['bells_fade'], inside=False)],
})

D[16] = dict(act=4, title="Men in Uniform", shots=[
 sh('d16_01', "Almost completely dark bunker, only the outlines of the bunk and ladder, faint glint of eyes.", [],
    [('N',"Day sixteen.","Gün on altı.")], sfx=['boots'], min=4.0),
 sh('d16_02', "View from below of the round steel hatch: a harsh white flashlight beam stabbing down through the narrow gap into darkness.", [],
    [('P1',"Police! Hand over your weapons and come up slowly.","Polis! Silahlarınızı verin ve yavaşça yukarı çıkın.")]),
 sh('d16_03', "Kemal on the ladder squinting into a harsh flashlight beam, hand shielding his eyes.", ['K'],
    [('K',"We don't have weapons.","Silahımız yok."),('P2',"Then you've got nothing to worry about.","O zaman endişelenecek bir şey yok.")]),
 sh('d16_04', "Extreme close-up at the hatch gap: only a flashlight and a dark sleeve visible, no face, no badge.", [],
    [('N',"A torch. A voice. A sleeve. Whether there was a uniform, nobody could see.","Bir fener. Bir ses. Bir kol. Üniforma var mıydı, kimse göremedi.")]),
 sh('d16_05', "In the dark, Jan whispering into the ear of his one-eyed plush rabbit, Kemal's silhouette nearby.", ['J','K'],
    [('J',"Are they the good ones?","Bunlar iyiler mi?")], post=1.4),
 sh('d16_06', "Choice moment: a circle of flashlight beam on the bunker floor rug, darkness all around.", [],
    [('N',"A: Ask for ID. B: Don't answer. What would you do?","A: Kimlik iste. B: Cevap verme. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d16_cA', "Kemal calling upward from the ladder while a flashlight beam stays perfectly still on him.", ['K'],
    [('K',"Badge number?","Sicil numarası?"),('N',"Then everyone listened very hard.","Sonra herkes çok dikkatle dinledi.")])],
 'B': [sh('d16_cB', "Kemal and Jan holding their breath in the dark corner while a flashlight beam sweeps slowly across the floor.", ['K','J'],
    [('N',"Nobody breathed. The torch looked for a long time.","Kimse nefes almadı. Fener uzun süre aradı.")])],
})

D[17] = dict(act=4, title="The Junkman's Debt", varname="helped on Day 15", shots=[
 sh('d17_01', "Kemal, Selin and Jan in the dark looking up at the hatch, faint hope.", ['K','S','J'],
    [('N',"Day seventeen. Bells.","Gün on yedi. Çanlar.")], sfx=['bells']),
 sh('d17_02A', "View from inside looking up through the open round hatch: the junkman leaning on a walking cane lowers a full wooden crate on a rope, grinning, fog.", ['JU'],
    [('JU',"Here to pay my debt. With interest.","Borcumu ödemeye geldim. Faiziyle.")], var='A'),
 sh('d17_02B', "View from inside looking up through the half-open round hatch: a lanky young man in an orange beanie pushing the junkman's handcart, leaning in.", ['T'],
    [('T',"My boss is on the mend. He wanted me to tell you something.","Patronum iyileşiyor. Size bir şey söylememi istedi.")], var='B'),
 sh('d17_03', "Selin and Kemal exchanging a look in the dim light, small surprised smiles.", ['S','K'],
    [('S',"People still keep promises.","İnsanlar hâlâ sözlerini tutuyor."),('K',"Some people.","Bazıları.")]),
 sh('d17_04', "Jan waving the paw of his one-eyed plush rabbit up at the hatch gap.", ['J'],
    [('J',"Carrot says hi.","Havuç selam söylüyor.")]),
 sh('d17_05A', "Choice moment: a full wooden crate of supplies sitting on the rim of the hatch, single beam of light.", [],
    [('N',"A: Thank him. B: Give half back. What would you do?","A: Teşekkür et. B: Yarısını geri ver. Sen olsan ne yapardın?")], var='A', hold=1.2),
 sh('d17_05B', "Choice moment: a young man's hand resting on the rim of the hatch gap, single beam of light.", [],
    [('N',"A: Thank him. B: Close the hatch. What would you do?","A: Teşekkür et. B: Kapağı kapat. Sen olsan ne yapardın?")], var='B', hold=1.2),
], clips={
 'A': [sh('d17_cA', "Selin's hand reaching up through the hatch gap and shaking a gloved hand warmly.", ['S'],
    [('S',"Thank you.","Teşekkürler."),('N',"He leaned in and whispered where the convoy stops.","Eğildi ve konvoyun nerede durduğunu fısıldadı.")])],
 'B1': [sh('d17_cB1', "Selin on the ladder pushing half of the supply crate back up through the hatch.", ['S'],
    [('S',"You need it too.","Sana da lazım."),('N',"For the first time, the junkman had nothing to say.","Hurdacı ilk kez söyleyecek bir şey bulamadı.")])],
 'B2': [sh('d17_cB2', "The round hatch closing; through the last gap a lanky young man in an orange beanie shrugs.", ['T'],
    [('N',"Tayfun shrugged and left. The bells didn't come back.","Tayfun omuz silkti ve gitti. Çanlar bir daha gelmedi.")])],
})

D[18] = dict(act=4, title="The Fog Thins", shots=[
 sh('d18_01', "Dark bunker, through the narrow gap of the round hatch a thin strip of pale blue sky light.", [],
    [('N',"Day eighteen. Through the gap, something blue.","Gün on sekiz. Aralıktan mavi bir şey.")]),
 sh('d18_02', "Kemal, Selin, Defne and Jan all looking up, their pale faces lit by a faint blue light from above.", ['K','S','D','J'],
    [('J',"Is that… sky?","Bu… gökyüzü mü?")]),
 sh('d18_03', "Defne on the top rung of the ladder, one hand on the hatch wheel, pleading face lit blue.", ['D'],
    [('D',"Just half an hour. Please. Just to see it.","Sadece yarım saat. Lütfen. Sadece görmek için.")]),
 sh('d18_04', "Kemal and Selin at the foot of the ladder looking up at their daughter, conflicted.", ['K','S'],
    [('K',"Two more days. We've done eighteen.","İki gün daha. On sekiz gün dayandık."),('S',"So has she.","O da dayandı.")]),
 sh('d18_05', "Wide shot: the dark bunker, one single thin blue line of light across the ladder.", [],
    [('N',"Nobody knew if it was safe to look at.","Bakmanın güvenli olup olmadığını kimse bilmiyordu.")]),
 sh('d18_06', "Choice moment: a hand on the hatch wheel bathed in faint blue light.", [],
    [('N',"A: Open the hatch for half an hour. B: Keep it shut. What would you do?","A: Kapağı yarım saat aç. B: Kapalı tut. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d18_cA', "The round hatch wide open, the whole family sitting on the ladder rungs and hatch rim, pale sky above, the fog thin; Jan lifting his plush rabbit up to the sky.", ['K','S','D','J'],
    [('J',"Carrot, look. It's still there.","Havuç, bak. Hâlâ orada.")])],
 'B': [sh('d18_cB', "Defne sitting alone on the ladder in the dark, hugging her knees.", ['D'],
    [('K',"Two more days.","İki gün daha."),('N',"Defne didn't come down from the ladder.","Defne merdivenden inmedi.")])],
})

D[19] = dict(act=4, title="The Last Night", shots=[
 sh('d19_01', "Kemal, Selin and Jan lying awake in the bunks, eyes open, the single bulb left on.", ['K','S','J'],
    [('N',"Day nineteen. Tomorrow is day twenty. Nobody could sleep. Kemal left the light on.","Gün on dokuz. Yarın yirminci gün. Kimse uyuyamadı. Kemal ışığı açık bıraktı.")]),
 sh('d19_02', "Selin lining up the last few tin cans and water bottles on the crate, very few.", ['S'],
    [('S',"This is everything.","Hepsi bu.")]),
 sh('d19_03', "Kemal and Selin face to face, quiet determination.", ['K','S'],
    [('K',"If they come, we'll need it ready. If they don't…","Gelirlerse hazır olması gerek. Gelmezlerse…"),('S',"Then we'll need it more.","O zaman daha çok gerekecek.")]),
 sh('d19_04', "Jan hugging his one-eyed plush rabbit, wistful smile.", ['J','K'],
    [('J',"Carrot wants a party. A last one.","Havuç parti istiyor. Son bir parti."),('K',"Not the last. The last one down here.","Son değil. Burada son.")]),
 sh('d19_05', "Choice moment: at the foot of the ladder a supply crate and empty backpacks waiting, single beam of light.", [],
    [('N',"A: Feast on whatever's left. B: Pack the bags. What would you do?","A: Kalan ne varsa ziyafet çek. B: Çantaları hazırla. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A': [sh('d19_cA', "Warm lamplight: Kemal singing with his arms out, Selin laughing, Jan dancing with his plush rabbit, open cans on the crate.", ['K','S','J'],
    [('N',"Kemal sang. Selin laughed. Jan danced with Carrot. For one night, it was just a basement.","Kemal şarkı söyledi. Selin güldü. Jan Havuç'la dans etti. Bir geceliğine burası sadece bir bodrumdu.")])],
 'B': [sh('d19_cB', "Packed backpacks lined up at the foot of the ladder with a flashlight, a red flare and a small mirror on top.", [],
    [('K',"If they come, we're ready.","Gelirlerse, hazırız.")])],
})

D[20] = dict(act=4, title="The Convoy", varname="rescue info >= 4", shots=[
 sh('d20_01', "The narrow gap of the round hatch growing dark as dusk falls, grey fog turning to night.", [],
    [('N',"Day twenty. Dark falls.","Gün yirmi. Karanlık çöküyor.")]),
 sh('d20_02A', "View through the hatch gap: at the end of the foggy street the headlights of slow-moving trucks approaching through the fog.", [],
    [('N',"Engines. On the north road. The day Night Owl promised.","Motorlar. Kuzey yolunda. Gece Kuşu'nun söz verdiği gün."),('K',"Now or never.","Ya şimdi ya hiç.")], var='A', sfx=['engines'], inside=False),
 sh('d20_02B', "View through the hatch gap: empty grey fog at night, nothing visible.", [],
    [('N',"Engines, very far away. A convoy? Which road? Nobody knew.","Motorlar, çok uzakta. Bir konvoy mu? Hangi yol? Kimse bilmiyordu.")], var='B', sfx=['engines_far'], inside=False),
 sh('d20_03', "Close-up: Kemal's hand on the hatch wheel, Selin's hand resting on top of his.", [], [], min=2.4),
 sh('d20_04', "Jan pressing his one-eyed plush rabbit tightly to his chest, brave face.", ['J'],
    [('J',"Carrot's ready.","Havuç hazır.")]),
 sh('d20_05', "Choice moment: Kemal's hand gripping the hatch wheel, darkness.", [],
    [('N',"Twenty days. One hatch. One choice left. A: Signal them. B: Stay hidden. What would you do?","Yirmi gün. Bir kapak. Tek bir seçim kaldı. A: İşaret ver. B: Saklan. Sen olsan ne yapardın?")], hold=1.2),
], clips={
 'A_seen': [sh('d20_cA1', "The round hatch thrown open at night, Kemal half out of it raising a bright light high into the fog.", ['K'],
     [('N',"Kemal raised whatever light they had left.","Kemal ellerinde kalan ışığı kaldırdı.", {'id':'raise'})]),
           sh('d20_cA2', "Night fog lit by convoy truck headlights; the family standing on the ladder and hatch rim bathed in bright light, hope returning.", ['K','S','J'],
     [('N',"The engines stopped. A headlight blinked twice.","Motorlar durdu. Bir far iki kez yanıp söndü.")], inside=False)],
 'A_unseen': [sh('d20_cA1u', "reuse:d20_cA1", [], [('N',"Kemal raised whatever light they had left.","Kemal ellerinde kalan ışığı kaldırdı.", {'ref':'raise'})]),
           sh('d20_cA3', "Night fog: distant truck headlights passing by at the end of the street and fading away, a lone raised light by the shed.", [],
     [('N',"The engines didn't stop. The sound faded away.","Motorlar durmadı. Ses uzaklaşıp kayboldu.")], sfx=['engines_far'], inside=False)],
 'B': [sh('d20_cB', "Kemal letting go of the hatch wheel, the family huddled together in the dark.", ['K','S','J'],
    [('S',"We'll find our own way.","Kendi yolumuzu buluruz.")])],
})
