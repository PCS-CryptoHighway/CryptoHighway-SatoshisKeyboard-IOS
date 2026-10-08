#!/usr/bin/env python3
"""AD / YOL SIZINTISI — izlenen dosyaya makinenin ev dizini ya da kişisel ad girmez.

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
I-K6-5 ölçtü: mutasyon karnesi yazan araçlar `yaz(f"yedek: {YEDEK}")` ile
makinenin MUTLAK yolunu (ev dizini → kullanıcı adı) repo dosyasına basıyordu.
`origin/sk` 59799879'da 97 izlenen dosya ev dizini yolu taşıyordu. Commit
öncesi ad taraması (CLAUDE.md madde 6) bir HATIRLAMA işiydi; yeni bir karne
üretildiği an sızıntı yeniden doğuyordu ve hiçbir kapı bakmıyordu.

═══ NE ÖLÇER ══════════════════════════════════════════════════════════════
Her izlenen (git ls-files) metin dosyasında, iki kalıptan birini taşıyan
SATIR sayılır:
  · ev dizini kökü `/U…s/<x>` — `Shared/` (DERSLER KARAR 16: ders yolları
    tam yolla yazılır, kişisel ad taşımaz) ve `<` (yer tutucu: `<ad>`) hariç
  · kişisel ad sözcükleri (büyük/küçük harf duyarsız)
Kalıplar kaynakta base64 durur: nöbetin kendisi taramayı kırmızıya
düşürmesin (CLAUDE.md: "adlar buraya yazılmaz").

S1 · tabanda olmayan dosyada isabet → KIRMIZI (yeni sızıntı)
S2 · dosyadaki isabet sayısı tabanı AŞTI → KIRMIZI (yeni satır)
S3 · sayı tabanın ALTINA indi ya da dosya gitti → KIRMIZI "taban bayat";
     `--sikistir` tabanı yalnız AŞAĞI çeker (cırcır: yalnız azalabilir)
S4 · izlenen DOSYA ADI kişisel ad taşıyor ve tabanda yok → KIRMIZI
VAKUM · taban yok/boş · izlenen dosya < 1000 · kalıp çapası tutmuyor

Taban (`ad_yol_sizinti_taban.json`) 2026-10-08'de dondu: devralınmış
defterler (`Yedek/`, `Arsiv/`, `Doctrine/` …) bayt bayt kalır, orada.
Çıktı eşleşen metni MASKELER — karneye ad sızmaz.

Kullanım: python3 tools/numbers/ad_yol_sizinti_guard.py [--sikistir]
"""
import base64
import json
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TABAN = Path(__file__).with_name("ad_yol_sizinti_taban.json")
EN_AZ_DOSYA = 1000


def _c(s):
    return base64.b64decode(s).decode()


EV = _c("L1VzZXJzLw==")
ADLAR = [_c("dXpheQ=="), _c("emloaW4=")]
EV_DESENI = re.escape(EV) + r"(?!Shared/|<)"
AD_DESENI = "|".join(re.escape(a) for a in ADLAR)
# Ev dizini harf DUYARLI (küçük harfli `…/me` bir API ucudur), ad duyarsız.
DESEN = re.compile(f"(?-i:{EV_DESENI})|{AD_DESENI}", re.I)
AD_YOLU = re.compile(AD_DESENI, re.I)


def maskele(s):
    return DESEN.sub("‹…›", s)


def yol_kodla(yol):
    """Adı taşıyan yol tabanda base64 durur: taban dosyası da ad taşımasın."""
    return "b64:" + base64.b64encode(yol.encode()).decode() if AD_YOLU.search(yol) else yol


def yol_coz(k):
    return _c(k[4:]) if k.startswith("b64:") else k


def cipa():
    """Kalıp çürürse 'sızıntı yok' bir körlük olur — örneklerle sınanır."""
    tutmali = [EV + "x/y", ADLAR[0].upper(), "a" + ADLAR[1].capitalize() + "b"]
    tutmamali = [EV + "Shared/Masters/x", EV + "<ad>/x", "/usr/local/x", EV.lower() + "me"]
    bozuk = [s for s in tutmali if not DESEN.search(s)] + [s for s in tutmamali if DESEN.search(s)]
    return [maskele(s) for s in bozuk]


def olc():
    cikti = subprocess.run(["git", "ls-files", "-z"], cwd=KOK, capture_output=True, check=True).stdout
    yollar = [p for p in cikti.decode("utf-8", "surrogateescape").split("\0") if p]
    sayim, ornek, ad_yollari = {}, {}, set()
    for yol in yollar:
        if AD_YOLU.search(yol):
            ad_yollari.add(yol)
        f = KOK / yol
        if not f.is_file() or f.is_symlink():
            continue
        veri = f.read_bytes()
        if b"\0" in veri[:8192]:
            continue
        satirlar = [(i, s) for i, s in enumerate(veri.decode("utf-8", "replace").splitlines(), 1) if DESEN.search(s)]
        if satirlar:
            sayim[yol] = len(satirlar)
            ornek[yol] = satirlar[:3]
    return len(yollar), sayim, ornek, ad_yollari


