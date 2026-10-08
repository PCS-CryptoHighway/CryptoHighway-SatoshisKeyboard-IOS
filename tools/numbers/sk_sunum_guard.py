#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK SUNUM NÖBETİ — presenter yalnız yetkiyle doğar, sonucu üretimde zorlamaz (M5 · I6-b, 2026-10-01)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Sunum paneli (`CryptoHighway/SK/Sunum/**`) oyuncu build'inde DURUR ama yalnız
sunucunun yetki verdiği hesapta (elle atanmış ADMIN + `SK_PRESENTER_ENABLED`)
açılır; saat ve sonuç zorlama yalnız üretim dışı sunucuda ve kum havuzu
hesabında (`M5-MIMARI-NOTU.md` §2.1 · §3 · §8 D2 D3). Bu kuralların hiçbiri
derleyicinin umurunda değil: bir `guard` satırı silinirse panel herkese açılır
ve build yine geçer.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 KAPI — `addGestureRecognizer(` SK/Sunum'da YALNIZ `func jestiBagla(`
     içinde ve ondan ÖNCE `SKSunumKurali.panelAcilir(` kapısı; panel
     görünümü (`UIHostingController(rootView: SKSunumPaneli`) YALNIZ
     `func panelAc(` içinde, aynı kapının ARKASINDA; `SKSunumPaneli(` başka
     hiçbir dosyada kurulmaz.
  S2 GÜÇ — `saatKaydir(` / `.zorla(` çağrıları panelde YALNIZ
     `if durum.cizilir(.saat)` / `if durum.cizilir(.zorla)` dalında;
     `SKSunumDurumu`nun `func saatKaydir` / `func zorla` gövdesi
     `guard cizilir(.saat` / `guard cizilir(.zorla` ile başlar.
  S3 PROB YALNIZ DEBUG — `"-skSunum"` dizesi yalnız `#if DEBUG` dalının
     İÇİNDE (`#else` sayılmaz). U7'nin (`-skBeat`) kardeşi.
  S4 KANCA — SK/Sunum DIŞINDA sunum kimliklerine (`SKSunum…`,
     `sunumVurusu`) dokunan KOD satırı ≤ 15 ve yalnız iki dosyada:
     `AppCoordinator.swift` (ömür + beat atlama) · `SKBilgiDugmesi.swift`
     (ⓘ modu, tek satır). Üç ömür çağrısı (`bagla(` · `yokla()` · `sok()`)
     ve ⓘ kancası VAR olmalı (kopuk kanca = ölü panel).
  S5 METİN EN, SIZMAZ — SK/Sunum'da `AppLocale.t(` yok, her `Text(`
     `verbatim:`; `SKSunumMetni` / `SKSunumBicim` SK/Sunum dışında okunmaz;
     iki metin bloğu `i18n:[K-BLOK]` mühürlü (KARAR 24 presenter istisnası).
  S5b KASA YERELSİZ — büyük harf rolü (`.etiket` · `.dugme` · …) giyen her
     `Text(verbatim:` metni `.buyukHarf(.kod)` ile önceden büyütülür:
     `rdlYazi` kasayı uygulama diliyle yapar, TR'de EN "FIRST" → "FİRST"
     (ACTİVİTY sınıfı; kare 2026-10-01'de gördü).
  S6 SAAT BAĞLI — `SKOyunSaati.swift` `"/sk/time"` ister, `SKSistemZamani()`
     kaynağını tutar ve `saat.hizala(` çağırır.
  S7 FİKSTÜR — `SKSunumKurali` + `SKGirdiGecikmesi` + `SKUyanisVuruslari` +
     `SKSaat` + `SKSistemZamani` `sk_sunum_probe.swift` ile derlenir ve KOŞAR
     (≥ 90 iddia, 0 düşen; ölçülen 95): D2/D3 tablosu, sunucu kapalı, beat etiketleri,
     yüzdelik = web `input-latency.ts`in ikinci yazımı, saat hizası.

⚠ ÖLÇMEDİĞİ: panelin ekranda doğru ÇİZİLDİĞİNİ (kare işi) ve sunucunun
  gerçekten 404 verdiğini (Server `tests/sk/sk-sunum.test.ts`).
⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya yoksa ya da swiftc çalışmazsa 2.
Mutasyon: `sk_sunum_mutasyon.py` (`SK_SUNUM_KOK` ile kopya ağaca bakar).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = Path(os.environ.get("SK_SUNUM_KOK", KOK / "CryptoHighway"))
SUNUM = KAYNAK / "SK/Sunum"
KURAL = SUNUM / "SKSunumKurali.swift"
GECIKME = SUNUM / "SKGirdiGecikmesi.swift"
DURUM = SUNUM / "SKSunumDurumu.swift"
PENCERE = SUNUM / "SKSunumPenceresi.swift"
PANEL = SUNUM / "SKSunumPaneli.swift"
SAAT = SUNUM / "SKOyunSaati.swift"
VURUS = KAYNAK / "SK/Cekirdek/SKUyanisVuruslari.swift"
SKSAAT = KAYNAK / "SK/Cekirdek/SKSaat.swift"
SISTEM = KAYNAK / "SK/Cekirdek/SKSistemZamani.swift"
KOORDINATOR = KAYNAK / "Coordinators/AppCoordinator.swift"
BILGI = KAYNAK / "SK/Bilgi/SKBilgiDugmesi.swift"
PROBE = Path(__file__).resolve().parent / "sk_sunum_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

KANCA_TAVANI = 15
KANCA_DOSYALARI = {"Coordinators/AppCoordinator.swift", "SK/Bilgi/SKBilgiDugmesi.swift"}
KASALI_ROL = re.compile(r"\.rdlYazi\(\.(etiket|dugme|bolum|satir|eylem|rozet|tus|istem)\)")
KANCA_KIMLIK = re.compile(r"\bSKSunum\w*|\bsunumVurusu\b")
IDDIA_TABANI = 90  # ölçüldü 2026-10-01: 95 iddia; taban altına düşerse fikstür daralmıştır


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def blok(t: str, imza: str) -> str:
    """`imza`dan başlayan bloğun tamamı (süslü parantez dengesiyle)."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    derin = 0
    for k in range(j, len(t)):
        derin += {"{": 1, "}": -1}.get(t[k], 0)
        if derin == 0:
            return t[i:k + 1]
    return ""


def debug_dallari(t: str) -> list[tuple[int, int]]:
    """`#if DEBUG` … (`#else` | `#endif`) aralıkları (yalnız DEBUG kolu)."""
    aralik, yigin = [], []
    for m in re.finditer(r"^[ \t]*#(if|elseif|else|endif)\b([^\n]*)", t, flags=re.M):
        tur, kosul = m.group(1), m.group(2).strip()
        if tur == "if":
            yigin.append((kosul == "DEBUG", m.end()))
        elif tur in ("else", "elseif") and yigin:
            debug, bas = yigin[-1]
            if debug:
                aralik.append((bas, m.start()))
            yigin[-1] = (False, m.end())
        elif tur == "endif" and yigin:
            debug, bas = yigin.pop()
            if debug:
                aralik.append((bas, m.start()))
    return aralik


def probe_kos() -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-sunum-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KURAL), str(GECIKME), str(VURUS),
                                str(SKSAAT), str(SISTEM), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=300)
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ((hata or derle.stderr.strip().splitlines() or ["?"])[0])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < IDDIA_TABANI:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        sayi = f"{m.group(1)} iddia" if m else "sayım yok"
        return False, f"fikstür düştü ({sayi}, taban {IDDIA_TABANI}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def main() -> int:
    gerekli = (KURAL, GECIKME, DURUM, PENCERE, PANEL, SAAT, VURUS, SKSAAT, SISTEM, KOORDINATOR, BILGI, PROBE)
    for p in gerekli:
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
    kirmizi: list[str] = []
    pencere = yorumsuz(PENCERE.read_text(encoding="utf-8"))
    panel = yorumsuz(PANEL.read_text(encoding="utf-8"))
    durum = yorumsuz(DURUM.read_text(encoding="utf-8"))
    sunum = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(SUNUM.rglob("*.swift"))}

    # ── S1 KAPI
    jb = blok(pencere, "private func jestiBagla(")
    toplam_jest = sum(t.count("addGestureRecognizer(") for t in sunum.values())
    kapi = jb.find("SKSunumKurali.panelAcilir(")
    ilk_jest = jb.find("addGestureRecognizer(")
    if not jb or ilk_jest < 0:
        kirmizi.append("S1 JEST YOK: `func jestiBagla(` ya da içinde `addGestureRecognizer(` bulunamadı")
    elif kapi < 0 or kapi > ilk_jest:
        kirmizi.append("S1 KAPISIZ JEST: `jestiBagla` `addGestureRecognizer(`dan önce `SKSunumKurali.panelAcilir(` sormuyor")
    if toplam_jest != jb.count("addGestureRecognizer("):
        kirmizi.append(f"S1 İKİNCİ JEST YOLU: SK/Sunum'da {toplam_jest} `addGestureRecognizer(`, "
                       f"`jestiBagla` içinde {jb.count('addGestureRecognizer(')}")
    pa = blok(pencere, "func panelAc(")
    kur = pa.find("UIHostingController(rootView: SKSunumPaneli")
    if not pa or kur < 0:
        kirmizi.append("S1 PANEL YOLU YOK: `func panelAc(` içinde `UIHostingController(rootView: SKSunumPaneli` yok")
    elif not (0 <= pa.find("SKSunumKurali.panelAcilir(") < kur):
        kirmizi.append("S1 KAPISIZ PANEL: `panelAc` paneli `SKSunumKurali.panelAcilir(` sormadan kuruyor")
    tum = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted(KAYNAK.rglob("*.swift"))}
    kuranlar = sorted(str(p.relative_to(KAYNAK)) for p, t in tum.items()
                      if re.search(r"\bSKSunumPaneli\(", t) and p != PENCERE)
    if kuranlar:
        kirmizi.append(f"S1 İKİNCİ PANEL KURUCUSU: {', '.join(kuranlar)}")

    # ── S2 GÜÇ
    saat_cagri = [m.start() for m in re.finditer(r"\.saatKaydir\(", panel)]
    zorla_cagri = [m.start() for m in re.finditer(r"durum\.zorla\(", panel)]
    sb = blok(panel, "private var saatBolumu")
    saat_dal = blok(sb, "if durum.cizilir(.saat)")
    if not saat_cagri or not saat_dal:
        kirmizi.append("S2 SAAT DALI YOK: panelde `.saatKaydir(` ya da `if durum.cizilir(.saat)` dalı bulunamadı")
    elif len(saat_cagri) != saat_dal.count(".saatKaydir("):
        kirmizi.append(f"S2 SAAT KAPISIZ: {len(saat_cagri)} `.saatKaydir(` çağrısının "
                       f"{saat_dal.count('.saatKaydir(')}'i `cizilir(.saat)` dalında")
    zb_ref = [m.start() for m in re.finditer(r"\bzorlaBolumu\b", panel)]
    zb_tanim = panel.find("private var zorlaBolumu")
    zb = blok(panel, "private var zorlaBolumu")
    kapili = re.findall(r"if durum\.cizilir\(\.zorla\) \{ zorlaBolumu \}", panel)
    if not zorla_cagri or not zb or len(zb_ref) != 2 or len(kapili) != 1:
        kirmizi.append("S2 ZORLA KAPISIZ: `zorlaBolumu` yalnız `if durum.cizilir(.zorla) { zorlaBolumu }` ile "
                       f"çizilmeli (kullanım {len(zb_ref) - (1 if zb_tanim >= 0 else 0)}, kapılı {len(kapili)})")
    elif len(zorla_cagri) != zb.count("durum.zorla("):
        kirmizi.append("S2 ZORLA DIŞARIDA: `durum.zorla(` `zorlaBolumu` dışında çağrılıyor")
    for imza, guc in (("func saatKaydir(", "saat"), ("func zorla(", "zorla")):
        g = blok(durum, imza)
        govde = g[g.find("{") + 1:].lstrip() if g else ""
        if not govde.startswith(f"guard cizilir(.{guc})"):
            kirmizi.append(f"S2 SERVİS KAPISIZ: `SKSunumDurumu.{imza}` gövdesi `guard cizilir(.{guc})` ile başlamıyor")

    # ── S3 PROB YALNIZ DEBUG
    prob_sayisi = 0
    for p, t in sunum.items():
        dallar = debug_dallari(t)
        for m in re.finditer(r'"-skSunum"', t):
            prob_sayisi += 1
            if not any(b <= m.start() < s for b, s in dallar):
                kirmizi.append(f"S3 PROB RELEASE'TE: `\"-skSunum\"` {p.name} içinde `#if DEBUG` dalı dışında")
    if prob_sayisi == 0:
        kirmizi.append("S3 PROB YOK: `\"-skSunum\"` bulunamadı (kare yolu kopuk ya da adı değişti)")

    # ── S4 KANCA
    kanca: dict[str, int] = {}
    for p, t in tum.items():
        rel = str(p.relative_to(KAYNAK))
        if rel.startswith("SK/Sunum/"):
            continue
        n = sum(1 for l in t.splitlines() if KANCA_KIMLIK.search(l))
        if n:
            kanca[rel] = n
    kanca_toplam = sum(kanca.values())
    yabanci = sorted(set(kanca) - KANCA_DOSYALARI)
    if yabanci:
        kirmizi.append(f"S4 KANCA SIZDI: sunum kimliği izinsiz dosyada: {', '.join(yabanci)}")
    if kanca_toplam > KANCA_TAVANI:
        kirmizi.append(f"S4 KANCA BÜYÜDÜ: {kanca_toplam} satır > {KANCA_TAVANI}")
    koord = tum.get(KOORDINATOR, "")
    for cagri in ("SKSunumKapisi.ortak.bagla(", "SKSunumKapisi.ortak.yokla()", "SKSunumKapisi.ortak.sok()"):
        if cagri not in koord:
            kirmizi.append(f"S4 KANCA KOPUK: `AppCoordinator`da `{cagri}` yok")
    if ".modifier(SKSunumBilgiNabzi())" not in tum.get(BILGI, ""):
        kirmizi.append("S4 ⓘ KANCASI KOPUK: `SKBilgiDugmesi`nde `.modifier(SKSunumBilgiNabzi())` yok")

    # ── S5 METİN EN, SIZMAZ
    metin_sayisi = 0
    for p, t in sunum.items():
        if "AppLocale.t(" in t or "NSLocalizedString(" in t:
            kirmizi.append(f"S5 KATALOG: {p.name} dil kataloğundan okuyor (panel EN, KARAR 24)")
        for m in re.finditer(r"\bText\(", t):
            metin_sayisi += 1
            if not t.startswith("verbatim:", m.end()):
                satir = t[:m.start()].count("\n") + 1
                kirmizi.append(f"S5 ÇEVRİLEBİLİR METİN: {p.name}:{satir} `Text(` `verbatim:` değil")
    kasali = 0
    for p, t in sunum.items():
        for m in re.finditer(r"\bText\(verbatim:([^\n]*)", t):
            sonra = "\n".join(t[m.end():].split("\n")[1:4])
            if KASALI_ROL.search(sonra):
                kasali += 1
                if ".buyukHarf(.kod)" not in m.group(1):
                    satir = t[:m.start()].count("\n") + 1
                    kirmizi.append(f"S5b KASA YERELLİ: {p.name}:{satir} kasalı rolde EN metin `.buyukHarf(.kod)` değil "
                                   "(TR'de i → İ)")
    if kasali < 3:
        kirmizi.append(f"S5b VAKUM: kasalı rolde yalnız {kasali} metin — başlık/bölüm/düğme bulunamadı")
    if metin_sayisi < 5:
        kirmizi.append(f"S5 VAKUM: SK/Sunum'da yalnız {metin_sayisi} `Text(` — panel bulunamadı")
    sizan = sorted(str(p.relative_to(KAYNAK)) for p, t in tum.items()
                   if re.search(r"\bSKSunum(Metni|Bicim)\b", t)
                   and not str(p.relative_to(KAYNAK)).startswith("SK/Sunum/"))
    if sizan:
        kirmizi.append(f"S5 METİN SIZDI: panel metni oyuncu yüzeyinde: {', '.join(sizan)}")
    ham_kural = KURAL.read_text(encoding="utf-8")
    ham_durum = DURUM.read_text(encoding="utf-8")
    if not re.search(r"//\s*i18n:\[K-BLOK\][^\n]*\n\s*enum SKSunumMetni\b", ham_kural):
        kirmizi.append("S5 MÜHÜR YOK: `enum SKSunumMetni` `i18n:[K-BLOK]` mührü taşımıyor")
    if not re.search(r"//\s*i18n:\[K-BLOK\][^\n]*\n\s*enum SKSunumBicim\b", ham_durum):
        kirmizi.append("S5 MÜHÜR YOK: `enum SKSunumBicim` `i18n:[K-BLOK]` mührü taşımıyor")

    # ── S6 SAAT BAĞLI
    saat = yorumsuz(SAAT.read_text(encoding="utf-8"))
    for parca in ('"/sk/time"', "SKSistemZamani()", "saat.hizala("):
        if parca not in saat:
            kirmizi.append(f"S6 SAAT KOPUK: `SKOyunSaati.swift`te `{parca}` yok")
    if not re.search(r"struct SKSistemZamani\s*:\s*SKZamanKaynagi", SISTEM.read_text(encoding="utf-8")):
        kirmizi.append("S6 KAYNAK: `SKSistemZamani` `SKZamanKaynagi`na uymuyor")

    # ── S7 FİKSTÜR
    ok, olcum = probe_kos()
    if not ok:
        kirmizi.append(f"S7 FİKSTÜR: {olcum}")

    if kirmizi:
        print(f"🔴 SK SUNUM: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ SK SUNUM: jest {toplam_jest} bağlama tek kapıda · kanca {kanca_toplam} satır / "
          f"{len(kanca)} dosya (tavan {KANCA_TAVANI}) · prob {prob_sayisi}× DEBUG · "
          f"{metin_sayisi} verbatim metin ({kasali} kasalı, yerelsiz) · fikstür {olcum}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
