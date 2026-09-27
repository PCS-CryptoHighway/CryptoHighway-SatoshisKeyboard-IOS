#!/usr/bin/env python3
"""
SİMÜLE ÇERÇEVE NÖBETİ — "para basan ROTA GÖVDESİ beyanı KENDİ taşır mı?"
(2026-08-22, PK-compliance-11)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`pushWallet` ile açılan Wallet ekranı, gövdesinde bir TÜREV TİCARET yüzeyi
basıyordu — CryptoMarket havuz bakiyesi + `uPNL` + "N open" — ve üstünde
sanal-para beyanı YOKTU.

═══ NİYE MEVCUT NÖBET BUNU GÖREMEDİ — İKİ AYRI KÖRLÜK ═══════════════════════
`simulated_kapsam_guard.py` bu dosyaya BAKIYOR (BORC_ADLARI içinde) ama
kusuru göremezdi; bu nöbet onun yerine geçmez, KÖR OLDUĞU İKİ EKSENİ ekler:

  KÖRLÜK 1 — LİTERAL ≠ ANAHTAR.  Eski desen `Text("…SIMULATED")` literalini
  arar. Oysa bu depoda beyan çoğu yerde ANAHTARLA konuşur:
  `Text(AppLocale.t("trade.tpsl.simNote"))`. Ölçüldü: TpSlSheet.swift'te
  literal "SIMULATED" sayısı **0** — yani beyanı yıllardır taşıyan bir dosya
  literal-arayan bir nöbete GÖRÜNMEZ. Bu nöbet ANAHTAR AİLESİ arar.

  KÖRLÜK 2 — DOSYA ≠ GÖVDE.  Wallet.swift'te "Simulated" İKİ kez geçiyordu
  (`wallet.barbell.positioning` ve `wallet.realizeAll.body.*`), ama İKİSİ DE
  rota gövdesinde değil: biri ayrı bir `.sheet`, diğeri karta DOKUNUNCA açılan
  onay dialogu. Karta hiç dokunmayan oyuncu hiçbirini görmez. Dosya-düzeyi
  grep "işaretli" der ve kusuru KAPATILMIŞ gösterir — bu kalem tam da böyle
  yanlış ölçülmüştü. Bu nöbet `.sheet/.alert/.confirmationDialog/.popover/
  .fullScreenCover` eklerini gövdeden SÖKER ve yalnız oyuncunun DOKUNMADAN
  gördüğü yüzeyi ölçer.

⚠ Ve yorumlar SÖKÜLÜR. Düzeltmenin yanındaki gerekçe yorumu anahtarın adını
anıyor; sökülmeseydi nöbet KENDİ KURULUMUNU ölçer, satır silinince bile yeşil
kalırdı ([[feedback_var_olmak_anlamli_degil]] — var olmak anlamlı olmak değil).

═══ YASA İKİ PARÇA (biri MUTLAK, biri CIRCIR) ═══════════════════════════════
  1. GÖVDE-İÇİ  → MUTLAK. Rota hedefinin KENDİ struct'ı içinde kompoze ettiği
                  yüzey para basıyorsa beyan o gövdede olmak ZORUNDA.
                  Bugün ölçüldü: bu eksende tek ihlal Wallet'tı, kapandı.
  2. ÇAPRAZ-DOSYA → CIRCIR. Gövde başka dosyadaki çocuk View'lara iniyorsa
                  kapsam büyür ve bugün 2 açık yüzey var (Profile · Signal).
                  Bunlar BAŞKA kalemlerin dosyaları — burada düzeltilemez.
                  Sayı VE ad kümesi donduruldu: büyüyemez, erimesi serbest.
                  (Doğduğu gün kırmızı doğan nöbet ilk gün devre dışı bırakılır
                  — `simulated_kapsam_guard.py` bu dersi zaten kayda geçirdi.)

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = IOS_KOK / "CryptoHighway"
ROUTER = SWIFT_KOK / "Routing" / "MainFlowRouter.swift"
YUZEYLER = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

# Beyanı taşıyan ve literal-arayan bir nöbete GÖRÜNMEYEN emsal dosya.
EMSAL_ANAHTARLI = SWIFT_KOK / "Components" / "CryptoMarket" / "TpSlSheet.swift"

# PARA BASAN yüzey: bakiye biçimlendirici · uPNL · açık pozisyon sayacı.
PARA = re.compile(r"uPNL|formattedPrice\(|openPositions|pnlString")

# SİMÜLE BEYANI — ANAHTAR AİLESİ (literal DEĞİL). Literal biçim de kabul
# edilir çünkü depoda ikisi de yaşıyor; ama aile olmadan yarısı görünmez.
AILE = re.compile(
    r"simNote"
    r"|sim\.notice\."
    r"|simSheet"
    r"|simulatedStats"
    r"|sim\.badge"
    r"|barbell\.positioning"
    r"|TradingDisclaimerFooter\(\)"
    r"|simulatedChartWatermark\(\)"
    r'|Text\(\s*"[^"]*SIMULATED'
)

# Eski (literal-only) desen — YALNIZ körlük ispatı için tutulur.
LITERAL_ONLY = re.compile(
    r'Text\(\s*"[^"]*SIMULATED|TradingDisclaimerFooter\(\)|simulatedChartWatermark\(\)'
)

# Oyuncunun DOKUNMADAN görmediği ekler: bunlar rota gövdesi DEĞİLDİR.
SUNUM = re.compile(r"\.(sheet|fullScreenCover|alert|confirmationDialog|popover)\s*[\(\{]")

VIEW_UYE = re.compile(
    r"(?:private\s+|public\s+|internal\s+)?(?:var|func)\s+(\w+)[^\n{]*?some View\s*\{"
)
VIEW_STRUCT = re.compile(r"struct\s+(\w+)\s*:\s*View\b")

# ── CIRCIR TABANI (2026-08-22, Wallet düzeltmesinden SONRA ölçüldü).
#
# ⚠ İLK TABAN 2'YDİ ({Profile, Signal}) VE YANLIŞTI — yorum sökülmeden ölçülmüştü.
# Profile'ın "parası" şu SATIRDI: `// 7. uPNL — LFA-only launch: gizli
# (showUPNL=false)`. Yani yüzey değil, KAPATILDIĞINI ANLATAN BİR YORUM.
# Taban 2 bırakılsaydı cırcır bir kalem GEVŞEK kalırdı: Profile gerçekten
# beyansız para basmaya başladığı gün nöbet SUSARDI ([[feedback_ham_sayi_yaniltir]]).
CAPRAZ_TABANI = 1
CAPRAZ_ADLARI = {"Signal"}


def kodu_ayikla(src: str) -> str:
    """Blok + satır yorumlarını söker. Satır yorumu ararken tırnak sayısı tek
    ise `//` bir DİZENİN İÇİNDEDİR (ör. bir URL) ve kesilmez."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def uyeler(kod: str) -> dict[str, str]:
    """struct içindeki view-builder üyelerini brace eşlemesiyle çıkarır."""
    out: dict[str, str] = {}
    for m in VIEW_UYE.finditer(kod):
        ad = m.group(1)
        i = m.end() - 1
        derinlik = 0
        for j in range(i, len(kod)):
            if kod[j] == "{":
                derinlik += 1
            elif kod[j] == "}":
                derinlik -= 1
                if derinlik == 0:
                    out.setdefault(ad, kod[i + 1 : j])
                    break
    return out


