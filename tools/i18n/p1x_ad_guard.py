#!/usr/bin/env python3
"""
P1X AD NÖBETİ — oyuncu dizelerinde "P1X" adı yok (C8 · h.34, 2026-10-02)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Reader düzeltmesi C8 (plan arşivi "C8"): oyuncunun gördüğü tek sanal para
**sanal $**'dır; P1X sunucuda defter birimi olarak yaşar, adı oyuncuya
GÖRÜNMEZ. Hüküm 34: 100 P1X = 1 $. CH'nin `Localizable.strings` tablosu ise
81 dizede "P1X" yazıyordu (EN 81 · TR 81, `sk.*` hariç; 2026-10-02 ölçümü).
Süpürme (dal `sk-p1x-ad`) 70'ini $ diline çevirdi. Bu nöbet adın geri
sızmasını yakalar: yeni bir dize "Earn P1X" yazarsa kırmızı.

═══ ROL KURALI (süpürmenin dili — aynı roldeki her yer) ══════════════════════
  R1 · AD        — cümlede/başlıkta para birimi adı → EN "Virtual $" ·
                   TR "Sanal $" (emsal `sk.ors.tarif.dolar`, `sim.badge`,
                   `sk.m3.piyasa.hata.bakiye`).
  R2 · KISA ETİKET — düğme/şerit/kutu başlığı → "$" (M0 ch-sk-m0.html
                   1936-1937: "$ · EARNED IN PLAY", "Earn $ in LFA").
  R3 · METİNDEKİ SAYI — P1X biriminde yazılmış sayı ÷100, "$" önekli,
                   en_US gruplama (`SKSanalDolar` biçimi): 1M P1X → $10,000.
  R4 · KOD BİRİMİ — sayı KODDAN P1X biriminde gelir (`%@ P1X`, çıplak sayının
                   etiketi): DOKUNULMAZ. Etiketi $ yapmak sayıyı 100 kat
                   yanlış okuturdu ("her şey gerçek"); sayıyı çevirmek kod
                   işidir. Bu dizeler `p1x_ad_istisna.txt`te adla, gerekçeyle
                   durur — liste YALNIZ DARALIR.

═══ NE ÖLÇÜLÜR ═══════════════════════════════════════════════════════════════
  A · AD SIZINTISI — `{en,tr}.lproj` altındaki HER `*.strings` (Localizable,
                     Sefer, Hunt, Kunye, DayLedger …) ve `*.stringsdict`
                     (her <string> yaprağı) değerinde "P1X" (büyük/küçük harf
                     duyarsız, alt dize: "P1XUSDT" de yakalanır). Anahtar adı
                     ölçülmez (iç ad: `wallet.p1x`). Yorumlar (`/* … */`,
                     `//`) ölçülmez. Rol kuralı: aynı rol yalnız Localizable'da
                     yaşamıyor — 2026-10-02'de 5 tabloda daha 12 dize vardı.
  İ · İSTİSNA      — listedeki anahtar iki tabloda da var ve hâlâ P1X taşır;
                     taşımıyorsa "istisna bayat, listeden sil" (liste daralsın).
                     Listede olmayan R4 adayı istisna sayılmaz.
  S · AYNA         — `sk.*` anahtarları bu dosyanın değil Server'ın malıdır
                     (`ayna.py --i18n`); sayılır, adla basılır, kırmızı DEĞİL.
  Ö · ÖZ-SINAV     — ayrıştırıcı her koşuda sentetik örnekle sınanır (sızıntı,
                     anahtar adı, yorum, istisna); düşerse ÖLÇÜLEMEDİ.
  V · VAKUM        — tablo ≥ 2000 satır (önce); TEMİZ hükmünden hemen önce
                     süpürmenin izi (EN "Virtual $" ≥ 40, TR "Sanal $" ≥ 40)
                     yoksa ÖLÇÜLEMEDİ — "0 sızıntı" boş/süpürülmemiş bir
                     tablodan gelemez. Taban `61f9f620`: sızıntı 150 (EN 75 ·
                     TR 75), iz 3/3.

═══ ÖLÇÜLMEYEN (bilerek, raporda) ════════════════════════════════════════════
  Swift kodundaki "P1X" (P1XSymbol X⃒ işareti, `P1XSymbol.plain` "… P1X",
  `Text(verbatim:)` literal'leri, `PnlInfoCard(title: "P1X")`) — kod işidir,
  bu nöbetin kapsamı tablo değerleridir.

Çıkış: 0 temiz · 1 sızıntı/bayat istisna · 2 ölçülemedi.
Mutasyon sınavı: `python3 tools/i18n/p1x_ad_mutasyon.py` (kum havuzu).
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path

LINE = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
AD = re.compile(r"p1x", re.IGNORECASE)
TABLO_ALT = 2000          # Localizable.strings satırı (dil başına)
DOSYA_ALT = 20            # *.strings + *.stringsdict dosyası (dil başına)
IZ_ALT = 40
IZ = {"en": "Virtual $", "tr": "Sanal $"}


def yorumsuz_satirlar(metin: str):
    """→ [(satır_no, satır)] — `/* … */` blokları ve `//` satırları atılır."""
    out, blokta = [], False
    for i, l in enumerate(metin.split("\n"), 1):
        s = l
        if blokta:
            if "*/" not in s:
                continue
            s = s.split("*/", 1)[1]
            blokta = False
        while "/*" in s:
            on, arka = s.split("/*", 1)
            if "*/" in arka:
                s = on + arka.split("*/", 1)[1]
            else:
                s = on
                blokta = True
                break
        if s.lstrip().startswith("//"):
            continue
        out.append((i, s))
    return out


def tablo_oku(metin: str):
    """→ (girdiler [(satır, anahtar, değer)], satır_sayısı)"""
    girdiler = []
    for i, s in yorumsuz_satirlar(metin):
        m = LINE.match(s)
        if m:
            girdiler.append((i, m.group(1), m.group(2)))
    return girdiler


def sozluk_oku(veri: bytes, ad: str):
    """`.stringsdict` → [(ad, anahtar, değer)] — her <string> yaprağı, üst anahtar adıyla."""
    out = []

    def gez(k, v):
        if isinstance(v, dict):
            for alt in v.values():
                gez(k, alt)
        elif isinstance(v, str):
            out.append((ad, k, v))
    for k, v in plistlib.loads(veri).items():
        gez(k, v)
    return out


def dil_oku(lproj: Path):
    """→ (girdiler [(konum, anahtar, değer)], Localizable satır sayısı, dosya sayısı)"""
    girdiler, ana, dosya = [], 0, 0
    for y in sorted(lproj.glob("*.strings")):
        g = tablo_oku(y.read_text(encoding="utf-8"))
        girdiler += [(f"{y.name}:{i}", k, v) for i, k, v in g]
        ana = len(g) if y.name == "Localizable.strings" else ana
        dosya += 1
    for y in sorted(lproj.glob("*.stringsdict")):
        girdiler += sozluk_oku(y.read_bytes(), y.name)
        dosya += 1
    return girdiler, ana, dosya


def istisna_oku(yol: Path):
    out = {}
    for l in yol.read_text(encoding="utf-8").split("\n"):
        l = l.strip()
        if not l or l.startswith("#"):
            continue
        anahtar, _, gerekce = l.partition("|")
        out[anahtar.strip()] = gerekce.strip()
    return out


def denetle(tablolar: dict, istisna: dict):
    """→ (sızıntılar, bayat istisnalar, ayna sayımı, istisna isabeti)"""
    sizinti, ayna, isabet = [], {}, {}
    var = {dil: {} for dil in tablolar}
    for dil, girdiler in tablolar.items():
        for i, k, v in girdiler:
            var[dil][k] = v
            if not AD.search(v):
                continue
            if k.startswith("sk."):
                ayna.setdefault(dil, []).append(k)
            elif k in istisna:
                isabet.setdefault(dil, []).append(k)
            else:
                sizinti.append((dil, i, k, v))
    bayat = []
    for k in istisna:
        for dil in tablolar:
            if k not in var[dil]:
                bayat.append((dil, k, "tabloda yok"))
            elif not AD.search(var[dil][k]):
                bayat.append((dil, k, "artık P1X taşımıyor — listeden sil"))
    return sizinti, bayat, ayna, isabet


def oz_sinav() -> bool:
    ornek = (
        '/* P1X yorumda sayılmaz */\n'
        '"a.b" = "Earn P1X";\n'
        '"wallet.p1x" = "VIRTUAL $ WALLET";\n'
        '/* çok satırlı\n"c.d" = "P1X yorumda";\n*/\n'
        '"e.f" = "P1XUSDT";\n'
        '"g.h" = "%@ P1X";\n'
        '"sk.x" = "P1X";\n'
    )
    g = tablo_oku(ornek)
    s, b, a, i = denetle({"en": g}, {"g.h": "kod birimi"})
    return ([x[2] for x in s] == ["a.b", "e.f"] and not b
            and a == {"en": ["sk.x"]} and i == {"en": ["g.h"]})


def main(argv=None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    kok = Path(argv[argv.index("--kok") + 1]) if "--kok" in argv else Path(__file__).resolve().parents[2]
    yollar = {d: kok / "CryptoHighway" / "Localization" / f"{d}.lproj" for d in ("en", "tr")}
    istisna_yolu = kok / "tools" / "i18n" / "p1x_ad_istisna.txt"

    if not oz_sinav():
        print("🔴 ÖLÇÜLEMEDİ (p1x_ad): öz-sınav düştü — ayrıştırıcı bozuk, temiz DEĞİL")
        return 2
    for d, y in yollar.items():
        if not (y / "Localizable.strings").is_file():
            print(f"🔴 ÖLÇÜLEMEDİ (p1x_ad): {d} tablosu yok: {y / 'Localizable.strings'}")
            return 2
    if not istisna_yolu.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ (p1x_ad): istisna listesi yok: {istisna_yolu}")
        return 2

    tablolar, olcu = {}, {}
    for d, y in yollar.items():
        try:
            tablolar[d], ana, dosya = dil_oku(y)
        except Exception as e:                      # bozuk plist/utf-8 = ölçülemedi
            print(f"🔴 ÖLÇÜLEMEDİ (p1x_ad): {d} okunamadı: {e}")
            return 2
        olcu[d] = (ana, dosya)
        if ana < TABLO_ALT or dosya < DOSYA_ALT:
            print(f"🔴 ÖLÇÜLEMEDİ (p1x_ad): VAKUM — {d} Localizable {ana} satır (alt {TABLO_ALT}), "
                  f"{dosya} dosya (alt {DOSYA_ALT})")
            return 2

    istisna = istisna_oku(istisna_yolu)
    sizinti, bayat, ayna, isabet = denetle(tablolar, istisna)

    for dil, i, k, v in sizinti:
        print(f"🔴 A · P1X ADI GÖRÜNÜR [{dil}:{i}] \"{k}\" = \"{v[:90]}\"")
    for dil, k, neden in bayat:
        print(f"🔴 İ · İSTİSNA BAYAT [{dil}] {k}: {neden}")
    ayna_n = {d: len(v) for d, v in ayna.items()}
    ist_n = {d: len(v) for d, v in isabet.items()}
    print(f"  ⓘ ölçülen: EN {len(tablolar['en'])} · TR {len(tablolar['tr'])} değer "
          f"({olcu['en'][1]} + {olcu['tr'][1]} dosya; Localizable {olcu['en'][0]}/{olcu['tr'][0]}) · "
          f"'Virtual $' {sum(IZ['en'] in v for _, _, v in tablolar['en'])} · "
          f"'Sanal $' {sum(IZ['tr'] in v for _, _, v in tablolar['tr'])}")
    olu = sum(g.startswith("ÖLÜ") for g in istisna.values())
    print(f"  ⓘ istisna (dokunulmadı, liste yalnız daralır): EN {ist_n.get('en', 0)} · "
          f"TR {ist_n.get('tr', 0)} / liste {len(istisna)} = R4 kod birimi {len(istisna) - olu} "
          f"+ ölü kalıntı {olu}")
    if ayna:
        print(f"  ⓘ sk.* ayna (sahibi Server, kırmızı değil): "
              + " · ".join(f"{d} {n} ({', '.join(ayna[d][:3])})" for d, n in ayna_n.items()))
    if sizinti or bayat:
        print(f"🔴 p1x_ad: sızıntı {len(sizinti)} · bayat istisna {len(bayat)}")
        return 1
    # İz yalnız TEMİZ hükmünden önce sorulur: sızıntı bulan koşu zaten ölçmüştür.
    for d, g in tablolar.items():
        iz = sum(IZ[d] in v for _, _, v in g)
        if iz < IZ_ALT:
            print(f"🔴 ÖLÇÜLEMEDİ (p1x_ad): VAKUM — {d} '{IZ[d]}' izi {iz} (alt {IZ_ALT}); "
                  f"'0 sızıntı' süpürülmemiş/yanlış bir tablodan gelemez")
            return 2
    print(f"✅ P1X ADI GÖRÜNMEZ — 0 sızıntı ({len(tablolar['en'])} EN + {len(tablolar['tr'])} TR değer · "
          f"{olcu['en'][1]} + {olcu['tr'][1]} tablo · istisna {len(istisna)} adla listede)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
