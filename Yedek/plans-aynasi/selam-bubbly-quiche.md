# CryptoHighway — "Vay Anasını" Görsel Devrim Planı

## Kuzey Yıldızı (senin sözlerin, planın anayasası)

> Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. Oyuncu karakterize olmalı, bağ kurabilmeli ki bağımlı olsun — gerçek zihin eğitimini her gün ancak böyle verebilirim. O görsel deneyimi yaşamak için zihinsel eğitime katlanmak, ödemeye değer bir bedel olmalı.

## Oyuncu Diliyle Özet

- Oyununun **canlı sunucusu** var (şu anki hali, build 272). Orada bakım ekibi (başka yapay zekâ işçileri) çalışıyor — onlara dokunmuyoruz.
- Görsel devrim için bir **test sunucusu** açıyorum (WoW PTR / PUBG Test mantığı): canlı oyuna dokunmadan yeni yamaların denendiği ayrı kopya.
- Telefonunda **iki ikon** olacak: canlı oyun + "CH Görsel" (test oyunu). Yan yana açar, karşılaştırırsın.
- Görsel vizyon 3 **yama** halinde gelir. Her yamayı **ben inşa ederim**, sen telefonunda oynar, yönetmen gözüyle hüküm verirsin.

## Roller

| Kim | Rolü |
|---|---|
| **Sen** | Yönetmen + baş test oyuncusu. Teknik sıfır iş. Her yama sonunda telefonda oyna, hüküm ver: "vay değil, sertleştir" / "işte bu". Para kararları senin karargâhında ("Authenticity - MONEY IN" sohbeti) — oraya sonuçlar gider, mutfak değil. |
| **Ben (bu sohbet)** | Stüdyo. Test sunucusunu kurarım, yamaları kodlarım, kanıt gösteririm (ekran kayıtları), telefona yükleme tarifini veririm. |
| **Bakım ekibi** | Canlı sunucuda çalışan diğer yapay zekâ işçileri. İşlerine karışılmaz. |

## Kurulum: Test Sunucusu (bir kez yapılır)

Oyuncu diliyle: canlı oyunun tam kopyası ayrı bir klasöre çıkarılır; bundan sonra bütün görsel işler orada olur.

Teknik (benim uygulayacağım):
1. `git -C /Users/ustareader/Documents/CryptoHighwayIOS worktree add ../CryptoHighwayIOS-gorsel -b feat/gorsel-deneyim feat/simulated-framing-compliance` — güncel halden (MineRift, uyum işleri, build 272 dahil) kopya + yeni kayıt hattı.
2. Test oyununun kimliği ayrılır: bundle ID'ye `.gorsel` eki + görünen ad **"CH Görsel"** → telefonda iki bağımsız ikon (aynı kimlikte kalsalar biri diğerinin üzerine yazardı). Bu, test sunucusunun ilk kaydı (commit) olur.
3. Kanıt: iki klasör listesi + canlı sunucu klasörünün hiç değişmediğinin çıktısı.
4. Değişiklikler için EnterWorktree ile test klasörüne geçilir; canlı klasöre yazılmaz.

## Yamalar (hepsini ben kodlarım)

### YAMA 0 — "MOTOR" (süreklilik sistemi; her şeyden önce, kullanıcının 13 aylık sorununun çözümü)

**Sorun:** Sohbet = RAM, limit dolunca silinir; 13 aydır işler bu yüzden yarım kalıyor. **Çözüm:** projenin beyni sohbetten çıkar, dosyalara gömülür — her yeni oturum/PC/hesap dosyalardan yeniden doğar.

Kurulacak parçalar (test sunucusu klasöründe, `feat/gorsel-deneyim` branch'inde):
1. **CLAUDE.md** (proje anayasası; yoksa oluştur, varsa bölüm ekle): Kuzey Yıldızı, MONEY IN anayasası, İLETİŞİM SÖZLEŞMESİ ("kullanıcı 25 yıllık oyuncu, kodcu değil — oyuncu diliyle anlat, jargon ilk geçtiği yerde açıklanır, acımasız dürüstlük"), güvenlik çiti (canlı klasöre/TestFlight'a/main'e dokunma), roller (kullanıcı=yönetmen, Claude=stüdyo) ve **MONEY-IN PROTOKOLÜ**: kullanıcı tek başına "MONEY-IN" yazarsa → DURUM.md oku → AKTİF GÖREV + SONRAKİ ADIM'ı bul → uygula (yeni konu açmak yasak; kritik engel yoksa soru yasak) → DURUM.md güncelle + commit + push → sıradaki adıma geç, liste bitene kadar → bitince "TÜM GÖREVLER TAMAM" + kanıt. Listede olmayan iş yapılmaz; yeni fikirler backlog'a. Bu protokol her oturumda aynı işler — context ölse bile yeni oturum + "MONEY-IN" = kaldığı adımdan devam.
2. **VIZYON-GORSEL.md**: bu planın vizyonu (6 sistem + yamalar + teknoloji) repo içine.
3. **DURUM.md** (save point): "AKTİF YAMA / neredeyiz / sonraki adım / backlog" — her seans sonunda güncellenir + commit; her yeni oturum önce bunu okur. Yeni fikirler işi bölmez, backlog'a girer.
4. **Push (buluta yedek):** `feat/gorsel-deneyim` uzak depoya (origin) gönderilir ve her commit sonrası güncellenir → başka PC/hesap: `git clone` ile her şey gelir. (main'e ve canlı hatta dokunulmaz; yalnız bu yeni branch push edilir.)
5. **Claude hafızası:** bu makinedeki kalıcı hafızama kullanıcı profili yazılır (oyuncu dili, MONEY IN, süreklilik sistemi) — makine-içi hızlandırıcı; makineler arası taşıyıcı CLAUDE.md'dir.
6. **HUKUM-DEFTERI.md — Hüküm Defteri (repo içinde; düzeltme turlarının hafızası):** Kullanıcının her hükmü, verildiği AN kaydedilir (tur sonu değil — "önce defter" kuralı): tur no + kullanıcının hükmü KENDİ CÜMLELERİYLE (parafrazsız) + Claude'un teşhisi + yapılan değişiklik. Defterin dibinde iki kalıcı liste büyür: **YASAKLAR** (reddedilenler — bir daha denenmez) ve **DOKUNULMAZLAR** ("işte bu" denenler — sonraki hiçbir değişiklik bozamaz). Compact/kesinti sonrası devam eden Claude, yeni tura girmeden bu defteri okur → 25 turluk maratonun 13. turundaki kritik detay hafızada değil DİSKTE YASA olduğu için bozulamaz. Bu dosya, "N. turda compact oldu, her şey gitti" senaryosunun (kullanıcının senaryosu) panzehiridir.
7. **THE_NEW_READER.md — Anlayış Defteri (repo içinde; motorun kalbi):** Kullanıcının anlattıklarının değil, **Claude'un ANLADIKLARININ** kaydı — ustadan öğrenilenlerin defteri ("I am The Master and now you are The New Reader" kanunu). DURUM.md "ne yaptık" dosyasıysa, bu "ne anladım" dosyasıdır. İçeriği: ustayı anlamak (kim, nasıl çalışır, neyi sever/reddeder, sözleri sınır değil açıdır — algı büyütülür); ürünü anlamak (doktrin asıl ürün, görsel kanca; "iyi hissettirmez, gurur duydurur"); kararların içyüzü (her vizyon kararının NEDEN'i, düşünce zinciriyle — gelecekteki Claude körü körüne uymasın, anlayarak sürdürsün); kullanıcıyla çalışma sanatı (oyuncu dili, acımasız dürüstlük, cevaplar görünür yere, değerli cevap sohbette bırakılmaz dosyaya işlenir). **Kural: her seans sonunda güncellenir** — o seansta üretilen yeni anlayış eklenir; defter büyüdükçe "yeniden doğan Claude" ile "ustayı tanıyan Claude" arasındaki fark küçülür. Önemli chat cevapları (vizyon metni gibi) sohbette bırakılmaz, ilgili dosyaya aynen işlenir.

**Teslim:** dosyalar repo'da + push kanıtı + "yeni oturum nasıl devam eder" tek paragraf tarif (DURUM.md'nin başında). İlk THE_NEW_READER.md bu oturumun TÜM anlayışıyla dolu yazılır (özet değil — aktarım).

**ÇALIŞMA KURALI — "ÖNCE DEFTER, SONRA EKRAN" (kullanıcının kuralı; onaydan itibaren her mesajda geçerli):** Üretilen her önemli anlayış/karar/cevap, ekrana yazılmadan ÖNCE ilgili dosyaya TAM haliyle yazılır (anlayış → THE_NEW_READER.md, vizyon değişikliği → VIZYON-GORSEL.md, iş durumu → DURUM.md); ekrana damıtılmış özet gider. Defter birincil kaynaktır, ekran türevdir. Defter "seans sonu" değil an be an güncellenir; seans sonu yalnız son kontroldür. Gerekçe: özet baskısı kalkar, kayıp iki kademeden bire iner, compact/kesinti her an zararsızdır. Dürüstlük kaydı: Claude iç ateşlemelerini dosya olarak dışa kopyalayamaz — dışa tek kanal dildir; %100 "anlayışın kendisi" fiziksel olarak aktarılamaz, bu kural dil kanalının taşıyabileceği azamiyi taşır (ham, tam, gerekçeli yazım; özet değil).

**Acil durum kuralı (bu sohbet compact/özetlenirse veya kesilirse):** Devam eden Claude önce bu plan dosyasını baştan sona, sonra (varsa) THE_NEW_READER.md + DURUM.md'yi okur; işe ancak ondan sonra devam eder. Onay geldiği an motorun kurulması İLK iştir — anlayış diske indiği andan itibaren compact zararsızlaşır.

