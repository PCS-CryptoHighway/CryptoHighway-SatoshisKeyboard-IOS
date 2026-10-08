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
ağaç dokunulmaz (`git status --porcelain` önce = sonra). Server tarafı:
    <tmp>/Server/src/content/sk/info/{*.icerik.json,index.json} + info-tr/
Kaynak katalog gerçek Server'dan alınır (köprü `--yol`, yoksa üst klasörler);
bulunamazsa manifestin aynalı kopyalarından (`aynali` + `aynaliTr`) kurulur ve
karne bunu söyler. Havuzu bu dosya kendi kurar (`havuz_kur`): TR aynasından
(2026-09-28) beri `ayna.py` `info/index.json › tr.onayli` ve `info-tr/` ister,
ithal edilen kurucu bunları kopyalamıyordu ve sınav ön koşulda "TR anahtarı
okunamadı" ile düşüyordu (kardeş onarım `ayna_mutasyon.py` @ ca32a256).

⚠ Bu dosya nöbet DEĞİLDİR: dosya YAZAR; koşucunun keşif deseni bilerek tek
  parça yazılmaz (emsal activity_kart_envanteri).
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True   # ithal, depoya __pycache__ bırakmasın
sys.path.insert(0, str(KOK / "tools" / "sk-bilgi"))
import ayna_mutasyon as havuz  # noqa: E402  (yollar, özet, koşucu)


def server_bul() -> Path | None:
    """Önce köprünün `--yol` kipi (paralel dalda `SK_SUNUCU_WORKTREE`): ayna
    hangi Server'dan yazıldıysa sınav onu kopyalar. Köprü yoksa üst klasörler."""
    kopru = KOK / "tools" / "ortak" / "sunucu_koprusu.sh"
    if kopru.is_file():
        r = subprocess.run(["bash", str(kopru), "--yol"], capture_output=True, text=True)
        aday = Path(r.stdout.strip()) / "src" / "content" / "sk" / "info"
        if r.returncode == 0 and r.stdout.strip() and aday.is_dir():
            return aday
    for ata in KOK.parents:
        aday = ata / havuz.REL_SERVER_INFO
        if aday.is_dir():
            return aday
    return None


def havuz_kur(td: Path) -> tuple[Path, str]:
    ios = td / "IOS"
    for rel in (havuz.REL_NOBET, havuz.REL_AYNA, havuz.REL_KAYNAKPY):
        (ios / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, ios / rel)
    shutil.copytree(KOK / havuz.REL_SK, ios / havuz.REL_SK)
    hedef = td / havuz.REL_SERVER_INFO
    hedef.mkdir(parents=True)
    hedef_tr = hedef.parent / "info-tr"
    kaynak = server_bul()
    if kaynak is not None:
        for p in kaynak.glob("*.icerik.json"):
            shutil.copy2(p, hedef / p.name)
        if (kaynak / "index.json").is_file():
            shutil.copy2(kaynak / "index.json", hedef / "index.json")
        if (kaynak.parent / "info-tr").is_dir():
            shutil.copytree(kaynak.parent / "info-tr", hedef_tr)
        nereden = f"gerçek Server: {os.path.relpath(kaynak, KOK)}"
    else:
        man = json.loads((KOK / havuz.REL_ICERIK / "AYNA.json").read_text(encoding="utf-8"))
        for ad in man.get("aynali", {}):
            shutil.copy2(KOK / havuz.REL_ICERIK / ad, hedef / ad)
        hedef_tr.mkdir()
        onayli = []
        for ad in man.get("aynaliTr", {}):
            shutil.copy2(KOK / havuz.REL_SK / "Bilgi" / "icerik-tr" / ad, hedef_tr / ad)
            onayli.append(ad.removesuffix(".icerik.tr.json"))
        (hedef / "index.json").write_text(json.dumps({"tr": {"onayli": onayli}}), encoding="utf-8")
        nereden = "Server bulunamadı → manifestin aynalı kopyalarından kuruldu"
    return ios, nereden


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
        # 2026-10-01 ölçüldü: kodda 107 kimlik (desen 5 · 55 · 60); bu beşi
        # yalnız `bilgiKimligi:` deseninde. Desen körleşince 102 ≥ ASGARI 5 →
        # nöbet YEŞİL kalır: açık nöbetin vakum çapasında (5 bayat), sınavın
        # değil. K5 gevşetilmez; nöbet onarılınca kendiliğinden yeşile döner.
        ("K5 VAKUM kimlik taraması kör", dunya,
         metin("bilgiKimligi: \"", "bilgiKimligiX: \"", say=5),
         1, "VAKUM — kodda"),
    ]


def main() -> int:
    git_once = havuz.git_durumu()
    satirlar, gecen, toplam = [], 0, 0
    with tempfile.TemporaryDirectory(prefix="kapsam-mutasyon-") as t:
        td = Path(t)
        ios, nereden = havuz_kur(td)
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
