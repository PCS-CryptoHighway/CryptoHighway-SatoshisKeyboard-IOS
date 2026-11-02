#!/usr/bin/env python3
"""
SK BİLGİ AYNASI — 191 EN bilgi sayfası Server'dan uygulamanın içine (M1-B3)

═══ NİYE AYNA, NİYE KOPYA ════════════════════════════════════════════════════
Kararı Reader verdi (2026-09-22, K1=A): ⓘ sayfaları uygulamanın İÇİNDE durur
ve ağsız okunur. İki seçenek elendi ve sebepleri ölçüldü: Swift'e çevirmek
(191 × 8 alan) M1-B2'de ölçülen tip denetleyicisi riskini büyütür; sunucudan
çekmek ⓘ'yi internete borçlandırır — oysa ⓘ bir AÇIKLAMADIR, canlı veri değil.

Kopya iki yönde de tehlikelidir ve bu betik iki yönü de ölçer:
  · kaynak değişip kopya kalırsa → uygulama BAYAT metin gösterir,
  · kopya elle düzeltilip kaynağa işlenmezse → iki gerçek doğar.
Bu yüzden ayna bir DOSYA LİSTESİ değil, ÖZET (sha256) listesidir.

═══ İKİ CİNS DOSYA, VE AYRIMI YAZILI ════════════════════════════════════════
  · AYNALI  : prototipten üretilen 34 grup (`Server/src/content/sk/info`).
              Kaynağı Server'dır; burada ELLE DÜZENLENMEZ.
  · YERLİ   : `kabuk.*.json` — M0'da doğan, prototipte KARŞILIĞI OLMAYAN
              sayfalar (ray pilleri). Kaynağı burasıdır.
YERLİ dosyalar Server'a KONMADI ve sebebi ölçüldü: `cikar.mjs` katalog
klasörünü kendi çıktısıyla yeniden yazıyor (index.json dahil), ve
`sk_tr_parite_guard` her EN dosyasına bir TR eşi arıyor. Prototipten
gelmeyen bir dosya o iki aracı kırar. Karar kendi kaynağının yanında durur.

═══ TÜRKÇE AYNA (2026-09-28, orkestra · Server `sk` @ 13a91769) ═══════════════
Server `info/index.json` › `tr` = `{durum, onayli: [grup…], bekleyen: [grup…]}`
(anahtarı `cikar.mjs` TR dosyalarının kendi `durum`undan üretir, elle
yazılmaz). Ayna YALNIZ `onayli` grupların `info-tr/<grup>.icerik.tr.json`
dosyalarını `SK/Bilgi/icerik-tr/`e kopyalar ve manifeste `aynaliTr` özetiyle
yazar; `bekleyen` grubun TR'si KOPYALANMAZ (okunmamış metin onaylı sayılmaz).
`icerik-tr/`de yerli TR (`kabuk.*`) dışında manifestte olmayan dosya kalırsa
kırmızı — bir grup onaydan düşerse eski TR'si sessizce oyuncuya gitmez.

═══ ARAYÜZ METNİ AYNASI — `--i18n` (I-A1, 2026-10-01) ═══════════════════════
SK arayüz metinlerinin (`sk.*`) evi Server'dır (ANDROID-MIMARI-NOTU §3.2,
S-A2 tohumu: `src/content/sk/i18n/{en,tr}/<grup>.json` + `index.json › i18n`).
iOS `Localizable.strings` bu evin AYNASIDIR; yön **Server → iOS**.
  · Yazım SATIR DÜZEYİNDEDİR: Server'daki her anahtarın iOS satırı yerinde
    düzeltilir, eksikse grubunun son satırının altına eklenir. Dosyanın geri
    kalanına (Classic anahtarları, yorumlar, sıra) dokunulmaz.
  · FAZLA SİLİNMEZ: iOS'ta olup Server'da olmayan `sk.*` (paralel dalın yeni
    anahtarı) yerinde kalır ve raporlanır; nöbeti kırmızı yakmaz.
  · ELLE DÜZELTME KIRMIZIDIR: aynalı bir satır ayna dışında değişirse
    `--dogrula` farkı anahtar anahtar yazar; manifestteki `hedefOzet` hangi
    grubun iOS'ta elle değiştiğini, `kaynakOzet` Server'ın ilerlediğini söyler.
  · YÜZDE KURALI (Server `%%` düzeltmesiyle aynı, iki yönde ölçülür):
    `yerTutucu` listesindeki anahtarda JSON `%` ↔ iOS `%%`; yer tutucusuz
    dizede `%` aynen ("TRAIL %"). `{{pN}}` ↔ özgün iOS belirteci, sırayla.
    Kaçış: ters bölü, çift tırnak, satır sonu, sekme. `--dogrula` hem
    Server → iOS çevirimini (bayt bayt) hem iOS → Server çözümünü (tohumun
    kuralı) karşılaştırır.

═══ ÇOĞUL — `i18n.cogul` (iOS Blok 178 · Server Blok 166) ════════════════════
Server i18next v4 çoğulu: `K_one` + `K_other`, çıplak K yok; `index.json ›
i18n.cogul` = {"grup:K": "pN"}. iOS karşılığı (Server manifestinin `bicim.
cogul` cümlesi): `.strings` K = `_other` (Server tohumu bunu okur) ve
`Localizable.stringsdict` K → biçim `%{N+1}$#@n@`, `n` one/other = iOS biçimi
(konumlu belirteç; sayı sona eklenen Int, `AppLocale.cogul` ile okunur).
Ayna stringsdict'te yalnız kendi işaretli bloğunu yazar; dosyanın geri kalanı
(yerli çoğullar, üst yorum) dokunulmaz. `--dogrula` girişleri bayt bayt sınar.

Kullanım:
  python3 tools/sk-bilgi/ayna.py --yaz             # ⓘ: Server'dan kopyalar, manifest yazar
  python3 tools/sk-bilgi/ayna.py --denetle         # ⓘ: yazmaz; fark varsa çıkış 1 (--dogrula aynı)
  python3 tools/sk-bilgi/ayna.py --i18n            # sk.*: Server JSON → iOS .strings + AYNA.json › i18n
  python3 tools/sk-bilgi/ayna.py --i18n --dogrula  # sk.*: yazmaz; fark 0 değilse çıkış 1, ölçülemedi 2
  python3 tools/sk-bilgi/ayna.py --i18n --eksik-birak  # sk.*: yalnız DEĞİŞEN satırı yazar; Server'da olup iOS'ta
                                                   # olmayan anahtar EKLENMEZ, raporlanır (paralel dilimin anahtarı —
                                                   # 4xx-satiri-3 ayna: I-P09c'nin p09.sure.* / seriSatiri / suresiDoldu);
                                                   # manifest diskteki hâlden yazılır, `--dogrula` eksiği kırmızı saymayı sürdürür
  Sunucu kökü: `SK_SUNUCU_WORKTREE=<kardeş klasör>` (köprünün `--yol` kipi).
"""
from __future__ import annotations

