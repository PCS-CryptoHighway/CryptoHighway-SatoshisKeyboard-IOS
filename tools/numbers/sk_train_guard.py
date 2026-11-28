#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TRAIN İSTEMCİSİ SÖZLEŞMESİ (TI-0, 2026-10-08)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
iOS Train istemcisi on dilime bölündü (TI-0 … TI-5, TI-K; plan
`IOS-TRAIN-ISTEMCI-PLAN-2026-10-07.md` §3). Sözleşmenin parçaları yedi
dosyaya dağılıyor (SKDunya · SKYol · MainFlowRouter · SKRayKoku ·
SKKapiDurumu · FeatureGate · SK/Train/*) ve Server'la üç yerde eşleşiyor
(uçlar · kalıp adları · DTO alanları). Biri kopunca ekran sessizce açılmaz,
çip ölü kalır ya da cevap çözülemez. Bu nöbet hepsini birlikte sayar.

═══ YASALAR ════════════════════════════════════════════════════════════════
  T1  HESAP YOK (§3.11 · KARAR 61) — `SK/Train/**` içinde P1X · ücret · ATR
      adlı bir değere aritmetik işleç değmez (karşılaştırma serbest: ses
      işareti `netP1x >= 0`). Ücret, net, kilit, karne yalnız DTO'dan.
  T2  ÖDEME YOK — `SK/Train/**` StoreKit / satın alma / claim çağırmaz.
  T3  RAY — Train › Lessons rayında `henuzYok` 0; beş çip tablodaki hedefe
      bağlı (TRAIN `.kok` · LESSONS · PATHS · MASTERCLASS · PROGRESS).
  T4  İKİ EV — `SK/Train/**`teki her `sk.*` anahtarı EN ve TR
      `Localizable.strings`te, her ⓘ kimliği (`bilgi:` · `kimlik:`)
      `SK/Bilgi/icerik/*.icerik.json` sayfalarında VAR (elle yazılmaz, ayna).
  T5  DOKTRİN — Train dizelerinde "LOCKED"/"Locked" (KARAR 61 "Not yet:"),
      "Günlük", "TRAIN STREAK", "QUIZ", "coming soon" YOK.
  T6  TEK EV — `/sk/train` dizesi yalnız `SKTrainServisi.swift`te.
  T7  KALIP — `SKTrainKalip` ham değerleri = Server `TRAIN_KALIPLARI`
      (sıra dahil); `SKKalipKaydi` her vakayı kendi tipine bağlar; her tip
      kendi dosyasında `static let kalip` ile aynı vakayı söyler.
  T8  UÇLAR — `SKTrainServisi`nin (yöntem, yol) kümesi = Server
      `train.route.ts` + `sinyal.service` (10 uç).
  T9  DTO — tablodaki her Server Zod nesnesinin üst düzey alanları Swift
      karşılığının `let` alanlarıyla BİREBİR (fazla da eksik de KIRMIZI).
      543-T9: sefer bekleme satırları (`P05OlcerSatiriSemasi` · `P03IzlemeSatiriSemasi`
      + iç `p03Uzaklik`) da tabloda. İLERİ AYNA (`ILERI_AYNA`): Swift alanı Server'dan
      önce inebilir YALNIZ tablodaki adlar için ve YALNIZ Server alanı da satır şemasını
      da hiç taşımıyorsa (eski kardeş klasör); biri varsa ölçü birebir.
  T10 ÇÖZÜM (TI-Y) — `SKTrainModelleri.swift` + kaynaktan KESİLEN `SKHamJSON`
      + `sk_train_cozum_probe.swift` swiftc ile derlenir ve KOŞAR (≥ 12
      iddia, 0 düşen): `GET /sinyaller` null'lu cevabı (`risk` · `olcum.gereken`
      · `kisiselSure` null — Server e77dfac5) çözülür ve alan `nil` kalır
      (uydurma 0 yok); dolu cevap birebir; `/ilerleme` `kisiselSure` aynı tip.
      543-T9 ek koşusu: `sk_543_t9_sefer_probe.swift` + `sk_543_t9_sefer_fikstur.json`
      (satırlar Server 542'nin canlı veriyle ürettiği örnekten birebir) — dolu · null
      (biten sefer / taze fiyat yok) · anahtarsız (Server-536 biçimi) `SKTrainSeferDTO`
      çözülür, ilk satır alan alan ham JSON'la aynı (≥ 9 iddia).
      T9 alan ADINI sayar, T10 null'u gerçekten çözer. Derleyici yoksa
      ÖLÇÜLEMEDİ (2) — kırmızı kalır.
  T11 SİNYAL ETİKETİ (Blok 525 · KARAR-NOTU-525, Y-154-1) — P02 sinyal
      kartının satır etiketleri tek biçim, büyük harf: `SKKalipSinyal`teki
      iki `sk.terminal.k.size` çağrısı da `.buyukHarf(.dil)` ile biter
      (EN «SIZE» · TR «BÜYÜKLÜK»); çıplak çağrı 0. Ortak `SKKotasyonSatiri`
      büyük harfe çevirmez (40+ kullanıcı) · tablo baytı `Size`/`Büyüklük`
      aynı kalır (Terminal maliyet dökümü cümle biçimli, ayrı rol).
  T12 GÖRÜLDÜ · OTURUM (Blok 527 · KARAR 42 d; web/RN Train denetiminin iki
      hatası iOS'ta olmasın) — `SKDersOynatici`: sefer ritmi (`GET /sefer`
      P05 penceresinde "görüldü" damgalar) YALNIZ `gorunur && onde` iken
      kurulur; ön plan `willResign`/`didBecomeActive` bildiriminden okunur
      (`\.scenePhase` bu uygulamada hep `.background` — kullanılmaz);
      `AuthStateDidChange` dinlenir ve ders yüklemesi `uid`ye bağlıdır (başka
      hesabın seferi kalmaz). `SKKalipTpSlTur`: tek isteği P01 önizlemesi
      (`SKTrainServisi` yalnız `.ortak.onizleme` + `.istenebilir`), P01 gövdesi yalnız `tpAtr`/`slAtr` (ATR'yi istemci
      göndermez, §3.11), yerel seçim `baglam.sefer.id` değişince düşer.
  T13 ÖN PLAN (Blok 527 scenePhase ölçümü) — `\.scenePhase` bu UIKit-yaşam-
      döngülü uygulamada öndeyken de `.background` döner (ölçüldü 2026-10-27:
      PATHS ekranda, `applicationState` 0, `didBecomeActive` geldi; scenePhase
      `background`, `.onChange` hiç tetiklenmedi). `SK/Train/**` kodunda
      `scenePhase` YOK. `SKKalipSinyal` (P02 `GET /sinyaller` "görüldü"
      damgalar) döngüsü `.task(id: gorunur && onde)` + `while … gorunur && onde`
      ile kapılı, görünürlük onAppear/onDisappear, ön plan `willResign`/
      `didBecomeActive`. `SKYollar` · `SKTrainIlerleme` öne gelişte yalnız
      görünürken (`if gorunur`) yeniden sorar.
  T14 TP/SL ÇİZGİ (Blok 527 ← Server 528) — `SKKalipTpSlTur`:
      `GET /sefer/:id/onizleme` tek çağrı, yalnız `onizlemeYukle` içinde;
      o yalnız `onizlemeDongusu`nden, döngü `while … onizlemeEtkin`, görev
      `.task(id: OnizlemeAnahtari(… etkin: onizlemeEtkin))`, kapı `surenTur ==
      nil` + `gorunur && onde` (onAppear/onDisappear + bildirim). −/+ tuşu
      (`katTusu`) istek atmaz (Task/await/servis 0). Her `SKFiyatCizgisi(`
      `fiyat:` argümanı çıplak bir ad (işlem yok, ≥ 8 çizgi). Plan satırı
      yalnız cevabın `tpAtr`/`slAtr`ı seçimle `ayniKat` iken. Pencere geri
      sayımı `pencereBitisMs`ten: `flagT` 0, `FLAG_MS` yalnız kip tanıma (1).
      429 `RATE_LIMITED_USER` (528-d1, 20/dk) → `.sinirli` tek satır; döngü
      seyrelme kurmaz (`case .sinirli: deneme = 0`), sıradaki 5 sn tikinde sorar.
  T15 P03 ÇAĞRI (Blok 530) — `SKKalipCagri`: sunucuya kendisi sormaz
      (`SKTrainServisi` 0, tek eylemi `baglam.kararVer`); gövde yalnız
      `["secim": .metin(…)]` ve değerler Server `CAGRI_SECIMLERI` (GIR ·
      BEKLE · GEC) + `YOK`; tur açmaz (`baglam.turAc` 0 — P03'te 400).
      Geri sayım `sonKararMs`ten (istemci saat toplamaz: `CALL_S` 0). #432
      karar A (530-d1'in yerine): sayaç ≤ 0 → tuşlar kapanır; saat kıyası
      YALNIZ tek kapı `pencereKapandi(bitis:simdi:)`te (`simdi >= bitis`,
      Server `cagri.ts` 409 kuralı), `acik:` yalnız `!mesgul`; «pencere
      kapandı» satırı tek yerde, kapısı 409 (`kapananTur`) ∨ sayaç
      (`sayaciBitenTur` ∨ `pencereKapandi`). Ayrıntı `x432_p03_pencere_guard`.
      Okuma hatasında (ritim durdu) «izleniyor» denmez: sebep satırı +
      dokununca `yenidenSor` (oynatıcı ritmi yeniden kurar). Yön alanı yoksa
      SHORT varsayılmaz (rozet yok). Puanlama `puanlanan`/`puanMumu`,
      "kırılımda girseydin" `karsiOlgu` (P1X) — DTO'dan. Her
      `SKFiyatCizgisi(` `fiyat:` çıplak ad (≥ 3). Yerel durum `baglam.sefer.id`
      değişince düşer. Oynatıcı: turu sunucu açan derste süren tur yokken de
      15 sn ritim (yalnız `gorunur && onde` görevinde — T12). Blok 532:
      `SKKalipKaydi.sunucuAcar` ders kartının `sunucuAcar`ını okur (Server
      kalıp kaydı; P02 · P03 · P05 true) — kalıp adından türetmez. Şerit
      `ROUND n / hedef` P03'te `tur.sira`dan değil `gorunurDurum.turYeri`nden
      (`SKTrainTurYeri`, T9'da `TurYeriSemasi`); yer yoksa «—», sayılmaz.
  T16 P04 BÖLGE (Blok 531 ← Server 532) — `SKKalipBolge`: sunucuya kendisi
      sormaz (`SKTrainServisi` 0, `baglam.kararVer` 0); tek eylemi
      `baglam.turAc` ve gövde yalnız `cizim {a, b, dokunus}` (= Server
      `BolgeCizimSemasi`). Fiyat yalnız grafik motorunun ölçeğinden
      (`SKGrafikCevirici` → LWC `coordinateToPrice`; `cevirici.fiyat(` 2).
      Bölgeler `gorunurDurum`dan (`SKTrainBolgeGorunurDurumu`, alanlar Server
      `BolgeGorunurDurumSemasi` iç nesnesiyle birebir; durum/taraf/ret
      enum'ları Server `BOLGE_DURUMLARI` · `S|R` · `BOLGE_RET_NEDENLERI`).
      Geri sayım `bitisMs`ten (`EXPIRE` · `lockT +` 0); puanlama `closes` /
      ders sabiti `K`. Ret `details.neden` → `bolgeReddi` → `p04.ret.*`
      (FIYATA_YAKIN eşiği ders sabiti `MINGAP`, oynatıcı `dersle`); 400 rengi
      her yerde `kararReddi` (`== .gecersizKarar ?` 0). Okuma hatasında sebep
      satırı + `yenidenSor`; yerel durum sefer değişince düşer. Çizim hareketi
      `ScrollView` içinde `highPriorityGesture` (düz `.gesture` 0 — kaydırma
      `onEnded`i yutar); taslak `@GestureState` (`.updating($taslak)`, elle
      `taslak =` 0 — iptalde düşer), istek sırasındaki bant ayrı `@State
      gonderilen`, `ciz`in `defer`inde düşer (Blok 531-d1). Kapanan tur
      karnesi `SKKarne`de `sonuc.bolgeler`den. Çizgi fiyatı çıplak ad (≥ 2).
  T17 CANLI SATIRLAR (Blok 534-d ← Server 533 `gorunurDurum.canli`) —
      `SKTrainCanliSatirlari.swift`, P04 `canliSatirlari` ve canlı satır
      çağrılarının argümanlarında sayı aritmetiği YOK (yalnız dize `+`;
      T1'in ad listesine girmeyen `b.p * 100` da yakalanır). Her canlı
      yüzeyin OFFLINE dalı var (CANLI SONUÇ · GİRİŞ GECİKMESİ · P04 İLK
      DEĞMEYE UZAKLIK → `SKTrainCanliYok` = `sk.terminal.grafik.canliYok`)
      ve çağrı yerinde `canli == nil` dalı açık. 12 canlı etiket anahtarı
      çağrılıyor. P04 KENARDAN UZAKLAŞMA eşiği ders sabiti `AWAY`.
  T18 KARNE BÖLÜMÜ (Blok 534-e ← Server `p01Karne` · `p05Karne` ·
      `cagriKarnesi`) — `SKKalipKarnesi.swift` ve P01 defter satırında sayı
      aritmetiği YOK (yalnız dize `+`); `SKKarne` bölümü sunucunun karnesiyle
      (`gecerliKarne`) çağırır; 31 karne/defter etiketi + P05 BIRAK çizgisi
      (`iz.decP`, `p05.birak`) çağrılıyor; her
      bölümün okuduğu karne alanı (`k.n("x")` · `nesne("x")`) o dersin Server
      karne işlevinde VAR; P01 defter satırının `sonuc` alanları (`a b rrG
      res atr`) Server P01 `sonuc`unda VAR. Tur kartlarının BÜYÜKLÜK satırı
      (`sk.terminal.k.size`) adedi defterle aynı dil biçimiyle basar
      (`SKTrainDolumDTO.adetMetni`; Blok 534-f: ham dize TR'de «0.224915»).
  T20 KART SÜRESİ (P07 kapanış K1 ← Server `kartTurSuresi`) — likidite kartı `turSuresi` → `sk.train.kart.birTur`
      (p1 = `yaklasikDk`), mum/parça dalından önce; DTO Int; Server kancası + şema.
  T19 ALAN EŞLEME (Blok 534-d1 ← iniş denetimi D1/D2 + §5 karşı örnekler) —
      T17/T18 aritmetiği tekli eksi (`{ -$0 }`) ve operatörsüz dönüşümü
      (`abs` · `rounded` · `magnitude` · `floor/ceil/round/min/max(`) da
      sayar. Etiketi taşıyan her satır o etiketin alanını okur, kümedeki
      öbür alanı okumaz: CANLI SONUÇ brüt/ücret/net · GİRİŞ GECİKMESİ (+
      kovalama amber iki yerde) · P04 uzaklık $ ↔ ATR birimi · P02 stop ↔
      hedef ↔ risk. Canlı satır çağrıları sunucunun alanıyla (`nil` 0).
      D1: P05 (GECİK. · % · STOP · ATR · R / bıraktın + BIRAKTIKTAN SONRA)
      ve P02 (yön · risk % · ATR · neden · başa baş) defter satırları bağlı,
      aritmetik 0, okudukları `sonuc` alanları Server P05/P02 `sonuc`unda
      VAR. D2: P04 `olay` cümlesi dersin `sonucCumleleri` şablonuyla, P05
      bırak fazında `canli.birakSonrasiAtr` satırı; ikisi Server'da üretilir.
      Blok 534-d2 (yeniden iniş denetimi N1): defter satırlarının İÇİNDE sıra
      tablosu — her etiket/işaret parçası kendi alanını basar (GECİK.→
      `sure(delayS)` · mum→`plural(…delayC)` (534-d3, EN one/other) · %→`pctMetni` · STOP→`carpan(stopATR` ·
      ATR $→`sayi(atr` · İŞARET ÖTESİ→`carpan(pastATR` (karne ile aynı veri rengi) ·
      en çok→`a` · son→`carpan(e` · R→`R.map`; P02 ATR $→`sayi(atr` · risk→
      `riskYuzde` · başa baş→`basaBasMetni`), enter/pass dalı literal, renk
      rolü (R ve bırak satırı işaretli, P02 yön LONG veri/SHORT zarar, neden
      pilot gibi K/Z işaretinden), `olay` sunucunun cümlesi (sabit metin 0).
      Blok 534-d4 (iniş denetimi 534-d3 §2 N1 SINIFI): `init?` okumalarında yerel
      ad = Server anahtarı (adlı istisna P01 `rr`←`rrG`, P02 `risk`/`net`), demet
      atamaları sırayla aynı ad, her defter parçasının rengi pilot rolüyle (tablo),
      hane pilot biçimiyle (`f1` · `atrUsd` ≥100→0/2 · `f2`), neden süresi kendi
      sabitinden; K2-1 kaçırılan tur nedeni (`back` · `expired`, FLAG_MS); R2 geçen
      süre `SKM3Bicim.gecen` aşağı (pilot `mmss`), `sure` yalnız geri sayımda.
      Blok 534-d5 (iniş denetimi 534-d4 N1-s, SINIF düzeyi; 17 → 25): (1) renk
      tablosu TAM (her `Text(verbatim:` parçası tek satıra düşer; P05·P01·P02 +
      kaçırılan tur + tur başlığı) ve hane tablosu TAM (`SKSayi` çağrı kümesi);
      Z tur başlığı rozeti her dersin pilot baytı (P05 :635 · P01 :667, ders/mod
      kapısı + renk; kaçırma türü okun yanında); C1 kaçırılan turda yön oku;
      (2) süre kaynakları (`…Suresi:` ya aynı ad ya `nil` ya kendi sabiti;
      `sure` yukarı · `gecen` aşağı); (3) ders kapısı (yapı adı = ders);
      (4) ayrıştırıcı biçim bağımsız (`norm`), `self.`siz/üçlü ve etiketli demet;
      (5) ms→sn: Train'deki her `SKM3Bicim` çağrısı birimiyle tabloda + Server kanıtı.
  R1  YOL — dört `SKYol` Train vakası `yurut`ta bağlı; router ekranı + itme +
      hedef; `SKRayKoku` dünya içinde açar.
  R2  KAPI — dört yol `SKCipKapisi.train`a bağlı; `SKKapiDurumu.olc`
      `FeatureGate.trainSurfaceEnabled`i okur; bayrak anahtarı
      `SK_TRAIN_ENABLED` Server bayrak defterinde VAR.
  R3  KÖK — `SKDunyaKoku` `(.train, "lessons")` → `SKTrainKoku()`.
  R4  İSKELET MANDALI — `SKTrainKokIskeleti(` çağıran kökler ve
      `SKKalipIskeleti()` çizen kalıplar tabloyla birebir. Dilim kökü
      doldurunca satır SİLİNİR (silinmezse BAYAT, KIRMIZI); tablo yalnız
      küçülür, TI-K'de ikisi de BOŞ.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Sökücü kendi sınavını geçer (yorumdaki `/sk/train` sayılmaz, dizedeki
      `//` yorum sanılmaz).
  V2  `SK/Train` ≥ 8 Swift dosyası, T8 ≥ 10 uç, T9 ≥ 10 nesne ölçülmeli;
      Server kökü okunamazsa ÖLÇÜLEMEDİ (2).

Mutasyon: `python3 tools/numbers/sk_train_mutasyon.py` (nöbet değildir).
Koşum: python3 tools/numbers/sk_train_guard.py
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `sk_train_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
SERVIS = TRAIN / "SKTrainServisi.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
KALIP_SW = TRAIN / "SKKalipGorunumu.swift"
DUNYA = UYG / "SK/Kabuk/SKDunya.swift"
YOL = UYG / "SK/Kabuk/SKYol.swift"
DUNYA_KOKU = UYG / "SK/Kabuk/SKDunyaKoku.swift"
KAPI_DURUMU = UYG / "SK/Kabuk/SKKapiDurumu.swift"
RAY_KOKU = UYG / "SK/Ekranlar/SKRayKoku.swift"
ROUTER = UYG / "Routing/MainFlowRouter.swift"
FEATURE_GATE = UYG / "Utils/FeatureGate.swift"
HAM_JSON = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
COZUM_PROBE = Path(__file__).resolve().parent / "sk_train_cozum_probe.swift"
# 543-T9 · gerçek `GET /sefer/:id` yanıtlarından fikstür (Server 542 kodu) → `SKTrainSeferDTO` çözümü
SEFER_PROBE = Path(__file__).resolve().parent / "sk_543_t9_sefer_probe.swift"
SEFER_FIKSTUR = Path(__file__).resolve().parent / "sk_543_t9_sefer_fikstur.json"
# I-P09a-1 · P09 çözüm: Server S-P09-1 Zod'undan geçen fikstür → rejim önizleme · görünür durum · kart `okuma` · `sinifla`
P09_PROBE = Path(__file__).resolve().parent / "sk_p09_t9_probe.swift"
P09_FIKSTUR = Path(__file__).resolve().parent / "sk_p09_t9_fikstur.json"
# I-P10a-1 · P10 çözüm + SÖZLEŞME probu: fikstür ve iOS'un kurduğu istekler Server S-P10 Zod'undan (Server'ın tsx'i) geçer
P10_PROBE = Path(__file__).resolve().parent / "sk_p10_t9_probe.swift"
P10_FIKSTUR = Path(__file__).resolve().parent / "sk_p10_t9_fikstur.json"
P10_ZOD = Path(__file__).resolve().parent / "sk_p10_sozlesme_zod.ts"
# I-P11a-1 · P11: çözüm + sözleşme (önizleme sorgusu · tur gövdesi · fikstür → Server S-P11-1 Zod'u)
P11_PROBE = Path(__file__).resolve().parent / "sk_p11_t9_probe.swift"
P11_FIKSTUR = Path(__file__).resolve().parent / "sk_p11_t9_fikstur.json"
P11_ZOD = Path(__file__).resolve().parent / "sk_p11_sozlesme_zod.ts"
# I-P12a-1 · P12: çözüm (`/ilerleme` `kayipAynasi` · görünür durum `kapatIstegiMs`) + fikstür → Server S-P12-1 Zod'u
P12_PROBE = Path(__file__).resolve().parent / "sk_p12_t9_probe.swift"
P12_FIKSTUR = Path(__file__).resolve().parent / "sk_p12_t9_fikstur.json"
P12_ZOD = Path(__file__).resolve().parent / "sk_p12_sozlesme_zod.ts"
# I-P15a-1 · P15: çözüm (`p15Izleme` · görünür durum · sonuç · karne · önizleme) + iOS karar gövdeleri → Server S-P15-1m Zod'u
P15_PROBE = Path(__file__).resolve().parent / "sk_p15_t9_probe.swift"
P15_FIKSTUR = Path(__file__).resolve().parent / "sk_p15_t9_fikstur.json"
P15_ZOD = Path(__file__).resolve().parent / "sk_p15_sozlesme_zod.ts"
# I-P16a-1 · P16: çözüm (`p16Izleme` · görünür durum · sonuç · karne · önizleme) + iOS karar gövdeleri → Server S-P16-1m Zod'u
P16_PROBE = Path(__file__).resolve().parent / "sk_p16_t9_probe.swift"
P16_FIKSTUR = Path(__file__).resolve().parent / "sk_p16_t9_fikstur.json"
P16_ZOD = Path(__file__).resolve().parent / "sk_p16_sozlesme_zod.ts"
# I-P17a-1 · P17: çözüm (görünür durum · önizleme · tur / ders karnesi) + iOS karar gövdeleri + önizleme sorguları → Server S-P17-1 Zod'u
P17_PROBE = Path(__file__).resolve().parent / "sk_p17_t9_probe.swift"
P17_FIKSTUR = Path(__file__).resolve().parent / "sk_p17_t9_fikstur.json"
P17_ZOD = Path(__file__).resolve().parent / "sk_p17_sozlesme_zod.ts"
# I-P18a-1 · P18: çözüm (kart `akis` · `p18Izleme` · görünür durum · karne · önizleme) + iOS karar gövdeleri → Server S-P18-1m Zod'u
P18_PROBE = Path(__file__).resolve().parent / "sk_p18_t9_probe.swift"
P18_FIKSTUR = Path(__file__).resolve().parent / "sk_p18_t9_fikstur.json"
P18_ZOD = Path(__file__).resolve().parent / "sk_p18_sozlesme_zod.ts"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
BILGI = UYG / "SK/Bilgi/icerik"

S_ROUTE = "src/features/sk-train/train.route.ts"
S_SINYAL = "src/features/sk-train/sinyal.service.ts"
S_SEMA = "src/features/sk-train/train.schema.ts"
S_KALIP = "src/features/sk-train/kalip.arayuz.ts"
S_BAYRAK = "src/features/configuration/feature-flag.service.ts"

# T3 — Train › Lessons rayı (plan §1 · §4 K-1/K-6).
TRAIN_VARISLARI = {
    "TRAIN": ".kok",
    "LESSONS": ".yol(.trainDersler)",
    "PATHS": ".yol(.trainYollar)",
    "MASTERCLASS": ".yol(.trainUstalik)",
    "PROGRESS": ".yol(.trainIlerleme)",
}
# R1 — SKYol vakası → (yurut çağrısı, SKRayKoku görünümü)
TRAIN_YOLLARI = {
    "trainDersler": ("router.pushSkTrainDersler()", "AnyView(SKDersListesi())"),
    "trainYollar": ("router.pushSkTrainYollar()", "AnyView(SKYollar())"),
    "trainUstalik": ("router.pushSkTrainYollar(cipa:SKYollar.ustalikCipasi)", "AnyView(SKYollar(cipa:SKYollar.ustalikCipasi))"),
    "trainIlerleme": ("router.pushSkTrainIlerleme()", "AnyView(SKTrainIlerleme())"),
}
# R1 — router (boşluksuz): ekran vakası · itme · hedef
ROUTER_PARCALARI = [
    "caseskDersListesi", "caseskTrainDers(id:String)", "caseskTrainYollar(cipa:String?)", "caseskTrainIlerleme",
    "activePath.append(.skDersListesi)",
    "activePath.append(.skTrainYollar(cipa:cipa))", "activePath.append(.skTrainIlerleme)",
    "case.skDersListesi:SKDersListesi()", "case.skTrainDers(letid):SKDersOynatici(dersId:id)",
    "case.skTrainYollar(letcipa):SKYollar(cipa:cipa)", "case.skTrainIlerleme:SKTrainIlerleme()",
]
# R4 — iskelet mandalı. Kök dolunca satır SİLİNİR.
ISKELET_KOKLER = {
}
ISKELET_KALIPLAR = {
    "SKKalipZamanaYayma.swift": "TI-3e",
    "SKKalipLikidite.swift": "TI-3f",
    "SKKalipTasfiye.swift": "TI-3g",
    "SKKalipRejim.swift": "I-P09a",
    "SKKalipIkili.swift": "I-P10a",
    "SKKalipSikisma.swift": "I-P15a",
}
# R4 dışı — dolmuş kalıbın KALICI ders kapısı (iskelet yer tutucu değil; biçimi T7c çiviler).
KAPI_ISKELETI = {
    "SKKalipCagri.swift": "I-P15a-0 · P15-PLAN K5: P03 dışı `cagri` dersi",
}
# T9 — Server Zod nesnesi (dosya, ad) → Swift struct (yol: "Dış.İç")
DTO_ESLEMESI = {
    (S_SEMA, "OdulDtoSemasi"): "SKTrainOdulDTO",
    (S_SEMA, "DersKartiDtoSemasi"): "SKTrainDersKartiDTO",
    (S_SEMA, "DolumDtoSemasi"): "SKTrainDolumDTO",
    (S_SEMA, "TurDtoSemasi"): "SKTrainTurDTO",
    (S_SEMA, "SeferDtoSemasi"): "SKTrainSeferDTO",
    (S_SEMA, "SinyalDtoSemasi"): "SKTrainSinyalDTO",
    (S_SEMA, "YolDtoSemasi"): "SKTrainYolDTO",
    (S_SEMA, "UstalikDtoSemasi"): "SKTrainUstalikDTO",
    (S_SEMA, "HomeDtoSemasi"): "SKTrainHomeDTO",
    (S_SEMA, "YollarDtoSemasi"): "SKTrainYollarDTO",
    (S_SEMA, "IlerlemeDersDtoSemasi"): "SKTrainIlerlemeDTO.Ders",
    (S_SEMA, "IlerlemeDtoSemasi"): "SKTrainIlerlemeDTO",
    (S_SEMA, "KisiselSureDtoSemasi"): "SKTrainKisiselSureDTO",
    # S-P12-1 · I-P12a-1: P12 «Kayıp aynası» (`IlerlemeDtoSemasi.kayipAynasi` üst düzey; `TpSlGorunurDurumSemasi` `kapatIstegiMs`)
    (S_SEMA, "KayipAynasiDtoSemasi"): "SKTrainKayipAynasiDTO",
    (S_SINYAL, "P02OnizlemeDtoSemasi"): "SKTrainP02OnizlemeDTO",
    (S_SINYAL, "AcikSinyalDtoSemasi"): "SKTrainAcikSinyalDTO",
    # Blok 528 · tp-sl-tur görünür durum + P01 önizleme
    (S_SEMA, "TpSlGorunurDurumSemasi"): "SKTrainTpSlGorunurDurumu",
    (S_SEMA, "P01OnizlemeDtoSemasi"): "SKTrainP01OnizlemeDTO",
    # S-P11-1 · I-P11a-1: P11 önizleme (+ iç plan/eşik/aynı ücret satırları; `TpSlGorunurDurumSemasi` `iv`/`ucretOrani`, kart `mumSecimi`)
    (S_SEMA, "P11OnizlemeDtoSemasi"): "SKTrainP11OnizlemeDTO",
    # S-P06 · zamana-yayma kurulum önizlemesi (P06-PLAN §3 I-P06a)
    (S_SEMA, "ZamanaYaymaOnizlemeDtoSemasi"): "SKTrainZamanaYaymaOnizlemeDTO",
    (S_SEMA, "ZamanaYaymaGorunurDurumSemasi"): "SKTrainZamanaYaymaGorunurDurumu",
    # Blok 532 · tur yeri (P03 `gorunurDurum.turYeri`; ders kartı `sunucuAcar` yukarıdaki satırda)
    (S_SEMA, "TurYeriSemasi"): "SKTrainTurYeri",
    # Blok 531 · P04 bölge görünür durum (iç bölge nesnesi adsız → T16)
    (S_SEMA, "BolgeGorunurDurumSemasi"): "SKTrainBolgeGorunurDurumu",
    # Blok 534 · P02 görünür durum (Server 533: teklif penceresi · giriş · canlı açık K/Z)
    (S_SEMA, "P02GorunurDurumSemasi"): "SKTrainP02GorunurDurumu",
    # 543-T9 · R3 (g) · KARAR 146 ← Server 542: sefer bekleme satırları (çizim 546/549)
    (S_SEMA, "P05OlcerSatiriSemasi"): "SKTrainP05OlcerSatiri",
    (S_SEMA, "P03IzlemeSatiriSemasi"): "SKTrainP03IzlemeSatiri",
    # S-P07 · I-P07a bağlama: likidite görünür durum + tahmin önizlemesi (iç defter nesnesi adlı `const`)
    (S_SEMA, "LikiditeGorunurDurumSemasi"): "SKTrainLikiditeGorunurDurumu",
    (S_SEMA, "LikiditeOnizlemeDtoSemasi"): "SKTrainLikiditeOnizlemeDTO",
    (S_SEMA, "LikiditeOnizlemeDefteriSemasi"): "SKTrainLikiditeOnizlemeDTO.Defter",
    # S-P08 · I-P08a bağlama: tasfiye görünür durum (önizlemenin `discriminatedUnion` dalları `sk_p08_pozisyon` T10'da)
    (S_SEMA, "TasfiyeGorunurDurumSemasi"): "SKTrainTasfiyeGorunurDurumu",
    # S-P09-1 · I-P09a-1: rejim görünür durum + önizleme + konum (iç `okumalar[]` adsız → T9 iç satırı `REJIM_IC`)
    (S_SEMA, "RejimGorunurDurumSemasi"): "SKTrainRejimGorunurDurumu",
    (S_SEMA, "RejimOnizlemeDtoSemasi"): "SKTrainRejimOnizlemeDTO",
    (S_SEMA, "RejimKonumSemasi"): "SKTrainRejimGorunurDurumu.Konum",
    # S-P10-1 · I-P10a-1: ikili görünür durum + önizleme + ölçü + canlı (iç `tahminler[]` · `sayac` · `seri` adsız → T9 iç satırı)
    (S_SEMA, "IkiliGorunurDurumSemasi"): "SKTrainIkiliGorunurDurumu",
    (S_SEMA, "IkiliOnizlemeDtoSemasi"): "SKTrainIkiliOnizlemeDTO",
    (S_SEMA, "IkiliOlcumSemasi"): "SKTrainIkiliOlcum",
    (S_SEMA, "IkiliCanliSemasi"): "SKTrainIkiliCanli",
    # S-P15-1 · I-P15a-1: sikisma akış rozeti · nöbet (`SeferDto.p15Izleme`) · görünür durum · önizleme · sonuç · karne
    # (Zod `x$` alanı Swift'te `xUsd`: `zod_alanlari` P15 kuralı; iç `cagriRozeti` · karne `akis`/`secim`/`void` iç satırı)
    (S_SEMA, "AkisRozetiSemasi"): "SKTrainAkisRozeti",
    (S_SEMA, "AkisKapsamSemasi"): "SKTrainAkisKapsami",
    # X20 · S-P15-K (Server 0fcf8e6b): ders kartı `akisKapsam` = `{olcum}`
    (S_SEMA, "KartAkisKapsamSemasi"): "SKTrainKartAkisKapsami",
    (S_SEMA, "P15SonEmirSemasi"): "SKTrainP15SonEmir",
    (S_SEMA, "P15BuMumSemasi"): "SKTrainP15BuMum",
    (S_SEMA, "P15IzlemeSemasi"): "SKTrainP15Izleme",
    (S_SEMA, "SikismaGorunurDurumSemasi"): "SKTrainSikismaGorunurDurumu",
    (S_SEMA, "SikismaOnizlemeDtoSemasi"): "SKTrainSikismaOnizlemeDTO",
    (S_SEMA, "SikismaSonucSemasi"): "SKTrainSikismaSonucu",
    (S_SEMA, "SikismaKarnesiSemasi"): "SKTrainSikismaKarnesi",
    (S_SEMA, "sikismaSayim"): "SKTrainSikismaKarnesi.Sayim",
    (S_SEMA, "sikismaSecimSatiri"): "SKTrainSikismaKarnesi.SecimSatiri",
    # S-P16-1 · I-P16a-1: itki ölçüsü · son itki satırı · nöbet satırı (`SeferDto.p16Izleme`) · görünür durum · önizleme ·
    # sonuç · karne (iç `itkiSecimSatiri`; adsız `piyasaYollari` · karne `tembel`/`secim`/`void` aşağıda)
    (S_SEMA, "ItkiOlcuSemasi"): "SKTrainItkiOlcu",
    (S_SEMA, "ItkiSatiriSemasi"): "SKTrainItkiSatiri",
    (S_SEMA, "P16IzlemeSatiriSemasi"): "SKTrainP16IzlemeSatiri",
    (S_SEMA, "ItkiGorunurDurumSemasi"): "SKTrainItkiGorunurDurumu",
    (S_SEMA, "ItkiOnizlemeDtoSemasi"): "SKTrainItkiOnizlemeDTO",
    (S_SEMA, "ItkiSonucSemasi"): "SKTrainItkiSonucu",
    (S_SEMA, "ItkiKarnesiSemasi"): "SKTrainItkiKarnesi",
    (S_SEMA, "itkiSecimSatiri"): "SKTrainItkiKarnesi.SecimSatiri",
    # S-P17-1 · I-P17a-1: kabul-ret ölçüsü · görünür durum · önizleme · tur karnesi (iç `kabulRetOran`) · ders karnesi
    # (adsız `bolgeler[]` · `sayac` · `uzaklik` · `taslak` · `void` · ders `dogru` aşağıda; karar gövdesi + sorgu T10 Zod'unda)
    (S_SEMA, "KabulRetOlcuSemasi"): "SKTrainKabulRetOlcu",
    (S_SEMA, "KabulRetGorunurDurumSemasi"): "SKTrainKabulRetGorunurDurumu",
    (S_SEMA, "KabulRetOnizlemeDtoSemasi"): "SKTrainKabulRetOnizlemeDTO",
    (S_SEMA, "KabulRetTurKarnesiSemasi"): "SKTrainKabulRetTurKarnesi",
    (S_SEMA, "kabulRetOran"): "SKTrainKabulRetTurKarnesi.Oran",
    (S_SEMA, "KabulRetKarnesiSemasi"): "SKTrainKabulRetDersKarnesi",
    # S-P18-1 · I-P18a-1: şerit noktası · hüküm / kesik (birlik dalları) · nöbet satırı (`SeferDto.p18Izleme`) · ölçü · bant ·
    # etkin kart · defter satırı · görünür durum · önizleme · karne (iç `akisSecimSatiri` · `akisOkumaSayisi`; adsız kart `akis` ·
    # `mumlar[]` · `deneme` · `son` · karne `tembel`/`secim`/`void` aşağıda)
    (S_SEMA, "AkisSeritNoktasiSemasi"): "SKTrainAkisSeritNoktasi",
    (S_SEMA, "AkisHukmuSemasi"): "SKTrainAkisHukmu",
    (S_SEMA, "AkisKesikSemasi"): "SKTrainAkisKesik",
    (S_SEMA, "P18IzlemeSatiriSemasi"): "SKTrainP18IzlemeSatiri",
    # X223 · X224 ayna: oluşan pencerenin canlı ölçüsü (`p18Izleme[].pencere`).
    (S_SEMA, "AkisOlusanPenceresiSemasi"): "SKTrainAkisOlusanPenceresi",
    (S_SEMA, "AkisOlcuSemasi"): "SKTrainAkisOlcu",
    (S_SEMA, "AkisBantSemasi"): "SKTrainAkisBant",
    (S_SEMA, "AkisEtkinKartSemasi"): "SKTrainAkisEtkinKart",
    (S_SEMA, "AkisDefterSatiriSemasi"): "SKTrainAkisDefterSatiri",
    (S_SEMA, "AkisGorunurDurumSemasi"): "SKTrainAkisGorunurDurumu",
    (S_SEMA, "AkisOnizlemeDtoSemasi"): "SKTrainAkisOnizlemeDTO",
    (S_SEMA, "AkisKarnesiSemasi"): "SKTrainAkisKarnesi",
    # S-P18-2 (e55c7669, P17 emsali): karne = tur + ders + puan; ortak çekirdek `akisKarneCekirdegi` yayılımı açılır
    (S_SEMA, "AkisTurKarnesiSemasi"): "SKTrainAkisKarnesi.Tur",
    (S_SEMA, "AkisDersKarnesiSemasi"): "SKTrainAkisKarnesi.Ders",
    (S_SEMA, "akisSecimSatiri"): "SKTrainAkisKarnesi.SecimSatiri",
    (S_SEMA, "akisOkumaSayisi"): "SKTrainAkisKarnesi.OkumaSayisi",
}
# 543-T9 · İLERİ AYNA: Swift alanı Server'dan önce inebilir, ama YALNIZ bu tabloda ve YALNIZ Server alanı da
# satır şemasını da hiç taşımıyorsa (eski kardeş klasör, ör. Server-536). Server birini taşıyorsa ölçü birebir.
ILERI_AYNA = {"SKTrainSeferDTO": {"p05Olcer": "P05OlcerSatiriSemasi", "p03Izleme": "P03IzlemeSatiriSemasi"}}
# Swift'te hesaplanan (DTO alanı olmayan) özellikler — `var … {` biçimi sayılmaz.

DOKTRIN = [r"(?<![_.A-Z])LOCKED\b", r"\bLocked\b", r"Günlük", r"TRAIN STREAK", r"\bQUIZ\b", r"(?i)coming soon"]
ODEME = [r"\bStoreKit\b", r"\bSKPayment", r"\bPurchaseManager\b", r"\bpushPurchase\(", r"\.purchase\(", r"/claim\b"]
HESAP_AD = r"[A-Za-z_]\w*(?:P1x|Ucret|ucret|Atr|ATR)\w*|\b(?:ucret|atr)\w*"


# ── Sökücü ───────────────────────────────────────────────────────────────

def yorumsuz(t: str) -> str:
    """Yorumları atar; dize içindeki `//` korunur. Satır yapısı korunur."""
    out, i, n, q = [], 0, len(t), None
    while i < n:
        c = t[i]
        if q:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(t[i + 1]); i += 2; continue
            if c == '"' or c == "\n":
                q = None
            i += 1; continue
        if c == '"':
            q = '"'; out.append(c); i += 1; continue
        if t.startswith("//", i):
            j = t.find("\n", i)
            i = n if j < 0 else j
            continue
        if t.startswith("/*", i):
            j = t.find("*/", i + 2)
            blok = t[i:(n if j < 0 else j + 2)]
            out.append("\n" * blok.count("\n"))
            i = n if j < 0 else j + 2
            continue
        out.append(c); i += 1
    return "".join(out)


def dizesiz(t: str) -> str:
    return re.sub(r'"(?:\\.|[^"\\\n])*"', '""', t)


def dizeler(t: str) -> list[str]:
    return re.findall(r'"((?:\\.|[^"\\\n])*)"', t)


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", "", s)


def ts_yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"(?m)(^|[^:'\"])//[^\n]*", r"\1", t)


