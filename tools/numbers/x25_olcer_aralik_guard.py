#!/usr/bin/env python3
"""
X25 ÖLÇER ARALIK NÖBETİ — tek satır ölçeri harf aralığını nereden gelirse gelsin görür (iOS X25 · 549 notu 3da52b84)

═══ NEDEN ═════════════════════════════════════════════════════════════════
`SKTekSatirOlcer` gereken ölçeği HARFSİZ genişlikle hesaplar (`minimumScaleFactor` glifi küçültür, `tracking`i
küçültmez — 544 bulgusu). 549'un ölçeri aralığı yalnız `rdlYazi` yazının İÇİNDEYSE sıfırlayabiliyordu; iki kör yer
kaldı (549 DURUM «Kör kalan» + N4):
  1. Rol ya da `.tracking` ATADA (kapsayıcıda): harfsiz kopya aralığı taşımaya devam ediyordu → hesap eski
     `yuva/doğal` hâline düşüyordu.
  2. `Text`e YAPIŞIK `.tracking(x)` / `.kerning(x)` (eski ekranlar): Text'in kendi değeri ortamdan ezilemez
     (macOS deneyi 11-07: `Text.tracking(5)` dıştan `.tracking(0)` ile 139 pt kalır, View aralığı 99'a iner).
X25: harfsiz kopya `skOlcumDisAraliksiz()` (= içteki `.tracking(0)`) ile atanın aralığını sıfırlar; `skTekSatir`
zincirindeki her elle aralık `skHarfAraligi(x)`ten geçer (aynı çizim, ölçüm kipinde 0 + harf başı bildirim).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  A1 KABLO — ölçerin harfsiz kopyası `skOlcumDisAraliksiz()` çağırır; `skHarfAraligi` ölçüm ortamını okur,
     bildirimi yapar; Release yolu yalnız `.tracking(pt)`; ölçüm bloğu DEBUG içinde.
  A2 PROB — ürünün iki saf bloğu (`HARF-ARALIGI-OLCUM-SAF`, `SK-HARF-ARALIGI`) macOS SwiftUI ile derlenip koşar:
     P1 atadaki View aralığı ölçer kopyasında sıfır · P2 `skHarfAraligi` ölçüm kipinde sıfır + harf başı bildirir ·
     P3 `skHarfAraligi(x)` çizimi `Text.tracking(x)` ile piksel piksel AYNI (görünüm değişmedi) · P4 Release derlemesi
     de aynı çizim · P5 Text'e yapışık aralık ezilemez (yasak A3'ün gerekçesi; SwiftUI değişirse nöbet söyler).
  A3 ZİNCİR — `CryptoHighway/**/*.swift`te her `.skTekSatir()` ifadesi (parantez/küme dengeli geri tarama: kabın
     içindeki yazılar dahil) `.tracking(` / `.kerning(` taşımaz; `SKIkiKatman.swift` (yardımcının evi) hariç.
  V1 VAKUM — prob 5 iddia koştu + KÖR OLMAMA KANITI (aşağıda K1–K3); sabit ifade tabanı YOK (#489).

═══ TABAN NEDEN GÖRELİ (#489) ═════════════════════════════════════════════
Eski V1 sabit sayıydı (900 → 886 → 874): AX1 rol kuralı her yazıyı tek satır sözleşmesinden saran / doğal enli
sözleşmeye (`skSatirSarar`) taşıdıkça sayı meşru olarak düşüyor, taban her süpürmede ELLE indiriliyordu (#481 · #483 ·
#485 · #488). Elle indirme hem iş hem gevşetme fırsatı: indirirken sessizce silinen ifade de yutulur. Bugünkü kural
sayıyı sabitle değil, KANITLA sınar:
  K1 ÇAPA — `CAPA_DOSYALARI`nın her biri taramada yer alır ve en az bir `skTekSatir` / `skSatirSarar` ifadesi verir
     (dağınık klasörler: tarama yolu / süzgeci bozulursa, ağaç boşalırsa çapa düşer). Taşıma çapayı bozmaz (iki yardımcı
     birlikte sayılır).
  K2 DOSYA KAPSAMI — taranan dosya sayısı diskteki Swift sayısının (bağımsız `os.walk`, yalnız yardımcının evi hariç)
     ≥ %99'u; diskteki sayı HEAD'in izlediği Swift sayısının ≥ %95'i (yarım / boşaltılmış ağaç kırmızı).
  K3 DENGE — toplam = `skTekSatir` + `skSatirSarar` ifadesi; toplam ≥ TABAN toplamı − izin. TABAN = `git merge-base
     HEAD origin/sk` ağacı (aynı sayım kuralıyla `git cat-file`dan okunur; `SK_X25_TABAN_REF` başka ref verir). HEAD
     origin/sk'nin ucundaysa (iniş sonrası ana dal filosu) merge-base = HEAD olur ve nöbet kendine karşı ölçerdi (kör) →
     taban HEAD~1 (ilk ebeveyn: inişten önceki sk). Yerel origin/sk 72 saatten eskiyse uyarı (fetch). Tek satırdan
     sarara taşıma toplamı değiştirmez → yeşil; ifade sessizce silinirse (commit edilmiş olsa da) toplam düşer →
     kırmızı. Taban git'ten okunamazsa ÖLÇÜLEMEDİ = kırmızı.
     İZİN (bilinçli silme, ör. ölü ekran): kalıcı yol commit izi `X25-Silme: <n> #<issue>` (taban..HEAD aralığındaki
     commit'lerde; inişten sonra da görünür). Elle tek nöbet koşusu için `SK_X25_SILME="<n> #<issue>"`; filo
     (`tools/nobetler.sh`, kanca dahil) bu değişkeni siler ve `SK_NOBET_FILO=1` koyar — miras kalan izin her itmeye
     sızmasın; nöbet filo altında env iznini yok sayar. Toplam izin ≤ IZIN_SINIRI (20); aşan ya da biçimsiz izin
     kırmızı. Sayı nöbete yazılmaz.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

KOK = Path(os.environ.get("SK_X25_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KATMAN = UYG / "SK/Bilgi/SKIkiKatman.swift"
# #489: sabit asgari ifade tabanı (874) kalktı → K1–K3 (başlık notu). Çapalar farklı klasörlerden.
CAPA_DOSYALARI = [
    "CryptoHighway/SK/Arena/SKArenaDuelEkrani.swift",
    "CryptoHighway/SK/Lsa/SKLsaEkrani.swift",
    "CryptoHighway/SK/MergeFall/SKMergeFallEkrani.swift",
    "CryptoHighway/SK/Coin/SKCoinsGovdesi.swift",
    "CryptoHighway/SK/Lfk/SKLaserEkrani.swift",
    "CryptoHighway/View/Main/History/HistoryView.swift",
    "CryptoHighway/NewComponents/Common/HoloFrame.swift",
    "CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift",
]
TARAMA_ORANI = 0.99   # taranan / diskteki Swift
DISK_ORANI = 0.95     # diskteki / HEAD'in izlediği Swift
TOLERANS = 0          # toplamda izinli düşüş (bilinçli silme yalnız commit izi / elle SK_X25_SILME ile)
IZIN_SINIRI = 20      # bir dalın toplam silme izni üst sınırı
BAYAT_SAAT = 72       # yerel origin/sk bundan eskiyse uyar
DEV = {**os.environ, "DEVELOPER_DIR": "/Applications/Xcode.app/Contents/Developer"}

CAPALAR = [
    ("ham.environment(\\.skOlcumAraliksiz, true).fixedSize().skOlcumDisAraliksiz().hidden()",
     "ölçerin harfsiz kopyası atadaki aralığı sıfırlamıyor"),
    ("func skOlcumDisAraliksiz() -> some View { tracking(0) }", "dış aralık sıfırlayıcı değişti"),
    ("func skHarfAraligi(_ pt: CGFloat) -> some View { modifier(SKHarfAraligiUygulayici(pt: pt)) }",
     "skHarfAraligi yardımcısı yok"),
    ("            .tracking(araliksiz ? 0 : pt)\n            .preference(key: SKOlcumHarfAraligiKey.self, value: araliksiz ? pt : 0)",
     "skHarfAraligi ölçüm kipinde sıfırlamıyor / bildirmiyor"),
    ("        #else\n        content.tracking(pt)\n        #endif", "skHarfAraligi Release yolu yalnız tracking değil"),
]

PROB = r'''
import SwiftUI
import AppKit
var bildirilen: CGFloat = -1
@MainActor func gen<V: View>(_ v: V) -> CGFloat { ImageRenderer(content: v.fixedSize()).nsImage?.size.width ?? -1 }
@MainActor func png<V: View>(_ v: V) -> Data? {
    let r = ImageRenderer(content: v.fixedSize()); r.scale = 2
    guard let i = r.nsImage, let t = i.tiffRepresentation else { return nil }
    return NSBitmapImageRep(data: t)?.representation(using: .png, properties: [:])
}
@MainActor func kos() {
    let f = Font.system(size: 20, weight: .black, design: .monospaced)
    let yalin = gen(Text("ABCDEFGH").font(f))
    let araliki = gen(Text("ABCDEFGH").font(f).tracking(5))
    print("P0 \(yalin < araliki ? 1 : 0) \(yalin) \(araliki)")
    #if DEBUG
    func olcer<V: View>(_ ham: V) -> some View { ham.environment(\.skOlcumAraliksiz, true).fixedSize().skOlcumDisAraliksiz() }
    print("P1 \(gen(VStack { olcer(Text("ABCDEFGH").font(f)) }.tracking(5)) == yalin ? 1 : 0)")
    let p2 = gen(olcer(Text("ABCDEFGH").font(f).skHarfAraligi(5)
        .backgroundPreferenceValue(SKOlcumHarfAraligiKey.self) { v in let _ = { bildirilen = v }(); Color.clear }))
    print("P2 \(p2 == yalin && bildirilen == 5 ? 1 : 0) \(p2) \(bildirilen)")
    print("P5 \(gen(olcer(Text("ABCDEFGH").font(f).tracking(5))) == araliki ? 1 : 0)")
    #endif
    let a = png(Text("ABCDEFGH").font(f).tracking(5)), b = png(Text("ABCDEFGH").font(f).skHarfAraligi(5))
    let c = png(Text("Iş 7").font(.system(size: 13, weight: .semibold)).tracking(1.5))
    let d = png(Text("Iş 7").font(.system(size: 13, weight: .semibold)).skHarfAraligi(1.5))
    print("P3 \(a != nil && a == b && c != nil && c == d ? 1 : 0)")
}
@main struct Prob { static func main() { MainActor.assumeIsolated { kos() } } }
'''


def blok(metin: str, ad: str) -> str | None:
    m = re.search(rf"// {ad}:BAS\n(.*?)// {ad}:SON", metin, re.S)
    return m.group(1) if m else None


def prob(katman: str) -> tuple[dict[str, bool], list[str]]:
    h: list[str] = []
    olcum, yardimci = blok(katman, "HARF-ARALIGI-OLCUM-SAF"), blok(katman, "SK-HARF-ARALIGI")
    if olcum is None or yardimci is None:
        return {}, ["V1 VAKUM: HARF-ARALIGI-OLCUM-SAF / SK-HARF-ARALIGI bloğu yok"]
    sonuc: dict[str, bool] = {}
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        (td / "olcum.swift").write_text("import SwiftUI\n" + olcum, encoding="utf-8")
        (td / "yardimci.swift").write_text("import SwiftUI\n" + yardimci, encoding="utf-8")
        (td / "prob.swift").write_text(PROB, encoding="utf-8")
        for kip, bayrak in (("debug", ["-D", "DEBUG"]), ("release", [])):
            dosyalar = [str(td / "yardimci.swift"), str(td / "prob.swift")]
            if kip == "debug":
                dosyalar.insert(0, str(td / "olcum.swift"))
            ikili = td / f"prob-{kip}"
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *bayrak, *dosyalar, "-o", str(ikili)],
                               capture_output=True, text=True, env=DEV)
            if r.returncode != 0:
                h.append(f"A2 PROB ({kip}) derlenmedi — ÖLÇÜLEMEDİ: {(r.stderr or r.stdout).strip()[:300]}")
                continue
            r = subprocess.run([str(ikili)], capture_output=True, text=True, env=DEV, timeout=120)
            for satir in r.stdout.splitlines():
                p = satir.split()
                if p and p[0] in {"P0", "P1", "P2", "P3", "P5"}:
                    anahtar = "P4" if (kip == "release" and p[0] == "P3") else p[0]
                    if kip == "release" and p[0] == "P0":
                        continue
                    sonuc[anahtar] = p[1] == "1"
    adlar = {"P0": "deney zemini (aralık genişletmiyor)", "P1": "atadaki View aralığı ölçer kopyasında sıfırlanmıyor",
             "P2": "skHarfAraligi ölçüm kipinde sıfırlamıyor ya da harf başı bildirmiyor",
             "P3": "skHarfAraligi çizimi Text.tracking ile aynı değil (görünüm değişti)",
             "P4": "Release'de skHarfAraligi çizimi Text.tracking ile aynı değil",
             "P5": "Text'e yapışık aralık artık ezilebiliyor — A3 yasağını yeniden değerlendir"}
    for k, ad in adlar.items():
        if k not in sonuc:
            h.append(f"A2 PROB {k}: sonuç yok — ÖLÇÜLEMEDİ")
        elif not sonuc[k]:
            h.append(f"A2 PROB {k}: {ad}")
    return sonuc, h


def kodsuz(satir: str) -> str:
    """Dize ve yorumları boşalt (küme/parantez sayımı için)."""
    satir = re.sub(r'"(?:\\.|[^"\\])*"', '""', satir)
    return satir.split("//", 1)[0]


def ifade(satirlar: list[str], i: int) -> str:
    """`.skTekSatir()`in uygulandığı ifadenin metni: zincir başına ve açık kalan kümelerin başına kadar geri."""
    on = satirlar[i].split(".skTekSatir()", 1)[0]
    parca = [on]
    derinlik = sum(kodsuz(on).count(c) for c in ")}]") - sum(kodsuz(on).count(c) for c in "({[")
    j = i
    ilk = on
    while j > 0 and (derinlik > 0 or not ilk.strip() or ilk.lstrip().startswith(".")):
        j -= 1
        s = satirlar[j]
        k = kodsuz(s)
        derinlik += sum(k.count(c) for c in ")}]") - sum(k.count(c) for c in "({[")
        parca.insert(0, s)
        ilk = s
    return "\n".join(parca)


def tarama_listesi() -> list[Path]:
    return [p for p in sorted(UYG.rglob("*.swift")) if p.name != "SKIkiKatman.swift"]


def say(satirlar: list[str]) -> tuple[int, int]:
    """(skTekSatir, skSatirSarar) ifade sayısı — dize ve yorum dışı."""
    tek = sarar = 0
    for s in satirlar:
        k = kodsuz(s)
        tek += ".skTekSatir()" in k
        sarar += ".skSatirSarar(" in k
    return tek, sarar


def _git(*arg: str, girdi: bytes | None = None) -> bytes:
    env = {k: v for k, v in os.environ.items() if k not in {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"}}
    r = subprocess.run(["git", "-C", str(KOK), *arg], input=girdi, capture_output=True, env=env, timeout=120)
    if r.returncode != 0:
        raise RuntimeError(f"git {' '.join(arg[:2])}: {r.stderr.decode(errors='replace').strip()[:200]}")
    return r.stdout


def _izlenen(ref: str) -> list[str]:
    adlar = _git("ls-tree", "-r", "-z", "--name-only", ref, "--", "CryptoHighway").decode().split("\0")
    return [a for a in adlar if a.endswith(".swift") and not a.endswith("/SKIkiKatman.swift")]


def taban_ref() -> tuple[str, str]:
    """(taban commit, neden). Ref verilmişse o; yoksa merge-base(HEAD, origin/sk); HEAD = merge-base ise HEAD~1."""
    verilen = os.environ.get("SK_X25_TABAN_REF")
    if verilen:
        return _git("rev-parse", "--verify", verilen + "^{commit}").decode().strip(), f"SK_X25_TABAN_REF={verilen}"
    bas = _git("rev-parse", "--verify", "HEAD^{commit}").decode().strip()
    mb = _git("merge-base", "HEAD", "origin/sk").decode().strip()
    try:
        yas = (time.time() - int(_git("log", "-1", "--format=%ct", "origin/sk").decode().strip())) / 3600
        if yas > BAYAT_SAAT:
            print(f"⚠️  x25 K3: yerel origin/sk {yas:.0f} saat eski — taban bayat olabilir (git fetch)")
    except (RuntimeError, ValueError):
        pass
    if mb == bas:
        return _git("rev-parse", "--verify", "HEAD~1^{commit}").decode().strip(), "HEAD = origin/sk ucu → HEAD~1"
    return mb, "merge-base(HEAD, origin/sk)"


def taban_toplami(ref: str) -> tuple[int, int]:
    """Taban ağacının (tek, sarar) sayısı."""
    adlar = _izlenen(ref)
    cikti = _git("cat-file", "--batch", girdi="".join(f"{ref}:{a}\n" for a in adlar).encode())
    tek = sarar = i = 0
    while i < len(cikti):
        son = cikti.index(b"\n", i)
        boy = int(cikti[i:son].split()[2])
        t, s = say(cikti[son + 1:son + 1 + boy].decode("utf-8", errors="replace").split("\n"))
        tek, sarar, i = tek + t, sarar + s, son + 1 + boy + 1
    return tek, sarar


IZIN_BICIMI = re.compile(r"(\d+) (#\d+)")


def izinler(ref: str) -> tuple[int, list[str], list[str]]:
    """(toplam izin, açıklama, hata) — commit izleri taban..HEAD + (filo dışında) elle SK_X25_SILME."""
    toplam, acik, hata = 0, [], []
    izler = _git("log", "--format=%(trailers:key=X25-Silme,valueonly)", f"{ref}..HEAD").decode().split("\n")
    for iz in (x.strip() for x in izler):
        if not iz:
            continue
        m = IZIN_BICIMI.fullmatch(iz)
        if not m:
            hata.append(f"K3 DENGE: commit izi `X25-Silme: {iz}` biçimi «<n> #<issue>» değil")
            continue
        toplam += int(m.group(1))
        acik.append(f"commit izi {m.group(1)} ({m.group(2)})")
    silme = os.environ.get("SK_X25_SILME", "").strip()
    if silme and os.environ.get("SK_NOBET_FILO"):
        print("⚠️  x25 K3: SK_X25_SILME filo altında YOK SAYILDI (izin yalnız elle tek nöbet koşusunda)")
    elif silme:
        m = IZIN_BICIMI.fullmatch(silme)
        if not m:
            hata.append(f"K3 DENGE: SK_X25_SILME biçimi «<n> #<issue>» değil: {silme!r}")
        else:
            toplam += int(m.group(1))
            acik.append(f"elle izin {m.group(1)} ({m.group(2)}) — bu koşu için")
    if toplam > IZIN_SINIRI:
        hata.append(f"K3 DENGE: silme izni {toplam} > üst sınır {IZIN_SINIRI}")
    return toplam, acik, hata


def kor_olmama(liste: list[Path], dosya_sayim: dict[Path, int]) -> list[str]:
    h: list[str] = []
    taranan = {p.relative_to(KOK).as_posix() for p in liste}
    for c in CAPA_DOSYALARI:
        if c not in taranan:
            h.append(f"K1 ÇAPA: {c} taramada yok (tarama yolu / süzgeç kör ya da ağaç eksik)")
        elif dosya_sayim.get(KOK / c, 0) < 1:
            h.append(f"K1 ÇAPA: {c} taramada skTekSatir / skSatirSarar vermedi (sayım kör)")
    disk = sum(1 for d, _, fs in os.walk(UYG) for f in fs if f.endswith(".swift") and f != "SKIkiKatman.swift")
    if disk == 0 or len(liste) < TARAMA_ORANI * disk:
        h.append(f"K2 DOSYA KAPSAMI: {len(liste)} dosya tarandı, diskte {disk} (≥ %{TARAMA_ORANI * 100:.0f} gerekir)")
    try:
        izlenen = len(_izlenen("HEAD"))
        if izlenen == 0 or disk < DISK_ORANI * izlenen:
            h.append(f"K2 DOSYA KAPSAMI: diskte {disk} Swift, HEAD {izlenen} izliyor (≥ %{DISK_ORANI * 100:.0f} gerekir)")
    except (RuntimeError, OSError, subprocess.SubprocessError) as e:
        h.append(f"K2 DOSYA KAPSAMI: HEAD izlenen dosyalar okunamadı — ÖLÇÜLEMEDİ: {e}")
    return h


def zincir_ihlalleri() -> tuple[list[Path], dict[Path, int], int, int, list[str]]:
    ihlal: list[str] = []
    liste = tarama_listesi()
    dosya_sayim: dict[Path, int] = {}
    tek_top = sarar_top = 0
    for p in liste:
        satirlar = p.read_text(encoding="utf-8").split("\n")
        tek, sarar = say(satirlar)
        dosya_sayim[p] = tek + sarar
        tek_top, sarar_top = tek_top + tek, sarar_top + sarar
        for i, s in enumerate(satirlar):
            if ".skTekSatir()" not in kodsuz(s):
                continue
            metin = "\n".join(kodsuz(x) for x in ifade(satirlar, i).split("\n"))
            if re.search(r"\.(tracking|kerning)\(", metin):
                ihlal.append(f"{p.relative_to(KOK)}:{i + 1}")
    return liste, dosya_sayim, tek_top, sarar_top, ihlal


def main() -> int:
    hata: list[str] = []
    try:
        katman = KATMAN.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 X25 ÖLÇER ARALIK: SKIkiKatman okunamadı — ÖLÇÜLEMEDİ: {e}")
        return 1
    for metin, ad in CAPALAR:
        if katman.count(metin) != 1:
            hata.append(f"A1 KABLO: {ad}")
    olcum = blok(katman, "HARF-ARALIGI-OLCUM-SAF") or ""
    bas = katman.find("// HARF-ARALIGI-OLCUM-SAF:BAS")
    if bas < 0 or katman.rfind("#if DEBUG", 0, bas) < katman.rfind("#endif", 0, bas):
        hata.append("A1 KABLO: ölçüm bloğu DEBUG dışında")
    if "skOlcumDisAraliksiz" not in olcum:
        hata.append("A1 KABLO: dış aralık sıfırlayıcı ölçüm bloğunda değil")
    sonuc, h = prob(katman)
    hata += h
    liste, dosya_sayim, sayi, sarar, ihlal = zincir_ihlalleri()
    for x in ihlal:
        hata.append(f"A3 ZİNCİR: {x} — tek satır yazıda elle `.tracking`/`.kerning` (ölçer göremez) → `skHarfAraligi(x)`")
    hata += kor_olmama(liste, dosya_sayim)
    denge = ""
    try:
        ref, neden = taban_ref()
        t_tek, t_sarar = taban_toplami(ref)
        izin, acik, h = izinler(ref)
        hata += h
        for x in acik:
            print(f"⚠️  x25 K3: bilinçli silme — {x}")
        izin += TOLERANS
        if sayi + sarar < t_tek + t_sarar - izin:
            hata.append(f"K3 DENGE: toplam {sayi}+{sarar}={sayi + sarar} < taban {ref[:9]} ({neden}) "
                        f"{t_tek}+{t_sarar}={t_tek + t_sarar} − {izin} — skTekSatir ifadesi yeni yardımcıya taşınmadan silindi")
        denge = (f" · denge {sayi + sarar} ≥ taban {ref[:9]} {t_tek + t_sarar} ({neden}; tek {t_tek}→{sayi}, "
                 f"sarar {t_sarar}→{sarar})")
    except (RuntimeError, OSError, ValueError, IndexError, subprocess.SubprocessError) as e:
        hata.append(f"K3 DENGE: taban git'ten okunamadı — ÖLÇÜLEMEDİ: {e}")
    if hata:
        print("🔴 X25 ÖLÇER ARALIK:")
        for x in hata:
            print("   ✕ " + x)
        return 1
    print(f"✅ x25_olcer_aralik: {sayi} skTekSatir ifadesi elle aralıksız · prob {sum(sonuc.values())}/{len(sonuc)} "
          f"· kör değil ({len(liste)} dosya, {len(CAPA_DOSYALARI)} çapa){denge} "
          "(atadaki aralık sıfır · skHarfAraligi ölçülür + aynı çizim Debug/Release · Text'e yapışık aralık ezilemez)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