import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik"
MANIFEST = HEDEF / "AYNA.json"
KOPRU = KOK / "tools" / "ortak" / "sunucu_koprusu.sh"


def sunucu_koku() -> Path:
    """Sunucu deposunun kökü — köprünün `--yol` kipi (tek kural, tek yer):
    paralel sunucu dalında `SK_SUNUCU_WORKTREE=<kardeş klasör>`; yoksa `Server`.
    (2026-09-26: `Server` sabitti; `Server-m1c`deki içerik düzeltmesi aynaya
    alınamıyor, nöbet ana klasöre bakıyordu.) Köprü düşerse eski sabit."""
    if KOPRU.is_file():
        r = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip():
            return Path(r.stdout.strip())
    return KOK.parent / "Server"


SUNUCU = sunucu_koku()
KAYNAK = SUNUCU / "src" / "content" / "sk" / "info"
KAYNAK_TR = KAYNAK.parent / "info-tr"
HEDEF_TR = HEDEF.parent / "icerik-tr"

YERLI_ONEK = "kabuk."
EN_AZ_SAYFA = 150          # katalog bir turda yarılanırsa nöbet görsün


def ozet(yol: Path) -> str:
    return hashlib.sha256(yol.read_bytes()).hexdigest()


def kaynak_dosyalari() -> list[Path]:
    return sorted(p for p in KAYNAK.glob("*.icerik.json"))


def sayfa_say(yol: Path) -> int:
    return len(json.loads(yol.read_text(encoding="utf-8")).get("sayfalar", {}))


def tr_onayli() -> list[str] | None:
    """Server `index.json` › `tr.onayli` (grup adları). Okunamazsa None."""
    try:
        tr = json.loads((KAYNAK / "index.json").read_text(encoding="utf-8")).get("tr")
    except Exception:
        return None
    if isinstance(tr, dict) and isinstance(tr.get("onayli"), list):
        return sorted(tr["onayli"])
    if tr == "pending":
        return []
    return None


def tr_ad(grup: str) -> str:
    return f"{grup}.icerik.tr.json"


def olculemedi(m: str) -> int:
    print(f"🔴 ÖLÇÜLEMEDİ: {m}")
    return 2