def taban_oku():
    if not TABAN.exists():
        return None
    v = json.loads(TABAN.read_text(encoding="utf-8"))
    return {yol_coz(k): n for k, n in v["dosyalar"].items()}, {yol_coz(k) for k in v["ad_tasiyan_yollar"]}


def taban_yaz(sayim, ad_yollari, not_):
    v = {
        "_not": not_,
        "dosyalar": {yol_kodla(k): sayim[k] for k in sorted(sayim)},
        "ad_tasiyan_yollar": sorted(yol_kodla(y) for y in ad_yollari),
    }
    TABAN.write_text(json.dumps(v, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def main():
    sikistir = "--sikistir" in sys.argv
    kur = "--taban-kur" in sys.argv
    bozuk = cipa()
    if bozuk:
        print(f"🔴 VAKUM: kalıp çapası tutmuyor ({bozuk}) — bu nöbet ÖLÇMÜYOR")
        return 1
    n_dosya, sayim, ornek, ad_yollari = olc()
    if n_dosya < EN_AZ_DOSYA:
        print(f"🔴 VAKUM: yalnız {n_dosya} izlenen dosya okundu (< {EN_AZ_DOSYA}) — git ls-files bozuk")
        return 1
    if kur:
        if TABAN.exists():
            print("🔴 taban zaten var — kurulum yalnız bir kez; daraltmak için --sikistir")
            return 1
        taban_yaz(sayim, ad_yollari, "2026-10-08 dondu (origin/sk 59799879 + sk-yol-supurme). Yalnız --sikistir ile AŞAĞI iner.")
        print(f"✅ taban kuruldu: {len(sayim)} dosya · {sum(sayim.values())} satır · {len(ad_yollari)} ad taşıyan yol")
        return 0
    t = taban_oku()
    if not t or not t[0]:
        print(f"🔴 VAKUM: taban yok ya da boş ({TABAN.name}) — karşılaştırılacak bir şey yok, yeşil sayılmaz")
        return 1
    taban, taban_yollar = t

    yeni, artan, azalan = [], [], []
    for yol, n in sorted(sayim.items()):
        if yol not in taban:
            yeni.append(yol)
        elif n > taban[yol]:
            artan.append(yol)
        elif n < taban[yol]:
            azalan.append(yol)
    azalan += [y for y in sorted(taban) if y not in sayim]
    yeni_ad_yolu = sorted(ad_yollari - taban_yollar)
    giden_ad_yolu = sorted(taban_yollar - ad_yollari)

    if sikistir:
        if yeni or artan or yeni_ad_yolu:
            print("🔴 --sikistir reddedildi: yeni/artan sızıntı var — taban YUKARI çekilmez")
        else:
            sikisan = {k: v for k, v in sayim.items()}
            taban_yaz(sikisan, ad_yollari, "2026-10-08 dondu; --sikistir ile AŞAĞI indi. Yukarı çekilmez.")
            print(f"🟢 MANDAL SIKILDI: {sum(taban.values())} → {sum(sayim.values())} satır · {len(taban)} → {len(sayim)} dosya")
            return 0

    kirmizi = 0
    for yol in yeni:
        kirmizi += 1
        print(f"🔴 S1 · YENİ SIZINTI {yol} ({sayim[yol]} satır):")
        for i, s in ornek[yol]:
            print(f"      {i}: {maskele(s.strip())[:140]}")
    for yol in artan:
        kirmizi += 1
        print(f"🔴 S2 · ARTTI {yol}: {taban[yol]} → {sayim[yol]} satır (yeni satır ev dizini/ad taşıyor; depo-göreli yol ya da klasör adı yaz)")
    for yol in azalan:
        kirmizi += 1
        print(f"🔴 S3 · TABAN BAYAT {yol}: {taban[yol]} → {sayim.get(yol, 0)} — `python3 tools/numbers/ad_yol_sizinti_guard.py --sikistir`")
    for yol in yeni_ad_yolu:
        kirmizi += 1
        print(f"🔴 S4 · DOSYA ADI kişisel ad taşıyor: {maskele(yol)}")
    for yol in giden_ad_yolu:
        kirmizi += 1
        print(f"🔴 S3 · TABAN BAYAT (yol gitti): {maskele(yol)} — --sikistir")
    if kirmizi:
        print(f"🔴 AD/YOL SIZINTISI: {kirmizi} ihlal")
        return 1
    print(f"✅ AD/YOL SIZINTISI: {n_dosya} izlenen dosya · taban {len(taban)} dosya / {sum(taban.values())} satır · yeni 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
