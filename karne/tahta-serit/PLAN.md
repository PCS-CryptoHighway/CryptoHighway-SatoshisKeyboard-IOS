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
