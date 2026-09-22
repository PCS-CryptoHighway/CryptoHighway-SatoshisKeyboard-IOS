#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_bilgi_kapsami_guard.py (bulgu #35)

`DURUM.md` M1-B3 kapanışında "iki yeni nöbet mutasyonla kanıtlı" diyor
(`sk_bilgi_kapsami_guard` ve `metin_sigma_guard`) ve bu nöbet için ayrıca
"Y3 çivili" diyor; hangi mutasyonların koştuğu yazılmamış, betik depoda
yoktu. Bu betik nöbetin üç yasasını ve vakum çapasını birer mutasyonla sınar
(AYNA ayağının dört mutasyonu `tools/sk-bilgi/ayna_mutasyon.py`dedir):

  K1 Y1 · sarkan ⓘ — bir pilin kimliği katalogda olmayan bir kimliğe döndü
  K2 Y2 · sözleşme — yerli sayfanın `nedir`i boşaldı
  K3 Y3 · inşaatçı notu — `SKBilgiSayfa` modeli `let urun` okumaya başladı
  K4 Y3 · aynı alan YORUMDA — kırmızı OLMAMALI (sökücü yorumu kod saymıyor);
     bu mutasyon ters yöndür: nöbet yeşil kalmalı
  K5 VAKUM · kimlik taraması kör — beş `bilgiKimligi:` etiketi yeniden adlandı

Kum havuzu `ayna_mutasyon.py` ile AYNIDIR ve aynı gerekçeyle: nöbet
`ayna.py --denetle`yi çağırır, ayna da BAŞKA DEPODAKİ Server kataloğunu okur;
worktree'de o yol yoktur. Havuz depo düzeninin birebir kopyasıdır; gerçek
ağaç dokunulmaz (`git status --porcelain` önce = sonra).

⚠ Bu dosya nöbet DEĞİLDİR: dosya YAZAR; koşucunun keşif deseni bilerek tek
  parça yazılmaz (emsal activity_kart_envanteri).
"""
from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True   # ithal, depoya __pycache__ bırakmasın
sys.path.insert(0, str(KOK / "tools" / "sk-bilgi"))
import ayna_mutasyon as havuz  # noqa: E402  (aynı havuz kurucusu)


def mutasyonlar(ios: Path):
    sk = ios / "CryptoHighway" / "SK"
    dunya = sk / "Kabuk" / "SKDunya.swift"
    model = sk / "Bilgi" / "SKBilgiKatalog.swift"
    icerik = sk / "Bilgi" / "icerik"
    yerli = icerik / sorted(json.loads(
        (icerik / "AYNA.json").read_text(encoding="utf-8"))["yerli"])[0]

    def metin(eski: str, yeni: str, say: int = 1):
        def boz(p: Path) -> None:
            m = p.read_text(encoding="utf-8")
            if m.count(eski) != say:
                raise RuntimeError(f"iddia tutmadı: {m.count(eski)} eşleşme")
            p.write_text(m.replace(eski, yeni), encoding="utf-8")
        return boz

    def nedir_bosalt(p: Path) -> None:
        d = json.loads(p.read_text(encoding="utf-8"))
        k = sorted(d["sayfalar"])[0]
        d["sayfalar"][k]["nedir"] = "  "
        p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    # (ad, dosya, bozan, beklenen çıkış, çıktıda aranan)
    return [
        ("K1 Y1 sarkan ⓘ (pill.sig → pill.hayalet)", dunya,
         metin('bilgiKimligi: "pill.sig")', 'bilgiKimligi: "pill.hayalet")'),
         1, "Y1 SARKAN ⓘ — 'pill.hayalet'"),
        ("K2 Y2 yerli sayfanın nedir'i boş", yerli, nedir_bosalt,
         1, "'nedir' yok ya da boş"),
        ("K3 Y3 model `let urun` okuyor", model,
         metin("    let dengeler: [String]?\n",
               "    let dengeler: [String]?\n    let urun: String?\n"),
         1, "Y3 İNŞAATÇI NOTU — model 'urun'"),
        ("K4 Y3 aynı alan YORUMDA (yeşil kalmalı)", model,
         metin("    let dengeler: [String]?\n",
               "    let dengeler: [String]?\n    // let urun: String?\n"),
         0, "✅ sk_bilgi_kapsami"),
        ("K5 VAKUM kimlik taraması kör", dunya,
         metin("bilgiKimligi: \"", "bilgiKimligiX: \"", say=5),
         1, "VAKUM — kodda"),
    ]


def main() -> int:
    git_once = havuz.git_durumu()
    satirlar, gecen, toplam = [], 0, 0
    with tempfile.TemporaryDirectory(prefix="kapsam-mutasyon-") as t:
        td = Path(t)
        ios, nereden = havuz.havuz_kur(td)
        if havuz.ozet(ios / havuz.REL_NOBET) != havuz.ozet(KOK / havuz.REL_NOBET):
            print("🔴 ÖN KOŞUL — havuzdaki nöbet asılla bayt bayt aynı değil.")
            return 2
        kod, cikti = havuz.koş(ios)
        if kod != 0:
            print(f"🔴 ÖN KOŞUL — havuzda nöbet mutasyondan ÖNCE yeşil değil "
                  f"(çıkış {kod}; {nereden}).\n" + cikti[:500])
            return 2
        satirlar.append(f"ⓘ  havuz: {nereden}")
        satirlar.append(f"ⓘ  ön ölçüm → 🟢 {cikti.splitlines()[-1]}")
        liste = mutasyonlar(ios)
        toplam = len(liste)
        for ad, dosya, bozan, beklenen_kod, aranan in liste:
            asil = dosya.read_bytes()
            try:
                bozan(dosya)
                kod, cikti = havuz.koş(ios)
            except RuntimeError as e:
                kod, cikti = -1, str(e)
            finally:
                dosya.write_bytes(asil)
            ilk = next((s.strip() for s in cikti.splitlines() if aranan in s), "")
            renk = "KIRMIZI" if beklenen_kod == 1 else "YEŞİL (doğru)"
            if kod == beklenen_kod and ilk:
                gecen += 1
                satirlar.append(f"🟢 {ad:42s} → {renk}  {ilk[:64]}")
            else:
                satirlar.append(f"🔴 {ad:42s} → BEKLENMEDİK (çıkış {kod}): "
                                f"{cikti.splitlines()[0][:60] if cikti else ''}")
        kod, son = havuz.koş(ios)
        satirlar.append(f"ⓘ  kapanış ölçümü (havuz){' ' * 19}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[-1] if son else ''}")
        if kod != 0:
            gecen = -1

    git_temiz = havuz.git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — sk_bilgi_kapsami_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{toplam} mutasyon beklendiği gibi yandı · "
          f"gerçek ağaç dokunulmadı (git status değişmedi): "
          f"{'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == toplam and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik dosya
# YAZAR, paralel süite giremez. Emsal activity_kart_envanteri_mutasyon.py.
# Elle koşum:  python3 tools/numbers/sk_bilgi_kapsami_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
