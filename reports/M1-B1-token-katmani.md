# M1-B1 · Tema token katmanı — ölçüm tablosu ve piksel farkı raporu

**Tarih:** 2026-09-21 · **Dal:** `sk` · **Kapsam:** yalnız token katmanı.
Ham renk süpürmesi (adım 2) ve sunucu hazırlığı (adım 3) bu rapora dahil
değildir. Chrome, TabView, üst çubuk, ray, çekmece, Classic anahtarı ve
Activity karnesine **dokunulmadı** (M1-B2..B5, Perşembe).

---

## 0 · Ne yapıldı

`Color.swift` · `Font.swift` · `RDLOlcu.swift` · `RDLYazi.swift` tema-indeksli
hâle geldi. İki yeni dosya:

| dosya | işi |
|---|---|
| `CryptoHighway/Extensions&Enums/SKTema.swift` | dokuz tema × (14 renk rolü + yazı üçlüsü + 7 ölçü rolü). `Color(hex:)` **çağırmaz** — değerler dize. |
| `CryptoHighway/Extensions&Enums/TemaYonetici.swift` | yürürlükteki temanın tek imleci; `-sk_tema <ad>` argümanı → `UserDefaults` → varsayılan `.pro`. |

Araç tarafı: `tools/ortak/rdl_tokenlari.py` (token çözücü) ve
`scripts/tema-kare.sh` (oturumsuz kare çekici).

**Varsayılan tema `.pro`dur ve bu bir ürün kararı değil, bir korumadır:** Pro
= bugünkü CH görünümü. Katman bugünü değiştirmemeli.

---

## 1 · Site ölçümü (`Server/src/features/app/site.shell.ts`)

Sitenin `:root` bloğu ölçüldü (satır 137-138) ve M0 taslak sayfasının
`:root`u ile **çaprazlandı: bire bir aynı**. Default teması budur.

| rol | site `--değişken` | değer |
|---|---|---|
| zemin | `--bg` | `#031822` |
| kart | `--panel` | `#0a2230` |
| girdi | `--in` (M0) | `#062330` |
| çizgi | `--line` | `rgba(45,212,168,.25)` → `#2DD4A8` α0,25 |
| metin | `--text` | `#dbe7ee` |
| soluk | `--muted` | `#7d95a3` |
| vurgu | `--cyan` | `#2DD4A8` |
| amber | `--amber` | `#FFC24B` |
| zarar | (M0 `--loss`) | `#ff7a6b` |
| veri | (M0 `--data`) | `#53EAFD` |
| kor | (M0 `--fire`) | `#ff8a3d` |
| menekşe | (M0 `--violet`) | `#a78bfa` |
| vurgu üstü | (M0 `--onmint`) | `#03231a` |

**Yazı:** site gövdesi `"SF Mono", SFMono-Regular, ui-monospace, Menlo,
Consolas, monospace` — yani Default teması **mono** presetidir (M0
`THEMES.default.type = 'mono'` ile aynı).

**Ölçü:** sitede kart köşesi 12, iç boşluk 24, düğme köşesi 8, etiket
(`.eyebrow`) 11 px / 3 px aralık, gövde 14 px. ⚠ Bu değerler **telefona
taşınmadı**: site bir masaüstü sayfasıdır ve plan §0.3'ün rol kuralları
(kart köşe 8 · iç boşluk 12 · etiket 10 px / 0,22 em) telefon için ayrıca
karar verilmiş ölçülerdir. Katman §0.3'ü uygular; site yalnız **renk ve
aile** kaynağıdır. Bu ayrım bilerek yazıldı: karıştırılsaydı telefonda
24 px iç boşluklu kartlar doğardı.

---

## 2 · Dokuz tema × on dört rol (kod tablosu)

Kaynak: `M0/m0/ch-sk-m0.html` `.dev[data-theme=…]` blokları (sekiz tema) +
depo ölçümü (Pro). `SKTema.swift`teki tablo budur.