def yaz() -> int:
    if not KAYNAK.is_dir():
        return olculemedi(f"kaynak katalog yok: {KAYNAK}")
    HEDEF.mkdir(parents=True, exist_ok=True)
    dosyalar = kaynak_dosyalari()
    if not dosyalar:
        return olculemedi("kaynak katalogda tek dosya yok")

    aynali = {}
    toplam = 0
    for src in dosyalar:
        shutil.copyfile(src, HEDEF / src.name)
        aynali[src.name] = ozet(src)
        toplam += sayfa_say(src)

    yerli = {}
    for p in sorted(HEDEF.glob(f"{YERLI_ONEK}*.json")):
        yerli[p.name] = ozet(p)
        toplam += sayfa_say(p)

    onayli = tr_onayli()
    if onayli is None:
        return olculemedi(f"TR anahtarı okunamadı: {KAYNAK / 'index.json'} › tr")
    HEDEF_TR.mkdir(parents=True, exist_ok=True)
    aynali_tr = {}
    for grup in onayli:
        src = KAYNAK_TR / tr_ad(grup)
        if not src.is_file():
            return olculemedi(f"onaylı grubun TR dosyası yok: {src}")
        shutil.copyfile(src, HEDEF_TR / src.name)
        aynali_tr[src.name] = ozet(src)
    for p in sorted(HEDEF_TR.glob("*.icerik.tr.json")):
        if not p.name.startswith(YERLI_ONEK) and p.name not in aynali_tr:
            p.unlink()   # onaydan düşen / bekleyen grubun eski TR'si oyuncuya gitmez

    # `i18n` bölümü (I-A1) bu yazımın konusu değil: olduğu gibi taşınır.
    i18n_bolumu = manifest_oku().get("i18n")
    MANIFEST.write_text(
        json.dumps(
            {
                "ne": "SK bilgi kataloğunun uygulama içi aynası (M1-B3, K1=A)",
                "kaynak": "Server/src/content/sk/info",
                "aynali": aynali,
                "yerli": yerli,
                "sayfa": toplam,
                "dil": "en",
                "aynaliTr": aynali_tr,
                "trKaynak": "Server/src/content/sk/info-tr (index.json › tr.onayli)",
                **({"i18n": i18n_bolumu} if i18n_bolumu is not None else {}),
            },
            ensure_ascii=False,
            indent=1,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"✅ ayna yazıldı: {len(aynali)} aynalı + {len(yerli)} yerli dosya · {toplam} sayfa · "
          f"TR {len(aynali_tr)} onaylı grup")
    return 0


def denetle() -> int:
    if not MANIFEST.is_file():
        return olculemedi(f"manifest yok: {MANIFEST}")
    if not KAYNAK.is_dir():
        return olculemedi(f"kaynak katalog yok: {KAYNAK}")

    man = json.loads(MANIFEST.read_text(encoding="utf-8"))
    aynali = man.get("aynali", {})
    yerli = man.get("yerli", {})
    hatalar: list[str] = []

    kaynaklar = {p.name: p for p in kaynak_dosyalari()}
    for ad in sorted(set(aynali) | set(kaynaklar)):
        if ad not in kaynaklar:
            hatalar.append(f"kaynakta YOK, aynada var: {ad}")
            continue
        if ad not in aynali:
            hatalar.append(f"kaynakta var, aynaya ALINMAMIŞ: {ad}")
            continue
        kopya = HEDEF / ad
        if not kopya.is_file():
            hatalar.append(f"kopya dosya kayıp: {ad}")
            continue
        k_ozet = ozet(kaynaklar[ad])
        if k_ozet != aynali[ad]:
            hatalar.append(f"KAYNAK DEĞİŞMİŞ, ayna bayat: {ad}")
        if ozet(kopya) != aynali[ad]:
            hatalar.append(f"KOPYA ELLE DEĞİŞMİŞ (ayna kaynağın kopyasıdır): {ad}")

    for ad, beklenen in sorted(yerli.items()):
        p = HEDEF / ad
        if not p.is_file():
            hatalar.append(f"yerli dosya kayıp: {ad}")
        elif ozet(p) != beklenen:
            hatalar.append(f"yerli dosya değişmiş, manifest tazelenmemiş: {ad}")

    diskteki_yerli = {p.name for p in HEDEF.glob(f"{YERLI_ONEK}*.json")}
    for ad in sorted(diskteki_yerli - set(yerli)):
        hatalar.append(f"yerli dosya manifeste YAZILMAMIŞ: {ad}")

    # ── TR aynası: kaynağın onaylı kümesi = manifest kümesi, özetler taze ──
    aynali_tr = man.get("aynaliTr")
    onayli = tr_onayli()
    if aynali_tr is None:
        hatalar.append("manifestte `aynaliTr` yok (TR aynası hiç yazılmamış)")
        aynali_tr = {}
    if onayli is None:
        hatalar.append(f"TR anahtarı okunamadı: {KAYNAK / 'index.json'} › tr")
    else:
        beklenen = {tr_ad(g) for g in onayli}
        for ad in sorted(beklenen - set(aynali_tr)):
            hatalar.append(f"TR onaylı ama aynaya ALINMAMIŞ: {ad}")
        for ad in sorted(set(aynali_tr) - beklenen):
            hatalar.append(f"TR aynada var ama kaynakta onaylı DEĞİL: {ad}")
    for ad, beklenen_ozet in sorted(aynali_tr.items()):
        kopya, src = HEDEF_TR / ad, KAYNAK_TR / ad
        if not kopya.is_file():
            hatalar.append(f"TR kopya kayıp: {ad}")
            continue
        if src.is_file() and ozet(src) != beklenen_ozet:
            hatalar.append(f"TR KAYNAK DEĞİŞMİŞ, ayna bayat: {ad}")
        if ozet(kopya) != beklenen_ozet:
            hatalar.append(f"TR KOPYA ELLE DEĞİŞMİŞ: {ad}")
    for p in sorted(HEDEF_TR.glob("*.icerik.tr.json")) if HEDEF_TR.is_dir() else []:
        if not p.name.startswith(YERLI_ONEK) and p.name not in aynali_tr:
            hatalar.append(f"icerik-tr'de manifestte OLMAYAN TR dosyası (oyuncuya gider): {p.name}")

    toplam = 0
    for ad in list(aynali) + list(yerli):
        p = HEDEF / ad
        if p.is_file():
            toplam += sayfa_say(p)
    if toplam < EN_AZ_SAYFA:
        hatalar.append(f"katalog küçülmüş: {toplam} sayfa (< {EN_AZ_SAYFA})")

    if hatalar:
        print("🔴 AYNA BOZUK")
        for h in hatalar:
            print(f"   · {h}")
        return 1
    print(f"✅ ayna taze: {len(aynali)} aynalı + {len(yerli)} yerli · {toplam} sayfa · TR {len(aynali_tr)} onaylı grup")
    return 0


# ═══════════════════════════════════════════════════════════════════════════
# ARAYÜZ METNİ AYNASI — `--i18n` (I-A1) · Server JSON → iOS `sk.*` `.strings`
# ═══════════════════════════════════════════════════════════════════════════
# Kural kaynağı Server'dadır, burada yeniden icat edilmez:
#   · geri çevirim  = `Server/tests/sk/i18n-tohum-ayna.test.ts` › A4 `iosaGeri`
#   · çözüm (ters)  = `Server/tools/sk-icerik/i18n-tohum.mjs` › `coz` + `yerTutucuya`
# İkisi de aşağıda satır satır karşılığıyla durur ve `--dogrula` her koşuda
# önce kendi öz-sınavını geçer (bozuk çevirici "fark 0" diyemesin).

I18N_EV = SUNUCU / "src" / "content" / "sk" / "i18n"
I18N_MANIFEST = SUNUCU / "src" / "content" / "sk" / "index.json"
DILLER = ("en", "tr")
STRINGS = {d: KOK / "CryptoHighway" / "Localization" / f"{d}.lproj" / "Localizable.strings"
           for d in DILLER}
STRINGSDICT = {d: KOK / "CryptoHighway" / "Localization" / f"{d}.lproj" / "Localizable.stringsdict"
               for d in DILLER}
COGUL_BAS = "\t<!-- ── sk.* çoğul · ayna: Server src/content/sk/i18n (index.json › i18n.cogul) — elle düzenlenmez ── -->"
COGUL_SON = "\t<!-- ── /sk.* çoğul aynası ── -->"
# SERVER'DAN ÖNCE İNEN (iOS Blok 336, orkestra 10-16; 317/319 kalıbı): iOS satırı
# Server'ın İLERİ dalındaki metni taşır, dalın Server kökü henüz taşımıyor. Satır
# yalnız bu baytla ölçülür (fark sayılmaz, hedef özeti Server değeriyle hesaplanır,
# `--i18n` yazımı ezmez). Kök bu metni yazınca 🔴 «SERVER İNDİ — istisnayı sil»;
# iOS satırı bu bayttan saparsa normal fark. Server 241 (f3fd4ccc) inince silinir.
# Birleşim 1022 (iOS 1022-I): Server 241 kökte indi → üç istisna kapandı (silindi).
SERVER_ONCE: dict[tuple[str, str], tuple[str, str]] = {}
I18N_EN_AZ = 700           # vakum çapası: bugün 862; katalog bir turda yarılanırsa nöbet görsün

# `"sk.grup.anahtar" = "değer";` — tohumun ve A4'ün düzenli ifadesiyle BİREBİR.
SATIR = re.compile(r'^\s*"(sk\.[^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
KABA = re.compile(r'^\s*"sk\.')
# Apple biçim belirteci: %@ %d %ld %lld %u %f %.2f %N$@ … (tohumun BELIRTEC'i)
BELIRTEC = r"%(?:(\d+)\$)?(?:[-+0#]*\d*(?:\.\d+)?)(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfeEgGcCsSp]"
YUZDE_YA_DA_BELIRTEC = re.compile(r"%%|" + BELIRTEC)
JSON_YER_TUTUCU = re.compile(r"\{\{p\d+\}\}")


class Olculemedi(Exception):
    pass


def ios_kacir(v: str) -> str:
    return v.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t")


def ios_coz(ham: str) -> str:
    return re.sub(r'\\(["\\nt])', lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), ham)


def iosa(deger: str, ozgun: list[str] | None) -> str:
    """JSON değeri → iOS ham değeri (A4 `iosaGeri`). Biçim dizesinde `%` → `%%`,
    `{{pN}}` → özgün belirteç (görünüş sırasıyla)."""
    v = deger
    if ozgun:
        v = v.replace("%", "%%")
        sayac = iter(ozgun)
        kalan = len(ozgun)

        def koy(_m: re.Match) -> str:
            nonlocal kalan
            kalan -= 1
            try:
                return next(sayac)
            except StopIteration:
                raise ValueError(f"fazla yer tutucu: {deger!r}") from None

        v = JSON_YER_TUTUCU.sub(koy, v)
        if kalan:
            raise ValueError(f"eksik yer tutucu: {deger!r}")
    return ios_kacir(v)


def jsona(ham: str) -> tuple[str, list[str]]:
    """iOS ham değeri → (JSON değeri, özgün belirteçler) — tohumun kuralı.
    `%%` önce tüketilir; biçim dizesinde `%`e iner, yer tutucusuz dizede kalır."""
    ozgun: list[str] = []
    sira = 0

    def cevir(m: re.Match) -> str:
        nonlocal sira
        if m.group(0) == "%%":
            return "\0"
        ozgun.append(m.group(0))
        if m.group(1):
            n = int(m.group(1))
        else:
            sira += 1
            n = sira
        return "{{p%d}}" % n

    yeni = YUZDE_YA_DA_BELIRTEC.sub(cevir, ios_coz(ham))
    return yeni.replace("\0", "%" if ozgun else "%%"), ozgun


def konumlu(v: str) -> str:
    """Konumsuz belirteçleri görünüş sırasıyla `%i$…` yapar (stringsdict
    değişkeninin içinde konumsuz belirteç argüman sırasını kaydırır)."""
    sira = 0

    def cevir(m: re.Match) -> str:
        nonlocal sira
        if m.group(0) == "%%" or m.group(1):
            return m.group(0)
        sira += 1
        return "%" + f"{sira}$" + m.group(0)[1:]

    return YUZDE_YA_DA_BELIRTEC.sub(cevir, v)


def cogul_girisi(one: str, other: str) -> dict:
    """Çözülmüş (kaçışsız) iOS biçimleri → stringsdict girişi. Sayı sona eklenen Int."""
    n = sum(1 for m in YUZDE_YA_DA_BELIRTEC.finditer(other) if m.group(0) != "%%")
    return {"NSStringLocalizedFormatKey": f"%{n + 1}$#@n@",
            "n": {"NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                  "NSStringFormatValueTypeKey": "d", "one": konumlu(one), "other": konumlu(other)}}


def _xml(v: str) -> str:
    return v.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def cogul_blogu(girisler: dict[str, dict]) -> list[str]:
    satir = [COGUL_BAS]
    for k in sorted(girisler):
        g = girisler[k]
        n = g["n"]
        satir += [f"\t<key>{_xml(k)}</key>", "\t<dict>",
                  "\t\t<key>NSStringLocalizedFormatKey</key>",
                  f"\t\t<string>{_xml(g['NSStringLocalizedFormatKey'])}</string>",
                  "\t\t<key>n</key>", "\t\t<dict>",
                  "\t\t\t<key>NSStringFormatSpecTypeKey</key>", f"\t\t\t<string>{n['NSStringFormatSpecTypeKey']}</string>",
                  "\t\t\t<key>NSStringFormatValueTypeKey</key>", f"\t\t\t<string>{n['NSStringFormatValueTypeKey']}</string>",
                  "\t\t\t<key>one</key>", f"\t\t\t<string>{_xml(n['one'])}</string>",
                  "\t\t\t<key>other</key>", f"\t\t\t<string>{_xml(n['other'])}</string>",
                  "\t\t</dict>", "\t</dict>"]
    return satir + [COGUL_SON]


def stringsdict_oku(d: str) -> dict:
    import plistlib
    yol = STRINGSDICT[d]
    if not yol.is_file():
        raise Olculemedi(f"iOS stringsdict yok: {yol.relative_to(KOK)}")
    with open(yol, "rb") as f:
        return plistlib.load(f)


def stringsdict_yaz(d: str, girisler: dict[str, dict]) -> None:
    yol = STRINGSDICT[d]
    satirlar = yol.read_text(encoding="utf-8").split("\n")
    if COGUL_BAS in satirlar:
        a = satirlar.index(COGUL_BAS)
        b = satirlar.index(COGUL_SON, a)
        del satirlar[a:b + 1]
    son = max(i for i, x in enumerate(satirlar) if x.strip() == "</dict>")
    satirlar[son:son] = cogul_blogu(girisler)
    yol.write_text("\n".join(satirlar), encoding="utf-8")


# Öz-sınav: (JSON değeri, özgün) ↔ iOS ham — iki yönde. Her biri gerçek bir sınıf.
OZ_SINAV = (
    ("Trailing stop {{p1}}%", ["%@"], "Trailing stop %@%%"),                 # EN yüzde kaçışı
    ("{{p1}} · likidasyon {{p2}}, %{{p3}} uzakta", ["%@", "%@", "%@"],
     "%@ · likidasyon %@, %%%@ uzakta"),                                     # TR önde yüzde
    ("TRAIL %", None, "TRAIL %"),                                             # yer tutucusuz: aynen
    ("sell-back 85% at opening", None, "sell-back 85% at opening"),
    ("{{p2}} önce, {{p1}} sonra", ["%2$@", "%1$@"], "%2$@ önce, %1$@ sonra"),  # konumlu
    ('"brief sol" de\nyeni satır\tsekme \\ ters', None,
     '\\"brief sol\\" de\\nyeni satır\\tsekme \\\\ ters'),                    # kaçışlar
)


def oz_sinav() -> list[str]:
    hata = []
    for deger, ozgun, ham in OZ_SINAV:
        if iosa(deger, ozgun) != ham:
            hata.append(f"öz-sınav Server → iOS: {deger!r} → {iosa(deger, ozgun)!r} ≠ {ham!r}")
        if jsona(ham) != (deger, ozgun or []):
            hata.append(f"öz-sınav iOS → Server: {ham!r} → {jsona(ham)!r} ≠ {(deger, ozgun or [])!r}")
    return hata


def manifest_oku() -> dict:
    if not MANIFEST.is_file():
        return {}
    return json.loads(MANIFEST.read_text(encoding="utf-8"))


def manifest_yaz(man: dict) -> None:
    MANIFEST.write_text(json.dumps(man, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def i18n_govdesi(m: dict) -> str:
    """Manifest içeriği; kaynak izi (commit, tarih) içerik DEĞİLDİR (tohumun `icerik()`i)."""
    return json.dumps({k: v for k, v in m.items() if k != "kaynakIzi"},
                      ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def server_katalogu() -> dict:
    """Server i18n evi → {sozluk: {dil: {tam: değer}}, ozgun: {(dil, tam): [...]},
    grup: [...], kaynakOzet: {...}, hata: [...]}. Ev yoksa Olculemedi."""
    if not I18N_MANIFEST.is_file():
        raise Olculemedi(f"Server manifesti yok: {I18N_MANIFEST}")
    try:
        man = json.loads(I18N_MANIFEST.read_text(encoding="utf-8"))["i18n"]
    except Exception as e:
        raise Olculemedi(f"Server `index.json › i18n` okunamadı: {e}")
    gruplar = list(man.get("grup") or {})
    if not gruplar:
        raise Olculemedi("Server `i18n.grup` boş")
    yer = man.get("yerTutucu") or {}
    bekleyen = {f"sk.{b.replace(':', '.', 1)}" for b in (man.get("bekleyen") or {}).get("tr", [])}
    hata: list[str] = []
    sozluk: dict[str, dict[str, str]] = {}
    ozgun: dict[tuple[str, str], list[str]] = {}
    kaynak_ozet: dict[str, str] = {}
    for d in DILLER:
        ev = I18N_EV / d
        if not ev.is_dir():
            raise Olculemedi(f"Server dil klasörü yok: {ev}")
        diskteki = sorted(p.stem for p in ev.glob("*.json"))
        for g in sorted(set(diskteki) - set(gruplar)):
            hata.append(f"Server {d}/{g}.json manifestte grup DEĞİL (bayat dosya)")
        sozluk[d] = {}
        for g in gruplar:
            yol = ev / f"{g}.json"
            if not yol.is_file():
                if d == "en":
                    hata.append(f"Server {d}/{g}.json YOK")
                continue
            kaynak_ozet[f"{d}/{g}.json"] = ozet(yol)
            for k, v in json.loads(yol.read_text(encoding="utf-8")).items():
                tam = f"sk.{g}.{k}"
                if not isinstance(v, str):
                    hata.append(f"Server {d}/{g}.json › {k}: değer metin değil")
                    continue
                sozluk[d][tam] = v
                oz = (yer.get(f"{g}:{k}") or {}).get(d)
                if oz:
                    ozgun[(d, tam)] = list(oz)
    kaynak_ozet["index.json#i18n"] = hashlib.sha256(i18n_govdesi(man).encode("utf-8")).hexdigest()

    # ── Server evinin kendi tutarlılığı (bozuksa aynalanmaz) ──
    en, tr = sozluk["en"], sozluk["tr"]
    if man.get("anahtar") != len(en):
        hata.append(f"Server manifest anahtar {man.get('anahtar')} ≠ EN JSON {len(en)}")
    for g in gruplar:
        n = sum(1 for t in en if t.startswith(f"sk.{g}."))
        if man["grup"][g] != n:
            hata.append(f"Server manifest grup {g}: {man['grup'][g]} ≠ EN JSON {n}")
    for t in sorted(set(tr) - set(en)):
        hata.append(f"Server TR'de var, EN'de YOK: {t}")
    if set(en) - set(tr) != bekleyen:
        hata.append(f"Server TR eksikleri `bekleyen.tr` ile tutmuyor: "
                    f"{sorted(set(en) - set(tr) ^ bekleyen)[:5]}")
    for anahtar in sorted(yer):
        g, k = anahtar.split(":", 1)
        if f"sk.{g}.{k}" not in en:
            hata.append(f"Server yerTutucu bayat (anahtar yok): {anahtar}")
    for d in DILLER:
        for tam, v in sozluk[d].items():
            oz = ozgun.get((d, tam))
            if oz:
                if "%%" in v:
                    hata.append(f"{d}: {tam} JSON'da `%%` — çift yüzde sızıntısı (Server düzeltmesi geri dönmüş; "
                                f"iOS'ta `%%%%` olurdu)")
                n = len(JSON_YER_TUTUCU.findall(v))
                if n != len(oz):
                    hata.append(f"{d}: {tam} yer tutucu sayısı {n} ≠ özgün belirteç {len(oz)}")
            else:
                if JSON_YER_TUTUCU.search(v):
                    hata.append(f"{d}: {tam} `{{{{pN}}}}` taşıyor ama `yerTutucu` kaydı yok "
                                f"(iOS'a çıplak `{{{{p1}}}}` giderdi)")
                if re.search(BELIRTEC, v.replace("%%", "")):
                    hata.append(f"{d}: {tam} yer tutucusuz dizede biçim belirteci "
                                f"(iOS'ta canlı `String(format:)` belirteci olurdu)")
    # ── Çoğul (Blok 166/178): K_one + K_other → .strings K (= _other) + stringsdict K ──
    cogul: dict[str, dict[str, tuple[str, str, list[str]]]] = {d: {} for d in DILLER}
    for gk in sorted(man.get("cogul") or {}):
        g, k = gk.split(":", 1)
        tam = f"sk.{g}.{k}"
        for d in DILLER:
            one, other = sozluk[d].pop(f"{tam}_one", None), sozluk[d].pop(f"{tam}_other", None)
            oz_one = ozgun.pop((d, f"{tam}_one"), [])
            oz = ozgun.pop((d, f"{tam}_other"), [])
            if one is None or other is None:
                hata.append(f"Server {d}: çoğul {gk} için {k}_one/_other eksik")
                continue
            if tam in sozluk[d]:
                hata.append(f"Server {d}: çoğul {gk} çıplak {k} de taşıyor (v4: çıplak K yok)")
            if oz_one != oz:
                hata.append(f"Server {d}: çoğul {gk} _one/_other yer tutucuları ayrı")
            sozluk[d][tam] = other
            if oz:
                ozgun[(d, tam)] = oz
            cogul[d][tam] = (one, other, oz)
    return {"sozluk": sozluk, "ozgun": ozgun, "grup": gruplar, "cogul": cogul,
            "kaynakOzet": kaynak_ozet, "hata": hata}


def yorum_durumlari(satirlar: list[str]) -> list[bool]:
    """Her satır için: satırın BAŞI bir `/* … */` bloğunun içinde mi."""
    durum, yorumda = [], False
    for s in satirlar:
        durum.append(yorumda)
        i, dizide = 0, False
        while i < len(s):
            if yorumda:
                if s.startswith("*/", i):
                    yorumda, i = False, i + 2
                    continue
            elif dizide:
                if s[i] == "\\":
                    i += 2
                    continue
                if s[i] == '"':
                    dizide = False
            elif s[i] == '"':
                dizide = True
            elif s.startswith("/*", i):
                yorumda, i = True, i + 2
                continue
            elif s.startswith("//", i):
                break
            i += 1
    return durum


def ios_oku(d: str) -> tuple[list[str], dict[str, tuple[int, str]], list[str]]:
    """iOS `.strings` → (satırlar, {tam: (satır no, HAM değer)}, hatalar)."""
    yol = STRINGS[d]
    if not yol.is_file():
        raise Olculemedi(f"iOS strings yok: {yol.relative_to(KOK)}")
    satirlar = yol.read_text(encoding="utf-8").split("\n")
    durum = yorum_durumlari(satirlar)
    kayit: dict[str, tuple[int, str]] = {}
    hata: list[str] = []
    for i, s in enumerate(satirlar):
        if not KABA.match(s):
            continue
        m = SATIR.match(s)
        if durum[i]:
            hata.append(f"{d}:{i + 1} yorum içinde sk.* satırı (canlı değil): {s.strip()[:70]}")
        elif not m:
            hata.append(f"{d}:{i + 1} ayrıştırılamayan sk.* satırı: {s.strip()[:70]}")
        elif m.group(1) in kayit:
            hata.append(f"{d}:{i + 1} yinelenen anahtar {m.group(1)} (ilki satır {kayit[m.group(1)][0] + 1})")
        else:
            kayit[m.group(1)] = (i, m.group(2))
    return satirlar, kayit, hata


def hedef_ozeti(d: str, sozluk: dict[str, str], kayit: dict[str, tuple[int, str]],
                gruplar: list[str]) -> dict[str, str]:
    """Aynalı satırların iOS'taki HAM hâli, grup grup (Server sırası). Elle
    düzeltilen satır, kaynağı değişmeden bu özeti değiştirir."""
    ozetler = {}
    for g in gruplar:
        govde = "\n".join(f"{t}\t{kayit[t][1] if t in kayit else '∅'}"
                          for t in sozluk if t.startswith(f"sk.{g}."))
        if govde:
            ozetler[f"{d}/{g}"] = hashlib.sha256(govde.encode("utf-8")).hexdigest()
    return ozetler


def i18n_olc() -> dict:
    """Ortak ölçüm: Server katalogu + iki iOS dosyası + anahtar düzeyinde fark."""
    sk = server_katalogu()
    sonuc = {"sk": sk, "dil": {}, "hata": list(sk["hata"]), "hedefOzet": {}, "serverOnce": []}
    for d in DILLER:
        satirlar, kayit, hata = ios_oku(d)
        sonuc["hata"] += hata
        sozluk = sk["sozluk"][d]
        eksik, degisen, ters = [], [], []
        kayit_ozet = dict(kayit)
        for (sd, st) in SERVER_ONCE:
            if sd == d and st not in sozluk:
                sonuc["hata"].append(f"{d}: Server'dan önce inen {st} Server katalogunda yok — istisna bayat")
        for tam, deger in sozluk.items():
            oz = sk["ozgun"].get((d, tam))
            try:
                beklenen = iosa(deger, oz)
            except ValueError as e:
                sonuc["hata"].append(f"{d}: {tam} çevrilemedi: {e}")
                continue
            if tam not in kayit:
                eksik.append(tam)
                continue
            ham = kayit[tam][1]
            once = SERVER_ONCE.get((d, tam))
            if once is not None:
                if beklenen == once[0]:
                    sonuc["hata"].append(f"{d}: SERVER İNDİ — {tam} Server kökünde de «{once[0]}»; "
                                         f"`SERVER_ONCE` istisnasını sil")
                elif ham == once[0]:
                    sonuc["serverOnce"].append((d, tam, beklenen))
                    kayit_ozet[tam] = (kayit[tam][0], beklenen)   # özet ayna hâliyle
                    continue
                elif ham == beklenen:
                    sonuc["hata"].append(f"{d}: Server'dan önce inen {tam} iOS'ta yok (hâlâ kök metni "
                                         f"«{ham}») — «{once[0]}» yazılmalı ya da istisna silinmeli")
            if ham != beklenen:
                degisen.append((tam, beklenen, ham))
            elif jsona(ham) != (deger, oz or []):
                # İleri yön tuttu ama geri çözüm tutmuyor: çevirici asimetrik.
                ters.append((tam, jsona(ham)[0], deger))
        fazla = [t for t in kayit if t not in sozluk]
        cogul_bek: dict[str, dict] = {}
        for tam, (one, other, oz) in sk["cogul"][d].items():
            try:
                cogul_bek[tam] = cogul_girisi(ios_coz(iosa(one, oz)), ios_coz(iosa(other, oz)))
            except ValueError as e:
                sonuc["hata"].append(f"{d}: çoğul {tam} çevrilemedi: {e}")
        sd = stringsdict_oku(d)
        cogul_fark = [t for t, g in cogul_bek.items() if sd.get(t) != g]
        sonuc["dil"][d] = {"satirlar": satirlar, "kayit": kayit, "eksik": eksik,
                           "degisen": degisen, "ters": ters, "fazla": fazla, "server": len(sozluk),
                           "cogul": cogul_bek, "cogulFark": cogul_fark}
        sonuc["hedefOzet"].update(hedef_ozeti(d, sozluk, kayit_ozet, sk["grup"]))
    return sonuc


def i18n_dogrula() -> int:
    """Yazmaz. Çıkış 0 = fark 0 · 1 = fark/hata · 2 = ölçülemedi."""
    oz = oz_sinav()
    if oz:
        return olculemedi("çevirici öz-sınavı düştü — " + " · ".join(oz))
    try:
        olcum = i18n_olc()
    except Olculemedi as e:
        return olculemedi(str(e))
    sk, hatalar = olcum["sk"], list(olcum["hata"])
    fark = 0
    for d in DILLER:
        o = olcum["dil"][d]
        fark += len(o["eksik"]) + len(o["degisen"])
        for t in o["eksik"]:
            hatalar.append(f"{d}: eksik (Server'da var, iOS'ta YOK): {t}")
        for t, bek, ham in o["degisen"]:
            hatalar.append(f"{d}: değişen {t}: iOS «{ham}» ≠ Server «{bek}»")
        for t, coz, deger in o["ters"]:
            hatalar.append(f"{d}: ters yön {t}: iOS çözümü «{coz}» ≠ Server JSON «{deger}»")
        fark += len(o["cogulFark"])
        for t in o["cogulFark"]:
            hatalar.append(f"{d}: çoğul {t}: Localizable.stringsdict girişi Server _one/_other ile aynı değil "
                           f"(`ayna.py --i18n` koş)")
    en_say = olcum["dil"]["en"]["server"]
    if en_say < I18N_EN_AZ:
        hatalar.append(f"Server katalogu küçülmüş: {en_say} anahtar (< {I18N_EN_AZ})")

    # ── Manifest: hangi taraf kıpırdadı ──
    man = manifest_oku().get("i18n")
    if man is None:
        hatalar.append("AYNA.json'da `i18n` bölümü yok — `ayna.py --i18n` hiç koşulmamış")
    else:
        eski_k, yeni_k = man.get("kaynakOzet") or {}, sk["kaynakOzet"]
        for ad in sorted(set(eski_k) | set(yeni_k)):
            if eski_k.get(ad) != yeni_k.get(ad):
                hatalar.append(f"KAYNAK DEĞİŞMİŞ, ayna bayat: Server {ad} (`ayna.py --i18n` koş)")
        # Elle düzeltme: grubun KAYNAĞI (dil dosyası + yer tutucu manifesti) son
        # aynadan beri aynıyken iOS'taki aynalı satırları değişmişse. Kaynak da
        # değiştiyse anahtar düzeyindeki fark zaten yazıldı; özet karışmaz.
        eski_h, yeni_h = man.get("hedefOzet") or {}, olcum["hedefOzet"]
        index_ayni = eski_k.get("index.json#i18n") == yeni_k.get("index.json#i18n")
        for ad in sorted(set(eski_h) | set(yeni_h)):
            kaynak_ayni = index_ayni and eski_k.get(f"{ad}.json") == yeni_k.get(f"{ad}.json")
            if kaynak_ayni and eski_h.get(ad) != yeni_h.get(ad):
                hatalar.append(f"iOS'ta ELLE DEĞİŞMİŞ: {ad} grubunun aynalı sk.* satırı ayna dışında "
                               f"düzenlenmiş (metin Server'da değişir, sonra `ayna.py --i18n`)")

    fazla = {d: olcum["dil"][d]["fazla"] for d in DILLER}
    yuzde = sum(1 for (d, t) in sk["ozgun"] if "%" in sk["sozluk"][d][t])
    ozet_satiri = json.dumps({
        "en": olcum["dil"]["en"]["server"], "tr": olcum["dil"]["tr"]["server"],
        "grup": len(sk["grup"]), "fark": fark, "hata": len(hatalar),
        "fazla": {d: len(v) for d, v in fazla.items()},
        "yuzdeKacisli": yuzde, "ozSinav": len(OZ_SINAV),
        "cogul": len(olcum["dil"]["en"]["cogul"])}, ensure_ascii=False)
    for d, tam, bek in olcum["serverOnce"]:
        print(f"ⓘ  {d}: Server'dan önce inen {tam} «{SERVER_ONCE[(d, tam)][0]}» (kök «{bek}»; "
              f"{SERVER_ONCE[(d, tam)][1]})")
    for d in DILLER:
        if fazla[d]:
            print(f"ⓘ  {d}: FAZLA {len(fazla[d])} sk.* (iOS'ta var, Server'da yok — silinmedi, "
                  f"Server'a taşınmalı): {', '.join(fazla[d][:8])}{' …' if len(fazla[d]) > 8 else ''}")
    if hatalar:
        print(f"🔴 I18N AYNASI BOZUK — fark {fark} · hata {len(hatalar)}")
        for h in hatalar[:60]:
            print(f"   · {h}")
        if len(hatalar) > 60:
            print(f"   · … {len(hatalar) - 60} satır daha")
        print("ÖZET " + ozet_satiri)
        return 1
    print(f"✅ i18n ayna taze: EN {olcum['dil']['en']['server']} · TR {olcum['dil']['tr']['server']} "
          f"anahtar · {len(sk['grup'])} grup · fark 0 · iki yön (Server → iOS bayt bayt, iOS → Server "
          f"çözüm) · yüzde kaçışlı {yuzde} · öz-sınav {len(OZ_SINAV)}/{len(OZ_SINAV)} · "
          f"fazla EN {len(fazla['en'])} / TR {len(fazla['tr'])} · çoğul {len(olcum['dil']['en']['cogul'])} stringsdict")
    print("ÖZET " + ozet_satiri)
    return 0


def i18n_yaz(eksik_birak: bool = False) -> int:
    """Server → iOS. Yalnız Server'daki anahtarların satırı yazılır; fazla kalır.
    `eksik_birak`: Server'da olup iOS'ta olmayan anahtar eklenmez (paralel dilimin anahtarı), raporlanır."""
    oz = oz_sinav()
    if oz:
        return olculemedi("çevirici öz-sınavı düştü — " + " · ".join(oz))
    try:
        olcum = i18n_olc()
    except Olculemedi as e:
        return olculemedi(str(e))
    sk = olcum["sk"]
    engel = olcum["hata"]
    if engel:
        print("🔴 YAZILMADI — önce bunlar düzelmeli (Server evi ya da iOS satır biçimi):")
        for h in engel[:40]:
            print(f"   · {h}")
        return 1

    rapor = []
    for d in DILLER:
        o = olcum["dil"][d]
        satirlar = list(o["satirlar"])
        sozluk, kayit = sk["sozluk"][d], o["kayit"]
        for tam, bek, _ham in o["degisen"]:
            satirlar[kayit[tam][0]] = f'"{tam}" = "{bek}";'
        # Eksikler: grubun iOS'taki son satırının altına, Server sırasıyla;
        # grup iOS'ta hiç yoksa dosya sonuna başlıklı blok.
        eksik_grup: dict[str, list[str]] = {}
        for tam in ([] if eksik_birak else o["eksik"]):
            eksik_grup.setdefault(tam.split(".")[1], []).append(tam)
        son_satir = {}
        for tam, (i, _) in kayit.items():
            g = tam.split(".")[1]
            son_satir[g] = max(son_satir.get(g, -1), i)
        yeni_satir = lambda t: f'"{t}" = "{iosa(sozluk[t], sk["ozgun"].get((d, t)))}";'
        alttan = sorted(((son_satir[g], g) for g in eksik_grup if g in son_satir), reverse=True)
        for i, g in alttan:   # alttan yukarı: üstteki satır numaraları kaymaz
            satirlar[i + 1:i + 1] = [yeni_satir(t) for t in eksik_grup[g]]
        yeni_gruplar = [g for g in eksik_grup if g not in son_satir]
        if yeni_gruplar:
            kuyruk = 1 if satirlar and satirlar[-1] == "" else 0
            blok = []
            for g in yeni_gruplar:
                blok += ["", f"/* ── sk.{g} · ayna: Server src/content/sk/i18n ({d}) — elle düzenlenmez ── */"]
                blok += [yeni_satir(t) for t in eksik_grup[g]]
            satirlar[len(satirlar) - kuyruk:len(satirlar) - kuyruk] = blok
        if satirlar != o["satirlar"]:
            STRINGS[d].write_text("\n".join(satirlar), encoding="utf-8")
        eklenen = 0 if eksik_birak else len(o['eksik'])
        birakilan = f" · BIRAKILAN {len(o['eksik'])} ({', '.join(o['eksik'][:6])})" if eksik_birak and o['eksik'] else ""
        rapor.append(f"{d}: güncellenen {len(o['degisen'])} · eklenen {eklenen}{birakilan} · "
                     f"fazla (silinmedi) {len(o['fazla'])}")
        lint = subprocess.run(["plutil", "-lint", str(STRINGS[d])], capture_output=True, text=True)
        if lint.returncode != 0:
            print(f"🔴 plutil -lint {d}: {(lint.stdout + lint.stderr).strip()}")
            return 1
        if o["cogulFark"]:
            stringsdict_yaz(d, o["cogul"])
            lint = subprocess.run(["plutil", "-lint", str(STRINGSDICT[d])], capture_output=True, text=True)
            if lint.returncode != 0:
                print(f"🔴 plutil -lint {d} stringsdict: {(lint.stdout + lint.stderr).strip()}")
                return 1
        rapor[-1] += f" · çoğul stringsdict {len(o['cogulFark'])}/{len(o['cogul'])}"

    # Manifest: yazımdan SONRA yeniden ölç (hedef özeti diskteki hâlden).
    son = i18n_olc()
    man = manifest_oku()
    man["i18n"] = {
        "ne": "SK arayüz metinleri (sk.*) — Server i18n evinin iOS .strings aynası (I-A1)",
        "kaynak": "Server/src/content/sk/i18n/{en,tr}/<grup>.json + index.json › i18n (yerTutucu, bekleyen)",
        "hedef": "CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings › sk.*",
        "yon": "Server → iOS. Aynalı sk.* satırı iOS'ta elle düzenlenmez; Server'da olmayan sk.* "
               "(fazla) silinmez, raporlanır.",
        "kural": {
            "yuzde": "yerTutucu anahtarında JSON % ↔ iOS %%; yer tutucusuz dizede % aynen",
            "yerTutucu": "{{pN}} ↔ index.json › i18n.yerTutucu özgün belirteci, görünüş sırasıyla",
            "kacis": "ters bölü, çift tırnak, satır sonu, sekme",
            "cogul": "i18n.cogul K_one/K_other → .strings K = _other + Localizable.stringsdict K "
                     "(%{N+1}$#@n@, konumlu belirteç, sayı sona eklenen Int)",
        },
        "anahtar": {d: son["dil"][d]["server"] for d in DILLER},
        "cogul": sorted(son["dil"]["en"]["cogul"]),
        "grup": len(sk["grup"]),
        "kaynakOzet": son["sk"]["kaynakOzet"],
        "hedefOzet": son["hedefOzet"],
    }
    manifest_yaz(man)
    print("✅ i18n ayna yazıldı · " + " · ".join(rapor))
    return i18n_dogrula()


if __name__ == "__main__":
    if "--i18n" in sys.argv:
        sys.exit(i18n_dogrula() if ("--dogrula" in sys.argv or "--denetle" in sys.argv) else i18n_yaz("--eksik-birak" in sys.argv))
    if "--yaz" in sys.argv:
        sys.exit(yaz())
    sys.exit(denetle())
