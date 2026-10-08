# Tur 18 · iOS şerit tahtası — `GET /sk/boards` + `reward` (PLAN)

Orkestra local_78b23f53 · Opus 5.5 · High · dal `sk-k6-birlesim-6` taban 4189979e · sunucu kökü `Server-birlesim-8` 881e7bd9.

## 1. Ölçüm

### iOS bugün
| kök | ne yapıyor |
|---|---|
| `SK/Ekranlar/SKBoardsKoku.swift` (çekmece BOARDS / TABLOLAR, M0 `CHIP2 'BOARDS'`) | yalnız `SKM3KokIskeleti` + tek satır durum. `SKM3KokYoklamasi(.boards)` `GET /sk/boards/me` yoklar, `lanes[].players > 0` ise `.acik` der ama **hiç satır çizmez** |
| `SK/Servis/SKPiyasaServisi.swift` `SKBoardSatiriDTO` | manip tahtası (`/sk/m3/...board`, pnlUsd) — ödemez, bu iş değil |
| `SK/Cekirdek/SKOdul.swift` | harmonik ödül hesabı; arayüzde çağıran yok, yalnız `tools/sk-cekirdek` vektör aracı. **Tahtaya bağlanmayacak** (ödül yalnız sunucudan) |
| `SK/Terminal/SKTahtaPaneli.swift` | Terminal FUN · CRYPTOMARKET · TODAY tahtası (`/sk/terminal/board`) — satır kalıbı (sıra · ad · değer · zemin çubuğu) buradan alınır |

`GET /sk/boards` iOS'ta **0 çağrı** (grep). Parite açığı doğrulandı.

### Server uç şekli (`Server-birlesim-8/src/features/sk-kesim/kesim.service.ts:495-557`)
- `GET /sk/boards?lane=&window=` (kimlikli; `SK_CUTOFF_ENABLED` kapalıysa 404; kaynağı kurulmamış kulvar 404 `LANE_NOT_INSTALLED`; hesapsız 409 `ACCOUNT_REQUIRED`).
- Cevap: `{ lane, lanes[], window, windowStart, cutoffAt, frozen, source, players, rows:[{rank,userId,handle,score,you,reward:{key,h2o,gold}}], me|null }`. İlk 100 satır.
- `reward` = `kulvarOnizleme(lane, rank)` (KARAR 76 b): KEYS kulvarında `key` **keyUnits** (1 KEYS = 1e8), Fun kulvarında `h2o` + `gold` (2 haneye yuvarlı sayı, centi değil).
- Kurulu kaynaklar bugün: `play` · `arcade` (kesim.kaynak.ts) · `tradeAvg` · `account` (craft; Ranked girişi açıksa). Öteki 9 kimlik katalogda var, kaynağı yok → 404 LANE_NOT_INSTALLED.
- Skor birimi: play = net PnL % · arcade = kâr toplamı $ · tradeAvg/account = % · lfa/mergeFall/arena = puan (web `formatValue` ile aynı).
- Yerel 3000 (ana `Server/`): `/sk/boards` 401 oturumsuz; tur 15 karesi `SK_CUTOFF_ENABLED` **kapalı** ("BU SUNUCUDA AÇIK DEĞİL").