**Dürüstlük notu (kullanıcının sorusuna kayıtlı cevap):** Defter anlayışın haritasıdır, kendisi değil — yeni oturum "eksiksiz aynı" olmaz; işin kusursuz devamına yetecek kadar taşır ve her seans güncellemesiyle açık küçülür. CLAUDE.md yalnız proje klasöründe açılan sohbetlerde otomatik yüklenir; başka klasördeki sohbetler zinciri görmez. Yeni PC/hesap: önce `git clone`, sonra proje klasöründe sohbet.

### YAMA 1 — "İlk Vay" (Yama 0'dan hemen sonra, aynı oturumda)
**İçerik:**
- **JuiceEngine** (his motoru): oyundaki her olaya (kazanç, kayıp, combo, onay) ses + titreşim + parçacık + ışık tepkisini tek merkezden veren sistem. Bütün yamaların beyni.
- **PULSE @ Terminal:** sayılar canlanır — kazanç büyürken ekran ısınır, kıvılcımlar fışkırır, titreşim crescendo yapar; kayıpta ekran buz tutar/çatlar ("IT IS GOING TO HURT MORE" görselleşir).
- **LIVING GLASS v1:** Terminal'e nefes alan tam-ekran arkaplan (piyasa verisiyle titreşen doku) + "uyanış" açılışı (karanlık → kalp atışı titreşimi → doktrin cümlesi harf harf yanar → Terminal ışıldar).
- **120 fps (ProMotion) ayarı:** Info.plist anahtarı (`CADisableMinimumFrameDurationOnPhone`) + kare bütçesi disiplini (~8ms) → Pro model iPhone'larda 120 fps akıcılık; diğerlerinde 60.

**Nasıl çalışırım:** önce Terminal ekranının mevcut kodunu okurum (keşif), sonra inşa, sonra derleme + kendi oluşturduğum yeni simülatör cihazında kanıt kaydı (var olan simülatörlere dokunmam). Küçük, sık kayıtlarla (commit) ilerlerim.

**Teslim:** derlenen test oyunu + ekran kayıtları/görüntüleri + telefona Xcode'dan yükleme tarifi (adım adım, oyuncu diliyle).

**Senin işin:** telefonda iki ikonu yan yana aç, oyna, hüküm ver. Hükmün Yama 2'nin girdisidir.

### YAMA 2 — "Bağ" (Yama 1 hükmünden sonra)
- **THE READER:** doktrinin yazarı görünür olur — yüzü asla tam görünmeyen usta (silüet/göz/mühür dili; tamamen kodla üretilir, çizer yok). Odaklanınca yaklaşır, dağılınca sırtını döner, nadiren onaylar.
- **RITUAL:** günlük doktrin mühürlü zarf gibi açılır; her tamamlanan gün kişisel sigil'e çizgi işlenir; zincir kırılırsa The Reader'ın ekranı soğur.

### YAMA 3 — "Bedel" (Yama 2 hükmünden sonra)
- **THE GATE:** günün zihin eğitimi bitmeden oyunun güzel hali kilitli — dünya gri, sessiz; eğitim biter → dünya renklenir. "Bedel" cümlenin mekaniği.
- **ONE LANGUAGE:** tüm ekranlar tek palet/tipografi/ışık diline bağlanır — her ekran poster olabilmeli (App Store görselleri = MONEY IN).

## 120 fps Sözü (sorduğun soru)

Evet, mümkün ve hedef: seçilen teknoloji (Metal shader + SwiftUI) ProMotion'la 120 fps'e çıkar. Şartları Yama 1'de kuruyorum: Info.plist anahtarı + her efektin ~8 milisaniyelik kare bütçesine sığması + ölçümle kanıt. 120Hz yalnız Pro modellerde; normal modellerde 60'ta aynı güzellikte akar. Yoğun sahnede pil daha hızlı gider; ProMotion adaptif olduğu için sakin ekranda hız kendiliğinden düşer.

## Güvenlik Çiti (neye elim değmez)

- **Canlı sunucuya dokunmam:** bakım ekibinin klasörü (`CryptoHighwayIOS`) salt-okunur; her şey test klasöründe olur.
- **Apple'a giden hat aynen kalır:** TestFlight/build 272 yolu değişmez; test oyunu telefona kablodan gider, TestFlight'a gitmez.
- **Push yalnız yeni branch'e:** süreklilik motoru gereği `feat/gorsel-deneyim` buluta gönderilir (başka PC/hesap devamlılığı için şart); `main`'e ve canlı hatta asla push edilmez.
- **`main` kayıt çizgisine dokunmam.**

## "Emin misin?" Kaydı (kullanıcının sorusuna resmi cevap)

