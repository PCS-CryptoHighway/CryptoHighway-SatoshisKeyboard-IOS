#!/usr/bin/env python3
"""
DISCLAIMER AYNA NÖBETİ — ilk açılış uyarısının yerel yedeği = sunucu metni
══════════════════════════════════════════════════════════════════════════════

═══ ÇİVİLENEN KURAL (M1-C, 2026-09-25) ══════════════════════════════════════
`DisclaimerViewModel.fallback/fallbackTR` sunucu `disclaimer.config.ts`
`DEFAULT_DISCLAIMERS` / `DEFAULT_DISCLAIMERS_TR`nin AYNASIDIR: yalnız fetch
düşerse okunur. İki metin ayrışırsa çevrimdışı oyuncu başka, çevrimiçi oyuncu
başka bir hukuki metin kabul eder — uyumluluk metninde iki gerçek.

Dosyanın kendi yorumu "lock-step güncellenir" diyordu ama bunu ölçen bir
nöbet YOKTU: 2.0 metni (policyVersion 5) sunucuya 09-25'te indi, iOS yedeği
1.3 metninde ("simulated sci-fi world", P1X) kaldı. Bu nöbet o boşluğu kapatır.

Ölçülen (her iki dil): `firstLaunch.title` · `body` satırları (sıra ve bayt) ·
`acceptLabel`. `tradingFooter`/`priceTag`/`currency*` bugün iki tarafta da
eski dilde ve M1-E'nin işi; onlar da aynı olmalı ⇒ onlar da ölçülür.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: sunucu deposu bulunamazsa ya da blok ayrıştırılamazsa 2.
Mutasyon: `disclaimer_ayna_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IOS = Path(os.environ.get("DISCLAIMER_AYNA_IOS", KOK / "CryptoHighway/ViewModel/DisclaimerViewModel.swift"))
SUNUCU_DOSYA = "src/features/app/disclaimer.config.ts"


def sunucu_yolu() -> Path:
    """Varsayılan: ana `Server/` (`CryptoHighwayServer` köprüsü). Paralel Server
    dalına karşı birleşim doğrulamasında `SK_SUNUCU_WORKTREE=<kardeş klasör>`
    verilir ve yalnız `tools/ortak/sunucu_koprusu.sh --yol` çözer (ios_sozlesme ·
    ws_sozlugu ile tek kural). 09-29 dalga 2: nöbet bu değişkeni dinlemiyordu —
    ana Server eski SHA'dayken iOS yedeği hedef sunucu metnine göre DOĞRU olsa da
    kırmızıydı (ORKESTRA.md › Tuzaklar "aynalı guard'lar ana Server/i okur").
    Değişken var ama çözülmüyorsa ÖLÇÜLEMEDİ — sessizce ana Server'a dönmez."""
    if not os.environ.get("SK_SUNUCU_WORKTREE"):
        return KOK.parent / "CryptoHighwayServer" / SUNUCU_DOSYA
    import subprocess
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = r.stdout.strip() if r.returncode == 0 else ""
    return Path(yol) / SUNUCU_DOSYA if yol else Path("/SK_SUNUCU_WORKTREE-cozulemedi") / SUNUCU_DOSYA


SUNUCU = sunucu_yolu()


def olculemedi(m: str) -> int:
    print(f"⚠ DISCLAIMER AYNA ÖLÇÜLEMEDİ: {m} — temiz DEĞİL")
    return 2


def ts_dize(ham: str) -> str:
    return ham.replace("\\'", "'").replace('\\"', '"').replace("\\\\", "\\")


