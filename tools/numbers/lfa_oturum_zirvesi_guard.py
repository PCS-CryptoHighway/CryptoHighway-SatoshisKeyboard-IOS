#!/usr/bin/env python3
"""LFA OTURUM ZİRVESİ NÖBETİ (2026-09-05, HAT ⑱ · 20.30)

Ölçüldü (prod, 2669 lfa_session_end): `peak` alanı 77/77 install'da hiç düşmüyordu (cihaz rekoru gönderiliyordu,
oturum zirvesi değil) ve `min(·, 99_999_999)` kırpması ≥1e8 rekorlu 12 cihazı 2388 satır boyunca aynı sayıya dondurdu.

Korunanlar:
  1. LFAPlayView: `sessionPeak` rekorla TOHUMLANMAZ (`= lastComboValue`; `runningPeak`/`senseiRememberedPeak` değil),
     `onChange(rawCombo)`de güncellenir, `lfaSessionEnd(sessionPeak: sessionPeak, record: runningPeak)` ile gider.
  2. FunnelTelemetry.lfaSessionEnd: kırpma sabiti (`99_999_999`) YOK; props `peak` (oturum) · `rec` (rekor) · `tier` (ComboTier) · `v`.
  3. `lfaPeakCombo` yazıcısı TAM 2 (LFAPlayView.onDisappear + LFAOmegatsuResultHost flush) — üçüncü açılmaz
     (`combo_merdiveni_sicili_guard` ile aynı kural); mekanik satırları (`runningPeak` tohumlama + geri yazım) yerinde.

Mutasyon: `sessionPeak = lastComboValue` → `= runningPeak` ⇒ 🔴 · kırpma geri ⇒ 🔴 · çağrı `sessionPeak: runningPeak` ⇒ 🔴 ·
üçüncü `set(…, forKey: "lfaPeakCombo")` ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
PLAY = APP / "View/Main/Game/LFAPlayView.swift"
FUN = APP / "Service/FunnelTelemetry.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    d, k = 0, j
    while k < len(kaynak):
        if kaynak[k] == "{": d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0: return kaynak[j:k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    for p in (PLAY, FUN):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}"); return 1
    play, fun = (yorumsuz(p.read_text(encoding="utf-8")) for p in (PLAY, FUN))
    hata = []

    # 1. LFAPlayView
    if "@State private var sessionPeak: Int = 0" not in play:
        hata.append("LFAPlayView.sessionPeak yok")
    if "sessionPeak = lastComboValue" not in play:
        hata.append("sessionPeak giriş combosundan tohumlanmıyor (rekor sızar)")
    if re.search(r"sessionPeak\s*=\s*(runningPeak|senseiRememberedPeak|max\()", play):
        hata.append("sessionPeak REKORLA tohumlanıyor — oturum zirvesi değil (20.30 sınıfı)")
    if "if v > sessionPeak { sessionPeak = v }" not in play:
        hata.append("onChange(rawCombo) sessionPeak'i güncellemiyor")
    if "lfaSessionEnd(sessionPeak: sessionPeak, record: runningPeak)" not in play:
        hata.append("lfaSessionEnd çağrısı (sessionPeak, runningPeak) değil")
    # mekanik satırları yerinde (bit-for-bit değilse mühür ihlali şüphesi)
    for satir in ("runningPeak = max(lastComboValue, senseiRememberedPeak)",
                  "if v > runningPeak { runningPeak = v }",
                  'if runningPeak > UserDefaults.standard.integer(forKey: "lfaPeakCombo") {'):
        if satir not in play:
            hata.append(f"Sensei Memory satırı değişmiş: {satir[:50]}…")

    # 2. FunnelTelemetry
    g = govde(fun, "func lfaSessionEnd(")
    if not g:
        hata.append("FunnelTelemetry.lfaSessionEnd yok (vakum)")
    else:
        if "99_999_999" in g or "99999999" in g:
            hata.append("lfaSessionEnd kırpma sabiti geri gelmiş (donma)")
        for alan in ('"peak": String(max(0, sessionPeak))', '"rec": String(max(0, record))',
                     '"tier": String(ComboTier.forCombo(max(0, record)).rawValue)', '"v": "3"'):
            if alan not in g:
                hata.append(f"zarf alanı yok: {alan.split(':')[0]}")
    if "func lfaSessionEnd(sessionPeak: Int, record: Int)" not in fun:
        hata.append("lfaSessionEnd imzası (sessionPeak:record:) değil")

    # 3. lfaPeakCombo yazıcı sayısı == 2
    yazicilar = []
    for p in APP.rglob("*.swift"):
        m = yorumsuz(p.read_text(encoding="utf-8"))
        n = len(re.findall(r'\.set\([^)]*forKey:\s*"lfaPeakCombo"\)', m))
        if n:
            yazicilar.append((str(p.relative_to(APP)), n))
    toplam = sum(n for _, n in yazicilar)
    if toplam != 2:
        hata.append(f"lfaPeakCombo yazıcısı {toplam} (beklenen 2): {yazicilar}")

    if hata:
        print(f"🔴 LFA OTURUM ZİRVESİ NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print("✅ LFA OTURUM ZİRVESİ NÖBETİ TEMİZ — oturum zirvesi rekordan ayrı · kırpma yok · tier sınıfı · yazıcı 2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
