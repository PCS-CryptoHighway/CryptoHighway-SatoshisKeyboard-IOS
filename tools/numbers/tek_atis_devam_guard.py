#!/usr/bin/env python3
"""TEK-ATIŞ DEVAM NÖBETİ (2026-09-06, HAT ㉘ · 20.47)

🔴 CANLI ÇÖKME, KAYDI ELDE. Reader'ın telefonundan çekilen 21 çökme kaydının **8'i**
(2'si RELEASE = gerçek oyuncu kurulumu) tek bir yerdeydi:
    libswiftCore `_assertionFailure` ← `CheckedContinuation.resume(returning:)`
    ← `closure #1 … in RealTimeService.sendPing()` (thread: com.apple.NSURLSession-delegate)
`URLSessionWebSocketTask.sendPing`in tamamlayıcısı BİRDEN FAZLA kez çağrıldı ve
`CheckedContinuation` ikinci resume'da uygulamayı ÖLDÜRDÜ. "Checked" bu kontrolü
RELEASE'de de yapar — bu bir DEBUG uyarısı değil, oyuncunun oturumunu bitiren çökmedir.

Korunanlar:
  1. `TekAtisDevami` VAR: kilitli, tek-atış, ikinci çağrı NO-OP.
  2. **HER** `withCheckedContinuation` / `withCheckedThrowingContinuation` gövdesi devamı
     `TekAtisDevami` ile sarmalar — çıplak `cont.resume(` YASAK. Yeni bir continuation
     sarmalayıcısız doğarsa KIRMIZI (kusur şekle özgüdür, `sendPing`e değil).
  3. `AppleSignInDelegate` continuation'ı ALANDA tutmaz; `TekAtisDevami` tutar
     (iki delege geri çağrısı birbirini dışlar SÖZLEŞMEDE, garanti DEĞİL).
  4. `TekAtisDevami.al()` kilitli ve devamı SIFIRLAR (ikinci çağrı nil görür).

Mutasyon: `sendPing` çıplak `cont.resume()`a döner ⇒ 🔴 · yeni bir sarmalanmamış continuation ⇒ 🔴 ·
`AppleSignInDelegate` çıplak continuation tutar ⇒ 🔴 · `al()` devamı sıfırlamaz ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
SARMAL = APP / "Utils/TekAtisDevami.swift"
APPLE = APP / "Utils/AppleSignInDelegate.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def blok(kaynak: str, bas: int) -> str:
    """`{` ile başlayan dengeli bloğu döndürür (bas = `{` indeksi)."""
    d, k = 0, bas
    while k < len(kaynak):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[bas:k + 1]
        k += 1
    return kaynak[bas:]


def main() -> int:
    hata = []
    if not SARMAL.exists():
        print(f"🔴 dosya yok: {SARMAL.relative_to(KOK)}")
        return 1
    sar = yorumsuz(SARMAL.read_text(encoding="utf-8"))

    # 1 + 4. sarmalayıcı sözleşmesi
    if "final class TekAtisDevami" not in sar:
        hata.append("TekAtisDevami sınıfı yok")
    if "NSLock()" not in sar:
        hata.append("TekAtisDevami kilitsiz — tamamlayıcılar farklı thread'lerden gelir")
    al = sar[sar.find("private func al()"):] if "private func al()" in sar else ""
    if "devam = nil" not in al:
        hata.append("al() devamı SIFIRLAMIYOR — ikinci resume yine fatal olur")

    # 2. depoda çıplak continuation kalmadı
    bulunan = 0
    for p in sorted(APP.rglob("*.swift")):
        metin = yorumsuz(p.read_text(encoding="utf-8"))
        for m in re.finditer(r"withChecked(?:Throwing)?Continuation\s*(?:<[^>]*>)?\s*\{", metin):
            bulunan += 1
            g = blok(metin, metin.index("{", m.end() - 1))
            if "TekAtisDevami" not in g:
                hata.append(f"SARMALANMAMIŞ continuation: {p.relative_to(KOK)} "
                            "(çıplak resume ikinci çağrıda uygulamayı öldürür)")
            ciplak = re.findall(r"\bcont(?:inuation)?\s*\.resume\s*\(", g)
            if ciplak:
                hata.append(f"ÇIPLAK resume ({len(ciplak)}×): {p.relative_to(KOK)}")
    if bulunan == 0:
        hata.append("VAKUM: depoda hiç continuation bulunamadı — tarama kırık")

    # 3. Apple delegesi
    if APPLE.exists():
        ap = yorumsuz(APPLE.read_text(encoding="utf-8"))
        if re.search(r"let\s+\w+\s*:\s*CheckedContinuation<", ap):
            hata.append("AppleSignInDelegate ÇIPLAK continuation tutuyor (TekAtisDevami olmalı)")
        if "TekAtisDevami<ASAuthorization, Error>" not in ap:
            hata.append("AppleSignInDelegate TekAtisDevami taşımıyor")

    if hata:
        print("🔴 TEK-ATIŞ DEVAM NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: bir continuation'ı DIŞ bir tamamlayıcıdan resume ediyorsan")
        print("   `TekAtisDevami` ile sarmala — ikinci resume Release'de de FATALDİR.")
        return 1
    print(f"✅ tek-atış devam: {bulunan} continuation, hepsi sarmalı; çıplak resume 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
