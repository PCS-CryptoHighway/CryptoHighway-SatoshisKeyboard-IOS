#!/usr/bin/env python3
"""X403 · KAPATMA ONAYI: PİYASA «TÜMÜNÜ KAPAT» PRO'NUN SAYFASINI AÇAR (2026-11-17 · Onay 294 Kalem 3 + Onay 295 Ş1)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2017 A'2a gözlemi: Piyasa'daki «Tümünü Kapat» onay sormadan bütün açık pozisyonları kapatıyordu
(`DELETE /active-intel/close-all`), Pro'daki ACTION · TÜMÜNÜ KAPAT aynı eylem için onay sayfası açıyor. Aynı rol,
iki davranış; geri alınamaz toplu eylem (D4 «Irreversible actions. Talk to human.»). Onay 294: Pro'nun sayfası
paylaşılan bir görünüme taşınır (onay eylemi dışarıdan), Piyasa «Tümünü Kapat» onu açar; Pro piksel aynı, yeni bayt
yok. Onay 295 § 5 Ş1: sayfadaki sayı sunucunun kapatacağı küme (`signalLocked != true`, tam liste; 20'şer sayfa).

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
  P5 · DOKUNULMAZ (3.c)   — Short / Long tuşları ve «Tümünü» tuşunun kapalı hâli bugünkü gibi.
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

YASALAR = {
    "P1": "Pro'nun sayfası tek gövde, Pro aynen",
    "P2": "«Tümünü Kapat» onaysız kapatmaz",
    "P3": "Piyasa aynı sayfayı aynı sunumla açar",
    "P4": "sayfadaki sayı = sunucunun kapatacağı küme",
    "P5": "Short / Long ve kapalı hâl aynen",
}
ANAHTARLAR = ['baslik: AppLocale.t("terminal.realizeAll")', 'sayiAdi: AppLocale.t("terminal.openPositions")',
              'AppLocale.plural("positions.closeAll.body"', 'onayMetni: AppLocale.t("etiket.realizeAllConfirm")',
              'suruyorMetni: AppLocale.t("etiket.realizing")', 'pnl: realTimeVM.unrealizedPnl,',
              'pnlBilinen: realTimeVM.unrealizedPnlBilinen,', 'pnlAn: realTimeVM.unrealizedPnlAn,',
              'kapaniyor: positionsVM.isClosingAllPositions,', 'hataVar: positionsVM.closeAllPositionsError != nil']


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


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        sayfa = kodsuz(SAYFA.read_text(encoding="utf-8"))
        pro = kodsuz(PRO.read_text(encoding="utf-8"))
        piyasa = kodsuz(PIYASA.read_text(encoding="utf-8"))
        pvm = kodsuz(PVM.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"⚪ V1 ÖLÇÜLEMEDİ — {e}")
        return 2

    # P1 · tek gövde
    if "struct SKKapatOnaySayfasi: View {" not in sayfa:
        yasa["V1"].append("SKKapatOnaySayfasi bulunamadı")
    for parca in ('AppLocale.t("pro.closeAll.heldTitle")', 'AppLocale.t("pro.closeAll.heldBody")',
                  "title: kapaniyor ? suruyorMetni : onayMetni", "onayla()",
                  ".skPnlYasi(an: pnlAn, hiza: .trailing)", "P1XSymbol.isaretliDolar("):
        if parca not in sayfa:
            yasa["P1"].append(f"paylaşılan sayfada `{parca}` yok")
        if parca in pro and parca != "P1XSymbol.isaretliDolar(":
            yasa["P1"].append(f"CryptoView gövdeyi kendi çiziyor (`{parca}`)")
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
                     r"\s*\{\s*realizeSheet\s*\.presentationDetents\(\[\.medium\]\)\s*\.presentationDragIndicator\(\.visible\)", pro):
        yasa["P1"].append("Pro sunumu (`.medium`, tutamak, onDismiss) değişmiş")
    if ".disabled(kapaniyor || sayi == nil)" not in sayfa:
        yasa["P4"].append("onay düğmesi sürerken / sayı bilinmezken kapanmıyor")
    if 'Text(verbatim: sayi.map { "\\($0)" } ?? "—")' not in sayfa:
        yasa["P4"].append("bilinmeyen sayı «—» basılmıyor")

    # P2 · onay şart
    cb = govde(piyasa, "private func closeButton(direction: TradeDirection?, text: String) -> some View {")
    kp = govde(piyasa, "private func kapat(direction: TradeDirection?) {")
    if not cb or not kp:
        yasa["V1"].append("closeButton / kapat bulunamadı")
    else:
        if not re.search(r"if direction == nil \{\s*kapatOnayi = \.tumu\s*\} else \{\s*kapat\(direction: direction\)\s*\}", cb):
            yasa["P2"].append("«Tümünü Kapat» dokunuşu onay sayfasını açmıyor")
        if "closeAllPositions" in cb:
            yasa["P2"].append("tuş doğrudan kapatıyor")
        if not re.search(r"positionsVM\.closeAllPositions \{\s*kapatOnayi = nil", kp):
            yasa["P2"].append("başarıda onay sayfası kapanmıyor")
    disari = piyasa.replace(kp, "") if kp else piyasa
    if re.search(r"closeAllPositions\s*\{", disari) or re.search(r"closeAllPositions\(\s*\)", disari):
        yasa["P2"].append("Piyasa'da `kapat(direction:)` dışında yönsüz kapatma var")
    ks = govde(piyasa, "private func kapatOnaySayfasi(_ onay: KapatOnayi) -> some View {")
    if not ks:
        yasa["V1"].append("kapatOnaySayfasi bulunamadı")
    else:
        c = cagri(ks)
        if not re.search(r"\)\s*\{\s*kapat\(direction: nil\)\s*\}", c):
            yasa["P2"].append("sayfanın onay eylemi `kapat(direction: nil)` değil")
        # P3 · aynı sayfa
        for a in ANAHTARLAR:
            if a not in c:
                yasa["P3"].append(f"Piyasa sayfası `{a}` geçirmiyor")
        # P4 · sayı
        if "let kume = kapanacaklar(nil)" not in ks or "sayi: kume?.count," not in c \
                or 'govde: kume.map { AppLocale.plural("positions.closeAll.body", $0.count) },' not in c:
            yasa["P4"].append("sayı / gövde sunucunun kapatacağı kümeden değil")
    if not re.search(r"\.sheet\(\s*item: \$kapatOnayi,\s*onDismiss: \{\s*positionsVM\.closeAllPositionsError = nil\s*\}\s*\)"
                     r"\s*\{\s*onay in\s*kapatOnaySayfasi\(onay\)\s*\.presentationDetents\(\[\.medium\]\)\s*"
                     r"\.presentationDragIndicator\(\.visible\)", piyasa):
        yasa["P3"].append("Piyasa sunumu `.medium` + tutamak + onDismiss hata temizliği değil")
    kc = govde(piyasa, "private func kapanacaklar(_ direction: TradeDirection?) -> [Position]? {")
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
    if not re.search(r"\.onAppear \{ tumListeyiYukle\(\) \}\s*\.onChange\(of: positionsVM\.openPositions\.count\) \{ tumListeyiYukle\(\) \}", piyasa):
        yasa["P4"].append("sayfa açılınca / yeni sayfa gelince kalan sayfalar yüklenmiyor")
    ty = govde(piyasa, "private func tumListeyiYukle() {")
    if 'positionsVM.loadMorePositions(targetStatus: "OPEN", mode: "MARKET")' not in ty:
        yasa["P4"].append("kalan sayfa OPEN / MARKET yüklenmiyor")

    # P5 · dokunulmaz
    for satir in ('closeButton(direction: .short, text: AppLocale.t("market.close.short"))',
                  'closeButton(direction: .long, text: AppLocale.t("market.close.long"))',
                  'closeButton(direction: nil, text: AppLocale.t("market.close.all"))'):
        if satir not in piyasa:
            yasa["P5"].append(f"tuş satırı değişmiş: {satir}")
    if cb and (".disabled(positionsVM.openPositions.isEmpty)" not in cb
               or ".opacity(positionsVM.openPositions.isEmpty ? 0.2 : 1.0)" not in cb):
        yasa["P5"].append("tuşların kapalı hâli değişmiş")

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
