#!/usr/bin/env python3
"""
X32 DERS ⓘ NÖBETİ — Train dersinin ⓘ sayfası P01–P18 katalogda (iOS I-X32 · Server X32 `sk-x32` a48474ef; X77-i: P16–P18, Server 4498dfc4)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Ders kartı (`SKDersKarti`) ve oynatıcı (`SKDersOynatici`) ⓘ'yi `SKDersOynatici.bilgiKimligi(id)` =
`"train.ders." + id.lowercased()` ile ister; `SKBilgiDugmesi` katalogda sayfası OLMAYAN kimliği hiç çizmez
(`SKBilgiGorunurlugu.cizilir`). X32'den önce P09–P15'in sayfası yoktu → yedi dersin kartında ve oynatıcısında ⓘ
yoktu, kimse fark etmedi (sessiz yokluk). Bu nöbet o yokluğu kırmızı yapar.
Dokunuşla açılış oyuncu yolunda ÖLÇÜLEMEDİ: P09–P15 `denetimli`, oyuncu listesinde görünmez (KARAR 149) —
orkestra kararı 2026-11-07; DURUM'da yazılı. Kanıt bu nöbet (sayfa çözülür) + sayfanın 375 pt render'ı.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  B1 KİMLİK — `SKDersOynatici.bilgiKimligi` biçimi tek ve ürünün iki ⓘ yeri ona bağlı (kart + oynatıcı başlığı);
     `SKBilgiGorunurlugu.cizilir` katalog sayfasını şart koşar.
  B2 EN — `SK/Bilgi/icerik/train.icerik.json` P01–P18'in her biri için sayfa taşır: `baslik` · `nedir` dolu dize,
     `nasil` dolu dize listesi.
  B3 TR — `train.icerik.tr.json` manifestin `aynaliTr` listesinde (onaylı ayna) ve aynı 18 sayfayı aynı alanlarla taşır
     (TR yoksa sayfa İngilizce açılırdı — sessiz düşüş).
  B4 MÜHÜR — P16–P18'in 30 alanı Onay 261 baytında (`DENETIM-TR-ONAY-261.md`; Server `x77-train-ders-info.test.ts` B3 ile
     aynı özet: sıralı [yol, değer] JSON'unun sha256[:12]'si). Bayt değişirse yeni Onay gerekir, nöbet kırmızı olur.
  V1 VAKUM — 18 ders sayıldı, kimlik çapaları bulundu.
"""
from __future__ import annotations

import hashlib
import json
import os
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X32_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
BILGI = UYG / "SK" / "Bilgi"
DERSLER = [f"P{n:02d}" for n in range(1, 19)]
# Onay 261 (X77): P16–P18, 30 alan. Server `tests/sk/x77-train-ders-info.test.ts` B3 ile aynı.
MUHUR_DERSLER = ("p16", "p17", "p18")
MUHUR_ALAN = 30
MUHUR = {"TR": "c65ccc2dc211", "EN": "46baeb812c47"}

CAPALAR = [
    (UYG / "SK/Train/SKDersOynatici.swift",
     'static func bilgiKimligi(_ id: String) -> String { "train.ders." + id.lowercased() }', "B1 kimlik biçimi"),
    (UYG / "SK/Train/SKDersOynatici.swift", "bilgi: Self.bilgiKimligi(ders.id)", "B1 oynatıcı başlığı ⓘ"),
    (UYG / "SK/Train/SKDersKarti.swift", "SKDersOynatici.bilgiKimligi(kart.id)", "B1 ders kartı ⓘ"),
    (UYG / "SK/Bilgi/SKBilgiDugmesi.swift", "gorunur && SKBilgiKatalog.sayfa(kimlik) != nil", "B1 sayfasız ⓘ çizilmez"),
]


def sayfa_hatalari(dil: str, sayfalar: dict) -> list[str]:
    h = []
    for d in DERSLER:
        k = "train.ders." + d.lower()
        s = sayfalar.get(k)
        if not isinstance(s, dict):
            h.append(f"{dil}: `{k}` sayfası YOK — {d} kartında ve oynatıcısında ⓘ çizilmez")
            continue
        for alan in ("baslik", "nedir"):
            if not isinstance(s.get(alan), str) or not s[alan].strip():
                h.append(f"{dil}: `{k}.{alan}` boş")
        nasil = s.get("nasil")
        if not isinstance(nasil, list) or not nasil or not all(isinstance(x, str) and x.strip() for x in nasil):
            h.append(f"{dil}: `{k}.nasil` boş ya da bozuk")
    return h


def muhur_hatalari(dil: str, sayfalar: dict) -> list[str]:
    try:
        o = []
        for p in MUHUR_DERSLER:
            s = sayfalar[f"train.ders.{p}"]
            for a in ("baslik", "nedir", "prototip"):
                o.append([f"train.ders.{p}.{a}", s[a]])
            for ad in ("nasil", "dengeler"):
                o += [[f"train.ders.{p}.{ad}[{i}]", v] for i, v in enumerate(s.get(ad) or [])]
    except (KeyError, TypeError) as e:
        return [f"{dil}: B4 mühür ÖLÇÜLEMEDİ — alan yok: {e}"]
    o.sort(key=lambda x: x[0])
    ozet = hashlib.sha256(json.dumps(o, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()[:12]
    if len(o) != MUHUR_ALAN or ozet != MUHUR[dil]:
        return [f"{dil}: B4 P16–P18 Onay 261 baytından saptı ({len(o)} alan · {ozet} ≠ {MUHUR[dil]}) — yeni Onay gerekir"]
    return []


def main() -> int:
    hata: list[str] = []
    capa = 0
    for yol, metin, ad in CAPALAR:
        if yol.is_file() and metin in yol.read_text(encoding="utf-8"):
            capa += 1
        else:
            hata.append(f"{ad}: çapa yok ({yol.relative_to(KOK)})")
    try:
        en = json.loads((BILGI / "icerik" / "train.icerik.json").read_text(encoding="utf-8"))["sayfalar"]
        hata += sayfa_hatalari("EN", en) + muhur_hatalari("EN", en)
    except Exception as e:  # noqa: BLE001
        hata.append(f"EN katalog okunamadı — ÖLÇÜLEMEDİ: {e}")
    try:
        ayna = json.loads((BILGI / "icerik" / "AYNA.json").read_text(encoding="utf-8"))
        if "train.icerik.tr.json" not in (ayna.get("aynaliTr") or {}):
            hata.append("TR: `train.icerik.tr.json` manifestin `aynaliTr` listesinde değil — sayfalar İngilizce açılır")
        tr = json.loads((BILGI / "icerik-tr" / "train.icerik.tr.json").read_text(encoding="utf-8"))["sayfalar"]
        hata += sayfa_hatalari("TR", tr) + muhur_hatalari("TR", tr)
    except Exception as e:  # noqa: BLE001
        hata.append(f"TR katalog okunamadı — ÖLÇÜLEMEDİ: {e}")
    if capa < len(CAPALAR):
        hata.append(f"V1 vakum: kimlik çapası {capa}/{len(CAPALAR)}")
    if hata:
        print("🔴 X32 DERS ⓘ:")
        for x in hata:
            print("   ✕ " + x)
        return 1
    print(f"✅ x32_ders_bilgi: {len(DERSLER)} ders (P01–P18) EN + TR sayfası dolu · kimlik çapası {capa}/{len(CAPALAR)} · "
          f"TR onaylı ayna · P16–P18 {MUHUR_ALAN} alan Onay 261 mührü")
    return 0


if __name__ == "__main__":
    sys.exit(main())
