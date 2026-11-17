#!/usr/bin/env python3
"""X403 · KAPATMA ONAYI: PİYASA «TÜMÜNÜ KAPAT» PRO'NUN SAYFASINI AÇAR (2026-11-17 · Onay 294 Kalem 3 + Onay 295 Ş1)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2017 A'2a gözlemi: Piyasa'daki «Tümünü Kapat» onay sormadan bütün açık pozisyonları kapatıyordu
(`DELETE /active-intel/close-all`), Pro'daki ACTION · TÜMÜNÜ KAPAT aynı eylem için onay sayfası açıyor. Aynı rol,
iki davranış; geri alınamaz toplu eylem (D4 «Irreversible actions. Talk to human.»). Onay 294: Pro'nun sayfası
paylaşılan bir görünüme taşınır (onay eylemi dışarıdan), Piyasa «Tümünü Kapat» onu açar; taşımada Pro piksel aynıydı,
yeni bayt yok. X411 (son tarama ✗5, rol kuralı): tablonun adı 14 → 12 (`.satirMetni`), değeri 14 → 18 (`.buyukDeger`)
— Pro'da da görünür; baytlar aynı. Onay 295 § 5 Ş1: sayfadaki sayı sunucunun kapatacağı küme (`signalLocked != true`, tam liste; 20'şer sayfa).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  P1 · TEK GÖVDE          — `SKKapatOnaySayfasi` var; `CryptoView` gövdeyi kendi çizmez (başlık / hata bandı /
                            onay düğmesi yalnız paylaşılan dosyada); `realizeSheet` sayfayı Pro'nun beş anahtarı
                            ve `realTimeVM` uPnL üçlüsüyle çağırır; Pro sunumu (`.medium`, onDismiss hata temizliği) aynen.
  P2 · ONAY ŞART          — Piyasa'da yönsüz `closeAllPositions {` yalnız `kapat(direction:)` içinde; «Tümünü Kapat»
                            (`direction == nil`) dokunuşu `kapatOnayi = .tumu` yapar, doğrudan kapatmaz; sayfanın
                            eylemi `kapat(direction: nil)`; başarıda sayfa kapanır (`kapatOnayi = nil`).
  P3 · AYNI SAYFA         — Piyasa sayfası aynı beş anahtar + `realTimeVM` üçlüsü; sunum `.medium` + tutamak; onDismiss
                            `closeAllPositionsError = nil`.
  P4 · SAYI = KAPANAN (Ş1) — sayı ve gövde `kapanacaklar(nil)`dan: `signalLocked != true` süzgeci; liste tam değilken
                            (`canLoadMoreOpen`) `nil` → «—» + onay kapalı (`.disabled(kapaniyor || sayi == nil)`);
                            `canLoadMoreOpen` yayınlanır; sayfa açılınca + satır sayısı değişince kalan sayfalar yüklenir.
  P5 · KAPALI HÂL (295 Ş2) — tuş satırları aynen; «Tümünü» kapısı bugünkü (`openPositions.isEmpty`); yön tuşu o yönde
                            kilitsiz pozisyon yokken kapalı (`yonKapali`; liste tam değilken bilinmeyen «0» sayılmaz);
                            sayfanın onayı 0 pozisyonla kapalı.
  P6 · YÖN SAYFASI (295 U4) — Short / Long dokunuşu `kapatOnayi = .yon(direction)`; sayfa `market.closeSide.*` sözleriyle
                            (literal anahtar), sayı / gövde `kapanacaklar(d)`, eylem `kapat(direction: d)`; başarıda kapanır.
  P7 · YÖN uPnL (295 Ş3)  — `yonPnl`: liste bilinmezse ya da bir satır `Double(pnlUsd)` okunamazsa «—» (bilinen false);
                            toplam P1X (sayfa `P1XSymbol` ile basar); an = satırların en eskisi (`anlar.min()`).
  P8 · BAYTLAR (295 § 1.2) — dokuz anahtarın 26 baytı sha256[:12] ile okurun tablosuna eşit (EN + TR, `.strings` +
                            `.stringsdict`); `TR_ONE_114` iki yeni gövdeyi taşır (Ş4).
  V1 · ÖLÇÜLEMEDİ        — dosya okunamadı / çapa yok.

Mutasyon: `python3 tools/numbers/x403_kapat_onay_mutasyon.py`. Kök: `SK_X403K_KOK` (mutasyon kopyası).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X403K_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAYFA = UYG / "View/Main/Terminal/SKKapatOnaySayfasi.swift"
PRO = UYG / "View/Main/Terminal/CryptoView.swift"
PIYASA = UYG / "View/Main/Market/Market.swift"
PVM = UYG / "ViewModel/PositionsViewModel.swift"
TUS = UYG / "View/Main/Market/PiyasaKapatTuslari.swift"

YASALAR = {
    "P1": "Pro'nun sayfası tek gövde, Pro aynen",
    "P2": "«Tümünü Kapat» onaysız kapatmaz",
    "P3": "Piyasa aynı sayfayı aynı sunumla açar",
    "P4": "sayfadaki sayı = sunucunun kapatacağı küme",
    "P5": "boş yönün tuşu kapalı, Tümünü kapısı aynen",
    "P6": "Short / Long kendi onay sayfasını açar",
    "P7": "yön uPnL kapıları",
    "P8": "Onay 295 baytları",
}
ANAHTARLAR = ['baslik: AppLocale.t("terminal.realizeAll")', 'sayiAdi: AppLocale.t("terminal.openPositions")',
              'AppLocale.plural("positions.closeAll.body"', 'onayMetni: AppLocale.t("etiket.realizeAllConfirm")',
              'suruyorMetni: AppLocale.t("etiket.realizing")', 'pnl: realTimeVM.unrealizedPnl,',
              'pnlBilinen: realTimeVM.unrealizedPnlBilinen,', 'pnlAn: realTimeVM.unrealizedPnlAn,',
              'isClosingAll: positionsVM.isClosingAllPositions,', 'hataVar: positionsVM.closeAllPositionsError != nil']


def kodsuz(t: str) -> str:
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i + len(imza) - 1)
    derin = 0
    for k in range(j, len(kaynak)):
        derin += {"{": 1, "}": -1}.get(kaynak[k], 0)
        if derin == 0:
            return kaynak[j:k + 1]
    return ""


def cagri(kaynak: str) -> str:
    """İlk `SKKapatOnaySayfasi(` çağrısının argüman listesi + izleyen kapanış bloğu."""
    i = kaynak.find("SKKapatOnaySayfasi(")
    if i < 0:
        return ""
    j = kaynak.find(")", i)
    derin = 0
    for k in range(i + len("SKKapatOnaySayfasi"), len(kaynak)):
        derin += {"(": 1, ")": -1}.get(kaynak[k], 0)
        if derin == 0:
            j = k
            break
    sonra = govde(kaynak[j:], ")")
    return kaynak[i:j + 1] + sonra


# Onay 295 § 1.2 — (dosya, anahtar[, çoğul dalı]) → sha256(UTF-8)[:12]
BAYT_STR = {
    ("en", "market.closeSide.title.short"): "9ccf513b248b", ("tr", "market.closeSide.title.short"): "8bf9bde3198d",
    ("en", "market.closeSide.title.long"): "d42e42e0833e", ("tr", "market.closeSide.title.long"): "fac6c38e65de",
    ("en", "market.closeSide.openPositions.short"): "81c760f9cef9", ("tr", "market.closeSide.openPositions.short"): "3790e0b67121",
    ("en", "market.closeSide.openPositions.long"): "1bba5015c067", ("tr", "market.closeSide.openPositions.long"): "54c2e2636dbf",
    ("en", "market.closeSide.confirm.short"): "6036a3b0cbb6", ("tr", "market.closeSide.confirm.short"): "ea6d6525b5b4",
    ("en", "market.closeSide.confirm.long"): "1c52d530e05f", ("tr", "market.closeSide.confirm.long"): "f034e7d7fd23",
    ("en", "market.closeSide.closing"): "8b00b3201a3c", ("tr", "market.closeSide.closing"): "e4560c7791c8",
}
BAYT_SD = {
    ("en", "market.closeSide.body.short"): ("3aff7af43970", "507ab3e4ad76", "5511bdc49e87"),
    ("en", "market.closeSide.body.long"): ("3aff7af43970", "08eddbc8e4c9", "5d48d78a3b7f"),
    ("tr", "market.closeSide.body.short"): ("72ae4fe486cc", "0cdeea39dbdc", "efc5d0c68271"),
    ("tr", "market.closeSide.body.long"): ("72ae4fe486cc", "83d60933255b", "4fa8e1a6682a"),
}


def baytlar() -> list[str]:
    import hashlib
    import plistlib
    h = lambda s: hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]
    hata = []
    for dil in ("en", "tr"):
        try:
            st = (UYG / f"Localization/{dil}.lproj/Localizable.strings").read_text(encoding="utf-8")
            sd = plistlib.loads((UYG / f"Localization/{dil}.lproj/Localizable.stringsdict").read_bytes())
        except (OSError, ValueError) as e:
            return [f"{dil} sözlük okunamadı: {e}"]
        for (d, k), sha in BAYT_STR.items():
            if d != dil:
                continue
            m = re.findall(r'^"' + re.escape(k) + r'" = "(.*)";$', st, re.M)
            if len(m) != 1:
                hata.append(f"{dil} {k}: {len(m)} satır (1 olmalı)")
            elif h(m[0]) != sha:   # dokuz anahtarda kaçış dizisi yok (§ 1.2)
                hata.append(f"{dil} {k}: bayt {h(m[0])} ≠ {sha}")
        for (d, k), (f, one, other) in BAYT_SD.items():
            if d != dil:
                continue
            e = sd.get(k)
            if not e:
                hata.append(f"{dil} {k}: stringsdict girişi yok")
                continue
            p = e.get("p", {})
            for ad, deger, sha in (("biçim", e.get("NSStringLocalizedFormatKey", ""), f), ("one", p.get("one", ""), one),
                                   ("other", p.get("other", ""), other)):
                if h(deger) != sha:
                    hata.append(f"{dil} {k} {ad}: {h(deger)} ≠ {sha}")
    try:
        ec = (KOK / "tools/i18n/en_cogul_guard.py").read_text(encoding="utf-8")
        for k in ("market.closeSide.body.short", "market.closeSide.body.long"):
            if f'("Localizable", "{k}", "p"): "count=1 «tümünü» taşımaz (KARAR 114 b · Onay 295)"' not in ec:
                hata.append(f"en_cogul TR_ONE_114 `{k}` istisnası yok (Ş4)")
    except OSError as e:
        hata.append(f"en_cogul okunamadı: {e}")
    return hata


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        sayfa = kodsuz(SAYFA.read_text(encoding="utf-8"))
        pro = kodsuz(PRO.read_text(encoding="utf-8"))
        piyasa = kodsuz(PIYASA.read_text(encoding="utf-8"))
        tus = kodsuz(TUS.read_text(encoding="utf-8"))
        pvm = kodsuz(PVM.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"⚪ V1 ÖLÇÜLEMEDİ — {e}")
        return 2

    # P1 · tek gövde (Pro aynen)
    if "struct SKKapatOnaySayfasi: View {" not in sayfa:
        yasa["V1"].append("SKKapatOnaySayfasi bulunamadı")
    for parca in ('AppLocale.t("pro.closeAll.heldTitle")', 'AppLocale.t("pro.closeAll.heldBody")',
                  "title: isClosingAll ? suruyorMetni : onayMetni", "onayla()",
                  ".skPnlYasi(an: pnlAn, hiza: .trailing)", "P1XSymbol.isaretliDolar(", "DoctrineAtmosphere("):
        if parca not in sayfa:
            yasa["P1"].append(f"paylaşılan sayfada `{parca}` yok")
    for parca in ('AppLocale.t("pro.closeAll.heldTitle")', "title: isClosingAll", "onayla()"):
        if parca in pro or parca in tus:
            yasa["P1"].append(f"gövde paylaşılan sayfa dışında çiziliyor (`{parca}`)")
    if not re.search(r"func skKapatSayfaSunumu\(\) -> some View \{\s*self\s*\.presentationDetents\(\[\.medium\]\)\s*"
                     r"\.presentationDragIndicator\(\.visible\)\s*\.presentationBackground \{ DoctrineAtmosphere\(", sayfa):
        yasa["P1"].append("ortak sunum `.medium` + tutamak + doktrin zemini değil")
    rs = govde(pro, "private var realizeSheet: some View {")
    if not rs:
        yasa["V1"].append("CryptoView.realizeSheet bulunamadı")
    else:
        c = cagri(rs)
        for a in ANAHTARLAR:
            if a not in c:
                yasa["P1"].append(f"Pro sayfası `{a}` geçirmiyor")
        if "sayi: count," not in c or "let count = positionsVM.openPositions.count" not in rs:
            yasa["P1"].append("Pro'nun sayısı değişmiş (bugünkü `openPositions.count`; Pro ayrı kalem)")
        if "positionsVM.closeAllPositions {" not in c or "showRealizeSheet = false" not in c:
            yasa["P1"].append("Pro'nun onay eylemi değişmiş")
    if not re.search(r"isPresented: \$showRealizeSheet,\s*onDismiss: \{\s*positionsVM\.closeAllPositionsError = nil\s*\}\s*\)"
                     r"\s*\{\s*realizeSheet\s*\.skKapatSayfaSunumu\(\)", pro):
        yasa["P1"].append("Pro sunumu (ortak sunum, onDismiss hata temizliği) değişmiş")
    if not re.search(r"\.disabled\(isClosingAll \|\| !sayimReady\)", sayfa):
        yasa["P4"].append("onay düğmesi sürerken / sayı bilinmezken kapanmıyor")
    if "private var sayimReady: Bool { (sayi ?? 0) > 0 }" not in sayfa:
        yasa["P5"].append("sayfa sayı bilinmezken ya da 0 iken onaylanabiliyor (Ş1 / Ş2)")
    if 'Text(verbatim: sayi.map { "\\($0)" } ?? "—")' not in sayfa:
        yasa["P4"].append("bilinmeyen sayı «—» basılmıyor")

    # P2 · onay şart (tuşlar kendi tipinde, tek yuva)
    if piyasa.count("PiyasaKapatTuslari { yon, bitti in kapat(direction: yon, bitti: bitti) }") != 1:
        yasa["P2"].append("Piyasa kapatma tuşlarını `PiyasaKapatTuslari` ile çizmiyor")
    if "closeButton(" in piyasa:
        yasa["P2"].append("Piyasa'da onaysız kapatma tuşu kaldı")
    cb = govde(tus, "private func closeButton(direction: TradeDirection?, text: String) -> some View {")
    kp = govde(piyasa, "private func kapat(direction: TradeDirection?, bitti: @escaping () -> Void) {")
    if not cb or not kp:
        yasa["V1"].append("closeButton / kapat bulunamadı")
    else:
        if not re.search(r"if let direction \{\s*kapatOnayi = \.yon\(direction\)\s*\} else \{\s*kapatOnayi = \.tumu\s*\}", cb):
            yasa["P2"].append("«Tümünü Kapat» dokunuşu onay sayfasını açmıyor")
            yasa["P6"].append("Short / Long dokunuşu yön sayfasını açmıyor")
        if "closeAllPositions" in cb or "kapat(" in cb:
            yasa["P2"].append("tuş doğrudan kapatıyor")
        if not re.search(r"positionsVM\.closeAllPositions \{\s*bitti\(\)", kp):
            yasa["P2"].append("başarıda «Tümünü» sayfası kapanmıyor")
        if not re.search(r"positionsVM\.closeAllPositions\(side: side\) \{\s*bitti\(\)", kp):
            yasa["P6"].append("yön kapatması başarıda sayfayı kapatmıyor")
    disari = piyasa.replace(kp, "") if kp else piyasa
    if re.search(r"closeAllPositions\s*[({]", disari) or re.search(r"closeAllPositions\s*[({]", tus):
        yasa["P2"].append("`Market.kapat` dışında kapatma çağrısı var")
    ks = govde(tus, "private func kapatOnaySayfasi(_ onay: KapatOnayi) -> some View {")
    if not ks:
        yasa["V1"].append("kapatOnaySayfasi bulunamadı")
    else:
        tumu = ks.split("case .yon(let d):")[0]
        c = cagri(tumu)
        if not re.search(r"\)\s*\{\s*kapat\(nil\) \{ kapatOnayi = nil \}\s*\}", c):
            yasa["P2"].append("«Tümünü» sayfasının eylemi `kapat(nil)` + kapanış değil")
        # P3 · aynı sayfa (sözler + kapılar Pro'yla aynı; uPnL üçlüsü P4'te: kilitsiz kümeden)
        for a in ANAHTARLAR:
            if a.startswith("pnl"):
                continue
            if a not in c:
                yasa["P3"].append(f"Piyasa sayfası `{a}` geçirmiyor")
        # P4 · 36. denetim şart 3: «Tümünü» uPnL'i sayıyla AYNI kümeden (Onay 295 § 5), Ş3 kapılarıyla
        if "let ozet = Self.yonPnl(kume)" not in tumu or "pnl: ozet.pnl," not in c \
                or "pnlBilinen: ozet.bilinen," not in c or "pnlAn: ozet.an," not in c:
            yasa["P4"].append("«Tümünü» uPnL'i kilitsiz kümeden değil (hesap toplamı kilitli satırı da sayar)")
        if "realTimeVM" in tus:
            yasa["P4"].append("Piyasa kapatma tipi hesap toplamını (realTimeVM) okuyor")
        # P4 · sayı
        if "let kume = kapanacaklar(nil)" not in tumu or "sayi: kume?.count," not in c \
                or 'govde: kume.map { AppLocale.plural("positions.closeAll.body", $0.count) },' not in c:
            yasa["P4"].append("sayı / gövde sunucunun kapatacağı kümeden değil")
    if tus.count(".sheet(") != 1 or not re.search(
            r"\.sheet\(\s*item: \$kapatOnayi,\s*onDismiss: \{\s*positionsVM\.closeAllPositionsError = nil\s*\}\s*\)"
            r"\s*\{\s*onay in\s*kapatOnaySayfasi\(onay\)\s*\.skKapatSayfaSunumu\(\)", tus):
        yasa["P3"].append("Piyasa sunumu tek yuva + ortak sunum + onDismiss hata temizliği değil")
    kc = govde(tus, "private func kapanacaklar(_ direction: TradeDirection?) -> [Position]? {")
    if not kc:
        yasa["V1"].append("kapanacaklar bulunamadı")
    else:
        if "guard !positionsVM.canLoadMoreOpen else { return nil }" not in kc:
            yasa["P4"].append("liste tam değilken sayı bilinir sayılıyor")
        if "p.signalLocked != true" not in kc:
            yasa["P4"].append("sinyale kilitli satır sayılıyor (sunucu onu kapatmaz)")
        if "resolveDirection(direction: p.direction, side: p.side) == direction" not in kc:
            yasa["P4"].append("yön süzgeci SideFormatter'dan değil")
    if "@Published private(set) var canLoadMoreOpen = true" not in pvm:
        yasa["P4"].append("`canLoadMoreOpen` yayınlanmıyor (son boş sayfada sayfa «—»da kalır)")
    if not re.search(r"\.onAppear \{ tumListeyiYukle\(\) \}\s*\.onChange\(of: positionsVM\.openPositions\.count\) \{ tumListeyiYukle\(\) \}", tus):
        yasa["P4"].append("sayfa açılınca / yeni sayfa gelince kalan sayfalar yüklenmiyor")
    ty = govde(tus, "private func tumListeyiYukle() {")
    if 'positionsVM.loadMorePositions(targetStatus: "OPEN", mode: "MARKET")' not in ty:
        yasa["P4"].append("kalan sayfa OPEN / MARKET yüklenmiyor")

    # P5 · kapalı hâl
    for satir in ('closeButton(direction: .short, text: AppLocale.t("market.close.short"))',
                  'closeButton(direction: .long, text: AppLocale.t("market.close.long"))',
                  'closeButton(direction: nil, text: AppLocale.t("market.close.all"))'):
        if tus.count(satir) != 1:
            yasa["P5"].append(f"tuş satırı değişmiş: {satir}")
    if cb and (".disabled(yondekiler(direction).isEmpty)" not in cb or ".opacity(yondekiler(direction).isEmpty ? 0.2 : 1.0)" not in cb):
        yasa["P5"].append("tuşların kapalı hâli Ş2 değil")
    yk = govde(tus, "private func yondekiler(_ direction: TradeDirection?) -> [Position] {")
    if not re.search(r"guard let direction else \{ return positionsVM\.openPositions \}\s*"
                     r"if positionsVM\.canLoadMoreOpen && !positionsVM\.openPositions\.isEmpty \{ return positionsVM\.openPositions \}\s*"
                     r"return kapanacaklar\(direction\) \?\? \[\]", yk):
        yasa["P5"].append("yondekiler: Tümünü kapısı aynen / boş yön kapalı / bilinmeyen sayı açık kuralı değil")

    # P6 · yön sayfası
    m = re.search(r"case \.yon\(let d\):(.*)", ks or "", re.S)
    if not m:
        yasa["P6"].append("kapatOnaySayfasi'nda yön dalı yok")
    else:
        yd = m.group(1)
        for parca in ('let kume = kapanacaklar(d)', 'let ozet = Self.yonPnl(kume)',
                      'baslik: d.isShort ? AppLocale.t("market.closeSide.title.short") : AppLocale.t("market.closeSide.title.long"),',
                      'sayiAdi: d.isShort ? AppLocale.t("market.closeSide.openPositions.short") : AppLocale.t("market.closeSide.openPositions.long"),',
                      'sayi: kume?.count,',
                      'd.isShort ? AppLocale.plural("market.closeSide.body.short", $0.count)',
                      ': AppLocale.plural("market.closeSide.body.long", $0.count)',
                      'pnl: ozet.pnl,', 'pnlBilinen: ozet.bilinen,', 'pnlAn: ozet.an,',
                      'onayMetni: d.isShort ? AppLocale.t("market.closeSide.confirm.short") : AppLocale.t("market.closeSide.confirm.long"),',
                      'suruyorMetni: AppLocale.t("market.closeSide.closing"),',
                      'isClosingAll: positionsVM.isClosingAllPositions,', 'hataVar: positionsVM.closeAllPositionsError != nil'):
            if parca not in yd:
                yasa["P6"].append(f"yön sayfasında `{parca}` yok")
        if not re.search(r"\)\s*\{\s*kapat\(d\) \{ kapatOnayi = nil \}\s*\}", yd):
            yasa["P6"].append("yön sayfasının eylemi `kapat(d)` + kapanış değil")

    # P7 · yön uPnL kapıları
    yp = govde(tus, "static func yonPnl(_ kume: [Position]?) -> (pnl: Decimal, bilinen: Bool, an: TimeInterval?) {")
    for parca, neden in (("guard let kume else { return (0, false, nil) }", "liste bilinmezken «—» değil"),
                         ("guard let d = Double(p.pnlUsd) else { return (0, false, nil) }", "okunamayan satır toplamı «—» yapmıyor"),
                         ("toplam += d", "toplam satır PnL'inden değil"),
                         ("kume.compactMap { PnlYas.an($0.pnlAsOf) }", "an satırlardan değil"),
                         ("return (Decimal(toplam), true, anlar.min())", "an en eski satırın anı değil / birim dönüşümü")):
        if parca not in yp:
            yasa["P7"].append(neden)
    if re.search(r"compactMap \{ Double\(\$0\.pnlUsd\) \}", yp):
        yasa["P7"].append("compactMap sessiz toplamı sayfaya giriyor")

    # P8 · baytlar
    yasa["P8"].extend(baytlar())

    kirmizi = [k for k, v in yasa.items() if v and k != "V1"]
    for k in YASALAR:
        if yasa[k]:
            print(f"🔴 {k} {YASALAR[k]}")
            for s in yasa[k]:
                print(f"     · {s}")
        else:
            print(f"✓ {k} {YASALAR[k]}")
    if yasa["V1"]:
        print("⚪ V1 ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"     · {s}")
        return 2
    print("🟢 x403_kapat_onay temiz (tek gövde · Tümünü onay ister · sayı = kapanacak küme)" if not kirmizi
          else "🔴 x403_kapat_onay KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