def sunum_soy(blok: str) -> str:
    """`.sheet/.alert/...` modifier'ını KAPANIŞINA kadar (varsa trailing
    closure'ıyla) siler. Sheet içindeki beyan rota gövdesini KAPSAMAZ."""
    out = blok
    for _ in range(200):  # sonsuz döngü koruması
        m = SUNUM.search(out)
        if not m:
            return out
        i = m.end() - 1
        derinlik = 0
        j = i
        while j < len(out):
            c = out[j]
            if c in "({":
                derinlik += 1
            elif c in ")}":
                derinlik -= 1
                if derinlik == 0:
                    k = j + 1
                    while k < len(out) and out[k] in " \n\t":
                        k += 1
                    if k < len(out) and out[k] == "{":
                        j = k
                        derinlik = 0
                        continue
                    break
            j += 1
        out = out[: m.start()] + out[j + 1 :]
    return out


def govde_metni(
    kok_dosya: Path,
    uye_haritasi: dict[Path, dict[str, str]],
    bildirim: dict[str, Path],
    capraz: bool,
) -> str | None:
    """`body`den başlayıp KOMPOZE EDİLEN üyeleri toplar. Sunum ekleri sökülür.
    `capraz=True` ise başka dosyadaki çocuk View'ların gövdesine de iner."""
    if "body" not in uye_haritasi.get(kok_dosya, {}):
        return None
    gorulen: set[tuple[Path, str]] = set()
    yigin: list[tuple[Path, str]] = [(kok_dosya, "body")]
    metin: list[str] = []
    while yigin:
        dosya, ad = yigin.pop()
        if (dosya, ad) in gorulen or ad not in uye_haritasi.get(dosya, {}):
            continue
        gorulen.add((dosya, ad))
        blok = sunum_soy(uye_haritasi[dosya][ad])
        metin.append(blok)
        for baska in uye_haritasi[dosya]:
            if (dosya, baska) not in gorulen and re.search(
                rf"(?<![\w.]){re.escape(baska)}\b", blok
            ):
                yigin.append((dosya, baska))
        if capraz:
            for tip in set(re.findall(r"(?<![\w.])([A-Z]\w+)\s*\(", blok)):
                q = bildirim.get(tip)
                if q and q != dosya and (q, "body") not in gorulen:
                    yigin.append((q, "body"))
    return "\n".join(metin)