| tema | zemin | kart | girdi | çizgi | metin | soluk | vurgu | kazanç | veri | zarar | amber | kor | menekşe | vurgu üstü |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Default** | 031822 | 0A2230 | 062330 | 2DD4A8 α,25 | DBE7EE | 7D95A3 | 2DD4A8 | 2DD4A8¹ | 53EAFD | FF7A6B | FFC24B | FF8A3D | A78BFA | 03231A |
| **Simple** | FFFFFF | F4F4F5 | EBEBED | 000000 α,14 | 111111 | 707070 | 111111 | 0F9D6E | 0F9D6E | D6453D | 4A4A4A | 1F1F1F | 3A3A3A | FFFFFF |
| **Focus** | FFFFFF | F4F4F5 | EBEBED | 000000 α,14 | 111111 | 707070 | 111111 | 2B2B2B | 2B2B2B | 8D8D8D | 4A4A4A | 1F1F1F | 3A3A3A | FFFFFF |
| **Pro** (bugün) | 121212 | 000000 α,20 | 2E2E2E | 2DD4A8 α,18 | FFFFFF | 94A3B8 | 2DD4A8 | 10B981 | 53EAFD | EF4444 | F59E0B | F97316 | 8B5CF6 | 020E14 |
| **V** | 0A0806 | 120E09 | 0F0B07 | FFB000 α,14 | FFB000 | B57A00 | FFB000 | FFB000 | 8CC6D9 | FF5A1F | FFD166 | FF5A1F | C9A0FF | 1A1200 |
| **Highway** | 02121A | 062230 | 041A25 | FFC24B α,22 | E6F1F5 | 7FA0AD | 2DD4A8 | 2DD4A8 | 53EAFD | FF7A6B | FFC24B | FF8A3D | A78BFA | 03231A |
| **Phosphor** | 020A05 | 06140B | 04100A | 33FF66 α,25 | D9FFE0 | 5F9E70 | 33FF66 | 33FF66 | 7DFFD0 | FF6B4A | B8FF5A | FFB347 | 9DFFB0 | 02150A |
| **Dōjō** | 070B1A | 0F1530 | 0B1026 | DAB2FF α,22 | E8ECFF | 8B93B8 | 53EAFD | 53EAFD | DAB2FF | FF5D8F | DAB2FF | FF8A3D | DAB2FF | 06131A |
| **Ledger** | 0B0B0D | 141417 | 0F0F12 | FFC24B α,25 | EFE9DC | 8C877A | FFC24B | FFC24B | 9AD1FF | FF6B6B | F0E6C8 | FF9F43 | C7B4FF | 2A1E00 |

¹ **h.47 açık (plan §0.4).** M0 tablosunun kuralı "kazanç yoksa vurgu"
olduğu için Default'un kazancı mint. Bugünkü CH'nin kazancı `#10B981` ve o
Pro temasında aynen duruyor. Hüküm gelince değişecek tek satır
`SKTema.palet` içindeki `varsayilan.kazanc`tır.

### Pro'nun değerleri nereden ölçüldü

| rol | bugünkü kaynak | kanıt |
|---|---|---|
| zemin | `color-background-dark` #121212 | 98 çağrı — dağılımın tepesi |
| kart | `colorBlack` α0,2 | oyunun kart malzemesi (2026-09-15 ölçümü: 28 ↔ 14) |
| girdi | `color-surface-dark` #2E2E2E | `CustomSegmentedPicker`, `ControllersItem` zemini |
| çizgi | `brandCyan` α0,18 | `accentBorder()` |
| metin | `color-text-dark` #FFFFFF | 1.409 çağrı |
| soluk · vurgu · kazanç · zarar · amber · kor · menekşe · vurgu üstü | `brandMuted` · `brandCyan` · `brandGreen` · `brandRed` · `brandAmber` · `tierAncient` · `brandPurple` · `inkOnAccent` | `Color.swift` kanonu (88 · 419 · 33 · 79 · 146 · 36 · 65 · 48 çağrı) |
| veri | `lfa-second-blue` #53EAFD | asset; M0 `--data` ile aynı değer |

**Temaya BAĞLANMAYAN renkler** (bilerek): coin renkleri (BTC/ETH/SOL),
eşya kademesi (`tier*`, `ItemTier`), kimlik aksanları (bushido/tempest/
tetsu), `statusOk`/`statusAlarm`, sıcaklık jetonları (`pulse*`). Bunlar tema
değil **kimlik** taşır; temaya bağlanmaları rolleri yok ederdi. Bir hata
rengi tema değişince kaybolmamalı.