def dengeli(t: str, i: int, ac: str = "{", kapa: str = "}") -> str:
    """`t[i]` açılış parantezi; eşinin dahil gövdesi."""
    d = 0
    for j in range(i, len(t)):
        if t[j] == ac:
            d += 1
        elif t[j] == kapa:
            d -= 1
            if d == 0:
                return t[i:j + 1]
    return t[i:]


def sokucu_sinavi() -> str | None:
    ornek = 'let a = "/sk/x // y"\n// "/sk/train"\n/* /sk/train */ let b = 1\n'
    s = yorumsuz(ornek)
    if "/sk/train" in s:
        return "yorumdaki `/sk/train` sayıldı"
    if '"/sk/x // y"' not in s or "let b = 1" not in s:
        return "dizedeki `//` yorum sanıldı ya da kod yutuldu"
    return None


# ── Server okuyucuları ───────────────────────────────────────────────────

def zod_alanlari(ts: str, ad: str) -> list[str] | None:
    # S-P07: iç nesne adlı ama dışa açık olmayabilir (`const LikiditeOnizlemeDefteriSemasi`).
    m = re.search(r"(?:export )?const " + ad + r"\s*=\s*([\w.]+?)\s*\.(?:object|extend)\(\s*\{", ts)
    if not m:
        m = re.search(r"(?:export )?const " + ad + r"\s*=\s*z\s*\.object\(\s*\{", ts)
        if not m:
            return None
    i = ts.index("{", m.end() - 1)
    alanlar = zod_govde_alanlari(ts, dengeli(ts, i)[1:-1])
    # `extend` tabanı: DersDetay = DersKarti.extend({...})
    if m.group(0).find(".extend(") >= 0:
        alanlar.insert(0, "@" + m.group(1))
    return alanlar


def zod_govde_alanlari(ts: str, govde: str) -> list[str]:
    """Nesne gövdesinin alan adları. S-P18-2 (e55c7669): `...ad` yayılımı, `ad` düz nesne sabitiyse
    (`const akisKarneCekirdegi = { … }`) onun alanlarına açılır; değilse `...ad` olarak kalır (eski davranış)."""
    alanlar, d, k, deger = [], 0, 0, False
    while k < len(govde):
        c = govde[k]
        if c in "({[":
            d += 1
        elif c in ")}]":
            d -= 1
        elif d == 0 and c == ",":
            deger = False
        elif d == 0 and not deger and (k == 0 or govde[k - 1] in " \n\t,{"):
            # `ad: …` ya da kısaltma `ad,` (ör. DolumDto `zaman,`)
            # S-P15-1: `sikisan$` · `short$` gibi `$` sonekli alan da alandır (yoksa T9 onu SESSİZCE atlardı — vakum);
            # Swift adı `$` taşıyamaz → eşi `…Usd` (CodingKey ham adı taşır, T10 probu gerçek JSON'la çözer).
            mm = re.match(r"(\w+)(\$?)\s*(:|,|$)", govde[k:])
            if mm:
                alanlar.append(mm.group(1) + ("Usd" if mm.group(2) else ""))
                deger = mm.group(3) == ":"
                k += mm.end()
                continue
            if govde.startswith("...", k):
                yad = re.match(r"\.\.\.(\w+)", govde[k:]).group(1)
                ym = re.search(r"(?:export )?const " + yad + r"\s*=\s*\{", ts)
                if ym:
                    alanlar.extend(zod_govde_alanlari(ts, dengeli(ts, ts.index("{", ym.end() - 1))[1:-1]))
                else:
                    alanlar.append("..." + yad)
                deger = True
        k += 1
    return alanlar


def swift_alanlari(sw: str, yol: str, var_da: bool = False) -> list[str] | None:
    govde = sw
    for ad in yol.split("."):
        m = re.search(r"\bstruct\s+" + re.escape(ad) + r"\b[^{]*\{", govde)
        if not m:
            return None
        govde = dengeli(govde, m.end() - 1)[1:-1]
    # İç struct gövdelerini at; yalnız bu düzeyin `let`leri.
    duz, k = [], 0
    ic = re.compile(r"\b(?:struct|enum)\s+\w+[^{]*\{")
    while k < len(govde):
        m = ic.search(govde, k)
        if not m:
            duz.append(govde[k:])
            break
        duz.append(govde[k:m.start()])
        k = m.end() - 1 + len(dengeli(govde, m.end() - 1))
    return re.findall(r"^\s*(?:let|var)\s+(\w+)\s*:" if var_da else r"^\s*let\s+(\w+)\s*:", "".join(duz), re.M)


# ── Denetim ──────────────────────────────────────────────────────────────

def oku(p: Path) -> str | None:
    return p.read_text(encoding="utf-8") if p.is_file() else None