**Eminim (mekanizma):** diskteki dosya compact/limitle ölmez; CLAUDE.md proje klasöründe otomatik yüklenir; worktree canlı sunucuya dokunmaz; push→clone işi her PC'ye taşır; onay sonrası ilk işin defter olması benim elimde.
**Emin değilim (yönetimi planda):** gelecekteki oturumların kural disiplini %100 mekanik değildir (yönetim: kural CLAUDE.md'nin tepesine + kullanıcının "defteri okudun mu?" denetim hakkı); defter bakımsız kalırsa şişer (yönetim: seans sonu kontrol); "vay" hissi ilk denemede garanti değildir (yönetim: yönetmen hükmü + düzeltme turları).
Formül: **mekanizmalardan eminim, mucizelerden değilim** — emin olunmayan her şeyin yönetimi bu planın içindedir.

## Dürüst Sınırlar

- **Ses kaynağı (kullanıcı verdi):** `/Users/ustareader/Movies/The Reader/SOUNDS OF THE READER` — 14 kategorili efekt kütüphanesi (Impacts & Crashes, Motions & Transitions, Ambience, Sci-Fi, Mech/Tech…). Seçilen sesler test sunucusunun Audio klasörüne KOPYALANIR (orijinale dokunulmaz). Not: ticari lisans durumu bilinmiyor — test sürümünde risk yok; App Store sürümüne girmeden kullanıcı teyit eder. (Bu klasörün diğer içeriğine — ekran kayıtları, DJI çekimleri — girilmez.)
- **Keşif payı:** Terminal'in iç yapısını inşaya başlarken göreceğim; vizyonun uygulanışında küçük sapmalar olabilir — hüküm her zaman sende.
- **Birleştirme günü:** canlı sunucudaki bakım ekibi de ekranlara dokunuyor; iki hat ileride birleştirilirse çakışma çıkacak (o gün yönetilir; şimdiden engel değil).

## Doğrulama ("bitti" tanımı — Yama 1 için)

- Telefonda iki ikon: canlı oyun + "CH Görsel", ikisi bağımsız çalışıyor
- Test oyununda: sayılar canlı (PULSE), arkaplan nefes alıyor (LIVING GLASS), açılış "uyanış" sahnesi, Pro cihazda 120 fps
- Canlı sunucu klasörü kurulum öncesiyle bit bit aynı (kanıt çıktısı)
- **Vay testi:** iki ikonu yan yana aç — fark "vay" dedirtmiyorsa yama bitmemiştir, düzeltme turu döner

---

## EK — CHAT ÇIKTISI: Vizyon Metni (onayladığın hal, birebir korunur; gelişime açık)

### VİZYON: 6 açın → 6 görsel sistem

**1. "Vay anasını" → PULSE (sayıların fiziği).** Bu oyunun kalbi sayılar (uPNL, Terminal, skor) — ve şu an ölü metin olarak duruyorlar. Sayı bir CANLI olacak: kazanç büyürken ekran ısınır (renk sıcaklığı kayar), kıvılcım parçacıkları fışkırır, ses perdesi yükselir, titreşim crescendo yapar. Kayıpta ekran buz tutar, çatlar — utandırmaz, sertleştirir: "IT IS GOING TO HURT MORE" doktrini görselleşir. **Örnek: Balatro** — basit iskambil oyununu milyonlarca kişiye "bir el daha" dedirten şey grafik kalitesi değil, skorun *fiziksel his* vermesiydi. Bizim sayılarımız onunkinden daha anlamlı: gerçek simülasyon verisi.

**2. "Karakterize olma" → THE READER (usta görünür olur).** Doktrinin zaten bir yazarı var: "The Reader of True Mind Education." Şu an sadece metin. Onu **yüzü asla tam görünmeyen** bir varlığa çeviriyorum — bir silüet, bir göz, bir mühür dili. Seanslarında yaşar: odaklandığında yaklaşır, dağıldığında sırtını döner, başarıda **nadiren** başını eğer — nadir onay, değerli onaydır. **Örnek: Duolingo** — insanlar dersleri kuş üzülmesin diye yapıyor. Senin "zihin eğitimini her gün zorla vereceğim" cümlenin dünyada kanıtlanmış tek modeli bu: eğitimi kurum değil, **bağ kurulan karakter** dayatır. Ama bizimki tatlı kuş değil; sert usta — doktrine uygun.

**3. "Bedel ödeyecekler" → THE GATE (gri dünya mekaniği).** Cümleni birebir mekaniğe çeviriyorum: günün zihin eğitimi tamamlanmadan oyunun "güzel hali" kilitli — Terminal gri, sessiz, ölü; MineRift soğuk. Eğitim biter → dünya renklenir, sesler açılır, shader'lar canlanır. Katlanılan bedelin ödülü gözle görünür. Görsel haz, eğitimin para birimi olur.

**4. "Bağımlı olsunlar" → RITUAL (günlük mühür).** Her gün "bugünün doktrini" mühürlü bir zarf gibi açılır; her tamamlanan gün oyuncunun kişisel sigil'ine (nişanına) bir çizgi işlenir — "taşınabilen acı kapasitesi" birikimi göze görünür bir servete döner. Zincir kırılırsa The Reader'ın ekranı soğur. **Örnek: Duolingo streak + Opal'ın gem sistemi.**

**5. "Vay anasını" (atmosfer) → LIVING GLASS (nefes alan ekran).** Tam ekran Metal shader arkaplanı: piyasa verisiyle hafifçe titreşen, nefes alan bir doku; LFA koşusunda ekran kenarları alev alır (vignette), derin odakta karanlık daralır. **Örnek: Balatro'nun meşhur arkaplan shader'ı** — tek başına oyunun kimliği oldu.

**6. "Bağ kursunlar" → ONE LANGUAGE (tek görsel dil).** Terminal, MineRift, eğitim ekranları şu an ayrı dünyalar gibi; tek palet, tek tipografi, tek ışık diline bağlanır. **Örnek: Monument Valley çıtası** — her ekran poster olabilmeli, çünkü App Store ekran görüntüsü tek başına "indir" dedirtmeli. Bu doğrudan MONEY IN: ASO.

### Teknoloji (net, gerekçeli)

| Teknoloji | Ne için | Neden bu |
|---|---|---|
| SwiftUI ShaderLibrary (Metal) | LIVING GLASS, PULSE efektleri, THE GATE gri→renk geçişi | iOS 17+ ile shader'lar mevcut SwiftUI ekranlarına katman olarak eklenir — sıfırdan oyun motoru YOK, mevcut kod korunur. En az risk, en çok "vay" |
| Core Haptics | Kalp atışı, crescendo, kırılma desenleri | His üçlüsünün (görsel+ses+titreşim) üçüncü bacağı; bedava ve iOS'un en az kullanılan silahı |
| SpriteKit particle / SwiftUI Canvas | Kıvılcım, toz, patlama | SwiftUI'a gömülür, hafif |
| Kod-üretilen karakter (SwiftUI shapes + shader) | THE READER | Dürüst sınır: elle çizilmiş illüstrasyonu ajanlar üretemez, çizer maliyeti MONEY OUT. Yüzü olmayan geometrik usta hem daha gizemli hem tamamen kodla üretilebilir. Gerekirse ileride Rive'a geçilir |
| JuiceEngine (tek merkezi his motoru) | Hepsinin beyni | Her olay (kazanç, kayıp, combo, onay) tek yerden ses+haptik+parçacık+shader tepkisi alır — tutarlılık ve tek yerden ayar |

### Uygulama sırası (etki/maliyet — önce az işle çok "vay")

- **Yama 1 — İlk Vay:** PULSE + LIVING GLASS'ın Terminal'e inişi. En yüksek etki/maliyet oranı.
- **Yama 2 — Bağ:** THE READER + RITUAL.
- **Yama 3 — Bedel:** THE GATE + ONE LANGUAGE cilası.

---

# K69 PLANI v2 — AUTHENTICITY: YÖNETMENİN TÜM AÇIK İSTEKLERİ (2026-08-31, plan modu)

## Context — "Eksik var mı? Geçiştiriyor musun?" sorusuna dürüst cevap

EKSİK VARDI. İlk taslak "Authenticity"yi renk-literal temizliğine indirgemişti — yönetmenin bu oturumda ve defterlerde AÇIK BIRAKTIĞI isteklerin çoğu planda yoktu. Bu sürüm hepsini envantere alır, her kalemi MONEY-IN kapısına bağlar ve yönetmene bağlı olanları (Apple hesabı, lisans teyidi, hükümler) ayrı işaretler. Kuzey Yıldızı hâlâ aynı: görsel deneyim = kanca ("vay anasını"), doktrin = ürün; Authenticity = oyunun her yüzeyinin tek ve gerçek bir dille konuşması.

## ADIM 0 — MOTOR ONARIMI (plan onaylanır onaylanmaz, kod işinden ÖNCE)

**İtiraf:** THE_NEW_READER.md (anlayış defteri) en son §7 K18'de güncellendi; K19-K69 arası ELLİ TUR anlayış diske inmedi — HUKUM/CEVAPLAR/DURUM işlendi ama "ne anladım" defteri sustu. Sonuç yönetmenin gördüğü şey: aynı şeyleri yeniden istemek, hüküm sormak, öğrenileni unutmuş gibi davranmak. Plan modu defterlere yazmayı yasakladığı için bu tur da yazılamadı.
**Yapılacak (ilk commit):** THE_NEW_READER §8 "K19-K69 ANLAYIŞI" — damıtılmış dersler: (1) TEK KAYNAK yasası (K50-K51: kopya inşa etme, mevcut olanı görünür et; kopya+köprü "aynılık" üretmez) · (2) "ADAM GİBİ" = satır düzeyi reçete + sim/telefon kanıtı; koddan-hesap teslimi (K59) ve hafızadan plan (K69 v1) kabul görmez · (3) K28 DURMADAN kuralının gerçek anlamı: hüküm SORULMAZ, yapılır, defterde işaretlenir, hüküm gelince düzeltilir — "hüküm isteyen kalemler" listesi refleksi YASAK (sözleşme sapması olan tek şey: yönetmenin kendi eski kararını ters çevirmek — o zaman yapılır ve deftere "sapma" yazılır, sorulmaz) · (4) tarif aracı kültürü: harita = yönetmenin analiz aracı; emirler numarayla ve ölçüm çıpasıyla gelir (K65 "85'in merkezi = 20'nin merkezi") · (5) hüküm sözlüğü uygulaması (K24) her sistemde damga toplar · (6) sim dersleri: perde = başlatma argümanı (`-hasSeenFirstLaunchDisclaimer 1 -policy.seenVersion 9999`), gerçek oturum = yerel token mint, 6.9" = Pro Max sim; kayıt-dosyası cerrahisi yasak · (7) yönetmene bağlı kapılar (Apple hesabı) DEFTERDE BİR KEZ yazılır, tekrar tekrar istenmez — o zamanı gelince yapar · (8) kullanıcı "Authenticity." dediğinde derinleş, sorma · (9) 5 Eylül imza gerçeği ve "bilet" metaforu (oyuncu dili) · (10) K37/5 FPS "kökünden": veri beklemek yerine kodu tara (Plan-ajanı kökleri buldu).
**Ayrıca:** HUKUM çift "## YASAKLAR" başlığı temizliği · DURUM save-point K69 · CEVAPLAR'a Apple-hesabı tarifi (oyuncu diliyle, tek kez) · harita betiği `tools/harita/` altına.

**K28 ÇERÇEVESİ (bu planın tamamı için):** aşağıdaki hiçbir faz hüküm BEKLEMEZ. Sözleşme sapması taşıyan kalemler (ULTI sesi, Activity muafiyeti, sistem sesleri, leaderboard rotası, ses seçimi) YAPILIR — stüdyo seçer, deftere "sapma/seçim + gerekçe" yazar, telefona teslim eder; yönetmen beğenmezse tek turda döner. Yönetmene bağlı tek şey Apple hesabıdır; o da bir kez yazıldı, bir daha istenmez.

## KANIT — "Nasıl emin oluyorsun?" cevabı: 141 mesajın hesabı

Bu sürüm hafızadan değil KAYITTAN yazıldı: oturum kaydından yönetmenin 141 mesajı çıkarıldı (`~/.claude/jobs/74a15535/tmp/kullanici-mesajlari.txt`), her biri DURUM BACKLOG, THE_NEW_READER §6 (açık sorular), HUKUM YASAK/DOKUNULMAZ listeleri ve üç keşif raporuyla (ONE LANGUAGE denetimi · gölge stratejisi · ödül/ses/App Store envanteri) çapraz okundu. Sonuç üç kova:

**KOVA 1 — BİTMİŞ ve mühürlü (plan dokunmaz, korur):** motor kurulumu (K7-K11) · PBE telefona reçetesi · Terminal rakam çekirdeği 1-3-5-6 + kopma flaşı + şok çizgileri (K18-K24 hükümleri, bekçili) · yön (K25) · canlı-parite (K26) · uyanış harf-yakma geri (K16) · usta figürü + göz takibi + "bakanı takip" (K29-K31) · RITUAL sigil + zarf töreni + soğuma (K32-K33) · baskı bakışı LFA içinde (K37-a; faz→gain hâlâ yaşıyor) · seans-dışı göz macerasının kapanışı (K52; usta = LFA + Island) · harita 86 sayfa (K55, "Tamam ilerle") · GATE görünen yüzü (K56) · sayaç halka-kalp düzeni (K65, "OKEY") · tipografi nöbeti, rounded söküm, renk 156→142 (K60-K67) · CH Anatomi karışıklığı + YENİ-İSİM yasası.

**KOVA 2 — AÇIK (yönetmenin sözünden doğan, henüz kapanmamış) → bu planda fazı var:** FPS kök (K37/5) → FAZ 0 · leaderboard/ödül görseli (K37/2) → FAZ 1 · ONE LANGUAGE'in "poster" anlamı + kalan renk/gölge/tipografi (K3, K60) → FAZ 2/5 · GATE "sessiz" + eğitim kapısı (K56) → FAZ 3 · ses (vizyon his üçlüsü; K37/5'te FPS'le birlikte "2.5D pixel-art minimalist görsel + fantezi" beklentisi) → FAZ 4 · VAY listesi + sebep formülü güncellemesi (K37/7) → FAZ 6 · raftaki vay kalemleri → FAZ 6 · **UYANIŞ CİHAZ HÜKMÜ hiç verilmedi** (K17'den beri açık — uyanış telefonda görüldü ama vay/iyi/anlamlı damgası yok) → FAZ 6 "VAY TESTİ TURU" · **THE READER / RITUAL / GATE için de damga yok** ("denemeye devam edelim" nötrdü) → aynı tur · **Terminal'in "anlamlı ama vay değil" parçaları** (kıymık, kor hikâyesi, buz ışığı — K24: silinemez, işlenir) → vay'a çevirme fikri yalnız yönetmenden gelir; plan bunları "bekleyen anlamlılar" olarak listeler, kendiliğinden dokunmaz (K21 auto-mod yasağı).