def oz_testler() -> list[str]:
    """🔴 DEDEKTÖR KÖR MÜ? Bu nöbetin yeşili, ancak bu testler geçerse anlamlı."""
    hata: list[str] = []

    if not AILE.search('Text(AppLocale.t("trade.tpsl.simNote"))'):
        hata.append("DEDEKTÖR KÖR: anahtarla konuşan beyan yakalanamıyor.")
    if not AILE.search('Text(AppLocale.t("sim.notice.positions"))'):
        hata.append("DEDEKTÖR KÖR: `sim.notice.*` ailesi yakalanamıyor.")
    if not AILE.search('Text("… · SIMULATED")'):
        hata.append("DEDEKTÖR KÖR: literal biçim yakalanamıyor.")

    # Yorum sökücü — düzeltmenin GEREKÇE YORUMU anahtarın adını anıyor.
    # Sökülmezse nöbet kendi kurulumunu ölçer.
    if AILE.search(kodu_ayikla('// mevcut sim.notice.positions yeniden kullanılıyor')):
        hata.append(
            "DEDEKTÖR KÖR: YORUMDAKİ anahtar beyan sayılıyor — nöbet kendi "
            "gerekçe yorumunu 'kanıt' sanar."
        )
    if not AILE.search(kodu_ayikla('Text(AppLocale.t("sim.notice.positions"))')):
        hata.append("DEDEKTÖR KÖR: yorum sökücü gerçek beyanı da yiyor.")

    # Panoya kazınan sicil EKRAN beyanı DEĞİLDİR.
    if LITERAL_ONLY.search('UIPasteboard.general.string = "BTC · SIMULATED"'):
        hata.append("DEDEKTÖR GEVŞEK: panoya kazınan ibare ekran beyanı sayılıyor.")

    # ── EN KRİTİK: SUNUM SÖKÜCÜ. Bu kalem tam da bu yüzden yanlış ölçülmüştü.
    sahte = """
        VStack { Text(formattedPrice(x)) }
        .sheet(isPresented: $s) { Text(AppLocale.t("sim.notice.positions")) }
    """
    if AILE.search(sunum_soy(sahte)):
        hata.append(
            "DEDEKTÖR KÖR: `.sheet` İÇİNDEKİ beyan gövde sayılıyor — "
            "oyuncunun DOKUNMADAN görmediği satır kanıt yerine geçiyor."
        )
    if not PARA.search(sunum_soy(sahte)):
        hata.append("SÖKÜCÜ AŞIRI: gövdedeki parayı da sildi.")
    if not AILE.search(sunum_soy('VStack { Text(AppLocale.t("sim.notice.positions")) }')):
        hata.append("SÖKÜCÜ AŞIRI: gövdedeki gerçek beyanı sildi.")
    return hata