---

## 3 · Yazı ve ölçü

### Aileler — ve pakette olmayanlar

Pakette **iki aile** var: Inter (18 kesim, `Info.plist` `UIAppFonts`) +
sistem mono. Taslağın presetleri sekiz font daha istiyor:

| tema | preset | gövde / başlık / etiket | pakette OLMAYAN (`eksikAile`) |
|---|---|---|---|
| Default · Highway | mono | mono / mono / mono | — |
| Simple · Focus | sansall | Inter / Inter / Inter | — |
| **Pro** | sans | **Inter / Inter / mono** (bugünkü karışım) | — |
| V | forge | mono / mono / mono | JetBrains Mono · Cinzel |
| Phosphor | crt | mono / mono / mono | Share Tech Mono · VT323 |
| Dōjō | tech | Inter / Inter / mono | Chakra Petch · Orbitron · Share Tech Mono |
| Ledger | serif | mono / mono / mono | IBM Plex Mono · Cormorant Garamond |

⚠ **Sistem serifi bilerek kullanılmadı.** İlk yazımda V ve Ledger'ın
başlıkları `.system(design: .serif)` okuyordu; `tipografi_alfabesi_guard`
T4'ü kırdı (düz `.system` metin 5 → 6). Nöbet haklıydı: pakette serif
olmadığı için o dal marka sesine **üçüncü bir alfabe** sokuyordu, üstelik
bugün hiçbir çağrısı olmayan bir yol için. Serif fontuyla birlikte gelir
(M1-E); eksiklik `eksikAile`de yazılı kaldı. **Font eklemek boyut ve telif
kararıdır — Reader'ın.**

### Yazı rolleri (`RDLYazi`)

