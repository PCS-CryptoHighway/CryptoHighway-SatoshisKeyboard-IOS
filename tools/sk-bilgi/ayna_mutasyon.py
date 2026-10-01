#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tools/sk-bilgi/ayna.py (bulgu #35)

`DURUM.md` (M1-B3): *"Ayna iki yönlü ölçülür … kaynak değişip kopya kalırsa
da, kopya elle düzenlenip kaynağa işlenmezse de kırmızı — üç mutasyonla
kanıtlı."* Betik depoda yoktu. DURUM iki mutasyonu adıyla anıyor; üçüncüsünü
anmıyor — burada DURUM'un "AYNA NÖBETİ İKİ EVİ AYRI TUTAR" paragrafındaki iki
yerli-dosya iddiası ayrı ayrı sınanır:

  A1 KAYNAK değişti, kopya kaldı          → "KAYNAK DEĞİŞMİŞ, ayna bayat"
  A2 aynalı KOPYA elle düzenlendi         → "KOPYA ELLE DEĞİŞMİŞ"
  A3 YERLİ dosya değişti, manifest bayat  → "yerli dosya değişmiş"
  A4 YERLİ dosya manifeste yazılmadı      → "manifeste YAZILMAMIŞ"

═══ AYNA NÖBET DEĞİLDİR, NÖBETİN İÇİNDE KOŞAR ═══════════════════════════════
`ayna.py` keşif desenini taşımaz (koşucu onu YARDIMCI sayar) ve öyle kalır.
Süitte onu `sk_bilgi_kapsami_guard` çağırır (`ayna.py --denetle`, çıkış 1 →
"AYNA …" satırı). Bu sınav o YOLU koşar: mutasyon ayna.py'ye doğrudan değil,
nöbete sorulur ve beklenen ayna satırı NÖBETİN çıktısında aranır.

