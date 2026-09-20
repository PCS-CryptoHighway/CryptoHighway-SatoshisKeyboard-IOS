# VİZYON — "Vay Anasını" Görsel Devrim (onaylanmış metin, birebir; gelişime açık)

Kaynak: 2026-08-29 plan oturumu. Kullanıcı hükmü (K3): "bunlar olmalı çünkü bunlar iyi tatmin edici duruyor, şimdilik gelişime açığız tabii ki." Çekirdek DOKUNULMAZ; evrim serbest, çöp yasak.

## Kuzey Yıldızı

> Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. Oyuncu karakterize olmalı, bağ kurabilmeli ki bağımlı olsun — gerçek zihin eğitimini her gün ancak böyle verebilirim. O görsel deneyimi yaşamak için zihinsel eğitime katlanmak, ödemeye değer bir bedel olmalı.

Çeviri: **görsel deneyim = kanca; doktrin = asıl ürün.** Bağ → her gün geri dönüş → tutundurma → MONEY IN.

## 6 açı → 6 görsel sistem

**1. "Vay anasını" → PULSE (sayıların fiziği).** Bu oyunun kalbi sayılar (uPNL, Terminal, skor) — ve şu an ölü metin olarak duruyorlar. Sayı bir CANLI olacak: kazanç büyürken ekran ısınır (renk sıcaklığı kayar), kıvılcım parçacıkları fışkırır, ses perdesi yükselir, titreşim crescendo yapar. Kayıpta ekran buz tutar, çatlar — utandırmaz, sertleştirir: "IT IS GOING TO HURT MORE" doktrini görselleşir. **Örnek: Balatro** — basit iskambil oyununu milyonlarca kişiye "bir el daha" dedirten şey grafik kalitesi değil, skorun *fiziksel his* vermesiydi. Bizim sayılarımız onunkinden daha anlamlı: gerçek simülasyon verisi.

**2. "Karakterize olma" → THE READER (usta görünür olur).** Doktrinin zaten bir yazarı var: "The Reader of True Mind Education." Şu an sadece metin. O, **yüzü asla tam görünmeyen** bir varlığa dönüşür — bir silüet, bir göz, bir mühür dili. Seanslarda yaşar: oyuncu odaklanınca yaklaşır, dağılınca sırtını döner, başarıda **nadiren** başını eğer — nadir onay, değerli onaydır. **Örnek: Duolingo** — insanlar dersleri kuş üzülmesin diye yapıyor; "eğitimi kurum değil, bağ kurulan karakter dayatır" modelinin dünyada kanıtlanmış hali. Ama bizimki tatlı kuş değil; sert usta — doktrine uygun.

**3. "Bedel ödeyecekler" → THE GATE (gri dünya mekaniği).** Kuzey Yıldızı cümlesi birebir mekaniğe döner: günün zihin eğitimi tamamlanmadan oyunun "güzel hali" kilitli — Terminal gri, sessiz, ölü; MineRift soğuk. Eğitim biter → dünya renklenir, sesler açılır, shader'lar canlanır. Katlanılan bedelin ödülü gözle görünür. **Görsel haz, eğitimin para birimi olur.**

**4. "Bağımlı olsunlar" → RITUAL (günlük mühür).** Her gün "bugünün doktrini" mühürlü bir zarf gibi açılır; her tamamlanan gün oyuncunun kişisel sigil'ine (nişanına) bir çizgi işlenir — "taşınabilen acı kapasitesi" birikimi göze görünür bir servete döner. Zincir kırılırsa The Reader'ın ekranı soğur. **Örnek: Duolingo streak + Opal'ın gem sistemi.**

**5. "Vay anasını" (atmosfer) → LIVING GLASS (nefes alan ekran).** Tam ekran Metal shader arkaplanı: piyasa verisiyle hafifçe titreşen, nefes alan bir doku; LFA koşusunda ekran kenarları alev alır (vignette), derin odakta karanlık daralır. Açılış "uyanış" anına döner: karanlık ekran → kalp atışı titreşimi → doktrin cümlesi harf harf yanar → Terminal ışıldayarak açılır. **Örnek: Balatro'nun meşhur arkaplan shader'ı** — tek başına oyunun kimliği oldu.

**6. "Bağ kursunlar" → ONE LANGUAGE (tek görsel dil).** Terminal, MineRift, eğitim ekranları şu an ayrı dünyalar gibi; tek palet, tek tipografi, tek ışık diline bağlanır. **Örnek: Monument Valley çıtası** — her ekran poster olabilmeli, çünkü App Store ekran görüntüsü tek başına "indir" dedirtmeli. Bu doğrudan MONEY IN: ASO.

## Teknoloji (net, gerekçeli)

| Teknoloji | Ne için | Neden bu |
|---|---|---|
| SwiftUI ShaderLibrary (Metal) | LIVING GLASS, PULSE efektleri, THE GATE gri→renk geçişi | iOS 17+ ile shader'lar mevcut SwiftUI ekranlarına katman olarak eklenir — sıfırdan oyun motoru YOK, mevcut kod korunur. En az risk, en çok "vay" |
| Core Haptics | Kalp atışı, crescendo, kırılma desenleri | His üçlüsünün (görsel+ses+titreşim) üçüncü bacağı; bedava ve iOS'un en az kullanılan silahı |
| SpriteKit particle / SwiftUI Canvas | Kıvılcım, toz, patlama | SwiftUI'a gömülür, hafif |
| Kod-üretilen karakter (SwiftUI shapes + shader) | THE READER | Elle çizim illüstrasyon yok (çizer maliyeti MONEY OUT; ajanlar çizemez). Yüzü olmayan geometrik usta hem daha gizemli hem tamamen kodla üretilebilir. Gerekirse ileride Rive'a geçilir |
| JuiceEngine (tek merkezi his motoru) | Hepsinin beyni | Her olay (kazanç, kayıp, combo, onay) tek yerden ses+haptik+parçacık+shader tepkisi alır — tutarlılık ve tek yerden ayar |
| 120fps ProMotion | Akıcılık = premium his | Info.plist: `CADisableMinimumFrameDurationOnPhone` + ~8ms kare bütçesi + Instruments ölçümü. Pro modellerde 120, diğerlerinde 60 |
| Ses kaynağı | Tüm sistemlerin sesi | `/Users/ustareader/Movies/The Reader/SOUNDS OF THE READER` (14 kategori: Impacts & Crashes, Motions & Transitions, Ambience, Sci-Fi, Mech/Tech…) — kopyalanır, orijinale dokunulmaz; App Store öncesi lisans teyidi |

## Yama sırası (etki/maliyet — önce az işle çok "vay")

- **YAMA 1 — İlk Vay:** JuiceEngine + PULSE + LIVING GLASS'ın Terminal'e inişi + 120fps. En yüksek etki/maliyet oranı.
- **YAMA 2 — Bağ:** THE READER + RITUAL. (Yama 1 kullanıcı hükmünden sonra)
- **YAMA 3 — Bedel:** THE GATE + ONE LANGUAGE cilası. (Yama 2 hükmünden sonra)

## "Bitti" tanımı (her yama için)

Telefonda iki ikon yan yana (canlı oyun + "CH Görsel") → fark "vay" dedirtmiyorsa yama bitmemiştir; hüküm defterine tur açılır, düzeltme döner. Hüküm her zaman yönetmenindir.