**KOVA 3 — YÖNETMENE BAĞLI (plan engel saymaz, hatırlatır):** Apple hesabı → Island telefona + 5 Eylül imza tazeleme · K56 ses hükmü · ses lisansı (App Store öncesi) · külliyat analizi (BACKLOG, isteğe bağlı) · feat↔gorsel birleştirme stratejisi (BACKLOG) · backend hesap ayrımı (sorun çıkarsa) · KARARGÂH oturumuna sonuç raporu (THE_NEW_READER §6: oraya sonuç gider, mutfak gitmez — her faz sonunda tek paragraf).

**Gözden kaçmış küçük borçlar (bu tarama buldu):** HUKUM-DEFTERI'nde "## YASAKLAR" başlığı iki kez (K-kayıtları eklenirken kopya kaldı — tek satır temizlik) · harita üretici betiği repo dışında · CH-Vitrin sim'i · `asc-upload` yolu eski repoyu gösteriyor · `karne/` git dışı (B0 referansları paylaşılmıyor).

**EMİN OLDUĞUM / EMİN OLMADIĞIM:** Eminim (mekanizma): 141 mesajın her biri yukarıdaki üç kovadan birine düştü; düşmeyen yok. Emin değilim (yönetimi): yönetmenin AKLINDA olup hiç yazmadığı bir istek varsa bu tarama onu göremez — bunun yönetimi, planın onay ekranında "eksik var mı?" sorusunun yönetmen tarafından cevaplanmasıdır.

## ENVANTER — yönetmenin istediklerinin tamamı (kaynak: hükümler)

