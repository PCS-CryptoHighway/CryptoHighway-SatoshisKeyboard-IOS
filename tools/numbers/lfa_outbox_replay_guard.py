#!/usr/bin/env python3
"""LFA OUTBOX REPLAY NÖBETİ (2026-09-06, HAT ⑳ · 20.35/20.36)

Ölçüldü: sunucu APS/PACE/CADENCE'ı VARIŞ zamanıyla sayar; kopukluk sonrası 240'lık kuyruk tek seferde
patlatılınca (retry canlanmış sunucuda, lokal probe) 129 tap 1 sn'de varıyor, aralık MAD 1,6 ms → CADENCE bayrağı →
koşu sıralamaya girmez. `.connected` soket açılmadan gönderiliyordu → el sıkışma penceresindeki tap'ler `t.send`
hatasında sessizce kayboluyordu.

Korunanlar (RealTimeService.swift · FunnelTelemetry.swift):
  1. `flushLFAOutboxLocked` tek seferde göndermez: `for msg in pending { sendJSON(` YOK; `replayLocked(pending, index: 0)` var.
  2. `replayLocked`: sonraki tap `workQueue.asyncAfter` ile, aralık `min(lfaReplayGapMaxMs, max(lfaReplayGapMinMs, ham))`;
     taban ≥ 8 ms (CADENCE jitter eşiği), tavan ≤ 1000 ms; bağlantı düşerse kalanlar `lfaOutbox.insert(contentsOf:… at: 0)`.
  3. `startReceiveLoop` içinde `.connected` gönderilmez (yalnız `didOpenWithProtocol` hop'unda).
  4. LFA mesajı `sendLFAJSONLocked` ile gider; gönderim hatasında `lfaOutbox.insert(msg, at: 0)`; `sendLFAAction` canlı tap
     için `sendLFAJSONLocked` kullanır (düz `sendJSON(msg)` değil).
  5. `lfaSessionEnd` zarfı `qf`/`qd` taşır ve `v: "3"`.

Mutasyon: replay yerine `for … sendJSON` patlaması ⇒ 1 🔴 · taban 12→2 ms ⇒ 2 🔴 · `.connected` geri ⇒ 3 🔴 ·
hata dalında insert silinir ⇒ 4 🔴 · zarftan qf silinir ⇒ 5 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
RTS = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
FUN = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"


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
    for p in (RTS, FUN):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}"); return 1
    r, f = (yorumsuz(p.read_text(encoding="utf-8")) for p in (RTS, FUN))
    hata = []

    g = govde(r, "private func flushLFAOutboxLocked()")
    if not g:
        hata.append("flushLFAOutboxLocked yok (vakum)")
    else:
        if re.search(r"for\s+\w+\s+in\s+pending\s*\{\s*sendJSON", g):
            hata.append("1: flush tek seferde patlatıyor (for … sendJSON) — sunucu makine görür (CADENCE)")
        if "replayLocked(pending, index: 0)" not in g:
            hata.append("1: flush replayLocked'a vermiyor")
    g2 = govde(r, "private func replayLocked(")
    if not g2:
        hata.append("2: replayLocked yok")
    else:
        if "workQueue.asyncAfter" not in g2:
            hata.append("2: replay aralıksız (asyncAfter yok)")
        if "min(lfaReplayGapMaxMs, max(lfaReplayGapMinMs, ham))" not in g2:
            hata.append("2: aralık kırpması (taban/tavan) yok")
        if "lfaOutbox.insert(contentsOf: pending[index...], at: 0)" not in g2:
            hata.append("2: bağlantı düşünce kalanlar kuyruğa geri dönmüyor")
    m = re.search(r"lfaReplayGapMinMs: Double = ([\d_.]+)", r)
    if not m or float(m.group(1).replace("_", "")) < 8:
        hata.append("2: replay tabanı < 8 ms (CADENCE jitter eşiği) ya da yok")
    m = re.search(r"lfaReplayGapMaxMs: Double = ([\d_.]+)", r)
    if not m or float(m.group(1).replace("_", "")) > 1000:
        hata.append("2: replay tavanı > 1000 ms ya da yok")

    g3 = govde(r, "private func startReceiveLoop(")
    if "statePublisher.send(.connected)" in g3:
        hata.append("3: startReceiveLoop .connected gönderiyor (soket açılmadan 'bağlı' — el sıkışma tap'leri kaybolur)")
    if "self.statePublisher.send(.connected)" not in govde(r, "didOpenWithProtocol"):
        hata.append("3: didOpenWithProtocol .connected göndermiyor")

    g4 = govde(r, "private func sendLFAJSONLocked(")
    if not g4:
        hata.append("4: sendLFAJSONLocked yok")
    else:
        # iki dönüş yolu AYRI: soket yokken (guard) ve gönderim HATASINDA (completion kapaması, `self.` ile)
        if "lfaOutbox.insert(msg, at: 0)" not in g4.split("t.send(")[0]:
            hata.append("4: soket yokken LFA mesajı kuyruğa dönmüyor")
        if "self.lfaOutbox.insert(msg, at: 0)" not in g4.split("t.send(", 1)[-1]:
            hata.append("4: gönderim HATASINDA LFA mesajı kuyruğa geri dönmüyor (sessiz kayıp)")
    g5 = govde(r, "public func sendLFAAction(")
    if "sendLFAJSONLocked(msg)" not in g5 or re.search(r"\bsendJSON\(msg\)", g5):
        hata.append("4: sendLFAAction canlı tap'i düz sendJSON ile gönderiyor (hata → kayıp)")

    g6 = govde(f, "func lfaSessionEnd(")
    for alan in ('"qf"', '"qd"', '"v": "3"'):
        if alan not in g6:
            hata.append(f"5: lfaSessionEnd zarfında {alan} yok")

    if hata:
        print(f"🔴 LFA OUTBOX REPLAY NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print("✅ LFA OUTBOX REPLAY NÖBETİ TEMİZ — replay insan temposuyla · .connected yalnız didOpen · hata → kuyruk · qf/qd v3")
    return 0


if __name__ == "__main__":
    sys.exit(main())