def ray_hedefleri(dunya: str) -> dict[str, str] | None:
    m = re.search(r"static let rayLessons\s*:\s*\[SKCip\]\s*=\s*\[", dunya)
    if not m:
        return None
    govde = dengeli(dunya, m.end() - 1, "[", "]")
    return {a: bosluksuz(h) for a, h in
            re.findall(r'\.init\(ad:\s*"([^"]+)",\s*hedef:\s*(\.[^\n]*?)\),?\s*$', govde, re.M)}


def cozum_sinavi(sunucu: Path) -> tuple[bool | None, str]:
    """T10 — modeller + kesilen `SKHamJSON` + probe GERÇEKTEN derlenir ve koşar.
    Döner (geçti mi, not); `None` = ÖLÇÜLEMEDİ (kaynak ya da derleyici yok)."""
    ham = oku(HAM_JSON)
    m = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", ham or "", flags=re.S)
    if not m or not MODELLER.is_file() or not COZUM_PROBE.is_file():
        return None, "`enum SKHamJSON` / modeller / probe bulunamadı"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-train-cozum-") as d:
        kesit = Path(d) / "SKHamJSONKesit.swift"
        kesit.write_text("import Foundation\n" + m.group(0), encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(COZUM_PROBE),
                                    "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            return None, f"derleyici çalışmadı: {e}"
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
        mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
        if kos.returncode != 0 or not mm or mm.group(2) != "0" or int(mm.group(1)) < 12:
            dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
            return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
        # 543-T9 · sefer aynası: gerçek yanıt fikstürü aynı modellerle çözülür.
        if not SEFER_PROBE.is_file() or not SEFER_FIKSTUR.is_file():
            return None, "543-T9 sefer probe / fikstür bulunamadı"
        sefer = Path(d) / "sefer"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(SEFER_PROBE),
                                "-o", str(sefer)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "sefer probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        ks = subprocess.run([str(sefer), str(SEFER_FIKSTUR)], capture_output=True, text=True, timeout=60)
        # I-P09a-1 · P09 aynası: modeller + `SKTrainHatasi` kesiti (sinifla) aynı derlemede.
        servis = oku(SERVIS) or ""
        mh = re.search(r"\nenum SKTrainHatasi: Error, Equatable \{.*?\n\}\n", servis, flags=re.S)
        if not P09_PROBE.is_file() or not P09_FIKSTUR.is_file() or not mh:
            return None, "P09 probe / fikstür / `enum SKTrainHatasi` bulunamadı"
        hk = Path(d) / "SKTrainHatasiKesit.swift"
        hk.write_text("import Foundation\n" + mh.group(0), encoding="utf-8")
        p09 = Path(d) / "p09"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P09_PROBE),
                                "-o", str(p09)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P09 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        kp = subprocess.run([str(p09), str(P09_FIKSTUR)], capture_output=True, text=True, timeout=60)
        # I-P10a-1 · P10: çözüm sınavı + iOS'un kurduğu istekleri yaz → Server Zod'u (tsx, Server kökünde) ikisini de sınar.
        if not P10_PROBE.is_file() or not P10_FIKSTUR.is_file() or not P10_ZOD.is_file():
            return None, "P10 probe / fikstür / sözleşme betiği bulunamadı"
        p10 = Path(d) / "p10"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P10_PROBE),
                                "-o", str(p10)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P10 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        istekler = Path(d) / "p10-istekler.json"
        k10 = subprocess.run([str(p10), str(P10_FIKSTUR), str(istekler)], capture_output=True, text=True, timeout=60)
        tsx = sunucu / "node_modules/.bin/tsx"
        if not tsx.exists():
            return None, f"P10 sözleşme probu ölçülemedi: {tsx} yok (Server Zod'u yüklenemedi)"
        if not istekler.is_file():
            return False, "P10 probe iOS isteklerini yazmadı: " + k10.stdout[-200:]
        kz = subprocess.run([str(tsx), str(P10_ZOD), str(sunucu), str(P10_FIKSTUR), str(istekler)],
                            capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P11a-1 · P11: aynı düzen (modeller + kesitler + probe; istekler Server Zod'una).
        if not P11_PROBE.is_file() or not P11_FIKSTUR.is_file() or not P11_ZOD.is_file():
            return None, "P11 probe / fikstür / sözleşme betiği bulunamadı"
        p11 = Path(d) / "p11"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P11_PROBE),
                                "-o", str(p11)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P11 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        istek11 = Path(d) / "p11-istekler.json"
        k11 = subprocess.run([str(p11), str(P11_FIKSTUR), str(istek11)], capture_output=True, text=True, timeout=60)
        if not istek11.is_file():
            return False, "P11 probe iOS isteklerini yazmadı: " + k11.stdout[-200:]
        kz11 = subprocess.run([str(tsx), str(P11_ZOD), str(sunucu), str(P11_FIKSTUR), str(istek11)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P12a-1 · P12: aynı düzen; I-P12a: prob iOS isteklerini (`SKTrainP12Istek`) yazar, fikstür + istekler Server Zod'una.
        if not P12_PROBE.is_file() or not P12_FIKSTUR.is_file() or not P12_ZOD.is_file():
            return None, "P12 probe / fikstür / sözleşme betiği bulunamadı"
        p12 = Path(d) / "p12"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P12_PROBE),
                                "-o", str(p12)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P12 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        istek12 = Path(d) / "p12-istekler.json"
        k12 = subprocess.run([str(p12), str(P12_FIKSTUR), str(istek12)], capture_output=True, text=True, timeout=60)
        if not istek12.is_file():
            return False, "P12 probe iOS isteklerini yazmadı: " + k12.stdout[-200:]
        kz12 = subprocess.run([str(tsx), str(P12_ZOD), str(sunucu), str(P12_FIKSTUR), str(istek12)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P15a-1 · P15: P11 düzeni (prob karar gövdelerini yazar; fikstür + gövdeler Server Zod'una).
        if not P15_PROBE.is_file() or not P15_FIKSTUR.is_file() or not P15_ZOD.is_file():
            return None, "P15 probe / fikstür / sözleşme betiği bulunamadı"
        p15 = Path(d) / "p15"
        istek15 = Path(d) / "p15-istek.json"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P15_PROBE),
                                "-o", str(p15)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P15 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        k15 = subprocess.run([str(p15), str(P15_FIKSTUR), str(istek15)], capture_output=True, text=True, timeout=60)
        if not istek15.is_file():
            return False, "P15 probe iOS karar gövdelerini yazmadı: " + k15.stdout[-200:]
        kz15 = subprocess.run([str(tsx), str(P15_ZOD), str(sunucu), str(P15_FIKSTUR), str(istek15)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P16a-1 · P16: P15 düzeni (prob karar gövdelerini yazar; fikstür + gövdeler Server Zod'una).
        if not P16_PROBE.is_file() or not P16_FIKSTUR.is_file() or not P16_ZOD.is_file():
            return None, "P16 probe / fikstür / sözleşme betiği bulunamadı"
        p16 = Path(d) / "p16"
        istek16 = Path(d) / "p16-istek.json"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P16_PROBE),
                                "-o", str(p16)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P16 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        k16 = subprocess.run([str(p16), str(P16_FIKSTUR), str(istek16)], capture_output=True, text=True, timeout=60)
        if not istek16.is_file():
            return False, "P16 probe iOS karar gövdelerini yazmadı: " + k16.stdout[-200:]
        kz16 = subprocess.run([str(tsx), str(P16_ZOD), str(sunucu), str(P16_FIKSTUR), str(istek16)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P17a-1 · P17: P16 düzeni (prob karar gövdelerini + önizleme sorgularını yazar; fikstür + ikisi Server Zod'una).
        if not P17_PROBE.is_file() or not P17_FIKSTUR.is_file() or not P17_ZOD.is_file():
            return None, "P17 probe / fikstür / sözleşme betiği bulunamadı"
        p17 = Path(d) / "p17"
        istek17 = Path(d) / "p17-istek.json"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P17_PROBE),
                                "-o", str(p17)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P17 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        k17 = subprocess.run([str(p17), str(P17_FIKSTUR), str(istek17)], capture_output=True, text=True, timeout=60)
        if not istek17.is_file():
            return False, "P17 probe iOS karar gövdelerini yazmadı: " + k17.stdout[-200:]
        kz17 = subprocess.run([str(tsx), str(P17_ZOD), str(sunucu), str(P17_FIKSTUR), str(istek17)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
        # I-P18a-1 · P18: P16 düzeni (prob karar gövdelerini yazar; fikstür + gövdeler Server Zod'una).
        if not P18_PROBE.is_file() or not P18_FIKSTUR.is_file() or not P18_ZOD.is_file():
            return None, "P18 probe / fikstür / sözleşme betiği bulunamadı"
        p18 = Path(d) / "p18"
        istek18 = Path(d) / "p18-istek.json"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(hk), str(P18_PROBE),
                                "-o", str(p18)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "P18 probe derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        k18 = subprocess.run([str(p18), str(P18_FIKSTUR), str(istek18)], capture_output=True, text=True, timeout=60)
        if not istek18.is_file():
            return False, "P18 probe iOS karar gövdelerini yazmadı: " + k18.stdout[-200:]
        kz18 = subprocess.run([str(tsx), str(P18_ZOD), str(sunucu), str(P18_FIKSTUR), str(istek18)],
                              capture_output=True, text=True, timeout=120, cwd=str(sunucu))
    mp = re.search(r"IDDIA (\d+) DUSEN (\d+)", kp.stdout)
    if kp.returncode != 0 or not mp or mp.group(2) != "0" or int(mp.group(1)) < 20:
        dusen = [l.strip() for l in kp.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P09 fikstürü düştü (çıkış {kp.returncode}): " + ("; ".join(dusen[:3]) or kp.stdout[-200:])
    ms = re.search(r"IDDIA (\d+) DUSEN (\d+)", ks.stdout)
    if ks.returncode != 0 or not ms or ms.group(2) != "0" or int(ms.group(1)) < 9:
        dusen = [l.strip() for l in ks.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"sefer fikstürü düştü (çıkış {ks.returncode}): " + ("; ".join(dusen[:3]) or ks.stdout[-200:])
    m10 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k10.stdout)
    if k10.returncode != 0 or not m10 or m10.group(2) != "0" or int(m10.group(1)) < 30:
        dusen = [l.strip() for l in k10.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P10 fikstürü düştü (çıkış {k10.returncode}): " + ("; ".join(dusen[:3]) or k10.stdout[-200:])
    mz = re.search(r"ZOD (\d+) DUSEN (\d+)", kz.stdout)
    if kz.returncode != 0 or not mz or mz.group(2) != "0" or int(mz.group(1)) < 40:
        dusen = [l.strip() for l in kz.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P10 sözleşme probu Server Zod'undan geçmedi (çıkış {kz.returncode}): " + ("; ".join(dusen[:3]) or (kz.stdout + kz.stderr)[-300:])
    m11 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k11.stdout)
    if k11.returncode != 0 or not m11 or m11.group(2) != "0" or int(m11.group(1)) < 15:
        dusen = [l.strip() for l in k11.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P11 fikstürü düştü (çıkış {k11.returncode}): " + ("; ".join(dusen[:3]) or k11.stdout[-200:])
    mz11 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz11.stdout)
    if kz11.returncode != 0 or not mz11 or mz11.group(2) != "0" or int(mz11.group(1)) < 70:
        dusen = [l.strip() for l in kz11.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P11 sözleşme probu Server Zod'undan geçmedi (çıkış {kz11.returncode}): " + ("; ".join(dusen[:3]) or (kz11.stdout + kz11.stderr)[-300:])
    m12 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k12.stdout)
    if k12.returncode != 0 or not m12 or m12.group(2) != "0" or int(m12.group(1)) < 36:
        dusen = [l.strip() for l in k12.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P12 fikstürü düştü (çıkış {k12.returncode}): " + ("; ".join(dusen[:3]) or k12.stdout[-200:])
    mz12 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz12.stdout)
    if kz12.returncode != 0 or not mz12 or mz12.group(2) != "0" or int(mz12.group(1)) < 15:
        dusen = [l.strip() for l in kz12.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P12 sözleşme probu Server Zod'undan geçmedi (çıkış {kz12.returncode}): " + ("; ".join(dusen[:3]) or (kz12.stdout + kz12.stderr)[-300:])
    m15 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k15.stdout)
    if k15.returncode != 0 or not m15 or m15.group(2) != "0" or int(m15.group(1)) < 25:
        dusen = [l.strip() for l in k15.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P15 fikstürü düştü (çıkış {k15.returncode}): " + ("; ".join(dusen[:3]) or k15.stdout[-200:])
    mz15 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz15.stdout)
    if kz15.returncode != 0 or not mz15 or mz15.group(2) != "0" or int(mz15.group(1)) < 15:
        dusen = [l.strip() for l in kz15.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P15 sözleşme probu Server Zod'undan geçmedi (çıkış {kz15.returncode}): " + ("; ".join(dusen[:3]) or (kz15.stdout + kz15.stderr)[-300:])
    m16 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k16.stdout)
    if k16.returncode != 0 or not m16 or m16.group(2) != "0" or int(m16.group(1)) < 25:
        dusen = [l.strip() for l in k16.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P16 fikstürü düştü (çıkış {k16.returncode}): " + ("; ".join(dusen[:3]) or k16.stdout[-200:])
    mz16 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz16.stdout)
    if kz16.returncode != 0 or not mz16 or mz16.group(2) != "0" or int(mz16.group(1)) < 15:
        dusen = [l.strip() for l in kz16.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P16 sözleşme probu Server Zod'undan geçmedi (çıkış {kz16.returncode}): " + ("; ".join(dusen[:3]) or (kz16.stdout + kz16.stderr)[-300:])
    m17 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k17.stdout)
    if k17.returncode != 0 or not m17 or m17.group(2) != "0" or int(m17.group(1)) < 30:
        dusen = [l.strip() for l in k17.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P17 fikstürü düştü (çıkış {k17.returncode}): " + ("; ".join(dusen[:3]) or k17.stdout[-200:])
    mz17 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz17.stdout)
    if kz17.returncode != 0 or not mz17 or mz17.group(2) != "0" or int(mz17.group(1)) < 20:
        dusen = [l.strip() for l in kz17.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P17 sözleşme probu Server Zod'undan geçmedi (çıkış {kz17.returncode}): " + ("; ".join(dusen[:3]) or (kz17.stdout + kz17.stderr)[-300:])
    m18 = re.search(r"IDDIA (\d+) DUSEN (\d+)", k18.stdout)
    if k18.returncode != 0 or not m18 or m18.group(2) != "0" or int(m18.group(1)) < 25:
        dusen = [l.strip() for l in k18.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P18 fikstürü düştü (çıkış {k18.returncode}): " + ("; ".join(dusen[:3]) or k18.stdout[-200:])
    mz18 = re.search(r"ZOD (\d+) DUSEN (\d+)", kz18.stdout)
    if kz18.returncode != 0 or not mz18 or mz18.group(2) != "0" or int(mz18.group(1)) < 15:
        dusen = [l.strip() for l in kz18.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"P18 sözleşme probu Server Zod'undan geçmedi (çıkış {kz18.returncode}): " + ("; ".join(dusen[:3]) or (kz18.stdout + kz18.stderr)[-300:])
    return True, (f"{mm.group(1)} iddia + sefer {ms.group(1)} iddia + P09 {mp.group(1)} iddia + P10 {m10.group(1)} iddia"
                  f" + sözleşme {mz.group(1)} Zod + P11 {m11.group(1)} iddia + P11 sözleşme {mz11.group(1)} Zod"
                  f" + P12 {m12.group(1)} iddia + P12 sözleşme {mz12.group(1)} Zod"
                  f" + P15 {m15.group(1)} iddia + P15 sözleşme {mz15.group(1)} Zod"
                  f" + P16 {m16.group(1)} iddia + P16 sözleşme {mz16.group(1)} Zod"
                  f" + P17 {m17.group(1)} iddia + P17 sözleşme {mz17.group(1)} Zod"
                  f" + P18 {m18.group(1)} iddia + P18 sözleşme {mz18.group(1)} Zod")


def denetle(sunucu: Path) -> tuple[list[str], dict[str, int]]:
    h: list[str] = []
    say: dict[str, int] = {}

    swiftler = sorted(TRAIN.rglob("*.swift"))
    kodlar = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in swiftler}
    say["dosya"] = len(swiftler)

    # T1 · hesap yok
    t1 = 0
    for p, k in kodlar.items():
        d = dizesiz(k)
        for m in re.finditer(r"(?:" + HESAP_AD + r")\s*[-+*/%]=?(?!>)\s*[\w(.]|[\w)\].]\s*[-+*/%]=?(?!>)\s*(?:[\w.]*\.)?(?:" + HESAP_AD + r")", d):
            satir = d[:m.start()].count("\n") + 1
            h.append(f"T1 HESAP: {p.relative_to(KOK)}:{satir} `{m.group(0).strip()}` — istemci para/ücret/ATR hesaplamaz")
            t1 += 1
    # T2 · ödeme yok
    for p, k in kodlar.items():
        for desen in ODEME:
            if re.search(desen, dizesiz(k)):
                h.append(f"T2 ÖDEME: {p.relative_to(KOK)} `{desen}` — Train'de satın alma/claim yok")
    # T5 · doktrin
    # Blok 534-d6 Ek · ADLI İSTİSNA: P01 AÇIK TUR BİLETİ rozeti LOCKED/KİLİTLİ (pilot P01-T024:666 `rozet veri`,
    # orkestra 534-d5 (b)) — KARAR 61'in «Not yet:» ders kilidi değil, biletin kilidi. Yalnız `SKDefterSunum.swift`te,
    # yalnız `sk.train.p01.kilitli` anahtarının EN varsayılanı; başka her LOCKED kırmızı.
    KILIT_ISTISNA = ('SKDefterSunum.swift', 'soz.t("sk.train.p01.kilitli", "LOCKED")')
    for p, k in kodlar.items():
        kk = k.replace(KILIT_ISTISNA[1], "") if p.name == KILIT_ISTISNA[0] else k
        for s in dizeler(kk):
            for desen in DOKTRIN:
                if re.search(desen, s):
                    h.append(f"T5 DOKTRİN: {p.relative_to(KOK)} dize `{s}` (`{desen}`)")

    # T4 · iki ev
    en, tr = oku(EN) or "", oku(TR) or ""
    en_k = set(re.findall(r'^"([^"]+)"\s*=', en, re.M))
    tr_k = set(re.findall(r'^"([^"]+)"\s*=', tr, re.M))
    # I-P07a: çoğul anahtarın evi stringsdict'tir — `en_cogul` E3 aynı anahtarın `.strings` satırını kaldırtır
    # (ayna çoğulu hariç); stringsdict `<key>` girişi de katalogdur.
    for k_, yol_ in ((en_k, EN), (tr_k, TR)):
        k_ |= set(re.findall(r"^\t<key>([^<]+)</key>\n\t<dict>", oku(yol_.with_suffix(".stringsdict")) or "", re.M))
    sayfalar: set[str] = set()
    for j in BILGI.glob("*.icerik.json"):
        try:
            sayfalar |= set((json.loads(j.read_text(encoding="utf-8")).get("sayfalar") or {}).keys())
        except (OSError, ValueError):
            h.append(f"T4 İKİ EV: {j.name} okunamadı")
    if len(en_k) < 1000 or len(tr_k) < 1000 or len(sayfalar) < 50:
        h.append(f"T4 VAKUM: katalog EN {len(en_k)} · TR {len(tr_k)} · ⓘ {len(sayfalar)} — okuma daraldı")
    anahtar, bilgi = set(), set()
    for p, k in kodlar.items():
        for s in dizeler(k):
            # Blok 536-i: «.» ile biten dize önektir (`SKCumleSatiri.katalogAnahtari` «sk.train.» + Server anahtarı),
            # anahtar değil; çözülen anahtarların iki evi `sk_train_bolge_536i_guard` K yasasında ölçülür.
            if re.fullmatch(r"sk\.[A-Za-z0-9_.]+", s) and not s.endswith("."):
                anahtar.add(s)
        for m in re.finditer(r'\b(?:bilgi|kimlik)\s*:\s*"([^"]+)"', k):
            bilgi.add(m.group(1))
    # I-P09b d1 Z2: Server'da doğması beklenen anahtar (satır yalnız katalogda varken çizilir). Server `train` kataloğunda
    # yokken iOS'ta da yoksa geçer; Server'da doğunca normal kural (EN+TR ayna) işler. Liste dar ve elle; silinir.
    # I-P08c d1 K-A: ⓘ ikinci katmanın iki anahtarı (Onay 213, Server `train:p08.*`), `SKP08Sunum.katalogda` kapısıyla.
    # I-P09c: süresi dolan tur sözü + satırı (Onay 212 aynası gelene dek bekler).
    # 2026-11-02 · Server e59fa696 aynası hepsini taşıdı → küme boş (kural yerinde: yeni bekleyen anahtar buraya girer).
    t4_bekleyen: set[str] = set()
    katalog_ham = " ".join(oku(sunucu / f"src/content/sk/i18n/{d}/train.json") or "" for d in ("en", "tr"))
    for a in sorted(anahtar):
        if a in t4_bekleyen and a not in en_k and a not in tr_k and f'"{a.rsplit(".", 1)[1]}"' not in katalog_ham:
            continue
        if a not in en_k or a not in tr_k:
            h.append(f"T4 İKİ EV: `{a}` {'EN' if a not in en_k else ''}{' TR' if a not in tr_k else ''} katalogda yok (ayna Server'dan; elle yazılmaz)")
    for b in sorted(bilgi):
        if b not in sayfalar:
            h.append(f"T4 İKİ EV: ⓘ `{b}` `SK/Bilgi/icerik` aynasında yok")
    say["anahtar"], say["bilgi"] = len(anahtar), len(bilgi)

    # T6 · tek ev
    t6 = 0
    for p in sorted(UYG.rglob("*.swift")):
        k = yorumsuz(p.read_text(encoding="utf-8"))
        if "/sk/train" in k:
            t6 += 1
            if p != SERVIS:
                h.append(f"T6 TEK EV: `/sk/train` {p.relative_to(KOK)} içinde — yalnız SKTrainServisi")
    if t6 == 0:
        h.append("T6 VAKUM: `/sk/train` hiçbir yerde yok (servis söküldü mü?)")

    # T3 · ray
    dunya = yorumsuz(oku(DUNYA) or "")
    hedef = ray_hedefleri(dunya)
    if hedef is None:
        h.append("T3 RAY: `rayLessons` bulunamadı")
    else:
        for cip, beklenen in TRAIN_VARISLARI.items():
            if hedef.get(cip) != beklenen:
                h.append(f"T3 RAY: Lessons › {cip} varışı `{hedef.get(cip)}` — sözleşme `{beklenen}`")
        if any("henuzYok" in v for v in hedef.values()):
            h.append("T3 RAY: Lessons rayında `henuzYok` var — Train çipi ölü")

    # R1 · yol
    yol = bosluksuz(yorumsuz(oku(YOL) or ""))
    ray_koku = bosluksuz(yorumsuz(oku(RAY_KOKU) or ""))
    router = bosluksuz(yorumsuz(oku(ROUTER) or ""))
    for v, (yurut, gorunum) in TRAIN_YOLLARI.items():
        if f"case{v}" not in yol:
            h.append(f"R1 YOL: `SKYol.{v}` yok")
        if f"case.{v}:{yurut}" not in yol:
            h.append(f"R1 YOL: `yurut` `.{v}` → `{yurut}` bağı yok")
        if f"case.{v}:return{gorunum}" not in ray_koku:
            h.append(f"R1 YOL: `SKRayKoku.gorunum` `.{v}` → `{gorunum}` yok")
    if "privatestaticlettrainKokleri:Set<SKYol>=[.trainDersler,.trainYollar,.trainUstalik,.trainIlerleme]" not in ray_koku \
            or ".union(trainKokleri)" not in ray_koku:
        h.append("R1 YOL: `SKRayKoku.trainKokleri` dört yolu dünya içinde açmıyor")
    for parca in ROUTER_PARCALARI:
        if parca not in router:
            h.append(f"R1 YOL: MainFlowRouter `{parca}` yok")

    # R2 · kapı
    eslem = re.search(r"staticfunckapi\(_yol:SKYol\)->SKCipKapisi\?\{(.*?)default:", bosluksuz(dunya))
    if not eslem or "case.trainDersler,.trainYollar,.trainUstalik,.trainIlerleme:return.train" not in eslem.group(1):
        h.append("R2 KAPI: `SKCipKapisi.kapi` dört Train yolunu `.train` kapısına bağlamıyor")
    if "if!FeatureGate.trainSurfaceEnabled{k.insert(.train)}" not in bosluksuz(yorumsuz(oku(KAPI_DURUMU) or "")):
        h.append("R2 KAPI: `SKKapiDurumu.olc` Train kapısını `FeatureGate.trainSurfaceEnabled`ten ölçmüyor")
    fg = bosluksuz(yorumsuz(oku(FEATURE_GATE) or ""))
    if 'staticlettrainRemoteFlag="SK_TRAIN_ENABLED"' not in fg \
            or "staticvartrainSurfaceEnabled:Bool{RemoteConfigManager.shared.isEnabled(trainRemoteFlag)}" not in fg:
        h.append("R2 KAPI: FeatureGate `SK_TRAIN_ENABLED` uzak bayrağını okumuyor")
    bayrak = oku(sunucu / S_BAYRAK) or ""
    if "key: 'SK_TRAIN_ENABLED'" not in bayrak:
        h.append("R2 KAPI: Server bayrak defterinde `SK_TRAIN_ENABLED` yok")

    # R3 · kök
    if 'case(.train,"lessons"):SKTrainKoku()' not in bosluksuz(yorumsuz(oku(DUNYA_KOKU) or "")):
        h.append("R3 KÖK: `SKDunyaKoku` `(.train, \"lessons\")` → `SKTrainKoku()` değil")

    # R4 · iskelet mandalı
    kok_iskelet = {p.name for p, k in kodlar.items() if "SKTrainKokIskeleti(" in k and p.name != "SKTrainIskelet.swift"}
    kalip_iskelet = {p.name for p, k in kodlar.items() if p.parent.name == "Kalip" and "SKKalipIskeleti()" in k} - KAPI_ISKELETI.keys()
    for ad in sorted(kok_iskelet - ISKELET_KOKLER.keys()):
        h.append(f"R4 İSKELET: {ad} iskelet çiziyor ama mandalda yok (yeni iskelet kök doğmaz)")
    for ad in sorted(ISKELET_KOKLER.keys() - kok_iskelet):
        h.append(f"R4 İSKELET: {ad} satırı BAYAT — kök doldu ({ISKELET_KOKLER[ad]}), satırı sil")
    for ad in sorted(kalip_iskelet - ISKELET_KALIPLAR.keys()):
        h.append(f"R4 İSKELET: {ad} iskelet kalıp ama mandalda yok")
    for ad in sorted(ISKELET_KALIPLAR.keys() - kalip_iskelet):
        h.append(f"R4 İSKELET: {ad} satırı BAYAT — kalıp doldu ({ISKELET_KALIPLAR[ad]}), satırı sil")
    say["iskelet"] = len(kok_iskelet) + len(kalip_iskelet)

    # T7 · kalıp
    kalip_ts = ts_yorumsuz(oku(sunucu / S_KALIP) or "")
    km = re.search(r"export const TRAIN_KALIPLARI\s*=\s*\[(.*?)\]", kalip_ts, re.S)
    sunucu_kalip = re.findall(r"'([^']+)'", km.group(1)) if km else []
    modeller = yorumsuz(oku(MODELLER) or "")
    em = re.search(r"enum SKTrainKalip\b[^{]*\{(.*?)\n\}", modeller, re.S)
    ios_kalip: list[tuple[str, str]] = []
    if em:
        for v, ham in re.findall(r"case\s+(\w+)(?:\s*=\s*\"([^\"]+)\")?", em.group(1)):
            if v != "bilinmeyen":  # I-P09c: tanınmayan kalıbın düşüşü, Server'ın adı değil (sk_train_hosgoru H1/H3)
                ios_kalip.append((v, ham or v))
    if len(sunucu_kalip) < 7:
        h.append(f"T7 VAKUM: Server `TRAIN_KALIPLARI` {len(sunucu_kalip)} ad okundu")
    elif [r for _, r in ios_kalip] != sunucu_kalip:
        h.append(f"T7 KALIP: iOS {[r for _, r in ios_kalip]} ≠ Server {sunucu_kalip}")
    kayit = bosluksuz(yorumsuz(oku(KALIP_SW) or ""))
    for v, _ in ios_kalip:
        mm = re.search(r"case\." + v + r":(SKKalip\w+)\(baglam:baglam\)", kayit)
        if not mm:
            h.append(f"T7 KALIP: `SKKalipKaydi` `.{v}` vakasını bir tipe bağlamıyor")
            continue
        tip = mm.group(1)
        dosya = TRAIN / "Kalip" / f"{tip}.swift"
        k = bosluksuz(yorumsuz(oku(dosya) or ""))
        if f"struct{tip}:SKKalipGorunumu" not in k or f"staticletkalip:SKTrainKalip=.{v}" not in k:
            h.append(f"T7 KALIP: {dosya.relative_to(KOK)} `{tip}` `.{v}` kalıbını kendi dosyasında söylemiyor")
    say["kalip"] = len(ios_kalip)
    # T7c · I-P15a-0 (P15-PLAN d1 K5): `cagri` ekranı YALNIZ P03'ün; başka `cagri` dersi dürüst iskelet (P03 diff 0).
    cagri_k = bosluksuz(yorumsuz(oku(TRAIN / "Kalip" / "SKKalipCagri.swift") or ""))
    if 'staticfuncoynanirMi(dersId:String)->Bool{dersId=="P03"}' not in cagri_k \
            or "varbody:someView{ifSelf.oynanirMi(dersId:baglam.ders.id){p03Govdesi}else{SKKalipIskeleti()}}" not in cagri_k:
        h.append("T7 KALIP: `SKKalipCagri` P03 dışı `cagri` dersini iskelete düşürmüyor (P15-PLAN K5 · eski ekran olmayan seçimi yollar)")
    if cagri_k.count("SKKalipIskeleti()") != 1:
        h.append(f"T7 KALIP: `SKKalipCagri` iskeleti kapının dışında da çiziyor ({cagri_k.count('SKKalipIskeleti()')} yer; R4 muafiyeti yalnız kapı)")

    # T8 · uçlar
    rt = ts_yorumsuz(oku(sunucu / S_ROUTE) or "")
    s_uclar = {(y.upper(), p) for y, p in re.findall(r"router\.(get|post)\(\s*'([^']+)'", rt)}
    servis = yorumsuz(oku(SERVIS) or "")
    i_uclar = set()
    for f, p in re.findall(r'\b(al|gonder)\(\s*"(/[^"]*)"', servis):
        i_uclar.add(("GET" if f == "al" else "POST", re.sub(r"\\\([^)]*\)", ":id", p)))
    if len(s_uclar) < 10:
        h.append(f"T8 VAKUM: Server `train.route.ts` {len(s_uclar)} uç okundu (10 beklenir)")
    else:
        for u in sorted(s_uclar - i_uclar):
            h.append(f"T8 UÇ: Server `{u[0]} {u[1]}` istemcide yok")
        for u in sorted(i_uclar - s_uclar):
            h.append(f"T8 UÇ: istemci `{u[0]} {u[1]}` Server'da yok")
    if 'privatestaticletkok="/sk/train"' not in bosluksuz(servis):
        h.append("T8 UÇ: servis kökü `/sk/train` değil")
    if '"Idempotency-Key":anahtar' not in bosluksuz(servis):
        h.append("T8 UÇ: tur açılışı `Idempotency-Key` taşımıyor")
    say["uc"] = len(i_uclar & s_uclar)

    # T9 · DTO
    ts_cache: dict[str, str] = {}
    t9 = 0
    ileri_atlanan: list[str] = []
    ileri_sema = {sema for alanlar in ILERI_AYNA.values() for sema in alanlar.values()}
    sema_ts = ts_yorumsuz(oku(sunucu / S_SEMA) or "")
    sefer_s = zod_alanlari(sema_ts, "SeferDtoSemasi") or []
    for (dosya, zod), swift in DTO_ESLEMESI.items():
        ts = ts_cache.setdefault(dosya, ts_yorumsuz(oku(sunucu / dosya) or ""))
        s_alan = zod_alanlari(ts, zod)
        i_alan = swift_alanlari(modeller, swift)
        if s_alan is None and zod in ileri_sema:
            alan = next(a for d in ILERI_AYNA.values() for a, s in d.items() if s == zod)
            if alan not in sefer_s:
                ileri_atlanan.append(zod)
                continue
        if s_alan is None:
            h.append(f"T9 VAKUM: Server `{zod}` okunamadı")
            continue
        for alan, sema in ILERI_AYNA.get(swift, {}).items():
            if i_alan is not None and alan in i_alan and alan not in s_alan and zod_alanlari(sema_ts, sema) is None:
                i_alan = [a for a in i_alan if a != alan]
        if i_alan is None:
            h.append(f"T9 DTO: Swift `{swift}` yok")
            continue
        taban = [a for a in s_alan if a.startswith("@")]
        s_alan = [a for a in s_alan if not a.startswith("@")]
        if taban:
            # `extend` — taban nesnenin alanları Swift'te `kart` içinde.
            if "kart" not in i_alan:
                h.append(f"T9 DTO: `{swift}` `{taban[0][1:]}` tabanını `kart` olarak taşımıyor")
            i_alan = [a for a in i_alan if a != "kart"]
        t9 += 1
        if sorted(s_alan) != sorted(i_alan):
            h.append(f"T9 DTO: `{swift}` ↔ `{zod}` alanları farklı · eksik {sorted(set(s_alan) - set(i_alan))} · fazla {sorted(set(i_alan) - set(s_alan))}")
    # DersDetay (extend) — ayrıca sınanır
    dd = zod_alanlari(ts_cache.get(S_SEMA, ""), "DersDetayDtoSemasi")
    if not dd or "@DersKartiDtoSemasi" not in dd or sorted(a for a in dd if not a.startswith("@")) != ["nasilCalisir", "sabitler", "sonucCumleleri"]:
        h.append(f"T9 DTO: `DersDetayDtoSemasi` beklenen biçimde değil (DersKarti.extend + nasilCalisir + sabitler + sonucCumleleri): {dd}")
    elif sorted(swift_alanlari(modeller, "SKTrainDersDetayDTO") or []) != ["kart", "nasilCalisir", "sabitler", "sonucCumleleri"]:
        h.append("T9 DTO: `SKTrainDersDetayDTO` = kart + nasilCalisir + sabitler + sonucCumleleri değil")
    else:
        t9 += 1
    # 543-T9 · adsız iç nesne `p03Uzaklik` (export değil) ↔ `SKTrainP03IzlemeSatiri.Uzaklik`
    m_uz = re.search(r"const p03Uzaklik\s*=\s*z\s*\.object\(\s*\{", sema_ts)
    if m_uz:
        uz = sorted(re.findall(r"(\w+)\s*:", dengeli(sema_ts, m_uz.end() - 1)[1:-1]))
        if uz != sorted(swift_alanlari(modeller, "SKTrainP03IzlemeSatiri.Uzaklik") or []):
            h.append(f"T9 DTO: `SKTrainP03IzlemeSatiri.Uzaklik` ↔ `p03Uzaklik` alanları farklı · Server {uz}")
        else:
            t9 += 1
    elif "P03IzlemeSatiriSemasi" not in ileri_atlanan:
        h.append("T9 VAKUM: Server `p03Uzaklik` okunamadı")
    # S-P09-1 · adsız iç nesneler: `RejimGorunurDurumSemasi.okumalar[]` ↔ `…Okuma` · `RejimOnizlemeDtoSemasi.kutu` ↔ `…Kutu`
    # · I-P09b d1 (Server 274d8ebe `sayac.serbest`): `RejimGorunurDurumSemasi.sayac` ↔ `…Sayac` (ileri ayna alanı `var`, en az 4).
    # · S-P10-1 · I-P10a-1: `IkiliGorunurDurumSemasi.tahminler[]` ↔ `…Tahmin` · `.sayac` ↔ `…Sayac` · `IkiliOnizlemeDtoSemasi.seri` ↔ `…Seri`.
    for ust, yol, ic, swift in (("RejimGorunurDurumSemasi", r"okumalar\s*:\s*z\s*\.array\(\s*z\s*\.object\(\s*\{", "okumalar[]",
                                 "SKTrainRejimGorunurDurumu.Okuma"),
                                ("RejimOnizlemeDtoSemasi", r"kutu\s*:\s*z\s*\.object\(\s*\{", "kutu", "SKTrainRejimOnizlemeDTO.Kutu"),
                                ("RejimGorunurDurumSemasi", r"sayac\s*:\s*z\s*\.object\(\s*\{", "sayac", "SKTrainRejimGorunurDurumu.Sayac"),
                                ("IkiliGorunurDurumSemasi", r"tahminler\s*:\s*z\s*\.array\(\s*z\s*\.object\(\s*\{", "tahminler[]",
                                 "SKTrainIkiliGorunurDurumu.Tahmin"),
                                ("IkiliGorunurDurumSemasi", r"sayac\s*:\s*z\s*\.object\(\s*\{", "sayac[ikili]", "SKTrainIkiliGorunurDurumu.Sayac"),
                                ("IkiliOnizlemeDtoSemasi", r"seri\s*:\s*z\s*\.object\(\s*\{", "seri", "SKTrainIkiliOnizlemeDTO.Seri")):
        m_ust = re.search(r"export const " + ust + r"\s*=\s*z\s*\.object\(\s*\{", sema_ts)
        m_ic = re.compile(yol).search(sema_ts, m_ust.end()) if m_ust else None
        if not m_ic:
            h.append(f"T9 VAKUM: Server `{ust}.{ic}` iç nesnesi okunamadı")
            continue
        ic_alan = zod_alanlari("const IC = z.object(" + dengeli(sema_ts, m_ic.end() - 1) + ")", "IC") or []
        en_az, var_da = (4, True) if ic == "sayac" else (3, False) if ic == "seri" else (5, False)
        if len(ic_alan) < en_az or sorted(ic_alan) != sorted(swift_alanlari(modeller, swift, var_da) or []):
            h.append(f"T9 DTO: `{swift}` ↔ `{ust}.{ic}` alanları farklı · Server {sorted(ic_alan)}")
        else:
            t9 += 1
    # S-P15-1 · I-P15a-1: adsız iç nesneler `P15IzlemeSemasi.cagriRozeti` ↔ `…CagriRozeti` · `SikismaKarnesiSemasi.akis` /
    # `.secim` / `.void` ↔ `…Akis` / `…Secim` / `…VoidSatiri` (alan sayısı Server'ınki kadar, en az eşiğiyle).
    for ust, yol, ic, swift, en_az in (
            ("P15IzlemeSemasi", r"cagriRozeti\s*:\s*z\s*\.object\(\s*\{", "cagriRozeti", "SKTrainP15Izleme.CagriRozeti", 5),
            ("SikismaKarnesiSemasi", r"akis\s*:\s*z\s*\.object\(\s*\{", "akis[karne]", "SKTrainSikismaKarnesi.Akis", 3),
            ("SikismaKarnesiSemasi", r"secim\s*:\s*z\s*\.object\(\s*\{", "secim[karne]", "SKTrainSikismaKarnesi.Secim", 4),
            ("SikismaKarnesiSemasi", r"void\s*:\s*z\s*\.object\(\s*\{", "void[karne]", "SKTrainSikismaKarnesi.VoidSatiri", 2),
            # S-P16-1 · I-P16a-1: `ItkiOnizlemeDtoSemasi.piyasaYollari` · `ItkiKarnesiSemasi.tembel` / `.secim` / `.void`
            ("ItkiOnizlemeDtoSemasi", r"piyasaYollari\s*:\s*z\s*\.object\(\s*\{", "piyasaYollari", "SKTrainItkiOnizlemeDTO.PiyasaYollari", 6),
            ("ItkiKarnesiSemasi", r"tembel\s*:\s*z\s*\.object\(\s*\{", "tembel[karne]", "SKTrainItkiKarnesi.Tembel", 2),
            ("ItkiKarnesiSemasi", r"secim\s*:\s*z\s*\.object\(\s*\{", "secim[itki]", "SKTrainItkiKarnesi.Secim", 5),
            ("ItkiKarnesiSemasi", r"void\s*:\s*z\s*\.object\(\s*\{", "void[itki]", "SKTrainItkiKarnesi.VoidSatiri", 1),
            # S-P17-1 · I-P17a-1: `KabulRetGorunurDurumSemasi.bolgeler[]` / `.sayac` / bölge `uzaklik` (P04 tipi) ·
            # `KabulRetOnizlemeDtoSemasi.taslak` · `KabulRetTurKarnesiSemasi.void` · `KabulRetKarnesiSemasi.dogru`
            ("KabulRetGorunurDurumSemasi", r"bolgeler\s*:\s*z\s*\.array\(\s*z\s*\.object\(\s*\{", "bolgeler[kabulRet]",
             "SKTrainKabulRetGorunurDurumu.Bolge", 27),
            ("KabulRetGorunurDurumSemasi", r"sayac\s*:\s*z\s*\.object\(\s*\{", "sayac[kabulRet]", "SKTrainKabulRetGorunurDurumu.Sayac", 4),
            ("KabulRetGorunurDurumSemasi", r"uzaklik\s*:\s*z\s*\.object\(\s*\{", "uzaklik[kabulRet]", "SKTrainBolgeGorunurDurumu.Bolge.Uzaklik", 2),
            ("KabulRetOnizlemeDtoSemasi", r"taslak\s*:\s*z\s*\.object\(\s*\{", "taslak[kabulRet]", "SKTrainKabulRetOnizlemeDTO.Taslak", 6),
            ("KabulRetTurKarnesiSemasi", r"void\s*:\s*z\s*\.object\(\s*\{", "void[kabulRet]", "SKTrainKabulRetTurKarnesi.VoidSatiri", 1),
            ("KabulRetKarnesiSemasi", r"dogru\s*:\s*z\s*\.object\(\s*\{", "dogru[kabulRetDers]", "SKTrainKabulRetDersKarnesi.Dogru", 2),
            # S-P18-1 · I-P18a-1: kart `akis` · `P18IzlemeSatiriSemasi.mumlar[]` · `AkisEtkinKartSemasi.deneme` ·
            # `AkisGorunurDurumSemasi.son` · `AkisKarnesiSemasi.tembel` / `.secim` / `.void`
            ("DersKartiDtoSemasi", r"\bakis\s*:\s*z\s*\.object\(\s*\{", "akis[kart]", "SKTrainAkisKartDTO", 3),
            ("P18IzlemeSatiriSemasi", r"\bmumlar\s*:\s*z\s*\.array\(\s*z\s*\.object\(\s*\{", "mumlar[]", "SKTrainP18IzlemeSatiri.Mum", 5),
            ("AkisEtkinKartSemasi", r"\bdeneme\s*:\s*z\s*\.object\(\s*\{", "deneme", "SKTrainAkisEtkinKart.Deneme", 2),
            ("AkisGorunurDurumSemasi", r"\bson\s*:\s*z\s*\.object\(\s*\{", "son[akis]", "SKTrainAkisGorunurDurumu.Son", 5),
            ("akisKarneCekirdegi", r"\btembel\s*:\s*z\s*\.object\(\s*\{", "tembel[akis]", "SKTrainAkisKarnesi.Tembel", 2),
            ("akisKarneCekirdegi", r"\bsecim\s*:\s*z\s*\.object\(\s*\{", "secim[akis]", "SKTrainAkisKarnesi.Secim", 4),
            ("akisKarneCekirdegi", r"\bvoid\s*:\s*z\s*\.object\(\s*\{", "void[akis]", "SKTrainAkisKarnesi.VoidSatiri", 3)):
        # S-P18-2 (e55c7669): ortak çekirdek düz nesne sabiti de üst olabilir (`const akisKarneCekirdegi = { … }`).
        m_ust = re.search(r"(?:export )?const " + ust + r"\s*=\s*(?:z\s*\.object\(\s*)?\{", sema_ts)
        m_ic = re.compile(yol).search(sema_ts, m_ust.end()) if m_ust else None
        if not m_ic:
            h.append(f"T9 VAKUM: Server `{ust}.{ic}` iç nesnesi okunamadı")
            continue
        ic_alan = zod_alanlari("const IC = z.object(" + dengeli(sema_ts, m_ic.end() - 1) + ")", "IC") or []
        if len(ic_alan) < en_az or sorted(ic_alan) != sorted(swift_alanlari(modeller, swift) or []):
            h.append(f"T9 DTO: `{swift}` ↔ `{ust}.{ic}` alanları farklı · Server {sorted(ic_alan)}")
        else:
            t9 += 1
    say["dto"] = t9
    say["t9_ileri"] = len(ileri_atlanan)
    if t9 < 10:
        h.append(f"T9 VAKUM: yalnız {t9} DTO ölçüldü")

    # T11 · sinyal kartı «Size/Büyüklük» etiketi büyük harf (Blok 525)
    sinyal = TRAIN / "Kalip" / "SKKalipSinyal.swift"
    sk = kodlar.get(sinyal, "")
    cagri = len(re.findall(r'AppLocale\.t\("sk\.terminal\.k\.size"', sk))
    buyuk = len(re.findall(r'AppLocale\.t\("sk\.terminal\.k\.size", value: "Size"\)\.buyukHarf\(\.dil\)', sk))
    if cagri != 2 or buyuk != 2:
        h.append(f"T11 SİNYAL ETİKETİ: SKKalipSinyal `sk.terminal.k.size` çağrısı {cagri} (beklenen 2), `.buyukHarf(.dil)` ile biten {buyuk} — kartın etiket satırları büyük harf")
    kotasyon = next(iter(sorted(UYG.rglob("SKKotasyonSatiri*.swift"))), None)
    ks = kotasyon.read_text(encoding="utf-8") if kotasyon else ""
    for m in re.finditer(r"struct SKKotasyonSatiri\b", ks):
        govde = dengeli(ks, ks.index("{", m.start()))
        if re.search(r"buyukHarf|uppercased|textCase|appBuyukHarf", yorumsuz(govde)):
            h.append("T11 SİNYAL ETİKETİ: ortak `SKKotasyonSatiri` büyük harfe çeviriyor — karar yalnız sinyal kartının iki çağrı yeri")
    for ev, beklenen in ((EN, "Size"), (TR, "Büyüklük")):
        d = re.search(r'^"sk\.terminal\.k\.size" = "([^"]*)";', oku(ev) or "", re.M)
        if not d or d.group(1) != beklenen:
            h.append(f"T11 SİNYAL ETİKETİ: {ev.parent.name} `sk.terminal.k.size` = {d.group(1) if d else None!r} (beklenen {beklenen!r}; bayt değişmez)")
    say["etiket"] = buyuk

    # T12 · görüldü + oturum (Blok 527)
    t12 = 0
    oyn = kodlar.get(TRAIN / "SKDersOynatici.swift", "")
    tps = kodlar.get(TRAIN / "Kalip" / "SKKalipTpSlTur.swift", "")
    for ad, kosul in (
        ("ritim `gorunur && onde` kapısı", re.search(r"\.task\(id: RitimAnahtari\([^)]*etkin: gorunur && onde\)\)\s*\{\s*guard gorunur && onde else \{ return \}", oyn)),
        ("görünürlük onAppear/onDisappear", re.search(r"\.onAppear \{ gorunur = true \}", oyn) and re.search(r"\.onDisappear \{ gorunur = false \}", oyn)),
        ("ön plan bildirimi", "willResignActiveNotification" in oyn and "didBecomeActiveNotification" in oyn),
        ("scenePhase yok", "scenePhase" not in oyn),
        ("AuthStateDidChange", ".AuthStateDidChange" in oyn),
        ("yükleme uid'ye bağlı", ".task(id: uid) { await durum.yukle() }" in oyn),
        ("tp-sl tek isteği önizleme", tps != "" and set(re.findall(r"SKTrainServisi\.\w+(?:\.\w+)?", tps))
            <= {"SKTrainServisi.ortak.onizleme", "SKTrainServisi.ortak.p11Onizleme", "SKTrainServisi.ortak.p12Onizleme",
                "SKTrainServisi.istenebilir"}),
        ("P01 gövdesi tpAtr/slAtr", '"tpAtr": .sayi(' in tps and '"slAtr": .sayi(' in tps and not re.search(r'"atr"\s*:', tps)),
        ("sefer değişince seçim düşer", re.search(r"\.onChange\(of: baglam\.sefer\.id\)\s*\{[^}]*tpSira = nil[^}]*slSira = nil", tps)),
    ):
        if not kosul:
            h.append(f"T12 GÖRÜLDÜ/OTURUM: {ad} yok")
        else:
            t12 += 1
    say["t12"] = t12

    # T13 · ön plan: scenePhase yerine bildirim (Blok 527)
    t13 = 0
    for p, k in kodlar.items():
        if "scenePhase" in k:
            h.append(f"T13 ÖN PLAN: {p.relative_to(KOK)} `scenePhase` okuyor — bu uygulamada hep `.background`")
    sny = kodlar.get(TRAIN / "Kalip" / "SKKalipSinyal.swift", "")
    gorunurluk = lambda k: bool(re.search(r"\.onAppear \{ gorunur = true \}", k) and re.search(r"\.onDisappear \{ gorunur = false \}", k))
    kosullar = [
        ("SKKalipSinyal görev kimliği `gorunur && onde`", ".task(id: gorunur && onde) { await dongu() }" in sny),
        ("SKKalipSinyal döngüsü `gorunur && onde`", re.search(r"while !Task\.isCancelled, gorunur && onde \{", sny)),
        ("SKKalipSinyal görünürlük", gorunurluk(sny)),
        ("SKKalipSinyal ön plan bildirimi", re.search(r"willResignActiveNotification\)\)\s*\{\s*_ in\s*onde = false", sny)
            and re.search(r"didBecomeActiveNotification\)\)\s*\{\s*_ in\s*onde = true", sny)),
    ]
    for ad in ("SKYollar.swift", "SKTrainIlerleme.swift"):
        k = kodlar.get(TRAIN / ad, "")
        kosullar.append((f"{ad} görünürlük", gorunurluk(k)))
        kosullar.append((f"{ad} öne gelişte yalnız görünürken", re.search(
            r"didBecomeActiveNotification\)\)\s*\{\s*_ in\s*if gorunur \{ Task \{ await veri\.yukle\(\) \} \}", k)))
    for ad, kosul in kosullar:
        if not kosul:
            h.append(f"T13 ÖN PLAN: {ad} yok")
        else:
            t13 += 1
    say["t13"] = t13

    # T14 · TP/SL çizgileri + P01 önizleme kapısı (Blok 527 ← Server 528)
    t14 = 0
    def govde(k: str, bas: str) -> str:
        i = k.find(bas)
        return dengeli(k, k.index("{", i)) if i >= 0 else ""
    dongu = govde(tps, "private func onizlemeDongusu(")
    servis_k = kodlar.get(SERVIS, "")
    etkin = govde(tps, "private var onizlemeEtkin: Bool")
    kat_tusu = govde(tps, "private func katTusu(")
    # Blok 535-a: çizgiler saf rol tablosundan (`SKTrainRolSunum.tpSlCizgileri` adlı argümanları · `seviyeCizgisi(.x, f)`) —
    # fiyat yine çıplak DTO adı/yolu (işlem yok).
    cizgi_fiyat = re.findall(r"SKFiyatCizgisi\(id:[^\n]*?fiyat:\s*([^,]+),", tps) \
        + re.findall(r"seviyeCizgisi\(\.\w+,\s*([^)]+)\)", tps) \
        + [a for a in re.findall(r"\b(?:giris|tp|sl|birak|isaret|baslangic):\s*([^,)\n]+)", " ".join(re.findall(r"tpSlCizgileri\([^)]*\)", tps)))
           if a.strip() != "nil"]
    for ad, kosul in (
        ("önizleme tek çağrı", tps.count(".onizleme(seferId:") == 1 and "SKTrainServisi.ortak.onizleme(seferId:" in govde(tps, "private func onizlemeYukle(")),
        ("onizlemeYukle yalnız döngüden", len(re.findall(r"\bonizlemeYukle\(", tps)) == 2 and "onizlemeYukle(" in dongu),
        ("döngü kapısı", "while !Task.isCancelled, onizlemeEtkin {" in dongu),
        ("görev kimliği kapılı", ".task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin)) { await onizlemeDongusu() }" in tps),
        ("kapı: tur yok + görünür + önde", "surenTur == nil" in etkin and "return gorunur && onde" in etkin),
        ("görünürlük + ön plan bildirimi", bool(re.search(r"\.onAppear \{ gorunur = true \}", tps) and re.search(r"\.onDisappear \{ gorunur = false \}", tps)
            and re.search(r"willResignActiveNotification\)\)\s*\{\s*_ in\s*onde = false", tps)
            and re.search(r"didBecomeActiveNotification\)\)\s*\{\s*_ in\s*onde = true", tps))),
        ("−/+ istek atmaz", kat_tusu != "" and not re.search(r"\bTask\b|\bawait\b|onizleme|SKTrainServisi", kat_tusu)),
        ("çizgi fiyatı çıplak DTO adı", len(cizgi_fiyat) >= 8 and all(re.fullmatch(r"[A-Za-z_]\w*(\??\.[A-Za-z_]\w*)*", f.strip()) for f in cizgi_fiyat)),
        ("plan kat eşitliğiyle", "Self.ayniKat(o.tpAtr," in tps and "Self.ayniKat(o.slAtr," in tps),
        ("429 → tek satır, sıradaki tik", "case .sinirli: deneme = 0" in dongu
            and "case .sinirli: return .sinirli" in govde(tps, "private func onizlemeYukle(")
            and "case (429, _): return .sinirli" in servis_k),
        # I-P12a: P12 kip koşulunun yasak ad listesi (`p12YasakAdlar`, d1 E4) `FLAG_MS`i yalnız YOKLUĞU için anar — sayım dışı.
        ("geri sayım sunucudan", "flagT" not in tps and re.sub(r"static let p12YasakAdlar = \[[^\]]*\]", "", tps).count("FLAG_MS") == 1 and ".pencereBitisMs)" in tps and ".bitisMs)" in tps),
    ):
        if not kosul:
            h.append(f"T14 TP/SL ÇİZGİ: {ad} yok")
        else:
            t14 += 1
    say["t14"] = t14

    # T15 · P03 çağrı (Blok 530)
    t15 = 0
    cag = kodlar.get(TRAIN / "Kalip" / "SKKalipCagri.swift", "")
    kalip_sw = kodlar.get(KALIP_SW, "")
    serit = kodlar.get(TRAIN / "SKTurDurumu.swift", "")
    cag_cizgi = re.findall(r"SKFiyatCizgisi\(id:[^\n]*?fiyat:\s*([^,]+),", cag) + re.findall(r"seviyeCizgisi\(\.\w+,\s*([^)]+)\)", cag)
    cag_secim = set(re.findall(r'private static let (?:gir|bekle|gec|yok) = "([A-Z]+)"', cag))
    sunucu_secim = set(re.findall(r"'([A-Z]+)'", (re.search(r"CAGRI_SECIMLERI = \[([^\]]*)\]", oku(sunucu / "src/features/sk-train/kalip/cagri.ts") or "") or re.match("", "")).group(1) or ""))
    for ad, kosul in (
        ("servis çağrısı yok", cag != "" and "SKTrainServisi" not in cag),
        ("tur açmaz", "baglam.turAc" not in cag),
        ("tek eylem kararVer + secim gövdesi", cag.count("baglam.kararVer(") == 1 and 'baglam.kararVer(t.id, ["secim": .metin(secim)])' in cag),
        ("seçimler Server CAGRI_SECIMLERI + YOK", len(sunucu_secim) == 3 and cag_secim == sunucu_secim | {"YOK"}),
        # Brif 549: `CALL_S` YALNIZ geri sayım çubuğunun ölçeği (pilot `sec/CALL_S`); kalan yine `sonKararMs`ten.
        ("geri sayım sonKararMs", 'g["sonKararMs"]?.sayi' in cag and "Self.an(gorunur(t).sonKararMs)" in cag
            and "CALL_S" not in cag.replace('cagriSn: baglam.ders.sabitler["CALL_S"]?.deger.sayi', "", 1)),
        # #432 karar A: saat kıyası yalnız tek kapıda (`pencereKapandi`); kapı dışında kıyas = ikinci, sapabilen kural.
        ("tuş kapısı tek yerde, sayaçtan (432)", cag != "" and "        return simdi >= bitis\n" in cag
            and not re.search(r"(\bsimdi|\bbitis|Date\(\)|\$0)\s*(<=|>=|<|>)|(<=|>=|<|>)\s*(\$0|simdi|bitis|SKTrainZaman|Date\(\))", cag.replace("        return simdi >= bitis\n", "", 1))
            # X347b: kalan iki YAPRAKTA okunur (sayaç metni + süre çubuğu); üçüncüsü yalnız uyanış süresi (`pencereyiBekle`).
            and cag.count("timeIntervalSince(") == 3 and cag.count("SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in") == 2
            and "timeIntervalSinceNow" not in cag and "let acik" not in cag
            and set(re.findall(r"SKAksiyonTusu\([^{]*?acik: ([^,)]*?)(?:, basisHaptigi: false)?\)\s*\{", cag, re.S)) == {"!mesgul"} and len(re.findall(r"SKAksiyonTusu\(", cag)) == 3),
        ("pencere kapandı = 409 ∨ sayaç ≤ 0 (432)", cag.count("SKTrainHatasi.pencereKapali.metin") == 1
            and re.search(r"let pencereKapali = kapananTur == t\.id \|\| sayaciBitenTur == t\.id\s*\|\| Self\.pencereKapandi\(bitis: bitis, simdi: SKTrainZaman\.simdi\(Date\(\)\)\)\n", cag)
            and re.search(r"if pencereKapali \{\s*SKYuzeyDurumu\(metin: SKTrainHatasi\.pencereKapali\.metin", cag)
            and cag.count("kapananTur = t.id") == 1 and "if kararHatasi == .pencereKapali { kapananTur = t.id }" in cag
            and "if let h = kararHatasi, h != .pencereKapali {" in cag),
        # Blok 535-a rol 5: okuma sebebinin tek satırı şeritte ve dokunulur (oynatıcı `yenidenSor`); kart «izleniyor» demez.
        ("okuma hatasında izleniyor denmez + dokun yeniden sor", re.search(r"if baglam\.okumaHatasi == nil \{\s*Text\(AppLocale\.t\(\"sk\.train\.p03\.izliyor\"", cag)
            and "yenidenSor: durum.okumaHatasi != nil ? { ritim += 1 } : nil" in oyn
            and "okumaHatasi: d.okumaHatasi" in oyn and "yenidenSor: { ritim += 1 }" in oyn
            and re.search(r"okumaHatasi = nil\s*return true", oyn) and re.search(r"hataYaz\(h, \.okuma\)\s*okumaHatasi = h\s*return false", oyn)),
        ("yön yoksa SHORT varsayılmaz", 'guard let y = t.karar["yon"]?.sayi, y != 0 else { return nil }' in cag
            and "?? 0) > 0" not in cag and re.search(r"if let long = yon\(t\) \{\s*SKRozet", cag)),
        ("puanlama + karşı olgu DTO'dan", 'g["puanlanan"]?.sayi' in cag and 'g["puanMumu"]?.sayi' in cag and '["karsiOlgu"]?.nesneDegeri?.p1x("netP1x")' in cag),
        ("çizgi fiyatı çıplak ad", len(cag_cizgi) >= 3 and all(re.fullmatch(r"[A-Za-z_]\w*", f.strip()) for f in cag_cizgi)),
        ("sefer değişince yerel durum düşer", re.search(r"\.onChange\(of: baglam\.sefer\.id\)\s*\{[^}]*kararHatasi = nil", cag)),
        ("sunucuAcar ders kartından (532)", re.search(r"static func sunucuAcar\(_ kart: SKTrainDersKartiDTO\) -> Bool \{\s*kart\.sunucuAcar\s*\}", kalip_sw)
            and "kalip == .cagri" not in kalip_sw),
        ("oynatıcı 15 sn bekleyen ritim", re.search(r"\} else if let kart = durum\.ders\?\.kart, SKKalipKaydi\.sunucuAcar\(kart\) \{[^}]*bekle = 15", oyn)),
        ("şerit P03 sayacı turYeri'nden (532)", re.search(r"guard kalip == \.cagri else \{ return nil \}", serit)
            and 'SKTrainTurYeri($0.gorunurDurum?["turYeri"])' in serit
            and re.search(r"if let cagri = cagriYeri \{\s*n = cagri\.map \{ \"\\\(\$0\.yer\)\" \} \?\? \"—\"\s*\} else \{", serit)
            and "SKTurDurumu(sefer: sefer, kalip: ders.kart.kalip, tur:" in oyn),
        ("tur yeri tamsayı ≥ 1, yoksa nil", re.search(r"t >= 1, y >= 1, t == t\.rounded\(\), y == y\.rounded\(\) else \{ return nil \}", modeller)),
    ):
        if not kosul:
            h.append(f"T15 P03 ÇAĞRI: {ad} yok")
        else:
            t15 += 1
    say["t15"] = t15

    # T16 · P04 bölge (Blok 531 ← Server 532)
    t16 = 0
    bol = kodlar.get(TRAIN / "Kalip" / "SKKalipBolge.swift", "")
    karne_k = kodlar.get(TRAIN / "SKKarne.swift", "")
    grafik_k = yorumsuz(oku(UYG / "NewComponents/Crypto/TradingChart.swift") or "")
    bolge_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip/bolge.ts") or "")
    sema_ts = ts_yorumsuz(oku(sunucu / S_SEMA) or "")
    def ts_dizi(ts: str, ad: str) -> list[str]:
        m = re.search(r"export const " + ad + r"\s*=\s*\[([^\]]*)\]", ts)
        return re.findall(r"'(\w+)'", m.group(1)) if m else []
    def sw_enum(ad: str) -> list[str]:
        m = re.search(r"enum " + ad + r"\b[^{]*\{(.*?)\n\}", modeller, re.S)
        # I-P09c: `.bilinmeyen` tanınmayan değerin düşüşüdür, Server'ın adı değil (sk_train_hosgoru H1).
        return re.findall(r"\bcase\s+([\w, ]+)", m.group(1)) and [c.strip() for x in re.findall(r"\bcase\s+([\w, ]+)", m.group(1)) for c in x.split(",") if c.strip() != "bilinmeyen"] if m else []
    # I-P09a-1 · P09 sayımları Server listeleriyle birebir (sıra dahil; ret = kilit nedenleri − OFFLINE)
    p09_kilit = ts_dizi(sema_ts, "REJIM_KILIT_NEDENLERI")
    for sw, srv in (("SKTrainRejimKarari", ts_dizi(sema_ts, "REJIM_KARARLARI")), ("SKTrainRejimDurumu", ts_dizi(sema_ts, "REJIM_DURUMLARI")),
                    ("SKTrainRejimKilitNedeni", p09_kilit), ("SKTrainRejimReddi", [x for x in p09_kilit if x != "OFFLINE"]),
                    ("SKTrainKutuDegistiNedeni", ts_dizi(sema_ts, "KUTU_DEGISTI_NEDENLERI")),
                    # I-P10a-1 · P10 sayımları (sıra dahil; ret listesi Server'da ayrı: kapı sırası 2–5 ve 7)
                    ("SKTrainIkiliBolgesi", ts_dizi(sema_ts, "IKILI_BOLGELERI")), ("SKTrainIkiliDurumu", ts_dizi(sema_ts, "IKILI_DURUMLARI")),
                    ("SKTrainIkiliEksikSeri", ts_dizi(sema_ts, "IKILI_EKSIK_SERI")),
                    ("SKTrainIkiliKilitNedeni", ts_dizi(sema_ts, "IKILI_KILIT_NEDENLERI")),
                    ("SKTrainIkiliReddi", ts_dizi(sema_ts, "IKILI_RED_NEDENLERI")),
                    # I-P17a-1 · P17 sayımları (sıra dahil; ret = P04 `BOLGE_RET_NEDENLERI` yayılımı + kendi ekleri)
                    ("SKTrainKabulRetOkumasi", ts_dizi(sema_ts, "KABUL_RET_OKUMALARI")),
                    ("SKTrainKabulRetKilitNedeni", ts_dizi(sema_ts, "KABUL_RET_KILIT_NEDENLERI")),
                    ("SKTrainKabulRetReddi", ts_dizi(sema_ts, "BOLGE_RET_NEDENLERI") + ts_dizi(sema_ts, "KABUL_RET_RET_NEDENLERI")
                     if re.search(r"export const KABUL_RET_RET_NEDENLERI\s*=\s*\[\s*\.\.\.BOLGE_RET_NEDENLERI\s*,", sema_ts)
                     else ts_dizi(sema_ts, "KABUL_RET_RET_NEDENLERI"))):
        if len(srv) < 2 or sw_enum(sw) != srv:
            h.append(f"T9 DTO: `{sw}` {sw_enum(sw)} ≠ Server {srv}")
        else:
            say["dto"] = say.get("dto", 0) + 1
    gm = re.search(r"export const BolgeGorunurDurumSemasi[\s\S]*?bolgeler:\s*z\.array\(\s*z\s*\.object\(", sema_ts)
    ic_alan = zod_alanlari("export const X = z.object(" + dengeli(sema_ts, sema_ts.index("{", gm.end() - 1)) + ")", "X") if gm else None
    cm = re.search(r"export const BolgeCizimSemasi\s*=\s*z\.object\(\{([^}]*)\}", bolge_ts)
    cizim_alan = re.findall(r"(\w+):", cm.group(1)) if cm else []
    bol_cizgi = re.findall(r"SKFiyatCizgisi\(id:[^\n]*?fiyat:\s*([^,]+),", bol)
    yan_m = re.search(r"side:\s*z\.enum\(\[([^\]]*)\]\)", dengeli(sema_ts, sema_ts.index("{", gm.end() - 1)) if gm else "")
    sunucu_yan = re.findall(r"'(\w+)'", yan_m.group(1)) if yan_m else []
    for ad, kosul in (
        ("servis çağrısı yok", bol != "" and "SKTrainServisi" not in bol and "baglam.kararVer" not in bol),
        ("tek eylem turAc + cizim gövdesi", bol.count("baglam.turAc(") == 1
            and 'baglam.turAc(["cizim": .nesne(["a": .sayi(a), "b": .sayi(b), "dokunus": .mantik(dokunus)])])' in bol
            and cizim_alan == ["a", "b", "dokunus"]),
        ("fiyat yalnız grafik ölçeğinden", bol.count("cevirici.fiyat(") == 2
            # Blok 544 (R3 · KARAR 142): P04 grafiği Train sarmalayıcısında (5m mum); çevirici aynı örnek.
            # Brif 545: aynı çağrı + bant katmanı + değme noktaları (çevirici yine aynı örnek).
            and re.search(r"SKTrainGrafigi\(sembol: s, aralik: SKTrainGrafikSunum\.aralik\(baglam\.ders\.sabitler\), cizgiler: cizgiler,\s*"
                          r"bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari\)", bol)
            and "seri.coordinateToPrice(coordinate:" in grafik_k and "cevirici?.coordinator = context.coordinator" in grafik_k),
        ("bölgeler gorunurDurum'dan", "SKTrainBolgeGorunurDurumu($0.gorunurDurum)" in bol and "durumVerisi" not in bol),
        ("bölge alanları Server'la birebir", ic_alan is not None and len(ic_alan) >= 10
            and swift_alanlari(modeller, "SKTrainBolgeGorunurDurumu.Bolge") == ic_alan),
        ("durum · taraf · ret Server'la birebir", len(ts_dizi(sema_ts, "BOLGE_DURUMLARI")) == 7
            and sw_enum("SKTrainBolgeDurumu") == ts_dizi(sema_ts, "BOLGE_DURUMLARI")
            and len(sunucu_yan) == 2 and sw_enum("SKTrainBolgeTarafi") == sunucu_yan
            and len(ts_dizi(sema_ts, "BOLGE_RET_NEDENLERI")) == 4 and sw_enum("SKTrainBolgeReddi") == ts_dizi(sema_ts, "BOLGE_RET_NEDENLERI")),
        ("geri sayım bitisMs (EXPIRE yok)", "kalanSure(Self.an(z.bitisMs))" in bol and "EXPIRE" not in bol and not re.search(r"lockT\s*[-+]", bol)
            and 'bitisMs = h["bitisMs"].sayi' in modeller),
        ("puanlama closes / K sabiti", 'let n = z.closes, let k = baglam.ders.sabitler["K"]?.deger.sayi' in bol),
        ("ret details.neden → p04.ret", 'ayrinti(mesaj, "neden").flatMap(SKTrainBolgeReddi.init(rawValue:))' in servis_k
            and all(f'case .bolgeReddi(.{n}, _): return ("sk.train.p04.ret.{n}"' in servis_k for n in ts_dizi(sema_ts, "BOLGE_RET_NEDENLERI"))
            and 'return .bolgeReddi(neden: .FIYATA_YAKIN, esik: ders.sabitler["MINGAP"]?.deger.sayi)' in servis_k
            and "SKTrainHatasi.sinifla(error).dersle(ders)" in oyn),
        ("400 rengi her yerde kararReddi", all("== .gecersizKarar ?" not in k for k in kodlar.values()) and "if h.kararReddi {" in oyn),
        ("okuma hatasında sebep + yeniden sor", "if baglam.okumaHatasi == nil, acikBolgeler" in bol),
        ("sefer değişince yerel durum düşer", re.search(r"\.onChange\(of: baglam\.sefer\.id\)\s*\{[^}]*cizimHatasi = nil[^}]*gonderilen = nil", bol)),
        ("çizim kaydırmaya yenilmez", re.search(r"\.highPriorityGesture\(\s*DragGesture\(minimumDistance: 0\)", bol)
            and not re.search(r"\.gesture\(", bol)),
        ("taslak iptalde düşer", "@GestureState private var taslak: Taslak?" in bol and ".updating($taslak)" in bol
            and not re.search(r"\btaslak\s*=(?!=)", bol) and "@State private var gonderilen: Taslak?" in bol
            and "if let t = taslak ?? gonderilen {" in bol
            and re.search(r"defer \{\s*mesgul = false\s*gonderilen = nil\s*\}", bol)),
        ("kapanan tur karnesi sonuc.bolgeler", re.search(r"if tur\.kalip == \.bolge \{\s*SKBolgeKarnesi\(tur: tur\)\s*\}", karne_k)
            and 'tur.sonuc?["bolgeler"]?.dizi' in bol),
        ("çizgi fiyatı çıplak ad", len(bol_cizgi) >= 2 and all(re.fullmatch(r"[A-Za-z_]\w*", f.strip()) for f in bol_cizgi)),
    ):
        if not kosul:
            h.append(f"T16 P04 BÖLGE: {ad} yok")
        else:
            t16 += 1
    say["t16"] = t16

    # T17 · canlı satırlar (Blok 534-d ← Server 533)
    t17 = 0
    canli_k = kodlar.get(TRAIN / "Kalip" / "SKTrainCanliSatirlari.swift", "")
    tpsl_k = kodlar.get(TRAIN / "Kalip" / "SKKalipTpSlTur.swift", "")
    sinyal_k = kodlar.get(TRAIN / "Kalip" / "SKKalipSinyal.swift", "")
    def aritmetik(k: str) -> list[str]:
        d = dizesiz(k)
        ikili = [m.group(0) for m in re.finditer(r'([\w)\]"])\s*([-+*/%])=?(?!>)\s*([\w("\[.])', d)
                 if not (m.group(2) == "+" and '"' in (m.group(1), m.group(3)))]
        # Blok 534-d1 (iniş denetimi §5 karşı örnek 1/2/7): tekli eksi (`{ -$0 }` işaret çevirir) ve
        # operatörsüz sayı dönüşümü (`abs` · `rounded` · `magnitude` · `floor/ceil/round(` · `min/max(`).
        tekli = re.findall(r'(?:[({,:=?]|\breturn)\s*-\s*[A-Za-z_$(]', d)
        donusum = re.findall(r'\babs\b|\.rounded\b|\.magnitude\b|\b(?:floor|ceil|round|min|max|fabs|trunc)\(', d)
        return ikili + tekli + donusum
    bi = bol.find("private func canliSatirlari")
    bol_canli = dengeli(bol, bol.index("{", bi)) if bi >= 0 else ""
    cagrilar = [dengeli(k, m.end() - 1, "(", ")") for k in (tpsl_k, sinyal_k)
                for m in re.finditer(r"SKTrain(?:PlanSatirlari|CanliSonucSatirlari|GirisGecikmesiSatirlari)\(", k)]
    def yapi(ad: str) -> str:
        i = canli_k.find("struct " + ad)
        return dengeli(canli_k, canli_k.index("{", i)) if i >= 0 else ""
    offline = r"\}\s*else\s*\{\s*SKTrainCanliYok\(\)\s*\}"
    canli_anahtar = ("p05.gecikme", "p05.stopIsarette", "p05.stopSimdi", "p05.riskSimdi", "etiket.canliSonuc", "p01.rr",
                     "p01.rrNet", "p04.tutmaEsigi", "p04.kirilmaKapanisi", "p04.uzaklik", "p04.degdi", "p04.uzaklasma")
    tum_kod = "\n".join(kodlar.values())
    for ad, kosul in (
        ("canlı satırlarda aritmetik 0", canli_k != "" and bol_canli != "" and len(cagrilar) >= 5
            and not aritmetik(canli_k) and not aritmetik(bol_canli) and not any(aritmetik(a) for a in cagrilar)),
        ("OFFLINE tek satırı canliYok", 'dilAnahtari: "sk.terminal.grafik.canliYok"' in yapi("SKTrainCanliYok")),
        ("her canlı yüzeyde OFFLINE dalı", re.search(offline, yapi("SKTrainCanliSonucSatirlari"))
            and re.search(offline, yapi("SKTrainGirisGecikmesiSatirlari"))
            and re.search(r"else if gorunur\?\.canli == nil \{\s*SKTrainCanliYok\(\)\s*\}", bol_canli)),
        ("çağrı yerinde OFFLINE dalı açık", "if g.canli == nil || g.canli?.acik != nil {" in tpsl_k
            and "g.canli == nil || g.canli?.simdiGirersen != nil {" in tpsl_k
            and "SKTrainCanliSonucSatirlari(acik: g?.canli?.acik)" in sinyal_k),
        ("12 canlı etiket çağrılıyor", all(f'AppLocale.t("sk.train.{a}"' in tum_kod for a in canli_anahtar)),
        ("uzaklaşma eşiği ders sabiti AWAY", 'if let away = baglam.ders.sabitler["AWAY"]?.deger.sayi {' in bol_canli
            and "SKSayi.sayi(away, hane: 2, dil: dil)" in bol_canli),
    ):
        if not kosul:
            h.append(f"T17 CANLI SATIR: {ad} yok")
        else:
            t17 += 1
    say["t17"] = t17

    # T18 · karne bölümü (Blok 534-e ← Server p01Karne · p05Karne · cagriKarnesi)
    t18 = 0
    karne_k = kodlar.get(TRAIN / "SKKalipKarnesi.swift", "")
    karne_ana = kodlar.get(TRAIN / "SKKarne.swift", "")
    defter_k = kodlar.get(TRAIN / "SKDefter.swift", "")
    # Blok 534-d6 S: defter satırları saf katmanda (`SKDefterSunum.swift`), işlev başına kesilir.
    sunum_k = kodlar.get(TRAIN / "SKDefterSunum.swift", "")
    def islev_of(k: str, ad: str) -> str:
        i = k.find("static func " + ad + "(")
        return dengeli(k, k.index("{", i)) if i >= 0 else ""
    p01_defter = islev_of(sunum_k, "p01Satirlari")
    tpsl_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip/tp-sl-tur.ts") or "")
    cagri_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip/cagri.ts") or "")
    def ts_islev(ts: str, ad: str) -> str:
        i = ts.find("export function " + ad + "(")
        return dengeli(ts, ts.index("{", ts.index(")", i))) if i >= 0 else ""
    def karne_yapi(ad: str) -> str:
        i = karne_k.find("struct " + ad)
        return dengeli(karne_k, karne_k.index("{", i)) if i >= 0 else ""
    def alanlar(k: str) -> set[str]:
        return set(re.findall(r'\.(?:n|nesne)\("(\w+)"\)', k)) | set(re.findall(r's\[\$0\.id\]\?\.nesneDegeri\?\.n\("(\w+)"\)', k))
    def sunucuda(ad: set[str], ts: str) -> bool:
        return ts != "" and bool(ad) and all(re.search(r"\b" + a + r"\b", ts) for a in ad)
    karne_anahtar = ("p01.defter", "p01.kazanilanTur", "etiket.basaBasOrt", "p01.basaBasAtr", "p01.girisAtrOrt", "p01.tpOrt",
                     "p01.slOrt", "p01.rrOrt", "p05.sayilar", "p05.giris", "p05.isaretOtesiOrt", "p05.gecikmeOrt", "p05.stopOrt",
                     "p05.yakin", "p05.kovalama", "p05.yesil", "p05.netROrt", "p05.stopAtrOrt", "p03.defter", "p03.tablo.secim",
                     "p03.tablo.tuttu", "p03.tablo.geriDondu", "p03.tablo.net", "p03.secilmedi", "p03.brutNet", "p03.bekleEngel",
                     "p03.bekleEngelGeri", "p03.gecenGirseydin", "p03.almadiginDefter", "etiket.brutKisa", "etiket.netKisa")
    p01_sonuc = re.search(r"ders: 'P01', res: [^}]*", tpsl_ts)
    boyut = [satir for yol, kod in kodlar.items() if str(yol).startswith(str(TRAIN))
             for satir in yorumsuz(kod).splitlines() if '"sk.terminal.k.size"' in satir]
    for ad, kosul in (
        ("karne bölümünde aritmetik 0", karne_k != "" and p01_defter != "" and not aritmetik(karne_k) and not aritmetik(p01_defter)),
        ("SKKarne sunucu karnesiyle çağırır", "let k = gecerliKarne {" in karne_ana and "SKKalipKarnesi(dersId: id, karne: k" in karne_ana),  # Brif 548: P02 `toplam:` eki (eksen TOTAL)
        ("31 karne etiketi + P05 BIRAK çizgisi çağrılıyor", all(f'AppLocale.t("sk.train.{a}"' in karne_k for a in karne_anahtar)
            and 'case .birak: return AppLocale.t("sk.train.p05.birak"' in yorumsuz(kodlar.get(TRAIN / "SKTrainRolGorunumu.swift", ""))
            and "birak: g.iz?.decP" in tpsl_k),
        ("P01 alanları p01Karne'de", sunucuda(alanlar(karne_yapi("SKP01Karnesi")), ts_islev(tpsl_ts, "p01Karne"))),
        ("P05 alanları p05Karne'de", sunucuda(alanlar(karne_yapi("SKP05Karnesi")), ts_islev(tpsl_ts, "p05Karne"))),
        ("P03 alanları cagriKarnesi'nde", sunucuda(alanlar(karne_yapi("SKP03Karnesi")), ts_islev(cagri_ts, "cagriKarnesi"))),
        ("P01 defter sonuc alanları", p01_sonuc is not None and all(re.search(r"\b" + a + r"\b", p01_sonuc.group(0))
            for a in set(re.findall(r's\["(\w+)"\]', p01_defter)) - {"ders"}) and len(re.findall(r's\["(\w+)"\]', p01_defter)) >= 6),
        ("BÜYÜKLÜK satırı dil biçimli", len([b for b in boyut if "deger: " in b]) >= 3
            and all(b.rstrip().endswith(".adetMetni)") for b in boyut if "deger: " in b)
            and not any(re.search(r"deger: \w+\.adet\)", k) for y, k in kodlar.items())
            and "SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)" in defter_k and "var adetMetni: String" in defter_k),
    ):
        if not kosul:
            h.append(f"T18 KARNE: {ad} yok")
        else:
            t18 += 1
    say["t18"] = t18

    # T19 · alan↔etiket eşlemesi + iniş denetimi D1/D2 (Blok 534-d1)
    t19 = 0
    sinyal_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip/sinyal-seferi.ts") or "")
    def yapi_of(k: str, ad: str) -> str:
        i = k.find("struct " + ad)
        return dengeli(k, k.index("{", i)) if i >= 0 else ""
    p05_defter, p02_defter = islev_of(sunum_k, "p05Satirlari"), islev_of(sunum_k, "p02Satirlari")
    def satir_cagrilari(k: str) -> list[str]:
        return [dengeli(k, m.end() - 1, "(", ")") for m in re.finditer(r"SKKotasyonSatiri\(", k)]
    def eslesir(k: str, tablo: dict[str, tuple[str, ...]]) -> bool:
        """Etiketi taşıyan her satırın değeri o etiketin alanını okur, kümedeki öbür alanları okumaz."""
        if not k:
            return False
        tum = {a for v in tablo.values() for a in v}
        for anahtar, gerek in tablo.items():
            # X261 S18: «@» önekli anahtar tırnaksız çağrı izidir (ücret satırı etiketi `SKUcretSatiri.etiket(` tek yoldan).
            iz = anahtar[1:] if anahtar.startswith("@") else f'"{anahtar}"'
            cs = [c for c in satir_cagrilari(k) if iz in c]
            if not cs or not all(all(g in c for g in gerek) and not any(o in c for o in tum - set(gerek)) for c in cs):
                return False
        return True
    def sonuc_bloklari(ts: str, isaret: str) -> str:
        return "\n".join(dengeli(ts, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", ts) if isaret in dengeli(ts, m.end() - 1))
    def norm(k: str) -> str:
        """Blok 534-d5 N1-s (4): ayrıştırıcı biçim bağımsız — `s[ "K" ]` · `s ["K"]` · `? .` boşlukları tek biçime (A8)."""
        k = re.sub(r'\[\s*"(\w+)"\s*\]', r'["\1"]', k)
        k = re.sub(r'\bs\s+\[', 's[', k)
        return re.sub(r'\]\s*\?\s*\.\s*', ']?.', k)
    def okunan(k: str) -> set[str]:
        return set(re.findall(r'\["(\w+)"\]', norm(k)))
    # Blok 534-d3 K2: P05 BAŞA BAŞ `basaBas{d,p,x}` alt alanları Server `basaBas()` dönüşünde.
    p05_ts = sonuc_bloklari(tpsl_ts, "ders: 'P05'") + "\n" + dengeli(tpsl_ts, tpsl_ts.index("{", tpsl_ts.find("function p05Kaydi("))) \
        + "\n" + ts_islev(tpsl_ts, "basaBas") if "function p05Kaydi(" in tpsl_ts else ""
    p02_ts = sonuc_bloklari(sinyal_ts, "riskYuzde: g.riskYuzde")
    gecikme = yapi("SKTrainGirisGecikmesiSatirlari")
    def parcalar(k: str) -> list[str]:
        """Bir satırın parçaları — Blok 534-d6 S: saf katmanda `SKDefterParca(` ve `.kotasyon(` (eski `Text(verbatim:` ·
        `SKKotasyonSatiri(` View'da kalmadı; onlar K kapısında)."""
        return [dengeli(k, k.index("(", m.start()), "(", ")")
                for m in re.finditer(r"(?:Text\(verbatim:|SKKotasyonSatiri\(|SKDefterParca\(|\.kotasyon\()", k)]
    # Blok 534-d4 · N1 SINIFI (iniş denetimi 534-d3 §2 Z1–Z9): yerel ad ↔ Server anahtarı, demet sırası, parça rengi/hanesi.
    def anahtar_bagi(k: str, istisna: dict[str, str]) -> bool:
        """`init?` okumaları: `let X = s["K"]?…` ve `X = s["K"]?…` → X == K (adlı istisna tablosu dışında); en az bir okuma."""
        ciftler = re.findall(r'(?:\blet\s+)?\b(\w+)\s*=\s*s\["(\w+)"\]\?\.(?:sayi|metinDegeri)\b', norm(k))
        return bool(ciftler) and all(ad == anahtar or istisna.get(ad) == anahtar for ad, anahtar in ciftler)
    def demet_bagi(k: str, istisna: dict[str, str]) -> bool:
        """`(self.a, self.b, …) = (a, b, …)` — sol ve sağ aynı adlar, aynı sırada (`Int(x)` sarmalı x sayılır)."""
        ds = re.findall(r"\(self\.([\w, .]+)\)\s*=\s*\(([^\n]+)\)\s*$", k, re.M)
        if not ds:
            return False
        for sol, sag in ds:
            sl = [x.strip().removeprefix("self.") for x in sol.split(",")]
            sg = [re.sub(r"^\w+\((\w+)\)$", r"\1", x.strip()) for x in sag.split(",")]
            if len(sl) != len(sg) or any(a != b and istisna.get(b) != a for a, b in zip(sl, sg)):
                return False
        return True
    def renk(k: str, isaret: str) -> list[str]:
        """İşareti taşıyan her `Text(verbatim:` parçasının `.foregroundStyle(…)` argümanı (bir sonraki parçaya kadar)."""
        out = []
        for m in re.finditer(r"Text\(verbatim:", k):
            arg = dengeli(k, k.index("(", m.start()), "(", ")")
            if isaret not in arg:
                continue
            kuyruk = k[m.start() + len("Text(") + len(arg) - 1:]
            son = re.search(r"\n\s*(?:Text\(|SKKotasyonSatiri\(|Spacer\(|if |\}|SKP05NedenSatiri\()", kuyruk)
            kuyruk = kuyruk[:son.start()] if son else kuyruk
            f = re.search(r"\.foregroundStyle\(", kuyruk)
            out.append(bosluksuz(dengeli(kuyruk, f.end() - 1, "(", ")")) if f else "")
        return out
    def renk_tablosu(k: str, tablo: dict[str, str]) -> bool:
        return all((rs := renk(k, i)) and all(r == bosluksuz("(" + beklenen + ")") for r in rs) for i, beklenen in tablo.items())
    # ─── Blok 534-d5 · N1-s: SINIF düzeyinde tablolar (iniş denetimi 534-d4 §2 A1–A16) ───────────────────────────────
    def ust_virgul(t: str) -> list[str]:
        """Üst düzey virgülle böl (iç parantez/köşeli ayraç/dize korunur)."""
        out, d, cur, dize = [], 0, "", False
        for ch in t:
            if ch == '"':
                dize = not dize
            if not dize and ch in "([{":
                d += 1
            elif not dize and ch in ")]}":
                d -= 1
            if ch == "," and d == 0 and not dize:
                out.append(cur.strip())
                cur = ""
            else:
                cur += ch
        return out + ([cur.strip()] if cur.strip() else [])
    def demet_genel(k: str, istisna: dict[str, str]) -> bool:
        """(4) `self.`li ya da `self.`siz HER demet ataması `(a, b, …) = …` (üçlü `koşul ? (…) : (…)` iki kolu dahil):
        sağdaki her öğe düz ad / `Int(ad)` ise ad == sol ad, `s["K"]?.…` okuması ise K == sol ad (adlı istisna iki yönlü);
        başka ifade öğesi bu tablonun değil. En az bir öğe ölçülür."""
        k, n = norm(k), 0
        for m in re.finditer(r"^[ \t]*\(([\w \t,.]+)\)\s*=\s*(.+)$", k, re.M):
            sol = [x.strip().removeprefix("self.") for x in m.group(1).split(",")]
            sag = m.group(2)
            for pm in re.finditer(r"\(", sag):
                if pm.start() > 0 and re.match(r"[\w.?\]]", sag[pm.start() - 1]):
                    continue  # çağrı/abone parantezi, demet değil
                ogeler = ust_virgul(dengeli(sag, pm.start(), "(", ")")[1:-1])
                if len(ogeler) != len(sol):
                    continue
                for a, e in zip(sol, ogeler):
                    b = re.fullmatch(r"(?:Int\()?(\w+)\)?", e) or re.fullmatch(r's\["(\w+)"\]\?\.\w+', e)
                    if not b or b.group(1) == "nil":
                        continue
                    b = b.group(1)
                    n += 1
                    if a != b and istisna.get(b) != a and istisna.get(a) != b:
                        return False
        return n > 0
    def etiketli_demet(k: str, ad: str, harita: dict[str, str]) -> bool:
        """(4) Etiketli demet `ad: (d: …, p: …, x: …)` · `ad = (bd, bp, s["G"]?["x"].sayi)`: i. öğenin okuduğu alt anahtar
        i. etiketin Server anahtarı (`harita`; P05 d/p/x · P02 hareket/yuzde/atrKati). Yerel ad `let bd = s["G"]?["K"]`."""
        k = norm(k)
        tm = re.search(r"\b" + ad + r":\s*\(([^()]*)\)", k)
        if not tm:
            return False
        etiketler = [x.split(":")[0].strip() for x in tm.group(1).split(",")]
        yerel = dict(re.findall(r'\blet\s+(\w+)\s*=\s*s\["\w+"\]\?\["(\w+)"\]', k))
        atamalar = list(re.finditer(r"^[ \t]*" + ad + r"\s*=\s*\(", k, re.M))
        if not atamalar:
            return False
        for m in atamalar:
            ogeler = ust_virgul(dengeli(k, m.end() - 1, "(", ")")[1:-1])
            if len(ogeler) != len(etiketler):
                return False
            for et, e in zip(etiketler, ogeler):
                ic = re.fullmatch(r's\["\w+"\]\?\["(\w+)"\]\.\w+', e)
                anahtar = ic.group(1) if ic else yerel.get(e)
                if anahtar != harita.get(et, et):
                    return False
        return True
    def renk_tam(k: str, tablo: dict[str, str]) -> bool:
        """(1) Renk tablosu TAM: yapının her `Text(verbatim:` parçası tablonun TEK satırına düşer ve rengi o satır."""
        ps = [dengeli(k, k.index("(", m.start()), "(", ")") for m in re.finditer(r"Text\(verbatim:", k)]
        return bool(ps) and all(sum(i in x for i in tablo) == 1 for x in ps) and renk_tablosu(k, tablo)
    def hane_tam(k: str, beklenen: tuple[str, ...]) -> bool:
        """(1) Hane tablosu TAM: yapıdaki her `SKSayi.(sayi|carpan|fiyat|yuzde)(…)` çağrısı (biçim, hane) tabloda, tablo yapıda."""
        cs = sorted(bosluksuz("SKSayi." + m.group(1) + dengeli(k, m.end() - 1, "(", ")"))
                    for m in re.finditer(r"SKSayi\.(sayi|carpan|fiyat|yuzde)\(", k))
        return bool(cs) and cs == sorted(bosluksuz(x) for x in beklenen)
    def sure_envanteri() -> list[tuple[str, str]]:
        """(2)(5) Train'deki HER süre biçimi çağrısı: (dosya, çağrı) — `SKM3Bicim.X(arg)` ya da `kaynak.map(SKM3Bicim.X)`."""
        out = []
        for yol, kod in kodlar.items():
            for m in re.finditer(r"SKM3Bicim\.(gecen|sure)\b", kod):
                if kod[m.end():m.end() + 1] == "(":
                    out.append((yol.relative_to(TRAIN).as_posix(), bosluksuz(m.group(0) + dengeli(kod, m.end(), "(", ")"))))
                else:
                    on = re.search(r'([\w.]+(?:\("[^"]*"\))?)\.map\($', kod[:m.start()])
                    out.append((yol.relative_to(TRAIN).as_posix(), bosluksuz((on.group(1) if on else "?") + ".map(" + m.group(0) + ")")))
        return sorted(out)
    def sira(k: str, tablo: tuple[tuple[str, tuple[str, ...]], ...]) -> bool:
        """Blok 534-d2 (N1): satır İÇİNDE etiket/işaret ↔ alan; işareti taşıyan her parça alanını okur (takas, birim, yer)."""
        for isaret, gerek in tablo:
            ps = [x for x in parcalar(k) if isaret in x]
            if not ps or not all(all(bosluksuz(g) in bosluksuz(x) for g in gerek) for x in ps):
                return False
        return True
    # ─── Blok 534-d6 · S/T/K: tablolar SAF KATMANA (`SKDefterSunum.swift`) bakar; anlam `sk_defter_sunum_534_guard`
    #     (swiftc fikstür) ile kanıtlanır — buradaki alt dize koşulları yapısal çapa + «yerine (T)» fikstür kapsamıdır
    #     (eksiltme yasağı: koruma azalmaz, taşınır). ──────────────────────────────────────────────────────────────
    tur_fn, rozet_fn = islev_of(sunum_k, "tur"), islev_of(sunum_k, "baslikRozeti")
    kacan_fn, baslik_fn, neden_fn = islev_of(sunum_k, "p05KacirmaSatirlari"), islev_of(sunum_k, "baslik"), islev_of(sunum_k, "nedenMetni")
    oynatici_k = kodlar.get(TRAIN / "SKDersOynatici.swift", "")
    istemci_k = yorumsuz(oku(TRAIN.parent / "Servis/SKM3Istemci.swift") or "")
    cumle_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/sonuc.cumlesi.ts") or "")
    try:
        fikstur = json.loads((Path(__file__).resolve().parent / "sk_defter_sunum_534_fikstur.json").read_text(encoding="utf-8"))["turlar"]
    except (OSError, ValueError, KeyError):
        fikstur = []
    def t_kapsar(*parca: str) -> bool:
        """«yerine (T)»: davranış fikstüründe bu sınıfı sınayan en az bir tur var (JSON metninde her parça geçer)."""
        return any(all(p in json.dumps(f, ensure_ascii=False) for p in parca) for f in fikstur)
    def rol_arg(parca: str, ad: str) -> str:
        for oge in ust_virgul(parca[1:-1]):
            if oge.startswith(ad + ":"):
                return bosluksuz(oge[len(ad) + 1:])
        return ""
    def rol_tam(k: str, tablo: dict[str, str]) -> bool:
        """(1) Rol tablosu TAM: işlevin her `SKDefterParca(` / `.kotasyon(` parçası tablonun TEK satırına düşer ve `rol:` o satır."""
        ps = [p for p in parcalar(k) if p.startswith("(metin:") or p.startswith("(etiket:")]
        return bool(ps) and all(sum(i in p for i in tablo) == 1 for p in ps) \
            and all(rol_arg(p, "rol") == bosluksuz(bek) for p in ps for i, bek in tablo.items() if i in p)
    # (1) rol tablosu — her ders, her parça (pilot sınıfı → rol): P05-T030:635/:647/:663-664 · P01-T024:694-697 · P02-T022:711-718;
    #     kart başı (tur başlığı) ve kaçırılan tur satırı dahil. Rol → renk tek tablo SKTrainRolGorunumu.swift `SKDefterRol.renk` (K);
    #     TP/SL çıkış adı `seviyeRolu(cikis:)` → `SKTrainRolSunum.seviyeRolu` (Blok 539 D1: TP amber · SL zarar).
    ROL = {
        "p05Satirlari": {"ok(dir)": ".govde", '"sk.train.p05.gecikmeKisa"': ".govde", '"sk.train.p05.mum"': ".govde", 's["pct"]': ".veri",
                         '"STOP "': ".govde", '"ATR $"': ".veri", '"sk.train.p05.biraktin"': ".soluk", "R.map": "R.map(yonRolu) ?? .soluk",
                         '"sk.train.p05.isaretOtesi"': ".veri", '"sk.terminal.karne.basaBas"': ".veri", '"sk.train.p05.birakSonrasi"': ".govde"},
        "p01Satirlari": {'"TP/SL "': ".govde", '"R:R "': ".govde", "metin: res,": 'seviyeRolu(cikis: res) ?? .zarar', '"ATR $"': ".veri",
                         '"sk.train.p01.sure"': ".soluk"},
        "p02Satirlari": {'"sk.terminal.long"': "long ? .veri : .zarar", "Self.yuzde(": ".govde", '"ATR $"': ".veri",
                         "metin: neden,": "seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))", '"sk.terminal.karne.basaBas"': ".veri"},
        "p05KacirmaSatirlari": {"ok(dir)": ".govde", "metin: neden,": ".etiket"},
        "nedenSatiri": {"metin: metin,": ".etiket"},
        # X28 (P03 + P15, pilot P15 :822 `satir soluk`): VOID girişte ödenen ücret soluk · GEÇ/işlemsiz «—» soluk.
        "baslik": {'"sk.train.etiket.tur"': ".govde", "sembolMetni(g": ".etiket", "SKSanalDolar.pnl(usd": "yonRolu(usd)",
                   "SKTrainPara.dolar(u)": ".soluk", '(metin: "—"': ".soluk"},
    }
    # Tur başlığı rozeti (Blok 534-d5 Z · 534-d6 Ek): dal → (metin, rol); pilot :635 `up`/`dn`/`soluk` · P01-T024:666 `veri` · :667 `up`/`dn`.
    # X198: GREEN/RED basılan net'in yönünden (`SKSanalDolar.yon`; ham `net >= 0` değil).
    ROZET = (('SKSanalDolar.yon(SKTrainPara.dolar(net)) >= 0 ? rozet(soz.t("sk.train.p05.yesil", "GREEN"), .veri)', 'if mode == "enter", g.durum == .kapandi, let net = g.netP1x {'),
             # I-P08b d1 (iniş denetimi D1): P08 likidasyonu LIQUIDATED (zarar), kart rozetiyle tek söz.
             ('return (rozet(soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED"), .zarar), nil)',
              'if g.kalip == .tasfiye, g.durum == .kapandi, g.sonuc?["kapanis"]?.metinDegeri == "tasfiye" {'),
             (': rozet(soz.t("sk.train.p05.kirmizi", "RED"), .zarar), nil)', 'dolar(net)) >= 0 ? rozet('),
             ('rozet(soz.buyukHarf(soz.t("sk.train.p05.biraktin", "let go")), .soluk), nil)', 'if mode == "pass", g.durum == .kapandi {'),
             ('rozet(soz.t("sk.train.p05.kararYok", "NO DECISION"), .soluk), durumRozeti)',
              'if mode == "missed", g.durum == .kacirildiHata || g.durum == .kacirildiGecerli {'),
             ('rozet(soz.t("sk.train.p01.vurdu", "%@ HIT").replacingOccurrences(of: "%@", with: res),',
              'if ders == "P01", g.durum == .kapandi, let res = g.sonuc?["res"]?.metinDegeri, res == "TP" || res == "SL" {'),
             ('seviyeRolu(cikis: res) ?? .zarar), nil)', 'rozet(soz.t("sk.train.p01.vurdu"'),
             ('rozet(soz.t("sk.train.p01.kilitli", "LOCKED"), .veri), nil)', 'if g.karar["ders"]?.metinDegeri == "P01", g.durum == .acik {'),
             ('return (durumRozeti, nil)', 'rozet(soz.t("sk.train.p01.kilitli"'))
    # (1) hane tablosu — her ders: pilot `f1` 1 · `f2` 2 · `x2` 2 · `CK.fmt(atr,0)` 0 · `atrUsd` (≥100 → 0, yoksa 2) · `Math.round` 0 · `p1` 1.
    HANE = {
        "p05Satirlari": ("SKSayi.sayi(Double(mum), hane: 0, dil: dil)", "SKSayi.carpan(stopATR, dil: dil, hane: 1...1)",
                         "SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil)", "SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true)",
                         "SKSayi.carpan(pastATR, dil: dil, hane: 1...1)", "SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)",
                         "SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true)", "SKSayi.sayi($0, hane: 0, dil: dil)"),
        "p01Satirlari": ("SKSayi.sayi(a, hane: 2, dil: dil)", "SKSayi.sayi(b, hane: 2, dil: dil)", "SKSayi.sayi(rrG, hane: 2, dil: dil)",
                         "SKSayi.sayi(atr, hane: 0, dil: dil)"),
        "p02Satirlari": ("SKSayi.sayi(riskYuzde, hane: 1, dil: dil)", "SKSayi.sayi(atr, hane: 0, dil: dil)"),
    }
    # (3) ders kapısı tablosu — her satır işlevi hangi derste üretir (işlev adı dersi söyler; P02 kapısı kalıp, `tur`da).
    KAPI = {
        "p01Satirlari": ("P01", ('s["ders"]?.metinDegeri == "P01"',), "satirlar += p01Satirlari(g.sonuc, sozluk: soz)"),
        "p05Satirlari": ("P05", ('s["ders"]?.metinDegeri == "P05"', 'mode == "enter" || mode == "pass"'),
                         "satirlar += p05Satirlari(g.sonuc, turSuresiMs: turSuresiMs, sozluk: soz)"),
        "p05KacirmaSatirlari": ("P05", ('s["ders"]?.metinDegeri == "P05"', 's["mode"]?.metinDegeri == "missed"'),
                                "satirlar += p05KacirmaSatirlari(g.sonuc, kararSuresiMs: kararSuresiMs, kacirma: rozet.kacirma, sozluk: soz)"),
        "p02Satirlari": (None, (), "if g.kalip == .sinyalSeferi {\n            satirlar += p02Satirlari(g.sonuc, sozluk: soz)"),
        # I-P15b: P15 olay satırı kalıpla kapılı (ders literal'i yok; `sikisma` yalnız P15'tir).
        "p15Satirlari": (None, ('s["secim"]?.metinDegeri', 's["tuttu"]'), "if g.kalip == .sikisma {\n            satirlar += p15Satirlari(g.sonuc, sozluk: soz)"),
        # I-P16b: P16 olay satırı kalıpla kapılı (`itki` yalnız P16'dır).
        "p17Satirlari": (None, ('sonuc?["bolgeKayitlari"]?.dizi', 'z["dogru"]'), "if g.kalip == .kabulRet {\n            satirlar += p17Satirlari(g.sonuc, sozluk: soz)"),
        "p16Satirlari": (None, ('s["secim"]?.metinDegeri', 's["yol"]?.metinDegeri'), "if g.kalip == .itki {\n            satirlar += p16Satirlari(g.sonuc, sozluk: soz)"),
    }
    def kapi_tamam() -> bool:
        adlar = set(re.findall(r"static func (\w+Satirlari)\(", sunum_k))
        if adlar != set(KAPI):
            return False
        for ad, (ders, gerek, cagri) in KAPI.items():
            y = norm(islev_of(sunum_k, ad))
            if set(re.findall(r'"(P\d\d)"', y)) != ({ders} if ders else set()) or not all(g in y for g in gerek) or cagri not in tur_fn:
                return False
        # `tur` yalnız bu dört işlevi + başlığı çağırır (tablosuz yeni satır işlevi yok).
        return set(re.findall(r"\b(\w+Satirlari)\(", tur_fn)) == set(KAPI)
    # (2) süre kaynakları tablosu — süre alanı ms olarak geçer (`…SuresiMs:`), kaynağı ders sabiti; biçim saf katmanda
    #     (geçen `gecen` aşağı · kalan `sure` yukarı, orkestra 534-d4).
    SURE_PARAM = {"turSuresiMs": '"ROUND_MS"', "kararSuresiMs": '"FLAG_MS"'}
    def sure_param_bagi() -> bool:
        n = 0
        for kod in kodlar.values():
            for m in re.finditer(r"[(,]\s*(\w+Suresi(?:Ms)?):\s*", kod):
                deger = kod[m.end():]
                if re.match(r"[A-Z]\w*\??\s*[,)=]", deger):
                    continue  # işlev imzasındaki tür, çağrı değil
                n += 1
                if re.match(r"(\w+)\b(?![\[.(])", deger):
                    if re.match(r"(\w+)", deger).group(1) not in (m.group(1), "nil"):
                        return False
                elif deger.startswith("ders.sabitler["):
                    if not deger.startswith("ders.sabitler[" + SURE_PARAM.get(m.group(1), "?") + "]"):
                        return False
        return n >= 6
    # (5) ms→sn tablosu — HER süre biçimi çağrısı: (dosya, çağrı, birim). ms kaynağı `/ 1000`, sn kaynağı bölmesiz.
    #     Blok 534-d6: oynatıcı ms'yi ham geçer; ROUND_MS/FLAG_MS çevrimi `SKDefterSunum.nedenMetni`de (`ms / 1000`).
    SURE = (("SKDefterSunum.swift", "SKM3Bicim.gecen(ms / 1000)", "ms"), ("SKDefterSunum.swift", "SKM3Bicim.gecen(ms / 1000)", "ms"),
            ("SKKarne.swift", "SKM3Bicim.gecen($0 / 1000)", "ms"),  # I-P07b: `SKCumleBicimi`nin `sure` kapanışı (değer ms)
            ("SKP08Karnesi.swift", "SKM3Bicim.gecen($0 / 1000)", "ms"),  # I-P08b: kapanışın `sureMs`i (Server `kapanisAdimi`)
            ("SKDefterSunum.swift", "sureS.map(SKM3Bicim.gecen)", "s"), ("SKDefterSunum.swift", "SKM3Bicim.gecen(delayS)", "s"),
            ("SKKalipKarnesi.swift", 'k.n("delay").map(SKM3Bicim.gecen)', "s"),
            ("Kalip/SKTrainCanliSatirlari.swift", "SKM3Bicim.gecen(s.delayS)", "s"),
            # X341: sıradaki tura geri sayım `SKM3Bicim.kalan(` okur (kadansın çözünürlüğünde canlı geri sayım; gövdesi
            # `geriSayim` → `sure`, yukarı). Train'de geri sayım için doğrudan `sure(` çağrısı kalmadı (aşağıda çivili).
            # Brif 549: P03 bekleme süresi — sunucunun ms anlarından (karar anı / sonKararMs / sefer açılışı) geçen.
            ("SKP03Parcalari.swift", "SKM3Bicim.gecen(max(0, simdiMs - b) / 1000)", "ms"),
            # Brif 547: P01 tuşunun geçen süresi — sn, saf katman ms farkını çevirir (`SKP01Sunum.gecenSaniye`, aşağı).
            ("SKP01Parcalari.swift", "SKM3Bicim.gecen(saniye)", "s"),
            # I-P11b (P11-PLAN §6 S1): defterin açık tur satırı — sn, saf katman ms farkını çevirir (P01 kuralı, aşağı).
            ("SKP11Karnesi.swift", "SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: $0, simdiMs: simdiMs)))", "s"),
            # I-P12b (P12-PLAN §3 karne): defter TUTMA (`turlar[].sureS`, sn) · ayna `hw`/`hl` (ms) · açık tur (sn, P11 kuralı).
            ("SKP12Karnesi.swift", "SKM3Bicim.gecen(TimeInterval(min($0, azamiSure)))", "s"),
            ("SKP12Karnesi.swift", "SKM3Bicim.gecen(TimeInterval(min(max(ms, 0) / 1000, azamiSure)))", "ms"),
            ("SKP12Karnesi.swift", "SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: $0, simdiMs: simdiMs)))", "s"),
            # I-P12a (P12-PLAN §2 kare 2–3): bilet TUTMA (sn, P01 tuşu kuralı) · «sonra» süresi (sn, saf katman iki sunucu
            # anının farkını aşağı çevirir) · kapanan bilet TUTMA (`sonuc.sureS`, sn; P01 defter alanı).
            ("SKP12Parcalari.swift", "SKM3Bicim.gecen(TimeInterval(SKP01Sunum.gecenSaniye(girisMs:girisMs,simdiMs:simdiMs)))", "s"),
            ("SKP12Parcalari.swift", "SKM3Bicim.gecen(TimeInterval($0))", "s"),
            ("SKP12Parcalari.swift", "sureS.map(SKM3Bicim.gecen)", "s"))
    birim_kaniti = bool(re.search(r"\bROUND_MS:\s*\{", tpsl_ts) and re.search(r"\bFLAG_MS:\s*\{", tpsl_ts)
                        and re.search(r"delayS:\s*\(iz\.decT - isaret\.flagT\) / 1000", tpsl_ts)
                        and re.search(r"sureS:\s*\(c\.zamanMs - d\.girisMs\) / 1000", tpsl_ts)
                        and re.search(r"d\('sure',[^\n]*\* 1000\)", cumle_ts)
                        and re.search(r"delay:\s*ort\(e\.map\(\(x\) => sayi\(x\.delayS\)\)\)", tpsl_ts))
    for ad, kosul in (
        ("CANLI SONUÇ etiket↔alan", eslesir(yapi("SKTrainCanliSonucSatirlari"), {
            "sk.train.etiket.brut": ("a.brutP1x",), "@SKUcretSatiri.etiket(": ("a.ucretP1x",), "sk.train.etiket.net": ("a.netP1x",)})),
        ("GİRİŞ GECİKMESİ etiket↔alan + kovalama amber", eslesir(gecikme, {
            "sk.train.p05.stopIsarette": ("s.stopIsaretteAtr",), "sk.train.p05.stopSimdi": ("s.stopATR",),
            "sk.train.p05.riskSimdi": ("s.riskP1x",), "@SKUcretSatiri.etiket(": ("s.ucretP1x",)})
            and ".foregroundStyle(s.chase ? Color.rdlAmber : Color.rdlMetin)" in gecikme
            and "degerRengi: s.chase ? .rdlAmber : .rdlMetin" in gecikme),
        ("P04 canlı etiket↔alan + birim", eslesir(bol_canli, {
            "sk.train.p04.uzaklik": ("SKSayi.fark(u.fiyat, referans: z.y0,", "SKSayi.sayi(u.atr, hane: 2,"), "sk.train.p04.degdi": ("z.touchP",),
            "sk.train.p04.uzaklasma": ("z.bestAtr",), "sk.train.p04.tutmaEsigi": ("z.tutmaEsigi",),
            "sk.train.p04.kirilmaKapanisi": ("z.kirilmaKapanisi",)})),
        ("P02 açık işlem stop↔hedef↔risk", eslesir(sinyal_k, {
            "sk.terminal.sl": (".sl, dil",), "sk.terminal.tp": (".tp, dil",), "sk.train.p02.risk": ("riskYuzde",)})
            and "SKSanalDolar.fiyat(gi.sl, dil: dil), degerRengi: SKTrainRolSunum.renk(.sl)" in sinyal_k
            and "SKSanalDolar.fiyat(gi.tp, dil: dil), degerRengi: SKTrainRolSunum.renk(.tp)" in sinyal_k),
        ("canlı çağrılar sunucu alanıyla (nil 0)", len(cagrilar) >= 5
            and all(bosluksuz(a) in ("(acik:g.canli?.acik)", "(acik:g?.canli?.acik)", "(simdi:g.canli?.simdiGirersen)")
                    for a in cagrilar if not bosluksuz(a).startswith("(rrBrut:"))
            and not any(re.search(r":\s*nil\b", a) for a in cagrilar)),
        # Blok 534-d6 S: defter satırları saf katmanda — bağlı, aritmetik 0 (ms→sn yalnız `nedenMetni`de).
        ("D1 P05/P02 defter satırı bağlı · aritmetik 0", KAPI["p05Satirlari"][2] in tur_fn and KAPI["p02Satirlari"][2] in tur_fn
            and p05_defter != "" and p02_defter != "" and not aritmetik(p05_defter) and not aritmetik(p02_defter) and not aritmetik(p01_defter)
            and all(f'soz.t("sk.train.{a}"' in p05_defter for a in ("p05.gecikmeKisa", "p05.biraktin", "p05.birakSonrasi", "p05.enCok", "p05.son"))),
        ("D1 P05 defter alanları Server P05 sonuc'unda", p05_ts.strip() != "" and len(okunan(p05_defter)) >= 8
            and all(re.search(r"\b" + a + r"\b", p05_ts) for a in okunan(p05_defter))),
        ("D1 P02 defter alanları Server P02 sonuc'unda", p02_ts != "" and len(okunan(p02_defter)) >= 7
            and all(re.search(r"\b" + a + r"\b", p02_ts) for a in okunan(p02_defter))),
        ("P05 defter sıra tablosu (etiket↔alan · enter/pass · renk) · yerine (T) fikstür enter/pass", sira(p05_defter, (
            ('"sk.train.p05.gecikmeKisa"', ("SKM3Bicim.gecen(delayS)",)),
            ('"sk.train.p05.mum"', ('soz.cogul("sk.train.p05.mum", SKSayi.sayi(Double(mum), hane: 0, dil: dil), mum)',)),
            ('s["pct"]', ('s["pct"]?.sayi.map { yuzde(SKSayi.sayi($0, hane: 0, dil: dil), dil: dil) } ?? "—"',)),
            ('"STOP "', ("SKSayi.carpan(stopATR,",)), ('"ATR $"', ("SKSayi.sayi(atr,",)),
            ('"sk.train.p05.isaretOtesi"', ("SKSayi.carpan(pastATR,", "rol: .veri")),
            ('"sk.train.p05.enCok"', ('soz.t("sk.train.p05.enCok", "max") + " " + SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)',
                                      'soz.t("sk.train.p05.son", "end") + " " + SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true) + "x ATR"')),
            ('"R"', ("R.map { SKSayi.sayi($0, hane: 2...2",))))
            and "rol: R.map(yonRolu) ?? .soluk" in p05_defter and "let mum = Int(delayC)" in p05_defter
            and 'if mode == "pass" {' in p05_defter and 'let R = s["R"]?.sayi' in p05_defter
            and 'if mode == "pass", let after = s["after"]?.sayi, let endATR = s["endATR"]?.sayi {' in p05_defter
            and re.search(r'if mode == "pass" \{\s*sag\.append\(SKDefterParca\(metin: soz\.t\("sk\.train\.p05\.biraktin", "let go"\), rol: \.soluk\)\)', p05_defter)
            and t_kapsar('"mode": "enter"', '"ad": "p05-enter-yesil-tr"') and t_kapsar('"mode": "pass"', '"ad": "p05-pass-en"')),
        ("P01 defter sıra tablosu (etiket↔alan) · yerine (T) fikstür TP/SL/SURE", sira(p01_defter, (
            ('"TP/SL "', ('"TP/SL " + SKSayi.sayi(a,', '"/" + SKSayi.sayi(b,')), ('"R:R "', ("SKSayi.sayi(rrG,",)),
            ('"ATR $"', ("SKSayi.sayi(atr,",))))
            and t_kapsar('"res": "TP"') and t_kapsar('"res": "SL"') and t_kapsar('"res": "SURE"')),
        ("P02 defter sıra tablosu (etiket↔alan · renk) · yerine (T) fikstür LONG/SHORT", sira(p02_defter, (
            ('"ATR $"', ("SKSayi.sayi(atr,",)), ("Self.yuzde(", ("SKSayi.sayi(riskYuzde, hane: 1, dil: dil)",)),
            ("metin: neden,", ("rol: seviyeRolu(cikis: neden) ?? yonRolu(SKTrainPara.dolar(Int(netP1x)))",)),
            ('"sk.terminal.long"', ("long ? .veri : .zarar",)), ('"sk.terminal.karne.basaBas"', ("basaBasMetni((hareket, yuzde,",))))
            and 'let long = yon == "LONG"' in p02_defter
            and t_kapsar('"yon": "LONG"', '"ad": "p02-long-tp-tr"') and t_kapsar('"yon": "SHORT"', '"ad": "p02-short-sl-en"')),
        ("D2 olay sunucunun cümlesi · bırak rengi işaretli", re.search(r"if let olay = z\.olay\?\.metin\(baglam\.ders\.sonucCumleleri\) \{\s*Text\(verbatim: olay\)", bol)
            and 'deger: SKSayi.carpan(a, dil: dil, hane: 2...2) + " ATR", degerRengi: skParaYonRengi(a))' in tpsl_k),
        ("D2 P04 olay cümlesi + P05 bıraktıktan sonra", "if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {" in bol
            and 'if g.faz == "birak", let a = g.canli?.birakSonrasiAtr {' in tpsl_k
            and 'AppLocale.t("sk.train.p05.birakSonrasi"' in tpsl_k
            and re.search(r"\bolay:\s*bolgeOlayCumlesi\(", ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip.kayit.ts") or ""))
            and re.search(r"\bbirakSonrasiAtr:\s*\(", tpsl_ts)),
        # Blok 534-d3 · orkestra K2: tur başına görünüm pilotun tur başına çizdiği alanı çizer (tablo DURUM 534-d3). 534-d6: saf katman.
        ("K2 P05 yön · neden · başa baş + P01 SÜRE (pilot :635/:664 · :625 · :651 · P01:697) · yerine (T)",
            'let dir = s["dir"]?.sayi else { return [] }' in p05_defter and "SKDefterParca(metin: ok(dir), rol: .govde)" in p05_defter
            and 'static func ok(_ dir: Double) -> String { dir > 0 ? "▲" : "▼" }' in sunum_k
            and 'nedenMetni(s["reason"]?.metinDegeri, turSuresiMs: turSuresiMs, kararSuresiMs: nil, sozluk: soz)' in p05_defter
            and all(f'case .{r}: return soz.buyukHarf(soz.t("sk.train.p05.sebep.{r}"' in neden_fn for r in ("target", "stop", "back"))
            and re.search(r'case \.time:\s*guard let ms = turSuresiMs else \{ return nil \}\s*return soz\.buyukHarf\(soz\.t\("sk\.train\.p05\.sebep\.time", "time %@"\)\.replacingOccurrences\(of: "%@", with: SKM3Bicim\.gecen\(ms / 1000\)\)\)', neden_fn)
            and neden_fn.count("soz.buyukHarf(") == 5 and "switch reason.flatMap(Neden.init(rawValue:)) {" in neden_fn
            and "enum Neden: String { case target, stop, time, back, expired }" in sunum_k
            and "satirlar.append(nedenSatiri(neden))" in p05_defter
            and ".sutunlar(sol: [], sag: [SKDefterParca(metin: metin, rol: .etiket)])" in islev_of(sunum_k, "nedenSatiri")
            and 'if mode == "enter", let bd = s["basaBas"]?["d"].sayi, let bp = s["basaBas"]?["p"].sayi {' in p05_defter
            and 'soz.buyukHarf(soz.t("sk.terminal.karne.basaBas", "Break-even move")),\n                                      deger: basaBasMetni((bd, bp, s["basaBas"]?["x"].sayi), dil: dil), rol: .veri)' in p05_defter
            and 'turSuresiMs: ders.sabitler["ROUND_MS"]?.deger.sayi' in oynatici_k
            and re.search(r"\bROUND_MS:\s*\{", tpsl_ts) and re.search(r"reason = c\.neden === 'TP' \? 'target' : c\.neden === 'SL' \? 'stop' : 'time'", tpsl_ts)
            and 'let sureS = s["sureS"]?.sayi' in p01_defter
            and 'soz.t("sk.train.p01.sure", "TIME") + " " + (sureS.map(SKM3Bicim.gecen) ?? "—"), rol: .soluk, sayisal: true)' in p01_defter
            and bool(p01_sonuc) and re.search(r"\bsureS:\s*\(c\.zamanMs - d\.girisMs\) / 1000", p01_sonuc.group(0))
            and t_kapsar('"reason": "target"') and t_kapsar('"reason": "stop"') and t_kapsar('"reason": "time"', '"turSuresiMs": 900000')
            and t_kapsar('"reason": "time"', '"ad": "p05-enter-time-sabitsiz-tr"') and t_kapsar('"sureS": 95.9')),
        # Blok 534-d4 · K2-1: kaçırılan tur nedeni `back` · `expired` (pilot :625/:635) — sunucunun `reason`ı, kapanan turla aynı
        # işlev (`nedenMetni`); `expired` süresi ders sabiti FLAG_MS (uydurma süre yok).
        ("K2-1 P05 kaçırılan tur nedeni back · expired (pilot :625 · :635 · :391-392) · yerine (T)",
            KAPI["p05KacirmaSatirlari"][2] in tur_fn
            and 's["mode"]?.metinDegeri == "missed"' in kacan_fn
            and 'nedenMetni(s["reason"]?.metinDegeri, turSuresiMs: nil, kararSuresiMs: kararSuresiMs, sozluk: soz)' in kacan_fn
            and "sag.append(SKDefterParca(metin: neden, rol: .etiket))" in kacan_fn
            and re.search(r'case \.expired:\s*guard let ms = kararSuresiMs else \{ return nil \}\s*return soz\.buyukHarf\(soz\.t\("sk\.train\.p05\.sebep\.expired", "no decision in %@"\)\.replacingOccurrences\(of: "%@", with: SKM3Bicim\.gecen\(ms / 1000\)\)\)', neden_fn)
            and 'kararSuresiMs: ders.sabitler["FLAG_MS"]?.deger.sayi' in oynatici_k
            and re.search(r"\bFLAG_MS:\s*\{", tpsl_ts) and "reason: alt" in tpsl_ts
            and re.search(r"kacirildi\('back'", tpsl_ts) and re.search(r"kacirildi\('expired'", tpsl_ts)
            and t_kapsar('"reason": "back"') and t_kapsar('"reason": "expired"', '"kararSuresiMs": 900000')
            and t_kapsar('"ad": "p05-missed-expired-sabitsiz-dirsiz-tr"')),
        # Blok 534-d4 · N1 sınıfı → 534-d6: yerel ad = Server anahtarı ADLI İSTİSNASIZ (rrG · riskYuzde · netP1x olduğu gibi),
        # demet ataması yok (B5 sınıfı imkânsız: saf işlevde saklanan özellik yok), rol/hane tabloları aşağıda.
        ("N1 yerel ad↔Server anahtarı · demet yok · hane (iniş denetimi 534-d3 Z1–Z9) · yerine (T)",
            anahtar_bagi(p05_defter, {}) and anahtar_bagi(p01_defter, {}) and anahtar_bagi(p02_defter, {}) and anahtar_bagi(kacan_fn, {})
            and "self." not in sunum_k and not re.search(r"^\s*\(\s*\w+\s*,", sunum_k, re.M)
            and sira(p05_defter, (
                ('"STOP "', ('"STOP " + SKSayi.carpan(stopATR, dil: dil, hane: 1...1)',)),
                ('"ATR $"', ('"ATR $" + SKSayi.sayi(atr, hane: atr >= 100 ? 0 : 2, dil: dil)',)),
                ('"sk.train.p05.isaretOtesi"', ("SKSayi.carpan(pastATR, dil: dil, hane: 1...1)",)),
                ('"sk.train.p05.enCok"', ("SKSayi.sayi(after, hane: 2...2, dil: dil, isaretli: true)", 'SKSayi.sayi(endATR, hane: 2...2, dil: dil, isaretli: true) + "x ATR"')),
                ('"R"', ("SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true)",))))
            and sira(p01_defter, (
                ('"TP/SL "', ("SKSayi.sayi(a, hane: 2, dil: dil)", "SKSayi.sayi(b, hane: 2, dil: dil)")),
                ('"R:R "', ("SKSayi.sayi(rrG, hane: 2, dil: dil)",)), ('"ATR $"', ("SKSayi.sayi(atr, hane: 0, dil: dil)",))))
            and t_kapsar('"stopATR": 1.23, "pastATR": 0.67') and t_kapsar('"atr": 57.891') and t_kapsar('"atr": 123.4')),
        # Blok 534-d4 · R2: geçen süre pilot `mmss` gibi aşağı (P05-T030:355 · P01-T024:396 `Math.floor`); Train'de
        # yukarı yuvarlayan `sure` yalnız geri sayımda. 534-d6: oynatıcı ms'yi ham geçer, `gecen` saf katmanda.
        # X341: geri sayımlar `SKM3Bicim.kalan(` okur (kadansın çözünürlüğü; gövde `geriSayim` → `sure`) — Train'de
        # doğrudan `sure(` çağıran dosya kalmadı (`SKTurDurumu` da `kalan(`; N1-s (5) çiviler).
        ("R2 geçen süre aşağı · `sure` yalnız geri sayım",
            re.search(r"static func gecen\(_ saniye: TimeInterval\) -> String \{\s*sure\(saniye\.rounded\(\.down\)\)\s*\}", istemci_k)
            and {p.name for p, k in kodlar.items() if "SKM3Bicim.sure(" in k or "SKM3Bicim.sure)" in k} == set()
            and all("SKM3Bicim.gecen" in kodlar.get(p, "") for p in (TRAIN / "SKDefterSunum.swift", TRAIN / "SKKalipKarnesi.swift",
                    TRAIN / "SKKarne.swift", TRAIN / "Kalip/SKTrainCanliSatirlari.swift"))
            and "SKM3Bicim" not in kodlar.get(TRAIN / "SKDefter.swift", "") and "SKM3Bicim" not in oynatici_k
            and t_kapsar('"delayS": 12.3') and t_kapsar('"delayS": 59.999') and t_kapsar('"delayS": 3599.5')),
        # Blok 534-d5 · N1-s → 534-d6: sınıf düzeyinde tablolar saf katmana; anlam fikstürle (her hücre `sk_defter_sunum_534_guard` F1).
        ("N1-s (1) rol tablosu TAM · her ders + kart başı + kaçırılan tur (P01·P02·P05) · yerine (T)",
            all(rol_tam(islev_of(sunum_k, ad), t) for ad, t in ROL.items())
            # Brif 549 (KARAR 145): BEKLIYOR + sunucunun yazdığı seçim → soluk; varsayılan (öteki dersler) amber.
            and re.search(r"case \.acik: return \.vurgu\s*case \.bekliyor: return secimYazili \? \.soluk : \.amber\s*case \.kapandi, \.kacirildiGecerli, \.kacirildiHata, \.void, \.suresiDoldu, \.bilinmeyen: return \.soluk", islev_of(sunum_k, "durumRolu"))
            and re.search(r"switch SKSanalDolar\.yon\(usd\) \{\s*case 1: return \.veri\s*case -1: return \.zarar\s*default: return \.soluk", islev_of(sunum_k, "yonRolu"))),
        ("N1-s (1) hane tablosu TAM · her ders (P01·P02·P05) · yerine (T)",
            all(hane_tam(islev_of(sunum_k, ad), t) for ad, t in HANE.items())
            and hane_tam(baslik_fn + islev_of(sunum_k, "turNumarasi"), ("SKSayi.sayi(Double(sira), hane: 0...0, dil: .en, gruplama: false)",))),
        ("N1-s Z tur başlığı rozeti · ders/mod kapısı + rol (pilot :635 · P01:666-667) · yerine (T)",
            "let rozet = baslikRozeti(g, sozluk: soz)" in tur_fn and "baslik(g, rozet: rozet.parca, sozluk: soz)" in tur_fn
            and "kacirma: rozet.kacirma" in tur_fn
            and set(re.findall(r'"(P\d\d)"', rozet_fn)) == {"P01", "P05"}
            and 'if ders == "P05", let mode = g.sonuc?["mode"]?.metinDegeri {' in rozet_fn
            and "let durumRozeti = rozet(soz.t(g.durum.metinAnahtari.0, g.durum.metinAnahtari.1), durumRolu(g.durum, secimYazili: g.secimYazili))" in rozet_fn
            and rozet_fn.count("return (") == 7 and rozet_fn.count(", nil)") == 6 and rozet_fn.count("durumRozeti)") == 1
            and all(a in rozet_fn and k in rozet_fn and rozet_fn.index(k) < rozet_fn.index(a) for a, k in ROZET)
            and 'SKDefterParca(metin: metin, rol: rol, bicim: .rozet)' in rozet_fn
            and t_kapsar('"ad": "p05-enter-sifir-time-en"') and t_kapsar('"ad": "p01-sure-tr"') and t_kapsar('"ad": "p01-acik-kilitli-tr"')
            and t_kapsar('"ad": "p05-acik-tr"') and t_kapsar('"ad": "p02-kacirildi-en"') and t_kapsar('"ad": "p01-bekliyor-en"')),
        ("N1-s C1 kaçırılan turda yön oku (pilot :635 `oklar(r.dir)`) + C1′ `dir`siz satır düşmez · yerine (T)",
            re.search(r'if let dir = s\["dir"\]\?\.sayi \{\s*sol\.append\(SKDefterParca\(metin: ok\(dir\), rol: \.govde\)\)', norm(kacan_fn))
            and re.search(r"if let kacirma \{\s*sol\.append\(kacirma\)", kacan_fn)
            and "return sol.isEmpty && sag.isEmpty ? [] : [.sutunlar(sol: sol, sag: sag)]" in kacan_fn
            and t_kapsar('"ad": "p05-missed-back-tr"', '"dir": -1') and t_kapsar('"ad": "p05-missed-expired-sabitsiz-dirsiz-tr"')),
        ("N1-s (3) ders kapısı tablosu (işlev adı = ders · mod · çağrı yeri)", kapi_tamam()),
        ("N1-s (4) ayrıştırıcı biçim bağımsız · saklanan özellik yok (B3–B5 sınıfı)",
            norm('s[ "x" ] ? .sayi') == 's["x"]?.sayi'
            # B3/B4/B5 sınıfı: parantezli `(s["K"])`, `.flatMap { $0.` okuması ve saklanan özellik (`self.`) saf katmanda 0;
            # her düz okuma `let X = s["K"]?.…` X == K (iç anahtar `?["…"]` okumaları etiketli demet yerine adıyla: bd/bp/hareket/yuzde).
            and not re.search(r'\(s\["\w+"\]\)', sunum_k) and ".flatMap { $0." not in sunum_k and "self." not in sunum_k
            and all(m.group(1) == m.group(2) for m in re.finditer(r'\blet (\w+) = s\["(\w+)"\]\?\.(?:sayi|metinDegeri)\b', norm(sunum_k)))
            and len(re.findall(r'\blet (\w+) = s\["(\w+)"\]\?\.(?:sayi|metinDegeri)\b', norm(sunum_k))) >= 20
            and all(m.group(1) == m.group(2) for m in re.finditer(r'\blet (\w+) = s\["basaBas"\]\?\["(\w+)"\]\.sayi', sunum_k) if m.group(1) not in ("bd", "bp"))
            and 'let bd = s["basaBas"]?["d"].sayi, let bp = s["basaBas"]?["p"].sayi' in sunum_k
            and 'let hareket = s["basaBas"]?["hareket"].sayi, let yuzde = s["basaBas"]?["yuzde"].sayi' in sunum_k),
        ("N1-s (2) süre kaynakları: etiket ↔ ders sabiti (ms ham) · geçiş adı korunur · biçim (geçen aşağı · kalan yukarı)",
            sure_param_bagi()
            and 'turSuresiMs: ders.sabitler["ROUND_MS"]?.deger.sayi,' in oynatici_k
            # #539: çağrı üçüncü satırda `grafikAraligi:` ile sürer → satır sonu `,` (x547_defter_sayfa_guard A).
            and 'kararSuresiMs: ders.sabitler["FLAG_MS"]?.deger.sayi,' in oynatici_k
            and re.search(r"static func sure\(_ saniye: TimeInterval\) -> String \{\s*let s = max\(0, Int\(saniye\.rounded\(\.up\)\)\)", istemci_k)
            and re.search(r"static func gecen\(_ saniye: TimeInterval\) -> String \{\s*sure\(saniye\.rounded\(\.down\)\)\s*\}", istemci_k)),
        ("N1-s (5) ms→sn tablosu TAM (her süre biçimi çağrısı · birim · Server kanıtı)",
            birim_kaniti and sure_envanteri() == sorted((d, bosluksuz(c)) for d, c, _ in SURE)
            and all(("/1000" in bosluksuz(c)) == (b == "ms") for _, c, b in SURE)
            and [c for _, c, b in SURE if b == "kalan"] == []
            and any(yol.name == "SKTurDurumu.swift" and "SKM3Bicim.kalan(bitis,simdi:SKTrainZaman.simdi(ctx.date))" in bosluksuz(kod)
                    for yol, kod in kodlar.items())
            and re.search(r"static func geriSayim\(_ saniye: TimeInterval\) -> String \{\s*let tam = Int\(max\(0, saniye\)\.rounded\(\.up\)\)", istemci_k)
            and re.search(r"static func kalan\(_ bitis: Date\?, simdi: Date\) -> String \{\s*guard let bitis else \{ return \"—\" \}\s*return geriSayim\(bitis\.timeIntervalSince\(simdi\)\)", istemci_k)),
    ):
        if not kosul:
            h.append(f"T19 ALAN EŞLEME: {ad} yok")
        else:
            t19 += 1
    say["t19"] = t19

    # T20 · kart süresi (P07 kapanış K1 ← Server 3e366599 `kartTurSuresi`): tur başına süren kalıpta (likidite) kart
    # satırı `turSuresi` → `sk.train.kart.birTur` (çoğul değil, p1 = sunucunun `yaklasikDk`'sı); mum/parça dalından ÖNCE
    # (Server: doluysa `sure` null) — «— CANDLES» basılmaz. Tek yol `SKDersKarti.sureMetni` (Z1).
    t20 = 0
    kart_sw = kodlar.get(TRAIN / "SKDersKarti.swift", "")
    sm = re.search(r"static func sureMetni\(_ kart: SKTrainDersKartiDTO\) -> String\? \{(.*?)\n    \}", kart_sw, re.S)
    smk = sm.group(1) if sm else ""
    kayit_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/kalip.kayit.ts") or "")
    sema_ts = ts_yorumsuz(oku(sunucu / "src/features/sk-train/train.schema.ts") or "")
    for ad, kosul in (
        ("turSuresi dalı birTur anahtarıyla", re.search(r'if let t = kart\.turSuresi \{\s*return String\(format: AppLocale\.t\("sk\.train\.kart\.birTur"', smk)),
        ("sayı sunucunun yaklasikDk'sı (tek biçimleyici)", "SKSayi.sayi(Double(t.yaklasikDk), hane: 0, dil: AppLocale.paraDili)" in smk),
        ("dal sırası turSuresi → yayma → sure", 0 <= smk.find("kart.turSuresi") < smk.find("kart.yayma") < smk.find("kart.sure")),
        ("DTO alanı Int", re.search(r"struct SKTrainTurSuresiDTO: Decodable, Equatable \{\s*let yaklasikDk: Int\s*\}", modeller)
            and "let turSuresi: SKTrainTurSuresiDTO?" in modeller),
        # S-P04k (KUYRUK P09 K8): bölge kalıbı `bolge` → `sk.train.kart.bolge` (çoğul `enCok`), mum × tur dalından ÖNCE.
        ("bolge dalı kart.bolge çoğuluyla", re.search(r'if let b = kart\.bolge \{\s*return AppLocale\.plural\("sk\.train\.kart\.bolge", '
                                                      r'SKTrainZaman\.aralik\(b\.aralik\),\s*SKSayi\.sayi\(Double\(b\.enCok\), hane: 0, '
                                                      r'dil: AppLocale\.paraDili\), b\.enCok\)', smk)),
        ("dal sırası bolge → sure", 0 <= smk.find("kart.bolge") < smk.find("kart.sure")),
        ("bolge DTO alanı", re.search(r"struct SKTrainBolgeKartDTO: Decodable, Equatable \{\s*let aralik: String\s*let enCok: Int\s*\}", modeller)
            and "let bolge: SKTrainBolgeKartDTO?" in modeller),
        ("Server bolge şeması", re.search(r"bolge: z\.object\(\{ aralik: z\.string\(\), enCok: z\.number\(\)\.int\(\)\.min\(1\) \}\)\.strict\(\)\.nullable\(\)", sema_ts)),
        ("Server likidite kancası + şema", "kartTurSuresi: () => ({ yaklasikDk: LIKIDITE_KART_TUR_DK })" in kayit_ts
            and re.search(r"turSuresi: z\.object\(\{ yaklasikDk: z\.number\(\)\.int\(\)\.min\(1\) \}\)\.strict\(\)\.nullable\(\)", sema_ts)),
    ):
        if not kosul:
            h.append(f"T20 KART SÜRESİ: {ad} yok")
        else:
            t20 += 1
    say["t20"] = t20

    # T10 · çözüm (null'lu cevap gerçekten çözülür)
    gecti, notu = cozum_sinavi(sunucu)
    if gecti is None:
        h.append(f"T10 ÖLÇÜLEMEDİ: {notu}")
    elif not gecti:
        h.append(f"T10 ÇÖZÜM: {notu}")
    say["cozum"] = notu
    say["t1"] = t1
    return h, say


def main() -> int:
    sinav = sokucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — sökücü kendi sınavını geçemedi: {sinav}")
        return 1
    if not TRAIN.is_dir() or len(list(TRAIN.rglob("*.swift"))) < 8:
        print(f"🔴 VAKUM — {TRAIN.relative_to(KOK) if TRAIN.is_relative_to(KOK) else TRAIN} yok ya da < 8 Swift dosyası")
        return 2
    sunucu = ortak_kok("ev")
    for s in (S_ROUTE, S_SEMA, S_KALIP, S_SINYAL):
        if not (sunucu / s).is_file():
            print(f"🔴 ÖLÇÜLEMEDİ — Server {s} yok ({sunucu})")
            return 2
    hata, say = denetle(sunucu)
    if hata:
        print("🔴 TRAIN SÖZLEŞMESİ:")
        for x in hata:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ TRAIN SÖZLEŞMESİ: {say['dosya']} dosya · hesap 0 (T1) · ödeme 0 (T2) · ray 5 çip henuzYok 0 (T3) · "
          f"{say['anahtar']} anahtar + {say['bilgi']} ⓘ iki evde (T4) · doktrin 0 (T5) · `/sk/train` tek ev (T6) · "
          f"{say['kalip']} kalıp Server'la birebir (T7) · {say['uc']} uç (T8) · {say['dto']} DTO alan alan (T9{' · ileri ayna ' + str(say['t9_ileri']) + ' şema Server`da yok' if say.get('t9_ileri') else ''}) · çözüm {say['cozum']} (T10) · sinyal etiketi {say['etiket']}/2 büyük harf (T11) · görüldü/oturum {say['t12']}/9 (T12) · ön plan {say['t13']}/8 (T13) · tp/sl çizgi {say['t14']}/11 (T14) · P03 çağrı {say['t15']}/16 (T15) · P04 bölge {say['t16']}/16 (T16) · canlı satır {say['t17']}/6 (T17) · karne {say['t18']}/8 (T18) · alan eşleme {say['t19']}/25 (T19) · kart süresi {say['t20']}/9 (T20) · "
          f"4 yol (R1) · kapı SK_TRAIN_ENABLED (R2) · kök (R3) · iskelet mandalı {say['iskelet']} (R4)")
    return 0


sys.exit(main())
