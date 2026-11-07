#!/usr/bin/env python3
"""
X32 DERS ⓘ NÖBETİ — Train dersinin ⓘ sayfası P01–P15 katalogda (iOS I-X32 · Server X32 `sk-x32` a48474ef)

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
  B2 EN — `SK/Bilgi/icerik/train.icerik.json` P01–P15'in her biri için sayfa taşır: `baslik` · `nedir` dolu dize,
     `nasil` dolu dize listesi.
  B3 TR — `train.icerik.tr.json` manifestin `aynaliTr` listesinde (onaylı ayna) ve aynı 15 sayfayı aynı alanlarla taşır
     (TR yoksa sayfa İngilizce açılırdı — sessiz düşüş).
  V1 VAKUM — 15 ders sayıldı, kimlik çapaları bulundu.
"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X32_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
BILGI = UYG / "SK" / "Bilgi"
DERSLER = [f"P{n:02d}" for n in range(1, 16)]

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
        hata += sayfa_hatalari("EN", en)
    except Exception as e:  # noqa: BLE001
        hata.append(f"EN katalog okunamadı — ÖLÇÜLEMEDİ: {e}")
    try:
        ayna = json.loads((BILGI / "icerik" / "AYNA.json").read_text(encoding="utf-8"))
        if "train.icerik.tr.json" not in (ayna.get("aynaliTr") or {}):
            hata.append("TR: `train.icerik.tr.json` manifestin `aynaliTr` listesinde değil — sayfalar İngilizce açılır")
        tr = json.loads((BILGI / "icerik-tr" / "train.icerik.tr.json").read_text(encoding="utf-8"))["sayfalar"]
        hata += sayfa_hatalari("TR", tr)
    except Exception as e:  # noqa: BLE001
        hata.append(f"TR katalog okunamadı — ÖLÇÜLEMEDİ: {e}")
    if capa < len(CAPALAR):
        hata.append(f"V1 vakum: kimlik çapası {capa}/{len(CAPALAR)}")
    if hata:
        print("🔴 X32 DERS ⓘ:")
        for x in hata:
            print("   ✕ " + x)
        return 1
    print(f"✅ x32_ders_bilgi: {len(DERSLER)} ders (P01–P15) EN + TR sayfası dolu · kimlik çapası {capa}/{len(CAPALAR)} · "
          "TR onaylı ayna")
    return 0


if __name__ == "__main__":
    sys.exit(main())
