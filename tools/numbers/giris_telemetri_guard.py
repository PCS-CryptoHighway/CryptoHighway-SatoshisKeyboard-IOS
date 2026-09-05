#!/usr/bin/env python3
"""GİRİŞ TELEMETRİSİ NÖBETİ (2026-09-05, HAT ⑮ · 20.26)

Ölçüldü (prod 30 gün): 296 auth_fail satırının 0'ı oturuma bağlanabiliyordu (zarfta sid/t yok);
211 oauth `enter` Apple/Google'a ayrılamıyordu (provider yok); misafir doğuşu 403 dışında HER
hatada telemetrisiz düşüyordu (4 install `enter`da kaldı, neden okunamadı); donmaların yeri yoktu.

Korunanlar:
  1. FunnelTelemetry `authStep(_:_:provider:)` var; `oauth` çağrılarının HEPSİ provider taşır
     (AuthViewModel'de `authStep(.oauth, …)` satırı provider'sız ise 🔴).
  2. AuthTelemetry.report zarfı `FunnelTelemetry.shared.oturumEki()` (sid+t) ile birleşir.
  3. GuestSession bootstrap catch'inde 403 dalı dışında `AuthTelemetry.shared.report(.guestBootstrap` var.
  4. CrashDiagnostics hang dalı `CrashFrames.ozetle(json: hang.callStackTree.jsonRepresentation())` okur.

Mutasyon: bir `authStep(.oauth, .enter, provider: "apple")` → provider'sız ⇒ 🔴 · `oturumEki` birleşimi
silinir ⇒ 🔴 · GuestSession report satırı silinir ⇒ 🔴 · hang çerçevesi silinir ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
FUN = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"
AUTH = KOK / "CryptoHighway/Service/AuthTelemetry.swift"
AVM = KOK / "CryptoHighway/ViewModel/AuthViewModel.swift"
GUEST = KOK / "CryptoHighway/Service/GuestSession.swift"
DIAG = KOK / "CryptoHighway/Service/CrashDiagnostics.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def main() -> int:
    hata = []
    for p in (FUN, AUTH, AVM, GUEST, DIAG):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}"); return 1
    fun, auth, avm, guest, diag = (yorumsuz(p.read_text(encoding="utf-8")) for p in (FUN, AUTH, AVM, GUEST, DIAG))

    if "func authStep(_ step: AuthStep, _ outcome: AuthOutcome, provider: String? = nil)" not in fun:
        hata.append("FunnelTelemetry.authStep provider parametresi yok")
    oauth = re.findall(r"authStep\(\.oauth,\s*\.(enter|ok)[^)]*\)", avm)
    providersiz = [m.group(0) for m in re.finditer(r"authStep\(\.oauth,\s*\.(enter|ok)\)", avm)]
    if not oauth:
        hata.append("AuthViewModel'de authStep(.oauth …) çağrısı yok (vakum)")
    if providersiz:
        hata.append(f"oauth authStep provider'sız: {len(providersiz)} çağrı → {providersiz[0]}")
    if 'provider: "apple"' not in avm or 'provider: "google"' not in avm:
        hata.append("oauth authStep hem apple hem google provider taşımıyor")
    if "FunnelTelemetry.shared.oturumEki()" not in auth or "func oturumEki() -> [String: String]" not in fun:
        hata.append("AuthTelemetry.report zarfı oturumEki (sid+t) ile birleşmiyor")
    if "AuthTelemetry.shared.report(.guestBootstrap" not in guest:
        hata.append("GuestSession bootstrap 403 dışı hatayı raporlamıyor (telemetrisiz düşüş)")
    if "CrashFrames.ozetle(json: hang.callStackTree.jsonRepresentation())" not in diag:
        hata.append("CrashDiagnostics hang dalı çerçeve okumuyor (donmanın yeri yok)")

    if hata:
        print(f"🔴 GİRİŞ TELEMETRİSİ NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print("✅ GİRİŞ TELEMETRİSİ NÖBETİ TEMİZ — oauth provider · auth_fail sid+t · misafir hatası raporlu · donma çerçevesi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
