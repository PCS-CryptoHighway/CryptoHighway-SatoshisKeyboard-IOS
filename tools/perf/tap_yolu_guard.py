#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TAP YOLU — dokunuş başına OLAY, DİSK ve AĞ YASAK (indeks:20.5).

P0-4'ün kuralı tek cümle: **tap başına olay YASAK.** Sebebi ölçü değil
FİZİK — LFA 30+ APS'te koşuyor; dokunuş başına bir olay yayını saniyede 30
kuyruk yazımı, bir `UserDefaults.set` saniyede 30 disk dokunuşu demektir.
Oyunun kalbi, kendini ölçen aletin altında kalır.

KURAL BUGÜN TUTUYOR ama HİÇBİR KAPI ONU TUTMUYORDU. `LFAStore.sendNormal`
yalnız `noteCoreAction()` çağırıyor; o da ömür boyu İLK dokunuşta bir kez
olay yayıyor (`firstCoreActionDone` bayrağı). Yani doğru davranış bir
YORUMDA yazılıydı — ve yorum korumaz ([[feedback_hatirlamak_mekanizma_degil]]).

Dört yasa:
  Y1  `noteCoreAction` gövdesinde İLK-KEZ kapısı (`firstCoreActionDone`)
      BULUNUR ve `emit(` çağrısı o kapının ARDINDA kalır.
  Y2  Tap giriş noktaları (`sendNormal` · `sendDash` · `sendUltimate`)
      DOĞRUDAN `emit(` çağırmaz.
  Y3  Tap giriş noktalarında `UserDefaults` / `defaults.set` YOK — disk
      dokunuşu tap başına olamaz.
  Y4  VAKUM: dosyalar/semboller bulunamazsa KIRMIZI. "Ölçemedim" ile
      "temiz" aynı şekle sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TEL = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"
STORE = KOK / "CryptoHighway/Model/LFAStore.swift"
TAP_GIRISLERI = ["sendNormal", "sendDash", "sendUltimate"]


def _yorum_soy(kaynak: str) -> str:
    """Swift yorumlarını siler, dizeleri KORUR — yorum kodu taklit eder."""
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod: str, imza: str):
    """`func <imza>(` … eşleşen `}` — girintiden bağımsız."""
    m = re.search(r"func\s+" + re.escape(imza) + r"\s*\(", kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main() -> int:
    for p in (TEL, STORE):
        if not p.exists():
            print(f"🔴 VAKUM: dosya yok — {p.relative_to(KOK)}")
            return 2

    tel = _yorum_soy(TEL.read_text(encoding="utf-8"))
    store = _yorum_soy(STORE.read_text(encoding="utf-8"))

    ihlal = []

    # ═══ Y1 · noteCoreAction: emit YALNIZ ilk-kez kapısının ardında ══════
    nca = _govde(tel, "noteCoreAction")
    if nca is None:
        print("🔴 VAKUM: `noteCoreAction` gövdesi ayrıştırılamadı — kapı "
              "ölçemez.")
        return 2
    # 🔴 VARLIK SORGUSU KÖRDÜR (mutasyon MD6, 2026-09-08).
    #
    # İlk yazımım `"firstCoreActionDone" not in nca` diyordu. Mutasyon
    # `guard !Self.firstCoreActionDone else { return }` satırını
    # `guard true else { return }` yaptı — yani KAPIYI SÖKTÜ — ama bayrak
    # gövdede HÂLÂ geçiyordu (`Self.firstCoreActionDone = true` atamasında).
    # Kapı yeşil kaldı. Bir sembolün BULUNMASI onun O ROLDE olduğunu
    # göstermez ([[feedback_varlik_sorgusu_kordur]]).
    #
    # Aranan şey artık DESEN: bayrağın DEĞİLLENMİŞ hâli bir erken-dönüşü
    # sürüyor mu. `guard !X else { return }` ya da `if X { return }`.
    KAPI_DESENI = re.compile(
        r"guard\s+![\w.]*firstCoreActionDone\b[^\n]*\breturn\b"
        r"|if\s+[\w.]*firstCoreActionDone\s*\{[^}]*\breturn\b",
        re.S)
    m_kapi = KAPI_DESENI.search(nca)
    if not m_kapi:
        ihlal.append(
            "`noteCoreAction` İLK-KEZ KAPISI SÜRMÜYOR — bayrak gövdede geçse "
            "bile erken dönüşü o sürmüyorsa her dokunuş olay yayar. 30 APS'te "
            "saniyede 30 kuyruk yazımı demektir.")
    else:
        for m in re.finditer(r"\bemit\(", nca):
            if m.start() < m_kapi.start():
                ihlal.append(
                    "`noteCoreAction` içinde İLK-KEZ kapısından ÖNCE bir "
                    "`emit(` var — kapı onu durdurmaz.")

    # ═══ Y2/Y3 · tap girişleri ═══════════════════════════════════════════
    bulunan = 0
    for ad in TAP_GIRISLERI:
        g = _govde(store, ad)
        if g is None:
            continue
        bulunan += 1
        if re.search(r"\bemit\(", g):
            ihlal.append(
                f"`{ad}` DOĞRUDAN `emit(` çağırıyor — tap başına olay YASAK "
                "(P0-4).")
        if re.search(r"UserDefaults|defaults\.set", g):
            ihlal.append(
                f"`{ad}` içinde disk yazımı var (`UserDefaults`) — tap başına "
                "disk dokunuşu YASAK.")
    if bulunan == 0:
        print("🔴 VAKUM: hiçbir tap giriş noktası bulunamadı (%s) — "
              "isimler değişmiş olabilir." % ", ".join(TAP_GIRISLERI))
        return 2

    if ihlal:
        print("🔴 TAP YOLU KİRLİ — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ TAP YOLU TEMİZ — %d giriş noktası doğrudan olay/disk taşımıyor · "
          "`noteCoreAction` olayı YALNIZ ömür boyu ilk dokunuşta yayıyor"
          % bulunan)
    return 0


sys.exit(main())