def sunucu_blogu(metin: str, ad: str) -> dict | None:
    parca = metin.split(f"export const {ad}: DisclaimerPayload = {{", 1)
    if len(parca) < 2:
        return None
    b = parca[1].split("\n};", 1)[0]
    dizeler = r"(?:'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\")"
    def alan(k: str) -> str | None:
        m = re.search(rf"\b{k}: {dizeler}", b)
        return None if not m else ts_dize(m.group(1) if m.group(1) is not None else m.group(2))
    govde = b.split("body: [", 1)
    if len(govde) < 2:
        return None
    satirlar = [ts_dize(m.group(1) if m.group(1) is not None else m.group(2))
                for m in re.finditer(rf"^\s*{dizeler},\s*$", govde[1].split("].join", 1)[0], re.M)]
    return {"title": alan("title"), "body": satirlar, "acceptLabel": alan("acceptLabel"),
            "text": alan("text"), "priceTag": alan("priceTag"),
            "currencySymbol": alan("currencySymbol"), "currencyName": alan("currencyName")}


def sw_dize(ham: str) -> str:
    return ham.replace('\\"', '"').replace("\\\\", "\\")


def ios_blogu(metin: str, ad: str) -> dict | None:
    parca = metin.split(f"private static let {ad} = DisclaimerData(", 1)
    if len(parca) < 2:
        return None
    b = parca[1].split("\n    )\n", 1)[0]
    kod = re.sub(r"^\s*//.*$", "", b, flags=re.M)
    dize = r"\"((?:[^\"\\]|\\.)*)\""
    def alan(k: str) -> str | None:
        m = re.search(rf"\b{k}: {dize}", kod)
        return None if not m else sw_dize(m.group(1))
    govde = kod.split("body: [", 1)
    if len(govde) < 2:
        return None
    satirlar = [sw_dize(m.group(1)) for m in
                re.finditer(rf"^\s*{dize},\s*$", govde[1].split("].joined", 1)[0], re.M)]
    return {"title": alan("title"), "body": satirlar, "acceptLabel": alan("acceptLabel"),
            "text": alan("text"), "priceTag": alan("priceTag"),
            "currencySymbol": alan("currencySymbol"), "currencyName": alan("currencyName")}


def main() -> int:
    if not IOS.is_file():
        return olculemedi(f"iOS dosyası yok: {IOS}")
    if not SUNUCU.is_file():
        return olculemedi(f"sunucu dosyası yok: {SUNUCU} (önce `bash tools/ortak/sunucu_koprusu.sh`)")
    ios = IOS.read_text(encoding="utf-8")
    srv = SUNUCU.read_text(encoding="utf-8")
    kirmizi: list[str] = []
    satir_sayisi = 0
    for dil, ios_ad, srv_ad in (("EN", "fallback", "DEFAULT_DISCLAIMERS"),
                                ("TR", "fallbackTR", "DEFAULT_DISCLAIMERS_TR")):
        i, s = ios_blogu(ios, ios_ad), sunucu_blogu(srv, srv_ad)
        if i is None or s is None:
            return olculemedi(f"{dil}: blok ayrıştırılamadı (iOS {i is not None} · sunucu {s is not None})")
        if len(s["body"]) < 5 or any(v is None for v in s.values()):
            return olculemedi(f"{dil}: sunucu bloğu eksik okundu ({len(s['body'])} satır)")
        for k in ("title", "acceptLabel", "text", "priceTag", "currencySymbol", "currencyName"):
            if i[k] != s[k]:
                kirmizi.append(f"{dil} {k}: iOS {i[k]!r} ≠ sunucu {s[k]!r}")
        if i["body"] != s["body"]:
            if len(i["body"]) != len(s["body"]):
                kirmizi.append(f"{dil} body: iOS {len(i['body'])} satır ≠ sunucu {len(s['body'])} satır")
            for n, (a, b) in enumerate(zip(i["body"], s["body"]), 1):
                if a != b:
                    kirmizi.append(f"{dil} body satır {n}: iOS {a[:60]!r}… ≠ sunucu {b[:60]!r}…")
        else:
            satir_sayisi += len(s["body"])
            print(f"   · {dil}: başlık + {len(s['body'])} satır + düğme + footer/etiket bayt bayt aynı")
    if kirmizi:
        print(f"🔴 DISCLAIMER AYNA: {len(kirmizi)} ayrışma (yedek sunucu metninden saptı)")
        for k in kirmizi[:12]:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ DISCLAIMER AYNA: iOS yedeği = sunucu metni · 2 dil · {satir_sayisi} gövde satırı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