1.3'ün beş rolü (`bolum` `satir` `eylem` `ad` `mantra`) **metrikleriyle
aynen** duruyor; değişen tek şey ailelerinin artık temadan gelmesi (Pro ve
Default'ta mono = bugünkü imza). §0.3'ün yedi rolü eklendi:

| rol | aile | punto | ağırlık | aralık | kasa |
|---|---|---|---|---|---|
| `etiket` | etiket | 10 | 400 | 0,22 em | BÜYÜK |
| `rozet` | etiket | 10 | 700 | 0,15 em | BÜYÜK |
| `dugme` | etiket | 12 | 700 | 0,15 em | BÜYÜK |
| `tus` | etiket | 15 | 700 | 0,20 em | BÜYÜK |
| `kartBasligi` | başlık | 14 | 700 | 0,04 em | dokunma |
| `buyukDeger` | **gövde** | 18 | 700 | 0 | dokunma |
| `satirMetni` | gövde | 12 | 400 | 0 | dokunma |

`em` → punto çevrimi kodda yapılır (`0,22 × punto`), elle hesaplanmış sayı
yazılmadı. Sayılar gövde ailesindedir — "başlık ağırlığı sayılara
uygulanmaz" (§0.3). **Yeni rollerin bugün çağrısı yok**; sözleşme önce
ölçülebilir hâle gelir, yüzeyler sonra göçer (M1-B2/B3, M1-E).

### Ölçü rolleri (`RDLOlcu`)

| rol | Pro (bugün) | öteki sekiz tema | kaynak |
|---|---|---|---|
| kart köşesi | **12** | 8 | ölçüm: `cornerRadius: 12` 17 çağrı (tepe) ↔ §0.3 "köşe 8" |
| kart iç boşluğu | 12 | 12 | ölçüm: `.padding(normalize(12))` 86 + `normalizeWidth(12)` 45 = 131 |
| yoğun kart iç boşluğu | 10 | 10 | §0.3 "terminalin yoğun kartları 10" |
| düğme köşesi | 6 | 6 | §0.3 |
| tuş köşesi | 8 | 8 | §0.3 |
| rozet yüksekliği | 18 | 18 | §0.3 |
| ⓘ çapı | 16 | 16 | §0.3 |

`altBarPayi = 92` **temasız** kaldı: o bir ekran ölçüsüdür (kareyle
ölçülmüş), bir tasarım tercihi değil. Bugün çağrısı olmayan roller (rozet,
ⓘ, düğme/tuş köşesi) her temada aynıdır — korunacak bir "bugün" yok, Pro
için sayı uydurulmadı.

---

## 4 · Piksel farkı raporu

### Yöntem

Kimlik arkasındaki yüzeylerin karesi bu hatta **alınamıyor**:
`scripts/sim-probe.sh` Firebase custom token ister, token `secrets/`ten
doğar ve o klasörü okumak bu oturumun kendi izin kapısıyla yasak. Bu yüzden
**auth zincirinin beş ekranı** ölçüldü (`-authProbe`, oturum gerektirmez):
`start` · `signIn` · `createAccount` · `createUsername` · `forgotPassword`.

- Cihaz: iPhone 17 · iOS 27.0 · 1206×2622 · Debug
- Durum çubuğu sabit (9:41, dolu pil) — saat rakamı gürültü olmasın diye
- Araç: `scripts/piksel-diff.py`; iki eşik: repo kapısı **Δ>2/255** ve
  **Δ>0** (tek kanal 1/255 fark bile sayılır, her piksel örneklenir)

### Sonuç — Pro teması: değişmedi

| ekran | ÖNCE↔SONRA Δ>2 | ÖNCE↔SONRA Δ>0 | aynı build iki koşu (taban gürültü) Δ>0 |
|---|---|---|---|
| start | **%0,0000** | %0,0010 | **%0,0010** |
| signIn | **%0,0000** | **%0,0000** | %0,0000 |
| createAccount | **%0,0000** | **%0,0000** | %0,0000 |
| createUsername | **%0,0000** | **%0,0000** | %0,0000 |
| forgotPassword | **%0,0000** | %0,0010 | **%0,0010** |

**Okunuşu:** repo kapısında (Δ>2) beş ekranda da fark **sıfır**. Δ>0'da üç
ekran **bit düzeyinde aynı**; iki ekranda 31 piksel bir kanalda 1/255
oynuyor — ve **aynı iki ekran, aynı derlemenin iki koşusunda da aynı 31
pikseli oynatıyor**. Yani sinyal gürültünün kendisidir, kodun değil.

⚠ **Bir hipotez ölçümle çürüdü ve öyle yazıldı.** Önce "asset rengi dinamik
`UIColor`dur, literal'e çevrilince yuvarlama kayar" diye düşünüldü ve Pro'da
asset kaynağını okuyan bir dal kondu. Fark **aynen kaldı**; sonra aynı
build iki kez koşturuldu ve fark orada da çıktı. Dal yerinde bırakıldı
(Pro'nun bugünkü **kaynağı** okuması kendi başına doğru) ama gerekçesi
düzeltildi — `Color.swift` içinde yazılı.

### Default teması

| ekran | Default ↔ Pro (Δ>0) |
|---|---|
| start · createAccount · createUsername · forgotPassword | %0,0000 |
| signIn | %0,0010 (gürültü bandında) |

**Default bu beş ekranda Pro'dan ayırt edilemiyor — ve sebebi ölçüldü:**
auth zincirinde temaya bağlı token'lardan yalnız `brandCyan` geçiyor
(18 çağrı; `brandRed` `brandAmber` `brandGreen` `brandPurple` `brandMuted`
`inkOnAccent` `kartZemini` `metinBirincil` = **0 çağrı**). Default'un
vurgusu da `#2DD4A8`. İki tema o ekranlarda aynı tek rengi konuşuyor.

**Vakum kapısı — araç kör değil:** aynı ekran Simple temasında (vurgu
`#111111`) **%0,2618** oynuyor. Ayrıca tema uygulandığı DEBUG izinden
okundu: `[tema] yürürlükte=simple argüman=simple`. Yani "fark yok" cevabı
aracın körlüğü değil, ekranların içeriğidir.

⚠ **Sınır, açıkça:** bu beş kare token katmanının bugünü bozmadığını
kanıtlar; temaların ekranı **nasıl değiştireceğini** kanıtlamaz. Onun için
temaya bağlı token'ı bol olan yüzeyler gerekir (Activity, Terminal, Pro) ve
onlar kimlik arkasında. M1-B5 karnesi o kareleri Reader'ın vereceği yolla
alacak.

Kareler: `karne/tema/pro/*.png` · `karne/tema/default/*.png` ·
`karne/tema/simple/start.png` (⚠ `karne/` `.gitignore`da — kareler ölçen
makinede durur).

---

## 5 · Nöbetler

**`✅ 334 NÖBET, KIRMIZI YOK`** (keşfedilen 334 = koşan 334) ·
`rdl_token_guard`: LITERAL 98 = taban 98 · KARMA 0 = taban 0 ·
`xcodebuild` `** BUILD SUCCEEDED **`.

Yol boyunca **11 nöbet kırmızıya döndü ve 11'i de düzeltildi.** Hiçbiri
istisnayla kapatılmadı; hepsinde araç ya da kayıt düzeltildi. Kırmızıların
ölçümü elle değil, değişiklik `git stash`lenip nöbetler yeniden koşularak
yapıldı: **11'i de değişiklikten önce yeşildi**, yani hepsi bizimdi.

| nöbet | neden kırmızıydı | ne yapıldı |
|---|---|---|
| `gun_defteri_icerik` · `kazanim_dolabi_icerik` · `sefer_icerik` · `kayit_salonu_icerik` · `cizim_adi` · `kare_uyumu` | altısı da `static let <ad> = Color(hex: "…")` desenini **kendi içinde** taşıyordu; tema-indeksli şekli göremediler | şekil bilgisi tek yere alındı: `tools/ortak/rdl_tokenlari.py` (token → **Pro** hex). Altı nöbet onu okuyor |
| `kanon_hex` | `SKTema.swift`teki palet dizeleri "ham kopya" sayıldı | kanon artık **iki dosya**: `Color.swift` (rol→renk) + `SKTema.swift` (tema→rol). Palet hex'leri de kanon; saf beyaz/siyah kapsam dışı (yoksa depodaki her beyaz ihlal olurdu — tek isabet `LFAPlayView:2214` ve orada beyaz bir palet rolü değil) |
| `kap_zemini` | `static let kartZemini` aranıyordu | desen `let|var` |
| `yazi_rolu` | yedi yeni rol kayıtta yoktu (R2 kasa kaydı) | kayıt elle büyütüldü: büyük-harf 7 rol, dokunulmaz 5 rol. Sayı ve satır metni **dokunulmaz** tarafta |
| `tipografi_alfabesi` | T4 düz `.system` metin 5 → 6 (serif dalı) | serif **kaldırıldı** (yukarıda §3) |
| `hesap_kapsam` | `sk_tema` sınıfsız `UserDefaults` anahtarı | **CİHAZ** kapsamına yazıldı, `app_language`/`userThemePreference` gerekçesiyle |
| `anayasa_kapi_kaydi` | `scripts/tema-kare.sh` başlığında bir GEREK numarası vardı; nöbet betiği o kuralın **kapısı** sandı | numara söküldü, kaynak nesirle gösterildi |

---

## 6 · Açık hükümler (Reader'a)

1. **Açılış teması.** Bugün `.pro` (bugünkü görünüm korunsun diye). Plan
   §0.3 lansmanda ilk seçicide Default + Simple diyor. Çevirmek tek satır
   (`TemaYonetici.varsayilanTema`) ama o gün ekranların yeni token'lara
   göçmüş olması gerekir — yoksa yarısı Default, yarısı bugünkü görünür.
2. **h.47 — Default'ta kazanç rengi.** Bugün mint (M0 kuralı). İki rol mü
   (CH mint + SK cyan), her yerde mint mi?
3. **Tema fontları.** Sekiz font pakette yok (§3 tablosu). Eklemek boyut +
   telif kararı; eklenmezse V · Phosphor · Dōjō · Ledger kendi karakterinin
   bir kısmını mono ile kurar.
4. **Canlı tema değişimi.** `TemaYonetici` `@Published`, ama token'ları
   okuyan statiklerin çoğu gözlemci değil; bugün tam geçiş yeniden açılışla
   olur. Ayarlar anahtarı M1-B4'te bağlanınca tamamlanır.