═══ NİYE KUM HAVUZU ════════════════════════════════════════════════════════
A1'in kaynağı BAŞKA BİR DEPODADIR (`Server/src/content/sk/info`); o depoya
yazmak bu betiğin işi değil. Ayrıca bir git worktree'sinde `KOK.parent/Server`
yoktur ve nöbet orada ÖLÇÜLEMEDİ (2) döner. Bu yüzden sınav, depo düzeninin
BİREBİR kopyasını geçici bir klasörde kurar:
    <tmp>/IOS/tools/numbers/sk_bilgi_kapsami_guard.py   (bayt bayt aynı)
    <tmp>/IOS/tools/sk-bilgi/ayna.py                    (bayt bayt aynı)
    <tmp>/IOS/tools/ortak/kaynak.py
    <tmp>/IOS/CryptoHighway/SK/**
    <tmp>/Server/src/content/sk/info/{*.icerik.json,index.json} + info-tr/
Kaynak katalog gerçek Server'dan alınır (köprü `--yol`, yoksa üst klasörler); bulunamazsa
manifestteki özetleri TUTAN aynalı kopyalardan kurulur ve karne bunu söyler.
Kopyaların asıllarla bayt bayt aynı olduğu, gerçek ağacın dokunulmadığı
(`git status --porcelain` önce = sonra) ölçülür.

⚠ Bu dosya nöbet DEĞİLDİR: dosya YAZAR; koşucunun keşif deseni bilerek tek
  parça yazılmaz (emsal activity_kart_envanteri).
"""
from __future__ import annotations

import hashlib
import os
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
REL_NOBET = Path("tools/numbers/sk_bilgi_kapsami_guard.py")
REL_AYNA = Path("tools/sk-bilgi/ayna.py")
REL_KAYNAKPY = Path("tools/ortak/kaynak.py")
REL_SK = Path("CryptoHighway/SK")
REL_ICERIK = REL_SK / "Bilgi" / "icerik"
REL_SERVER_INFO = Path("Server/src/content/sk/info")


def ozet(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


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
        aday = ata / REL_SERVER_INFO
        if aday.is_dir():
            return aday
    return None


def havuz_kur(td: Path) -> tuple[Path, str]:
    ios = td / "IOS"
    for rel in (REL_NOBET, REL_AYNA, REL_KAYNAKPY):
        (ios / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, ios / rel)
    shutil.copytree(KOK / REL_SK, ios / REL_SK)
    hedef = td / REL_SERVER_INFO
    hedef.mkdir(parents=True)
    # TR aynası (2026-09-28) `info/index.json › tr.onayli` ve `info-tr/` ister;
    # ilk sürüm yalnız `*.icerik.json` kopyalıyordu ve ön koşul o günden beri
    # "TR anahtarı okunamadı" ile düşüyordu (I-A1'de ölçüldü, onarıldı).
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
        man = json.loads((KOK / REL_ICERIK / "AYNA.json").read_text(encoding="utf-8"))
        for ad in man.get("aynali", {}):
            shutil.copy2(KOK / REL_ICERIK / ad, hedef / ad)
        hedef_tr.mkdir()
        onayli = []
        for ad in man.get("aynaliTr", {}):
            shutil.copy2(KOK / REL_SK / "Bilgi" / "icerik-tr" / ad, hedef_tr / ad)
            onayli.append(ad.removesuffix(".icerik.tr.json"))
        (hedef / "index.json").write_text(json.dumps({"tr": {"onayli": onayli}}), encoding="utf-8")
        nereden = "Server bulunamadı → manifestin aynalı kopyalarından kuruldu"
    return ios, nereden


def koş(ios: Path) -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(ios / REL_NOBET)], cwd=ios,
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def mutasyonlar(td: Path, ios: Path):
    icerik = ios / REL_ICERIK
    server = td / REL_SERVER_INFO
    man = json.loads((icerik / "AYNA.json").read_text(encoding="utf-8"))
    aynali = sorted(man["aynali"])[0]
    yerli = sorted(man["yerli"])[0]

    def sayfa_degistir(p: Path) -> None:
        d = json.loads(p.read_text(encoding="utf-8"))
        k = sorted(d["sayfalar"])[0]
        d["sayfalar"][k]["baslik"] = d["sayfalar"][k]["baslik"] + " (mutasyon)"
        p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    def yeni_yerli(_: Path) -> None:
        shutil.copy2(icerik / yerli, icerik / "kabuk.mutasyon.icerik.json")

    return [
        ("A1 kaynak değişti, kopya kaldı", server / aynali, sayfa_degistir,
         "KAYNAK DEĞİŞMİŞ, ayna bayat"),
        ("A2 aynalı kopya elle düzenlendi", icerik / aynali, sayfa_degistir,
         "KOPYA ELLE DEĞİŞMİŞ"),
        ("A3 yerli dosya değişti", icerik / yerli, sayfa_degistir,
         "yerli dosya değişmiş"),
        ("A4 yerli dosya manifeste yazılmadı", icerik, yeni_yerli,
         "manifeste YAZILMAMIŞ"),
    ]


def main() -> int:
    git_once = git_durumu()
    satirlar, gecen, toplam = [], 0, 0
    with tempfile.TemporaryDirectory(prefix="ayna-mutasyon-") as t:
        td = Path(t)
        ios, nereden = havuz_kur(td)
        ayni = all(ozet(ios / r) == ozet(KOK / r) for r in (REL_NOBET, REL_AYNA))
        if not ayni:
            print("🔴 ÖN KOŞUL — havuzdaki nöbet/ayna asılla bayt bayt aynı değil.")
            return 2
        kod, cikti = koş(ios)
        if kod != 0:
            print(f"🔴 ÖN KOŞUL — havuzda nöbet mutasyondan ÖNCE yeşil değil "
                  f"(çıkış {kod}; {nereden}).\n" + cikti[:500])
            return 2
        satirlar.append(f"ⓘ  havuz: {nereden}")
        satirlar.append(f"ⓘ  ön ölçüm → 🟢 {cikti.splitlines()[-1]}")
        liste = mutasyonlar(td, ios)
        toplam = len(liste)
        for ad, hedef, bozan, beklenen in liste:
            yedek = {p: p.read_bytes() for p in ([hedef] if hedef.is_file()
                                                 else hedef.glob("*.json"))}
            try:
                bozan(hedef)
                kod, cikti = koş(ios)
            finally:
                if hedef.is_dir():
                    for p in hedef.glob("*.json"):
                        if p not in yedek:
                            p.unlink()
                for p, b in yedek.items():
                    p.write_bytes(b)
            ilk = next((s.strip() for s in cikti.splitlines() if beklenen in s), "")
            if kod == 1 and ilk.startswith("· AYNA"):
                gecen += 1
                satirlar.append(f"🟢 {ad:36s} → KIRMIZI  {ilk[:72]}")
            else:
                satirlar.append(f"🔴 {ad:36s} → NÖBET KÖR (çıkış {kod}, `{beklenen}` yok)")
        kod, son = koş(ios)
        satirlar.append(f"ⓘ  kapanış ölçümü (havuz){' ' * 13}→ "
                        f"{'🟢' if kod == 0 else '🔴'} {son.splitlines()[-1] if son else ''}")
        if kod != 0:
            gecen = -1

    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — ayna.py (sk_bilgi_kapsami_guard yolundan) ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{toplam} mutasyon kırmızı yaktı · "
          f"gerçek ağaç dokunulmadı (git status değişmedi): "
          f"{'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == toplam and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik dosya
# YAZAR, paralel süite giremez. Emsal activity_kart_envanteri_mutasyon.py.
# Elle koşum:  python3 tools/sk-bilgi/ayna_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