### Web (`CryptoHighwayApp-w-87-ayna` dd1a3a4, Blok 98)
`src/screens/Leaderboards.tsx`: üç grup (RANKED · KEYS / FUN / ÖDÜLSÜZ) · dönem çipleri (GÜNLÜK/HAFTALIK/AYLIK/TÜM ZAMANLAR; yalnız tradeAvg/account'ta) · `serverLaneOf` (weekly/monthly → `weeklyTradeAvg` …; volume/winRate/team/all → sunucu tahtası yok, dürüst boş satır) · satır `♛`/`#n` · ad · değer · ödül (`boardRewardText`: key>0 → KEYS; değilse "N H2O · N gold"; ödülsüz satır boş) · senin satırın (ilk 100 dışındaysa altta) · "N SIRADA" · katılma ipucu `join.*`. Sözler `src/i18n/{en,tr}/boards.json`.

### M0 (`M0/m0/sk.js` › `SKC.frag.boards`, `ch-sk-m0.html` `'boards'`)
Başlık LEADERBOARDS / "Who's on top, live" · "cutoff in 4:49:23" ⓘ craft.cutoff · üç grup çip satırı (ⓘ craft.lanes · boards.play · boards.unrewarded) · dönem çipleri + ⓘ boards.periods · "N RANKED · WINNER RECORDS…" ⓘ boards.records · satır: ♛/#n · klavye ikonu · @ad · +%değer · "120.48 KEYS" · altta katılma ipucu. Kare: `M0/m0/sk/shots/leaderboards.png`.

## 2. Nerede, hangi kuralla
- **Kök:** `SKBoardsKoku` (çekmece BOARDS). Başlık mevcut `sk.cekmece.boards` (BOARDS / TABLOLAR) — ikinci ad doğmaz.
- **Rol kuralları (plan §0.3 + DERSLER):** board TR = **tablo** (KARAR 59 n/o, tur 15 TABLOLAR; "pano"/"tahta" 0) · sıralama yalnız rank, puan yalnız points (59 m n) · Daily Streak değil · KEYS sabit 4 hane (KARAR 52 i, `SKKeysBicim`) · H2O/gold `SKSayi` seçili dil · Fun/Ranked/KEYS bilerek EN (KARAR 23 b) · tape/şerit ayrımı (KARAR 77: bu ekranda "şerit" sözü oyuncuya YAZILMAZ; kulvar = lane) · aynı ad her yerde (KARAR 78 dayanağı) → TR sözler web `boards.json`dan bayt bayt.
  - Not: orkestra "KARAR 71 (pano/tablo)" dedi; DERSLER'de 71 giriş zinciri ritüelidir. Pano/tablo kuralı KARAR **59 n/o**'dur — o uygulandı.
- **Durum hâlleri (sahte veri yok):** soruluyor · OFFLINE (adres/oturum/ağ/401/5xx/409 ACCOUNT_REQUIRED) · kapalı (404 bayrak) · kulvar kurulu değil (404 LANE_NOT_INSTALLED) · sunucu tahtası yok (volume/winRate/team/ALL TIME — istek atılmaz) · boş (`rows` 0 → `.bos`) · satırlar.
- **Ödül:** yalnız `reward` alanından; alan yoksa ya da üçü de 0 ise hücre çizilmez. `SKOdul` bağlanmaz. Yerel ödül tablosu yok.
- **Dil anahtarları:** yeni `sk.boards.*` EN+TR (Server i18n kataloğunda karşılığı YOK → `ayna.py --i18n` FAZLA raporlar, silmez). TR satırlar **iOS doğumlu**: `.strings` blok başlığında "iOS doğumlu · kaynak web boards.json · KARAR 23 onayı bekler · Server'a taşınacak" damgası.

## 3. Nöbet (önce kırmızı)
`tools/numbers/sk_serit_tahtasi_guard.py`:
- **T1** `/sk/boards` gerçekten çağrılır (servis `"/sk/boards"` + `lane` sorgusu) ve kök servisi kullanır.
- **T2** satır DTO'su `reward` taşır (`key`·`h2o`·`gold`), ödül hücresi yalnız `reward`dan; tahta dosyalarında `SKOdul`/`seritHavuzu`/`harmonik`/`laneReward` 0 (yerel ödül tablosu yok).
- **T3** KEYS `SKKeysBicim.metin` ile (keyUnits), H2O/gold sıfırsa çizilmez.
- **T4** dürüst hâller: 404 LANE_NOT_INSTALLED · 404 · offline · `.bos` ayrı; örnek/sahte satır yok (`@amber_block`, `Array(repeating`, `rows = [` literal 0).
- **T5** EN+TR anahtar paritesi `sk.boards.*` + TR'de "pano"/"tahta" 0, "tablo" var + iOS doğumlu damga bloğu var.
- **T6** Server kaynağı (`Server-birlesim-8`) `BoardSatiri` `reward` alanını taşır; yoksa ÖLÇÜLEMEDİ (çıkış 2 değil kırmızı).
- Vakum: denetlenen dosya ve anahtar sayısı > 0.
Mutasyon `tools/numbers/sk_serit_tahtasi_mutasyon.py`: reward'ı `SKOdul`dan hesapla · LANE_NOT_INSTALLED dalını sil · TR'ye "pano" · KEYS biçimini `String(format:)` · sahte satır ekle · `/sk/boards` yolunu `/sk/boards/me` yap · damga sil … her biri kırmızı vermeli.

Taban 435 → **436**.

---

# Tur 19 · WINNER RECORDS satırı + kesim kayıtları — `GET /sk/cutoff/history` (PLAN)

Orkestra local_78b23f53 · Opus 5.5 · High · dal `sk-k6-birlesim-6` taban d51ecb3c · sunucu kökü `Server-birlesim-8` 881e7bd9.

## 1. Ölçüm
- **iOS bugün:** `/sk/cutoff/*` **0 çağrı** (grep). Tablonun "N SIRADA" satırında "· WINNER RECORDS…" yok; kesim ödülü kayıtları hiçbir yüzeyde yok. ⓘ `boards.records` EN+TR katalogda VAR (Server aynası).
- **Server uç** (`Server-birlesim-8/src/features/sk-kesim/kesim.service.ts:599-641`, route `:83`): `GET /sk/cutoff/history?cursor=&limit=` (kimlikli; bayrak kapalı 404; hesapsız 409). Cevap `{ records:[KesimKaydi], nextCursor|null }`, yeni → eski, varsayılan 20. `KesimKaydi`: `windowStart` · `cutoffAt` (ISO) · `lines[{lane,label,rank|null,value,key(keyUnits),h2o,gold,share}]` · `totalKeyUnits` (string, keyUnits) · `keys` · `h2o` · `goldQty` (kuralın ondalığı) · `goldPaid` (verilen tam sayı) · `summary` (**yalnız EN**, `kesim.rules.ts:204`) · imza alanları.
- **Web** (`CryptoHighwayApp-w-87-ayna`): `Leaderboards.tsx:224-231` — `t('recordsOpen')` + ⓘ `boards.records`, **yalnız** son kayıt varsa (`useCutoffHistory().records[0]`) VE kulvar `tradeAvg`/`account`. `Profile.tsx:286-321` CUTOFF REWARDS ⓘ craft.cutoff: KEYS EARNED (Σ totalKeyUnits) · H2O EARNED (Σ h2o) · GOLD EARNED (Σ goldPaid) · BEST FINISH (`#rank · fx:cutoff.lane.<lane>`, yoksa "no cutoff yet") · son 6 kayıt `YYYY-MM-DD` (cutoffAt) · `summary`. Yenileme 60 s.
- **M0** (`SKC.frag.boards`): "1,408 RANKED · WINNER RECORDS OPEN AFTER EACH CUTOFF ⓘ" aynı satır. `SKC.frag.profile`: CUTOFF REWARDS ⓘ · KEYS EARNED · H2O EARNED · BEST FINISH `#1 · Fun · PvP Arena` · tarih + satır ("No rank in a paid top 100 this time." / "+98.81 KEYS · +24.1 H2O · +12.05 gold").

## 2. Nerede, hangi kuralla
- **Satır:** `SKKulvarTahtasi` "N SIRADA" satırının yanında `sk.kesimKayit.kayitlarAcik` + ⓘ `boards.records`; koşul web'le aynı (son kayıt var + iki Craft kulvarı). Satır sarabilir (402 pt'de tek satıra sığmaz; kesilmez).
- **Kayıtlar:** iOS'ta SK profil yüzeyi yok → orkestranın dediği yer: BOARDS kökünde tablonun **altında** ikinci kart `KESİM ÖDÜLLERİ / CUTOFF REWARDS` ⓘ craft.cutoff. Modül kapısı aynı (`.acik`/`.bos`'ta çizilir).
- **Sayı yalnız sunucudan:** toplamlar sayfadaki kayıtların alanlarından (web gibi). Satır metni `summary`'den DEĞİL (yalnız EN) — aynı kaydın sayılarından seçili dille (KARAR 52 h: sunucu sayı taşır, metni istemci dille kurar): `+KEYS` (`SKKeysBicim`, 4 hane, KARAR 52 i) · `+N H2O` · `+N gold` (`goldPaid` = verilen; toplamla aynı alan); hepsi 0 → "ödüllü ilk 100'de sıran yok". Tarih ISO gün (dil bağımsız, web/M0 aynı).
- **Kulvar adı:** web `fx.json` `cutoff.lane.*` 13 kimlik EN+TR bayt bayt; bilinmeyen kimlik → sunucunun `label`ı.
- **Hâller:** soruluyor · OFFLINE · kapalı (404) · okunamadı (decoding) · kayıtlar (0 kayıt = toplamlar 0 + "henüz kesim yok", web gibi). Sahte kayıt yok.
- **Dil:** yeni önek `sk.kesimKayit.*` (EN+TR), TR web `boards.json`/`account.json`/`fx.json`/`growth.json` bayt bayt; iOS doğumlu damga (Server i18n'de yok; `ayna.py --i18n` FAZLA raporlar). TR: kesim (KARAR 59: board = tablo, "pano/tahta" 0) · KARAR 77 "şerit" bu yüzeyde yazılmaz · KARAR 78 tek ad.

## 3. Nöbet (önce kırmızı) — `tools/numbers/sk_kesim_kayitlari_guard.py`
- **K1** servis `"/sk/cutoff/history"` çağırır; BOARDS kökü servisi kurar ve kartı + satır bayrağını tabloya verir.
- **K2** DTO `totalKeyUnits` · `h2o` · `goldPaid` · `lines[rank,lane,label]`; satır metni `SKKeysBicim.metin(` + sayılardan; görünümde `.summary` okunmaz; yerel ödül hesabı 0.
- **K3** WINNER RECORDS satırı: anahtar + ⓘ `boards.records` + koşul (`donemli` + son kayıt).
- **K4** dürüst hâller (5) + sınıflama (404 → kapali · decoding → okunamadi · gerisi offline) + sabit/örnek kayıt 0.
- **K5** `sk.kesimKayit.*` EN+TR parite, ölü anahtar 0, TR pano/tahta/şerit 0, damga; 13 kulvar anahtarı.
- **K6** Server `kesimGecmisi` + `kesimDto` alanları (`totalKeyUnits`, `h2o`, `goldPaid`, `lines`) + `router.get('/cutoff/history'`; yoksa ÖLÇÜLEMEDİ (2).
- Vakum. Mutasyon `sk_kesim_kayitlari_mutasyon.py`. Taban 436 → **437**.