def main() -> int:
    # `--strict` bu nöbette varsayılandır; koşucu bayrağı geçebilsin diye kabul
    # edilir (gevşek koşmak, koşmamanın sessiz hâlidir).
    for arg in sys.argv[1:]:
        if arg != "--strict":
            print(f"🔴 bilinmeyen bayrak: {arg}")
            return 1

    if not SWIFT_KOK.is_dir():
        print("🔴 ÖLÇÜLEMEDİ: CryptoHighway kaynak ağacı yok — 'bakamadım' ≠ 'temiz'.")
        return 1

    hata = oz_testler()
    if hata:
        print("🔴 NÖBET KENDİ DEDEKTÖRÜNDEN KALDI:\n")
        for h in hata:
            print(f"   ✕ {h}")
        return 1

    # ── VAKUM 1: girdi haritası okunabiliyor mu, rota sınıfı DOLU mu?
    try:
        harita = json.loads(YUZEYLER.read_text(encoding="utf-8"))
        yuzeyler = harita["yuzeyler"]
    except (OSError, ValueError, KeyError) as e:
        print(f"🔴 VAKUM: {YUZEYLER} okunamadı ({e}) — 'sıfır ihlal' burada YALAN.")
        return 1
    # SİLİNDİ damgalı kayıtlar kapsam DIŞIDIR — ama haritadan silinmezler.
    # Gerekçe (2026-08-23'te canlı yakalandı): `pushMaintenance` bu haritada
    # "ULAŞILAMAZ" teşhisiyle duruyordu, teşhis İŞ ÜRETTİ ve fonksiyon
    # silindi — sonra bu nöbet, kendi tetiklediği düzeltmeyi "harita bayat"
    # diye KIRMIZI yaktı. Kapı, düzeltmeyi cezalandırmamalıdır.
    # Kaydın kendisi (neden vardı, neden kalktı) korunur
    # ([[feedback-transform-dont-delete]]); yalnız CANLI kapsam iddiasından
    # düşer. `durum` alanı olmayan kayıt eskisi gibi CANLI sayılır — yani
    # bu süzgeç bir bypass değil, açıkça damgalanmış bir kapanış kaydıdır.
    silinmis = {y["ad"] for y in yuzeyler if y.get("durum") == "SİLİNDİ"}
    rota_adlari = {y["ad"] for y in yuzeyler
                   if y.get("sinif") == "rota" and y.get("durum") != "SİLİNDİ"}
    if len(rota_adlari) < 40:
        print(f"🔴 VAKUM: yuzeyler.json'da yalnız {len(rota_adlari)} rota — "
              "harita boşalmış, tarama yola çıkmamış.")
        return 1

    # ── VAKUM 2: harita BAYAT mı? Rota adları router'da gerçekten var mı?
    try:
        router_kod = kodu_ayikla(ROUTER.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 VAKUM: MainFlowRouter okunamadı ({e}).")
        return 1
    router_fonk = set(re.findall(r"func\s+(push\w+)\s*\(", router_kod))
    hayalet = sorted(rota_adlari - router_fonk)
    if hayalet:
        print(f"🔴 HARİTA BAYAT: yuzeyler.json'daki {len(hayalet)} rota router'da "
              f"YOK: {', '.join(hayalet[:8])} — kapsam iddiası çürük.")
        return 1

    # SİLİNDİ damgası bir BYPASS'a dönüşemez: damga "bu rota artık yok" der;
    # router'da HÂLÂ varsa damga yalan söylüyordur ve o rota sessizce kapsam
    # dışında kalırdı — yani süzgecin kendisi bir kör nokta üretirdi.
    dirilen = sorted(silinmis & router_fonk)
    if dirilen:
        print(f"🔴 DAMGA YALAN: SİLİNDİ işaretli {len(dirilen)} rota router'da "
              f"HÂLÂ VAR: {', '.join(dirilen[:8])} — ya damga kalkmalı ya rota.")
        return 1

    # ── Kaynak ağacı
    kod: dict[Path, str] = {}
    for p in SWIFT_KOK.rglob("*.swift"):
        try:
            kod[p] = kodu_ayikla(p.read_text(encoding="utf-8", errors="replace"))
        except OSError:
            print(f"🔴 ÖLÇÜLEMEDİ: {p} okunamadı.")
            return 1
    if len(kod) < 200:
        print(f"🔴 VAKUM: yalnız {len(kod)} .swift okundu — tarama yola çıkmamış.")
        return 1

    # ── VAKUM 3: LİTERAL KÖRLÜĞÜ HÂLÂ GERÇEK Mİ? (bu nöbetin varlık sebebi)
    emsal = kod.get(EMSAL_ANAHTARLI)
    if emsal is None:
        print(f"🔴 VAKUM: emsal {EMSAL_ANAHTARLI.name} yok — körlük ispatı yapılamıyor.")
        return 1
    if not AILE.search(emsal):
        print(f"🔴 DEDEKTÖR KÖR: {EMSAL_ANAHTARLI.name} beyanı taşıyor ama anahtar "
              "ailesi göremiyor — `trade.tpsl.simNote` sökülmüş ya da desen körelmiş.")
        return 1
    if LITERAL_ONLY.search(emsal):
        print(f"   ⓘ NOT: {EMSAL_ANAHTARLI.name} artık literal de taşıyor; bu nöbetin "
              "anahtar-ailesi ekseni yine de gereklidir (diğer yüzeyler anahtarla konuşuyor).")

    # ── Rota hedefleri: destinationView switch'i GERÇEK çözüm tablosudur.
    m = re.search(
        r"func destinationView\(for screen: Screen\)(.*?)\n    \}\n", router_kod, re.S
    )
    if not m:
        print("🔴 VAKUM: `destinationView(for:)` bulunamadı — rota→ekran tablosu "
              "değişmiş, iddia yeniden çapalanmalı.")
        return 1
    hedefler = sorted(set(re.findall(r"case \.\w+[^:]*:\s*([A-Z]\w+)\s*\(", m.group(1))))
    if len(hedefler) < 20:
        print(f"🔴 VAKUM: switch'ten yalnız {len(hedefler)} rota hedefi çözüldü — "
              "desen körelmiş. 'Sıfır ihlal' burada iyi haber DEĞİLDİR.")
        return 1

    bildirim: dict[str, Path] = {}
    for p, t in kod.items():
        for tip in VIEW_STRUCT.findall(t):
            bildirim.setdefault(tip, p)
    cozulemeyen = [h for h in hedefler if h not in bildirim]
    if cozulemeyen:
        print(f"🔴 VAKUM: {len(cozulemeyen)} rota hedefinin dosyası bulunamadı: "
              f"{', '.join(cozulemeyen)} — sessizce atlanan ekran = ölçülmemiş ekran.")
        return 1

    uye_haritasi = {p: uyeler(t) for p, t in kod.items()}

    ihlaller: list[str] = []
    govde_para = 0
    capraz_acik: list[str] = []

    for hedef in hedefler:
        p = bildirim[hedef]

        # ══ 1) GÖVDE-İÇİ — MUTLAK
        ic = govde_metni(p, uye_haritasi, bildirim, capraz=False)
        if ic is not None and PARA.search(ic):
            govde_para += 1
            if not AILE.search(ic):
                ihlaller.append(
                    f"🔴 {hedef} ({p.relative_to(SWIFT_KOK)}): rota GÖVDESİ para "
                    "basıyor (uPNL/bakiye/açık pozisyon) ama simüle beyanı YOK. "
                    "Sheet'teki ya da dialogdaki beyan SAYILMAZ — oyuncu oraya "
                    "dokunmadan bu ekranı görüyor."
                )

        # ══ 2) ÇAPRAZ-DOSYA — CIRCIR
        dis = govde_metni(p, uye_haritasi, bildirim, capraz=True)
        if dis is not None and PARA.search(dis) and not AILE.search(dis):
            capraz_acik.append(hedef)

    # ── VAKUM 4: gövdesinde para basan HİÇ rota yoksa desen körelmiştir.
    if govde_para == 0:
        print("🔴 VAKUM: gövdesinde para basan tek bir rota bile bulunamadı — "
              "PARA deseni körelmiş. 'Sıfır ihlal' burada YALAN.")
        return 1

    yeni = sorted(set(capraz_acik) - CAPRAZ_ADLARI)
    if yeni:
        ihlaller.append(
            "🔴 CIRCIR KIRILDI — taban listesinde OLMAYAN beyansız para yüzeyi "
            f"doğdu ({len(yeni)}): {', '.join(yeni)}"
        )
    if len(capraz_acik) > CAPRAZ_TABANI:
        ihlaller.append(
            f"🔴 CIRCIR KIRILDI — çapraz-dosya açık {CAPRAZ_TABANI} → {len(capraz_acik)}."
        )

    if ihlaller:
        print(f"🔴 SİMÜLE ÇERÇEVE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print(f"\n   ⓘ sayım: rota hedefi {len(hedefler)} · gövdesinde para basan "
              f"{govde_para} · çapraz-dosya açık {len(capraz_acik)}")
        return 1

    print("✅ SİMÜLE ÇERÇEVE TEMİZ")
    print(f"   · rota hedefi {len(hedefler)} (yuzeyler.json rota sınıfı {len(rota_adlari)} "
          "ile çapraz doğrulandı)")
    print(f"   · gövdesinde para basan {govde_para} — HEPSİ beyanı GÖVDEDE taşıyor")
    print(f"   · çapraz-dosya açık borç {len(capraz_acik)}/{CAPRAZ_TABANI}"
          + (f" ({', '.join(sorted(capraz_acik))})" if capraz_acik else ""))
    print("   · sunum ekleri (.sheet/.alert/.dialog) gövdeden SÖKÜLDÜ · yorumlar SÖKÜLDÜ")
    if len(capraz_acik) < CAPRAZ_TABANI:
        print(f"   ✅ BORÇ ERİDİ: {CAPRAZ_TABANI} → {len(capraz_acik)}. CAPRAZ_TABANI ve "
              "CAPRAZ_ADLARI güncellensin (cırcır ancak sıkılırsa cırcırdır).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