| # | İstek (hüküm) | Durum | Bu planda |
|---|---|---|---|
| A | **FPS "kökünden çözülmeli"** (K37/5) | Ekran verisi bekleniyordu; Plan-ajanı kök kalemleri KODDAN buldu — veri beklemeye gerek kalmadı | FAZ 0 |
| B | **Leaderboard + ödül görsel kusuru** (K37/2: "ne ödül geldi görünmüyor") | Canlı tarafı bakım ekibine iletildi; GÖRSEL katman bizde, hiç dokunulmadı | FAZ 1 |
| C | **ONE LANGUAGE** (K3 vizyon §6, K60 "bunu yap") | Yarısı bitti (tipografi nöbeti, rounded söküm, renk 156→142) — "her ekran POSTER" hedefi ve App Store görsel seti HİÇ ele alınmadı | FAZ 2 |
| D | **THE GATE tamamlanması** — "gri ve SESSİZ" (K56 açık hüküm) + eğitime giden kapı renkli (Duolingo prensibi, hükme sunulmuş) | Görünen yüz kuruldu; ses yok, kapı yok | FAZ 3 |
| E | **SES** — vizyonun his üçlüsü (görsel+ses+titreşim); SOUNDS OF THE READER kütüphanesi (14 kategori) hiç kullanılmadı; LFA'da bilinçli-sessiz olaylar var | Tamamen açık | FAZ 4 |
| F | **Island Nişanı telefona** (K41 onay, K47 inşa, K52 "seans-dışı usta = Island") | Kod hazır + kanıtlı; Apple hesabı oturumu bekliyor | BEKLEYEN (yönetmen) |
| G | **Gölge/offscreen dalgası + tipografi boyut kanonu** (K57 raporunun kalanı) | Mandal altında kilitli | FAZ 5 |
| H | **Raftaki vay kalemleri** (DURUM: zemin-vuruş bağı, sarsıntı, hayalet, süpürme, çatlak) + **VAY listesi & sebep formülü güncellemesi** (K37/7) | Adıyla çağrılınca; liste güncel değil | FAZ 6 |
| I | **Bakım**: 7-günlük imza tazeleme (profil 5 Eylül'de ölüyor — Apple hesabı ile aynı kapı), harita üretici betiği repoya, CH-Vitrin sim (iş bitince silinir), HUKUM çift-başlık temizliği, `asc-upload` yolu | — | BEKLEYEN / kapanış |
| J | **VAY TESTİ TURU** — uyanış (K17'den beri damgasız), THE READER, RITUAL, THE GATE, sayaç halka-kalp: her sistem için yönetmenden K24 sözlüğüyle damga (vay be / iyi / anlamlı / ret); "bitti" tanımı vizyonda bu (VIZYON: "fark vay dedirtmiyorsa yama bitmemiştir") | Hiç yapılmadı — "denemeye devam" nötr geçti | FAZ 6 (tek onay ekranı: sistem × damga) |
| K | **Terminal'in "anlamlı ama vay değil" parçaları** (kıymık, kor hikâyesi, buz ışığı — K24: silinemez) | Bekliyor; vay'a çevirme fikri yönetmenden | FAZ 6 listesi (dokunulmaz, hatırlatılır) |
| L | **Karargâh raporu** — "Authenticity - MONEY IN" oturumuna her fazın SONUCU (mutfak değil) | Hiç gönderilmedi | Her faz kapanışında tek paragraf (CEVAPLAR'a + yönetmen iletir) |

## SIRALAMA — MONEY-IN etkisi × risk (kullanıcıya bağlı olmayanlar önce)

**FAZ 0 — FPS KÖK (LFA sıcak yolu; bugün; kare-kanıtlı).** Vay hissinin ön şartı: akmayan oyun kanca olamaz. Ayrıntı aşağıda "Gölge/offscreen" bölümü, FAZ 1 kalemleri. Kabul: LFA tap-yağmurunda minFps ≥ 110, hitch ≤ 5 ms/s ÖNCE/SONRA (FPSCounterHUD + `tools/numbers/hitch_olcum_guard.py` kriteri); görsel birebirlik piksel-diff ile.

**FAZ 1 — ÖDÜL/LEADERBOARD GÖRSEL KATMANI ("ne kazandım?" gözle görülür).** Şikâyet: bildirim "ödül geldi" diyor, ne geldiği görünmüyor; leaderboard canlı hissi vermiyor. Görsel katman (bizim işimiz): ÖDÜL KARTI — item görseli + miktar + kaynağı (leaderboard sırası/etkinlik) tek kartta, RealizePop/ItemDropPopup diliyle ($+5 kanonu); bildirimden gelişte AYNI kart açılır (PushDeepLinkRouter rotası); leaderboard yüzeyinde canlılık işaretleri (son güncelleme anı + sıra değişimi vuruşu) — veri tazeliği bakım ekibinin (canlı) işi, iskelet ve sinyal bizde. Dosyalar ve bulunan BUG'lar aşağıda "AYRINTI — FAZ 1". MONEY-IN: ödül görünmezse rekabet yok, rekabet yoksa geri dönüş yok.

**FAZ 2 — ONE LANGUAGE bitişi + POSTER SETİ (App Store = MONEY-IN'in kendisi).** (a) Renk dalga-3 (aşağıda; görsel birebir; mandal 142→≤110). (b) POSTER SETİ: 5 poster ekranı seçilir — LFA idle (usta+halkalar+sayaç), LFA Omegatsu, Terminal PULSE anı, Dōjō/Reader zarf töreni, Island Nişanı — `scripts/sim-probe.sh` ile 6.9" karelerde çekilir, tek dil denetiminden geçirilir (aynı palet/tipografi/ışık), App Store görsel seti TASLAĞI olarak repoya (`KANIT/poster-*.png`) + yönetmene sunulur. Metinli mağaza görselleri (slogan bantları) ayrı tasarım turu — bu planda yalnız ham poster kareleri.

**FAZ 3 — THE GATE tamamlanması.** (a) SESSİZLİK: gateChanged köprüsüne SFXManager ses-kısma kapısı (kapalıyken dünya sesleri %20'ye; açılınca RDL ceremony temposuyla döner) — K56 hükmü hâlâ açık: uygulanmadan önce "gri yeterli mi, ses de kısılsın mı?" cevabı alınır. (b) EĞİTİM KAPISI: gri dünyada eğitime giden yol (Dōjō sekmesi/TrueMind girişi) saturation'dan MUAF — bedelin nerede ödeneceği görünür (Duolingo prensibi). Görsel karar → hükme sunulur, kendiliğinden yapılmaz.

**FAZ 4 — SES DALGASI (his üçlüsünün eksik bacağı).** SOUNDS OF THE READER'dan seçim (kopyala; orijinale dokunma; klasörün diğer içeriğine girme): tap-vuruş tıkı (PULSE'la senkron), ULTI patlaması, Omegatsu girişi, nadir onay (usta baş eğmesi), soğuma (zincir kırık), GATE canlanması, uyanış perdesi. Bağlantı noktası mevcut SFXManager/ActionSound (yeni motor YOK — JuiceEngine kurulmayacak kısıtı). Her ses ambientOn/sfxEnabled kapılarına saygılı. LİSANS: App Store öncesi yönetmen teyidi — bu planda test-sunucusu kullanımı. Kalem listesi ve mevcut altyapı aşağıda "AYRINTI — FAZ 4" (43 ses zaten kütüphaneden seçilmiş; boşluk Ulti/Omegatsu/ödül/onay/soğuma/GATE).

**FAZ 5 — Gölge Faz 2-3 (offscreen ~68→~40) + tipografi boyut kanonu.** Aşağıdaki ayrıntılarla; tipografi kanonu AYRI onay turu.

**FAZ 6 — VAY TESTİ TURU + raftaki vay kalemleri.** (a) TEK ONAY EKRANI: telefonda sırayla görülecek beş sistem (uyanış · THE READER · RITUAL zarf/sigil/soğuma · THE GATE · sayaç halka-kalp) için yönetmenden K24 damgası — "vay be / iyi / anlamlı / ret"; damga defterde mühürlenir, "ret" alan aynı yüzeyde iş emrine döner (K18-e: vay değil = aktif iş). (b) Raftaki kalemler — zemin-vuruş bağı, sarsıntı, hayalet, süpürme, çatlak — yalnız yönetmen adıyla çağırınca, her biri vitrin kanıtı → telefon → hüküm. (c) Terminal'in "anlamlı ama vay değil" parçaları (kıymık, kor hikâyesi, buz ışığı) listede hatırlatılır, dokunulmaz (K24 + K21). (d) K37/7 VAY LİSTESİ + sebep formülü ("eylemine dünyanın ANINDA, OKUNUR, KİŞİSEL tepkisi") damgalarla CEVAPLAR'da güncellenir; sonuç KARARGÂH'a tek paragraf.

**BEKLEYEN — yönetmene bağlı (plan bunları ENGEL saymaz, paralel yürür):** 🔴 **ACİL (bugün 4 Eylül): Apple hesabı Xcode'a** — kişisel-takım imza profili 5 EYLÜL'de ölüyor; ölünce telefondaki CH Görsel AÇILMAZ (yeniden imzalamak için hesap şart) + Island Nişanı da aynı kapıdan iner — tek adım: Xcode > Settings > Accounts > + > Apple Account; K56 ses hükmü; uyanış cihaz hükmü; ses lisansı (App Store öncesi).

**KAPANIŞ BAKIMI:** harita üretici betiği (`harita_uret.py`) repoya `tools/harita/` altına; CH-Vitrin sim'i iş bitince silinir; DURUM/HUKUM/CEVAPLAR her faz sonunda.

---

## AYRINTI — FAZ 1: Ödül/Leaderboard görsel katmanı (keşif: kırık halkalar bulundu)

**Keşif gerçekleri:** Ödülün KENDİSİ hiçbir yerde render edilmiyor — foreground toast düz metin (`AppDelegate.swift:145-160` → `NewComponents/Common/ToastMessageView.swift`: iki satır + SF Symbol, ödül alanı yok); `RealizePayload` (`PnLCelebrationOverlay.swift:188-199`) ve `NotificationsData` modellerinde item/miktar alanı yok; zengin ödül dili (ikon+tier+ışın) yalnız `Components/Animations/ItemDropPopup.swift`'te ve yalnız Omegatsu drop'una bağlı. 🔴 BUG: `View/MainTabView.swift:723` (deeplink tap) ile `:744` (haptic+dismiss tap) AYNI toast'a bağlı — sonraki kazanır, bildirime dokunmak hiçbir yere gitmiyor. 🔴 `Components/MainTab/PushDeepLinkHost.swift:33-72` rota sözlüğünde `/reward`, `/leaderboard` YOK. Leaderboard: 5dk cache (`LeaderBoardRepository.swift:17`), yalnız kendi aksiyonunda tazelenir (`LeaderBoardViewModel.swift:23-32`), polling/socket/pull-to-refresh yok; ödül vaadi tablosu yalnız `LiveEventDetailView.swift:302-330`'da. Rewards ekranı kapalı (`FeatureGate.swift:103`, sunucu 403 — bakım ekibi).

**Yapılacak (görsel katman, bizde):**
1. **Ödül kartı** — yeni `NewComponents/Common/OdulKarti.swift`: `ItemDropPopup`'ın dilini (ItemIcon + tier rengi + ışın) ödül türlerine genelleştirir: Gold/P1X miktar chip'i (BalanceDeltaWatcher'ın "+N" diliyle, $+5 kanonu), item ise ikon+tier, kaynağı ("Leaderboard #3 · haftalık"). Tek bileşen, üç çağrı yeri: toast (kompakt hal), bildirimden geliş (tam kart), leaderboard ödül-vaadi (ön izleme).
2. **Toast bug'ı** — `MainTabView.swift:723/744` çift gesture teke indirilir (haptic+dismiss+deeplink tek closure); `PushDeepLinkHost` sözlüğüne `/reward` ve `/leaderboard` rotaları (LeaderBoard ekranı + ödül kartı sunumu).
3. **Payload** — `NotificationsData`/toast modeline opsiyonel `odul` alanı (tür, miktar, itemCode); sunucu göndermiyorsa kart yalnız metinle düşer (geriye uyumlu). Sunucu payload genişletmesi BAKIM EKİBİNİN işi — CEVAPLAR'a not.
4. **Leaderboard canlılık** — `LeaderBoard.swift`'e `.refreshable` + "son güncelleme · Xsn önce" damgası + sıra değişiminde tek-atış vuruş (RDLMotion.reveal); ödül vaadi şeridi (LiveEvent'teki `rewardTable` dilinin ana tahtaya taşınması). Saliselik tazeleme = sunucu/soket işi (bakım ekibi) — bizde yalnız görünür sinyal.

### FAZ 1 UYGULAMA REÇETESİ (satır düzeyi — Plan-ajanı, sunucu kodu dahil okundu)

**Sunucu gerçeği (bakım ekibine SÖZLEŞME):** `CryptoHighwayServer/.../leaderboard.reward.service.ts:354-360` ödül push'u `templateKey:'CUSTOM'` + başlık/gövde — `data`/`deepLink` YOK; leaderboard ödül config uçları ADMIN-only (`leaderboard.route.ts:63-72,101-106,213-218`), public yanıt ödül taşımıyor. → İstemci sözleşmesi (sunucu şemasıyla uyumlu `rewardItemSchema`): push `data` anahtarları `rewardType (P1X|GOLD|ITEM) · rewardAmount · rewardItemCode · rewardItemLevel · rewardSource` + `deepLink: "/reward"`; ayrıca public `GET /leaderboards/:title/rewards` → `{minRank,maxRank,rewards:[{type,amount,itemCode}]}`. Bunlar CEVAPLAR'a "canlıya iletilecek" olarak yazılır; istemci tarafı sözleşme gelmeden de KIRILMAZ (payload nil → eski toast).

1. **`NewComponents/Common/OdulKarti.swift` (yeni):** `OdulPayload{tur: gold|p1x|item, miktar, itemCode?, itemLevel, kaynak}` + `from(pushUserInfo:)` (anahtar yoksa nil) + `OdulKarti(hal: .kompakt|.tam)`. Görsel dil ItemDropPopup'tan KOPYA (o dosya tören-zamanlaması mühürlü, refaktör yok): tier eyebrow (:298-306), `TierFrameView{ItemIcon}` (:312-327), kart zemini `deepNavy` + gradient stroke 0.7 + shadow (kök RoundedRectangle → offscreen KUCUK), `CountingText` count-up (`RDLMotion.arrive`), `FrameMogCornerGem`. Loot beam/partikül ALINMAZ (K17). Renk yalnız token (`brandGold` kazanılan altın, `brandCyan` P1X, `TierDisplayInfo.color` item). Köprü butonu `LFAPressStyle` + `.tap/.light`. Anahtarlar EN/TR: `odul.kart.eyebrow` (REWARD/ÖDÜL), `odul.kart.bridge.wallet` (YOURS · SEE IT IN WALLET / SENİN · CÜZDANDA GÖR — `·` zorunlu).
2. **Toast BUG (iki tane):** `MainTabView.swift:723-728` deeplink tap SİLİNİR; `:744-750` tek closure: haptic → `rota/odul` yakala → mevcut `withAnimation(.easeInOut(0.2)) showToast=false` → 0.25s sonra `odul` varsa `.odulKartiGoster` post, yoksa `PushDeepLinkRouter.shared.handle(rota)` → `drainPendingNotificationsAfterToast()`. (Silinen `.easeOut` ile ham animasyon sayısı 1 DÜŞER — rdl_benimseme yeşil.) İkinci bug: `PendingToast` (`:1726-1731`) `deepLink`/`odul` taşımıyor, `drainPendingNotificationsAfterBarbell` (`:1171-1182`) `toastDeepLink`i sıfırlamıyor → bayat rota; alan eklenir, drain'de atanır. `@State toastOdul` (`:79`), `:793` atama, `:720` `ToastMessageView(... odul:)`; `ToastMessageView.swift:20` `var odul: OdulPayload?`, `:46-48` arasına kompakt kart. `AppDelegate.swift:157` userInfo'ya `odul` (from pushUserInfo), arka-plan dokunuşu `:185-192` öncesine `stashOdul + handle("/reward")`.
3. **Rotalar:** sheet host YOK — kanon: leaf host + NotificationCenter (`AchievementCelebrationHost`, `PackRevealHost` emsali); kök zincire modifier EKLENMEZ (type-check bütçesi `:558-563`) → `MainTabView.swift:660-663` ZStack'ine `OdulKartiHost()` (yeni dosya `Components/Animations/OdulKartiHost.swift`: perde + `OdulKarti(.tam)` + `CelebrationExclusion` dar kapısı (omegatsu/dropPopup/modalSheet açıkken 0.5s×12 bekle), `odulKartiActive` bayrağı `CelebrationExclusion.swift:101` + `quietForAutoPresent` (:178-195); tek sting: item ancient/primal → `.rare/.heavy`, diğer → `.success/.successPop`; köprü: item→`router.pushInventory()`, gold/p1x→`router.pushWallet()` (RewardsView 403-kapılı — dokunulmaz)). `PushDeepLinkRouter.swift:26-40` `stashOdul/consumeOdul`; `PushDeepLinkHost.swift:66-67` sonrası `case "/leaderboard": router.pushLeaderBoard(context: .lfa)` (probe `leaderboard` ile aynı, `MainTabView:1394`), `case "/reward": consumeOdul → post ?? pushWallet()`; `DeepLinkRouter.acceptedPaths` (~:66-78) ikiz çivisi (deeplink_sahipligi R2).
4. **Leaderboard canlılık:** `LeaderBoardListView.swift:173` sonrası `.refreshable { HapticManager.fire(.soft); await vm.refreshAwaiting() }`; VM'ye `@Published lastUpdatedAt` (`:60` receiveValue'da Date()) + `refreshAwaiting()` (Combine→async: `for await` isLoadingFirstPage); damga `:117 Spacer` yanına mono 9pt, tik `Timer.publish(every: 30)` (`TopNavigatorBar.swift:23-32` emsali; saniye hassasiyeti pil vergisi — dakika; `.periodic(by:1)` nöbetle yasak); sıra değişimi: `oncekiSelfRank/selfVurus` state, `.animation(RDLMotion.honest(.reveal), value: items.map(\.id))`, yükselişte `HapticManager.fire(.soft)` + 1.02 scale tek-atış; rank sayısı zaten `.numericText`. **Ödül vaadi şeridi:** sunucu vermiyor → ÇİZİLMEZ (olmayan_mekanik/skor_kaynagi nöbetleri + HUKUM:296-298 devri); istemci hazırlığı `Components/LeaderBoard/OdulVaadiSeridi.swift` (`LiveEventDetailView.swift:302-335 rewardTable` dili) `FeatureGate.leaderboardRewardStripEnabled=false` arkasında — uç gelince açılır.
5. **Doğrulama:** DEBUG probe `MainTabView.swift:1566` öncesine `case "odultoast"` (6sn sonra `.showInAppToast` + `odul` payload'lı) ve `case "odulkart"` (`.odulKartiGoster`); `bash scripts/sim-probe.sh odultoast odulkart leaderboard` → kareler; `bash tools/nobetler.sh` yeşil (deeplink_sahipligi, rdl_benimseme, tipografi, buton_merdiveni, dokunus_hissi, offscreen, sicak_yol, toren_yaz_oku, strings_doctor --strict, kanonik_ad).

## AYRINTI — FAZ 2b: Poster seti (mevcut hat üzerinden)

**Keşif:** fastlane yok; ev yapımı hat var ve çalışıyor: `scripts/sim-probe.sh` (oturum tohumlu `-uiProbe <rota>` çekimi → `karne/probe/<rota>.png`), `scripts/piksel-diff.py`, `scripts/asc-upload-appstore-screens.py` (6 kare: 01-lfa · 02-terminal · 03-p1x · 04-forge · 05-leaderboard · 06-founder; EN yüklü, TR seti review kilidinde). `AppStoreSubmission/screenshot-captions.md` kadraj kuralları (SIMULATED çipi zorunlu, gerçek-para iması yasak).
**Yapılacak:** görsel devrim sonrası 6 karenin YENİDEN çekimi (usta+halkalar+halka-kalp sayaç, PULSE Terminal, zarf töreni Dōjō, Island Nişanı kompozit) + 2 aday kare (`packreveal`/`dropnow` — ödül kartı FAZ 1'den sonra); tek-dil denetimi; `KANIT/poster-*.png` repoya; `asc-upload` yolu düzeltilir (`ASC_SHOT_DIR` eski repoyu gösteriyor — bu repoya). Yükleme yönetmen "yükle" deyince (review kilidi + TR seti durumu not).

### FAZ 2b UYGULAMA REÇETESİ (satır düzeyi — Plan-ajanı)

**Ölçülen gerçekler:** CH-Vitrin = iPhone 17 Pro 6.3" (1206×2622) — ASC 6.9" seti 1320×2868 ister → poster için YENİ sim `CH-Poster` (iPhone 17 Pro Max, iOS 26.5; iş bitince silinir — var olan cihaza dokunulmaz). **Perde çözümü:** bayraklar diskte doğruymuş, sorun cfprefsd önbelleğiydi (sim kapalıyken temiz); KESİN kaldıraç = başlatma argümanları `-hasSeenFirstLaunchDisclaimer 1 -policy.seenVersion 9999` (NSArgumentDomain, `sim-probe.sh:177-180` deseni; `-seedProbeDefaults` `ProbeDefaultsSeed.swift:55-73` policy'yi yazmıyor). **Gerçek oturum:** `-fbCustomToken` ← `CryptoH1/CryptoHighwayServer/scripts/mint-sim-token.sh` (YEREL mint, servis anahtarı var; `CHW_SIM_EMAIL` varsayılan yönetmenin hesabı; 1 saat; çıktı canlı repo `.sim-token` — salt okunur okunur). `scripts/sim-probe.sh` bu worktree'de 3 yerde kırık (`:82` bundle canlı, `:83` token yolu, `:219` sips 900px küçültme) → ham simctl ile çekilir ya da 3 satırlık yama. **Rota boşlukları (kod işi, DEBUG-only, `MainTabView.swift:1566 default:` öncesi):** `dojohome` (`router.pushDojoHome()` — `dojo` rotası DojoGate açıyor, DojoHome değil) ve `pulsenow` (Terminal PULSE anı: `NewTerminalViewModel.numpadValue`'ya VitrinView senaryosu gibi zamanlı atama — vitrin postere giremez, üstünde "VITRIN" yazısı var).

**Komut iskeleti:** sim yarat+boot+`status_bar override --time 9:41 --batteryLevel 100` → Debug build (probe DEBUG-only) → install → token mint → ORTAK argümanlar (`-fbCustomToken $TOK -seedProbeDefaults -noPushPrompt -noAutoDailyReturn -noAchievementPop -hasSeenFirstLaunchDisclaimer 1 -policy.seenVersion 9999 -app_language en`) → iki-aşamalı tohum (launch 8sn, terminate) → `kare <rota> <png> <bekleme>` fonksiyonu (`simctl io screenshot`, `sips -g` ile 1320×2868 doğrulama). Bekleme ≥16sn (soğuk açılış). TR seti `-app_language tr` → `KANIT/tr/`.

**Rota tablosu (6+2):** 01 `lfa` (`:1361`; idle: usta arka duvarda, halkalar h*0.34, sayaç halka-kalp; `streak` rotası YANLIŞ — StreakHub açar) · 02 `omegatsunow` (`:342-350`, 3sn deterministik; 1M · ANCIENT · streak 12) ya da `omegatsu` (30sn tavan) — `-noAchievementPop` şart (önceki set bu kareyi kaybetmişti) · 03 `terminal` (+ `pulsenow` gelene dek kart boş; uyanış overlay'i 16sn'de bitmiş olmalı; **SIMULATED çipi `TerminalValueCard.swift:115` kadrajda ZORUNLU**) · 04 `dojohome` (eklenecek; tören koşulu TrueMind açık + streak>0 + `-ritual.envelopeDay ""` argümanı; 0.3sn aralıklı 6 kare tarama) · 05 `leaderboard2` (`:1401`, isimsiz — gizlilik) ya da `leaderboard` (`:1394`) — karar yönetmenin · 06 `foundernow` (`:1482-1499`; pop 9.5sn'de, ömrü 1.4sn → 0.4sn aralıklı 20 kare tarama; taze hesap şart) · 07 `dropnow` (`:1506-1515`) ya da `packreveal` (`:1374`, 8sn) · 08 Island: token'lı normal açılış → 12sn → `simctl launch com.apple.Preferences` → 3sn → kare (adadaki streak yalnız gateChanged'de tazelenir — planMet=false hesapta "THE READER IS WAITING.").

**Kare kontrolü:** 1320×2868 · perde/auth/yükleme ekranı yok · SIMULATED okunur (#3) · GATE grileşmesi poster hesabında KAPALI (planMet=true ya da TrueMind kapalı) · tek dil · tek doktrin accent'i, HUD mono · gerçek-para iması yok · `piksel-diff` taban gürültü. **asc-upload:** `ASC_SHOT_DIR` env ile bu repo `KANIT/`; `:16 FRAMES` 8 poster adı; `:14 ASC_LOC_ID` yeni sürüm id'si (env); kimlik `.asc-auth.env` canlı repoda (salt okunur source); set varsa önce DELETE; "In Review" iken yaratılamaz. Yükleme yalnız yönetmen "yükle" deyince.

### FAZ 6 UYGULAMA REÇETESİ — VAY TESTİ TURU (satır düzeyi)

**Telefonda tetik tarifleri (oyuncu diliyle yönetmene verilecek):** (1) UYANIŞ: oyunu tamamen kapat → aç → Terminal'e gir (kutlamalar ayarı açık; açılış başına bir kez; sim'de görülemez). (2) THE READER: LFA aç → usta silik → yamult → yalnız göz takip → TAP'la combo → usta yaklaşır (0.55→0.75→0.90), bakış yapışkanlaşır; nadir onay: zincir uzayınca tek atış (günde en çok bir). (3) RITUAL: Profil → kimlik kartı → Dōjō; günün İLK girişinde zarf töreni (0.9sn); soğuma = streak 0 (gerçek bedel; vitrin soğuma sahnesi YOK — `VitrinView.swift:144` `readerCold: true` varyantı 3 satır). (4) THE GATE: plan tamam değilken aç → gri → eğitimi tamamla → ekran girişinde 60sn penceresi → 0.9sn'de renk. (5) SAYAÇ HALKA-KALP: LFA, TAP (K66 "OKEY" yerleşim onayı var; sözlük damgası yok).

**Damga tablosu (CEVAPLAR'a):** sistem × tetik × damga × yönetmen cümlesi (parafrazsız) × işlem × nöbet; sözlük K24: vay be = DOKUNULMAZ + nöbet · biraz vay/iyi = kalır · anlamlı = koru-işle · nitelemesiz ret = kaldır. Sistem başına AYRI hüküm (K16-a).

**HUKUM'a işleme:** vay be → DOKUNULMAZLAR'a maddeli mühür + `tools/numbers/<sistem>_guard.py` (pulse_cekirdegi deseni: docstring alıntı → `kodu_ayikla` → `MUHUR{madde:[(dosya,[izler])]}` → `YASAK` → `_kendini_sina` → main çıkış kodları → `sys.exit`; `nobetler.sh` diskten keşfeder). Örnek ReaderPresence 5 iz: `case .omegatsu: return (0.90, 1.12, -10)` (:136) · `gaze: gazeMotion.gaze,` (:173) · `eyeFree: false)` (:177) · `case .omegatsu: return (1.6, 0.30)` (:148) · `.degrees(Double(nod) * 4), anchor: .bottom)` (:189) + YASAK `repeatForever`. Anlamlı → YASAKLAR "ANLAMLI'yı silmek" kapsamına ad; ret → YASAKLAR'a kayıt.

## AYRINTI — FAZ 4: Ses dalgası (altyapı hazırmış — boşluklar net)

**Keşif:** `CryptoHighway/Audio/` 43 CAF (36 SFX + 7 ambiyans) ZATEN SOUNDS OF THE READER'dan seçilmiş (SFXManager.swift:25 — 2026-07-17); miks hiyerarşisi + tier evrimi kurulu; ambiyans hatları (dojo/storm/forge) var. 🔴 ULTI ve OMEGATSU için ÖZEL ses YOK — oyunun en büyük anı jenerik Apple `SFX.rare` ile geçiyor. Ödül teslimi/claim için ayrı ses yok. Bilinçli sessizlikler korunur (Terminal vuruşu K22, çift-ses yasakları).
**Yapılacak (yeni motor YOK, mevcut ActionSound'a 5-6 case):** `omegatsuGiris` (boss açılışı), `ultiPatlama`, `nadirOnay` (usta baş eğmesi — RITUAL), `soguma` (zincir kırık), `gateCanlanma` (dünya renklenirken), `odulTeslim` (ödül kartı) — kütüphaneden seçim (kopyala, orijinale dokunma), CAF'a çevir, `Audio/`'ya koy (senkron klasör — pbxproj dokunmadan bundle'a girer), miks hiyerarşisine yerleştir (zirve 0.88 bandı), çağrı yerleri: LFAOmegatsuResultHost, ULTI basışı, ReaderPresence nod, readerCold geçişi, MainTabView gateChanged, OdulKarti. LİSANS teyidi App Store öncesi (DURUM:96 borcu) — test sunucusunda serbest.

### FAZ 3 UYGULAMA REÇETESİ — GATE sessizliği + eğitim kapısı (satır düzeyi)

**Ses kısma gerçeği:** master/duck YOK (`SFXManager.swift` yalnız `progressionScale` :348 + `PlayerPool.play(scale:)` :136-144; `AmbienceManager.duck` :137-148 zamanlı/geçici — kapı için uygun değil). `play(_ sfx: SFX)` :316-319 = Apple sistem sesi, API'de seviye yok, sözleşme "havuza yönlendirilmez" (55 çağrı) → KISILAMAZ. Kısılabilen: `playEnhanced` :374-381 (206 çağrı), `playEnhanced(SFX)` :325-335, `playAttackThrottled`. Görsel `EffectsSettings.ambientOn` ses kapısına BAĞLANMAZ. Ses oturumu `.ambient+mixWithOthers` (AppDelegate:238) — telefon testinde sessiz anahtar KAPALI.
**Kod:** `RDLMotion.swift:51` altına `static let ceremonySeconds: TimeInterval = 0.90` (saniye hâli — sayı icat edilmiyor, :51'deki 0.90) · `SFXManager` `dunyaOlcegi` (0.2/1.0) + `setDunyaSessiz(_:)`; :331 `pool.play(scale: dunyaOlcegi)`, :380 `scale * dunyaOlcegi` · `AmbienceManager` `dunyaOlcegi` + `setDunyaSessiz(_:rampa:)` → `setVolume(targetVolume, fadeDuration: rampa)`; `targetVolume(for:)` :71-74 çarpanı tek yerden (transition :130 ve duck-restore :143-146 otomatik uyar) · **dinleyen: `MainTabView.swift:468-478` onReceive'in İÇİ** (singleton'lar tembel — manager-içi abonelik ilk gateChanged'i kaçırabilir; kök zaten gerçeği tutuyor): guard sonrası `SFXManager.setDunyaSessiz(!acik)` → `AmbienceManager.setDunyaSessiz(!acik, rampa: ceremonySeconds)` → `if acik { playEnhanced(.gateCanlanma, haptic: .successPop) }` (soluş SESSİZ) → `akici(ceremony){dunyaRenkli}`.
**Dürüst sınır → HÜKÜM:** gri dünyada TAM sesle kalanlar = sistem-sesi yolu (ULTI :1424 `.combo`, sağ buton :1500/:1503, TrueMindCard:240) ve ödül/tören overlay'leri — bunlar zaten saturation DIŞINDA (overlay'ler TabView'ın üstünde) → görselle tutarlı ("ödül gri dünyada da renkli ve sesli"). Sistem seslerini havuza yönlendirip kısmak = sözleşme sapması → yönetmen hükmü.
**Eğitim kapısı gerçeği:** Dōjō SEKME DEĞİL — `Screen.dojoHome` push'lu ekran (`MainFlowRouter.swift:149,573-575,742`; tek giriş `IdentityShowcaseCard.swift:102` ← Profile). TrueMind kartı yalnız `ActivityView.swift:134` (LFA sekmesi çift-tık). `.saturation` :467 TabView'a → 3 NavigationStack + tab bar gri; SideMenu ve overlay'ler renkli. SwiftUI'da alt view saturation'ı GERİ ALAMAZ → muafiyet DURUMSAL: `MainFlowRouter` `var ustEkran: Screen? { activePath.last }` + MainTabView `egitimKapisi` (.dojoHome kesin; **.activity → HÜKÜM** — hub'ın tamamı ya renklenir ya hiç) → `.saturation(dunyaRenkli || egitimKapisi ? 1.0 : 0.18).animation(RDLMotion.honest(.reveal, travel:false), value: egitimKapisi)`. Tab bar gri kalır (kapı orada değil — dünya gri, tutarlı). Tuzak: `-uiProbe dojo` DojoGate'tir; `dojohome` rotası eklenir.

### FAZ 4 UYGULAMA REÇETESİ — 6 olay sesi (satır düzeyi)

**Enum** `SFXManager.swift:70` altına: `omegatsuGiris="sfx_omegatsu_giris" · ultiPatlama="sfx_ulti_patlama" · nadirOnay="sfx_nadir_onay" · soguma="sfx_soguma" · gateCanlanma="sfx_gate_canlanma" · odulTeslim="sfx_odul_teslim"` (dosyalar `CryptoHighway/Audio/` — senkron klasör; yoksa :270 sessiz atlama). **Miks** `mixProfile` :173-199 (exhaustive): omegatsuGiris/gateCanlanma (2, 0.88 zirve) · ultiPatlama/odulTeslim (3, 0.72) · nadirOnay/soguma (2, 0.6 usta katmanı); `progressionScaledSounds` :368-370'e ilk dördü.
**Çağrı noktaları + çift-ses kararları:** (1) omegatsuGiris → `LFAPlayView.swift:854-868` onChange(isOmegatsuActive) **:858 `.mantra` yerine** (`.mantra` dojo fallback'ta yaşar :412; `.rare` :1146/1163/1174 sonuç kutlaması KALIR). (2) ultiPatlama → `:1422-1427` ultimateButton **:1424 `.combo` yerine** — commit 1109ee99 "Ultimate/Omegatsu eski sesleri değişmedi" sözleşmesi → **HÜKÜM**; hüküm gelmezse ses `canOmegatsu` onChange :937 pencere açılışına. (3) nadirOnay → `ReaderPresence.swift:202-206` `.readerNod` — ÇİFT-MOUNT TUZAĞI (DojoHome LFA yığınına push'lanınca iki ReaderPresence canlı → 2 ses) → `playAttackThrottled(.nadirOnay, minInterval: 1.0)`, reduceMotion guard'ının DIŞINDA, 0.45s gecikme (arrive.delay :205 — baş eğmenin dibi; aynı fetch'teki gateChanged ile çakışmayı da açar), `haptic(.light)`. (4) soguma → sahip `DojoHomeView.swift` (readerCold'u hesaplayan tek yer :80-81): onChange yetmez (ilk kare true / geçiş yok) → gün bayrağı `@AppStorage("ritual.sogumaDay")` (:54 envelopeDay emsali), `.onChange(of: soguk, initial: true)`; haptik YOK (hâl, ceza değil — three_senses allow). (5) gateCanlanma → MainTabView (FAZ 3 iskeleti), soluşta ses yok. (6) odulTeslim → `ItemDropPopup.swift:603` altına `asyncAfter(revealAt)` (tier chime t=0 :503-533 KALIR = giriş; dikiş merdiveni :622-624 KALIR; reveal'de ses yoktu); haptik eklenmez (Ancient/Primal follow-up'ları reveal vuruşu :632-634); FAZ 1'de OdulKarti doğunca çağrı oraya taşınır.
**CAF üretimi:** mevcut format 2ch 44.1/48k AAC-in-CAF ~1.4-1.6s; `afconvert` kırpmaz/normalize etmez → `brew install ffmpeg` sonra tek satır: `ffmpeg -i K.caf -t 1.4 -af "loudnorm=I=-16:TP=-1.5:LRA=7,afade=t=out:st=1.2:d=0.2" -ar 48000 -ac 2 x.wav && afconvert -f caff -d aac -b 128000 x.wav Audio/sfx_x.caf`. Ölçülmüş adaylar (afinfo, kütüphane): omegatsuGiris → Motions&Transitions/Air Reverse Burst 3 (0.58s hazır) · ultiPatlama → Mech-Tech/Air Valve Blast (0.79s) ya da Impacts/Basement Hit FX (0.64s) · nadirOnay → Bell Small (1.2s kırp) · soguma → Impacts/LFE Descending (ilk 1.4s) · gateCanlanma → Appear Crystal 01 / Bell Transition (1.4s pencere) · odulTeslim → Bell Cascade 1 (1.4s; Coin Drop 1 `sell` ailesiyle çakışır). **Kulak seçimi yönetmenin** (vitrin/telefon dinletisiyle). Lisans: App Store öncesi teyit.
**Doğrulama probe'ları (DEBUG, `MainTabView.swift:1566` öncesi):** `gateoff`/`gateon` (2s false, 5s true — soluş+rampa+renk+canlanma tek kayıtta) · `dojohome` · `nodnow` (dojohome + 3s readerNod) · `-probeSoguk` argümanı (DojoHome `soguk ||`) · `bossnow` (LFAPlayView onAppear: 3s isOmegatsuActive true, 6.7s false) · `ultinow` (canUltimate) · `dropnow` mevcut. Ses kanıtı: sim sesi Mac'ten çıkar ama `recordVideo` ses kaydetmez → `-sfxTrace` DEBUG argümanıyla `playEnhanced` :374'te iz satırı → `simctl launch --console`. Telefon: Release + sessiz anahtar KAPALI. Nöbet: `three_senses --strict` allow satırları (soguma, odulTeslim; :858 metin değişimi "bayat izin" güncellemesi); ham süre yok (setVolume fadeDuration nöbete girmez).

**STÜDYO SEÇİMLERİ (K28 — sorulmaz, yapılır, deftere yazılır, hüküm gelince düzelir):** ULTI sesi → `ultiPatlama`'ya geçer (sapma deftere) · Activity hub'ı gri-MUAF (eğitim kapısının odası) · sistem sesleri gri modda olduğu gibi kalır (sözleşme korunur; tutarlılık notu deftere) · leaderboard posteri `leaderboard2` (isimsiz — gizlilik; mağaza görseli herkese açık) · poster yükleme YAPILMAZ (yalnız kareler repoya; yükleme mağaza kararıdır) · 6 ses: reçetedeki ölçülmüş adaylardan stüdyo seçer, vitrin/telefonda dinletir · ses kısma: vizyonun "sessiz" maddesi gereği YAPILIR (K56 sorusu geri çekildi).

## AYRINTI — ONE LANGUAGE renk dalga-3 (FAZ 2a; küçük, güvenli; 1 teslim)

Kanıtlanmış desen (K67'nin aynısı): aynı-değer literaller → `Color.swift` token'ı; girdi→renk tabloları → `IKINCI_DERECE` tescili; renk DEĞERİ asla değişmez.

- `View/Main/Streak/StreakHubView.swift` (8): madalya çiftleri (bronz `CD7F32`/`8B5A2B` vb.) → `madalyaBronz/…` token çiftleri; `FF0000` canlı kırmızı → bağlamına bak (statusAlarm ile AYNI değer mi? değilse kendi token'ı).
- `Components/LFAGame/InstantComboView.swift` (7): combo yüzeyi — LFA glow merdiveniyle akraba değerler varsa MEVCUT `comboPrimal/Mythic/…` token'larına bağla; kalanına token.
- `View/Main/SideMenuView.swift` (üç ham gri :677-679): tek `menuGri` ailesi ya da mevcut `brandMuted`/opaklık helper'ları (DEĞER birebirse).
- Dağınık ~40 (MarketAttackOverlay:46, ItemDropPopup:324, NameColorSheet:32, PurchaseScreen 5, Pro CryptoTickerRow:27 …): dosya başına aynı desen; NameColorSheet kullanıcı-seçimi renk paleti ise DINAMIK/veri-güdümlü sayılabilir — tescil, taşıma değil.
- Doğrulama: `rdl_token_guard` LITERAL 142 → hedef ≤110 ve GERÇEK AD-HOC ≤50; Debug build + telefon teslimi; görsel fark iddiası YOK (değerler birebir).

## AYRINTI — Gölge/offscreen = FPS KÖK (FAZ 0 = aşağıdaki "FAZ 1 — LFA sıcak yolu"; FAZ 5 = "FAZ 2-3")

Keşif (ajan, ayna-koşuyla): 77 BUYUK = 67 shadow + 10 blur; ~49'u accent-glow (14'ü `glowShadow()` token'lı, ~35 elle), 18'i siyah derinlik. Tören/modal host'larında yaygın desen: aynı panelde ÇİFT gölge (glow + siyah). KRİTİK: FPS'in iki en ağır kalemi mandalın radarında bile değil — (1) LFA combo sayısının 4-yön `radius:0` outline'ı + glow = HER VURUŞTA 5 offscreen pass (sayı her tap'ta yeniden çizilir); (2) FocusChamber amblem gölgesi TimelineView gerçek-saatinde — ekranın %92'si üzerinde HER KAREDE.

**İkame desenleri (sınıf → ucuz teknik):** `radius:0` outline → 4 siyah offset Text kopyası (MATEMATİKSEL birebir) · pill/CTA ve dairesel glow → RadialGradient altlığı (kanon: `Components/Signal/LFAButton.swift:273,365` — "Blur YASAK" yorumlu, yönetmen-kabullü aile) · ince-stroke (şimşek) glow → geniş-stroke halo (1-2 halka) · kart glow → soğan-halkası `strokeBorder` · siyah derinlik → İKAME YOK (statikse bırak; çift-gölgede accent yarısı sökülüp teke iner) · statik blur → gradient'i yumuşat ya da bırak · sub-piksel blur (0.5-0.6) → SİL (emsal: FocusChamber:550 mote sökümü). Önceden-bulanık asset YOK (blur'lar doktrin-rengine parametrik).

**BIRAK listesi (dokunulmaz):** TerminalActionPanel:89 (K18 PULSE mührü) · FocusChamber:425 kor hattı (mühür yorumu) · MarketAttackOverlay + PurchaseAscension tek-atış dramaları · tören/modal host'ları (steady-state ~0; yalnız Faz 3'te isteğe bağlı) · LFAPlayView:1357 statik zemin blur'u · numeral glow'un kendisi (glowOn-kapılı, metin-şekilli — RadialGradient taklit edemez).

**FAZ 1 — LFA sıcak yolu** (~yarım gün, 2 dosya; mandal 77→~68): FocusChamber 3 sub-piksel blur SİL + 2 şimşek-gölgesi → halo + amblem gölgesi → RadialGradient; LFAPlayView 4-yön outline → 4 offset kopya (birebir) + 3 nav-buton glow'u → LFAButton kanonu.
**FAZ 2 — canlı-değer glow'ları** (~1 gün, ~10 dosya; → ~55): PositionsCard pnlHeat, InstantCombo per-tap, sekme pill'leri, CTA pill'leri (DailyChallenge/QuantumForge/Caravan…) → RadialGradient/halo.
**FAZ 3 — statik kart yüzeyleri** (~1-1.5 gün; → ~40; görsel riski en yüksek — kalem kalem hüküm listesine): çift-gölge kartlarda accent yarısı → soğan-halkası (siyah derinlik TEK kalır), OrderHub 3 BUYUK, equip-section `blur(4,opaque:)` kaldırma denemesi, huzme blur'ları → genişletilmiş gradient.

**Kültür kuralı:** RadialGradient ikamesi görseli TEKNİK olarak değiştirir → Faz 1 dahil, görsele dokunan HER kalem yönetmene ÖNCE/SONRA kare çiftiyle TOPLU onay ekranında sunulur; RET edilen satır geri gelir (emsal: FocusChamber:566 yorumu).

**Dalga-4 doğrulaması:** `scripts/sim-probe.sh <rota>` ÖNCE/SONRA kare + `scripts/piksel-diff.py --taban` (taban = aynı build'de 2 ardışık kare gürültüsü; oransal hüküm) · `offscreen_census` düşüş · FPSCounterHUD ile LFA tap-yağmurunda **minFps ≥ 110, hitch ≤ 5 ms/s** ÖNCE/SONRA (`tools/numbers/hitch_olcum_guard.py` kriteri).

## AYRINTI — Tipografi boyut kanonu (FAZ 5b; ayrı onay ister; bu planda yalnız çerçeve)

359 çıplak `.system(size:)` mandal altında kilitli (büyüyemez). Tam kanonlaşma = rol token'ları (`RDLType.hudRakam(28)` gibi) kurmak ve ~120 dosyaya dokunmak — BÜYÜK iş, görsel risk düşük ama diff dev. Öneri: bu dalga AYRI bir plan turu olarak, Dalga 3-4 bittikten ve yönetmen "devam" dedikten sonra açılır. Bu planda taahhüt YOK; yalnız kapı not edildi.

## Verification (her faz için ortak "bitti" tanımı)

1. Nöbetler: `python3 tools/numbers/rdl_token_guard.py` + `tipografi_guard.py` + `tools/perf/offscreen_census.py` — 133 nöbet YEŞİL, düşüş sayıları raporda; pre-push `--no-verify` YASAK.
2. Debug build (sim) → BUILD SUCCEEDED; kişisel-takım Release reçetesi → telefona kurulum + `Launched` kanıtı (Island embed'i geçici ayrık — bilinen cerrahi; hesap açılınca embed geri).
3. FAZ 0 kabulü: FPSCounterHUD ile LFA tap-yağmurunda minFps ≥ 110 ve hitch ≤ 5 ms/s ÖNCE/SONRA tablosu + piksel-diff (taban gürültü ölçülü) — fark görülürse kalem HÜKME döner.
4. FAZ 1 kabulü: sim'de bildirim rotasından (`-uiProbe` / deeplink) ödül kartının açıldığı kare + leaderboard yüzeyinde canlılık işaretinin karesi; telefonda gerçek ödül akışı yönetmen hükmüyle.
5. FAZ 2 kabulü: 5 poster karesi repoda (`KANIT/poster-*.png`), tek-dil denetimi (aynı palet/tipografi/ışık) + mandal düşüşü.
6. FAZ 3-4 kabulü: telefonda duyulur/görülür — GATE kapalıyken ses kısılır, açılınca döner; her ses olayı doğru anda (vitrin/telefon kanıtı); lisans notu defterde.
7. Görsele dokunan her kalem HUKUM-DEFTERI'ne (K24 sözlüğü: vay be / iyi / anlamlı / ret); defterler + commit + push `feat/gorsel-deneyim` her faz sonunda.

## Dokunulmazlar (bu plan boyunca)

SIMULATED damgaları (metin/görünürlük/font birebir) · mühürlü `fillGradient` bloğu · $+5 RealizePop · PULSE hissi · uyanış · Reader ailesi disiplini · canlı sunucu/main/TestFlight · `--no-verify` yasak.
