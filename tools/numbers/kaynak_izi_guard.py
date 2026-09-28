#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KAYNAK İZİ NÖBETİ — ekrandaki her iz kodu kayıtta çözülür; bağsız kullanım
yalnız AZALIR (DERSLER KARAR 13 · plan §0.3 KAYNAK İZİ, 2026-09-25)

═══ NE ÖLÇER ═════════════════════════════════════════════════════════════════
Kayıt Server'dadır (`src/content/sk/kaynak-izi/kayit.json`, orkestra kararı 4);
yolunu sunucu köprüsü verir (`bash tools/ortak/sunucu_koprusu.sh --yol`;
paralel sunucu dalında `SK_SUNUCU_WORKTREE=<kardeş klasör>`).

  Y1 KOD ÇÖZÜLÜR   Swift'teki her `SKIzKodu("XXXXXXXX")` ve üretilmiş ⓘ
                   tablosundaki her kod kayıtta VAR. Olmayan kod, oyuncuya
                   "bu sayının kaynağı var" deyip boş balon açmaktır.
  Y2 TABLO TAZE    `SKKaynakIziSayfalari.swift` kayıttan yeniden üretilince
                   BAYTI BAYTINA aynı (`izler.py --yaz`). Elle düzenlenmiş ya
                   da bayat tablo kırmızı.
  Y3 DEFTER DOĞRU  `tools/kaynak-izi/baglar.tsv`nin her satırının kaydı var
                   (kod + dosya + satır kayıtta aynı kullanım), Swift dosyası o
                   kodu GERÇEKTEN çiziyor; Swift'te çizilen her kod defterde.
                   Kodsuz bir `SKIzKodu(` yalnız `SK/KaynakIzi/` içinde olur.
  Y4 ⓘ BAĞLI       `SKBilgiSayfasi` tabloyu okuyor ve `SKIzAkisi`ni çiziyor;
                   SK kökü sahneyi kuruyor. Yoksa tablodaki bağlar kağıt
                   üstündedir — o bağlar SAYILMAZ, kırmızı.
  Y5 CIRCIR        Oyuncunun gördüğü iOS kullanımlarından (kayıtta `IOS/`,
                   yeri "görünmez" değil) kodu HİÇBİR yüzeye bağlanmamış
                   olanların sayısı ≤ TABAN. Liste her koşuda basılır.
                   Sayı tabanın altına inerse "TABAN SIKILABİLİR" der; taban
                   yalnız aşağı yazılır.
  Y7 İKİ DİL       Balonun ölçüm metinleri (`SKIzOlcum.sonuc`,
                   `SKIzCanliYaniti.sonuc`) `SKIzIkiDil`dir ve ekrana `.yerel`
                   ile (uygulama dili) basılır; `SK/KaynakIzi/` içinde tek
                   dilli `sonuc: String` alanı ya da `.sonuc)` ham basımı YOK.
  Y6 GEREKÇE       Her bağsız kullanımın `tools/kaynak-izi/bagsiz.tsv`de tek
                   satırlık gerekçesi var (uyarı/toast metni, ölü yüzey, sahne
                   öncesi ekran …). Gerekçesiz bağsız ya da artık bağlanmış /
                   kayıtta olmayan bir satırın gerekçesi (bayat) KIRMIZI.
  Y8 SÖZ TUTULUR   (DERSLER KARAR 16 · SM "yalnız arkasında durulabilecek söz")
                   1. kademenin "TAP AGAIN: SOURCE TRACE"i YALNIZ kayıt elde
                   ve kod kayıttayken çizilir; OFFLINE dalı dürüst satırı
                   (`sk.iz.offlineIpucu`, EN+TR) basar; ikinci dokunuş kaydı
                   yeniden ister (`yukle()`), yani "bağlantı gelince" sözü
                   tutulur. Dize iki dilde de "tap/dokun" vaadi taşımaz.
  Y9 ⓘ YOLU        (DERSLER KARAR 16 · SM "gizli değer bulunabilir olmalı")
                   2. kademe kodu taşıyan ⓘ sayfalarını dokunulur satır
                   olarak verir (kök sahnesinde); kök o satıra ⓘ açıcıyı
                   veriyor; ⓘ sayfası kendi kimliğini koda geçiriyor. Sonra
                   yol HESAPLANIR: kök sahnesindeki bağlı kodlardan (baglar.tsv,
                   alt sahne dosyaları hariç) sayfa → kod → sayfa. Ulaşılamayan
                   her sayfa `tools/kaynak-izi/ulasilmaz.tsv`de gerekçeli;
                   liste hesapla BİREBİR (eksik ya da bayat satır kırmızı);
                   ulaşılan sayfa sayısı ≥ TABAN_ULASILAN (yalnız yukarı).

═══ YEŞİL OLMAYAN HÂLLER ═════════════════════════════════════════════════════
  · Kayıt bulunamadı / okunamadı → 🔴 ÖLÇÜLEMEDİ (asla yeşil değil).
  · Swift ağacı boş ya da hiç kod yok → 🔴 VAKUM.

⚠ KAPSAM, YAZILI: nöbet kodun ekranda GÖRÜNDÜĞÜNÜ değil, çağrının kaynakta
  durduğunu ölçer. Görünürlük karesi karneye aittir (`karne/kaynak-izi/`).
  Kayıttaki `satir` alanı kaydın ölçüldüğü anki satırdır — kimliktir, canlı
  satır numarası değil; Y3 onu kayıtla eşler, dosyada aramaz.

Mutasyon sınavı: `python3 tools/kaynak-izi/kaynak_izi_mutasyon.py`
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
sys.path.insert(0, str(KOK / "tools" / "kaynak-izi"))
from kaynak import yorumsuz  # noqa: E402
import izler  # noqa: E402

# TABAN 32 → 15 (14bee2c7) → 17 (DÜZELTME, gerileme değil): 15'in iki bağı
# aralık satırında 'All'/'Tümü'yü kesiyordu (karede ölçüldü); tek satır
# sözleşmesi bağdan önce gelir, iki kullanım gerekçesiyle bağsıza döndü.
TABAN = 17
# Y9: kök sahnesinden dokunuşla varılan kodlu ⓘ sayfası (2026-09-25: 27/73).
# Yalnız YUKARI yazılır.
TABAN_ULASILAN = 31   # 2026-09-28 M3 · I4-A: Arcade/Events kodları bağlandı (27 → 31)
ULASILMAZ = KOK / "tools" / "kaynak-izi" / "ulasilmaz.tsv"
DIL = {d: KOK / "CryptoHighway" / "Localization" / f"{d}.lproj" / "Localizable.strings"
       for d in ("en", "tr")}
IOS = KOK / "CryptoHighway"
IZ_KLASORU = IOS / "SK" / "KaynakIzi"
BILGI_SAYFASI = IOS / "SK" / "Bilgi" / "SKBilgiSayfasi.swift"
KOK_KABUK = IOS / "SK" / "Kabuk" / "SKKokKabuk.swift"
SWIFT_DIBI = 400
KOD = re.compile(r'\bSKIzKodu\(\s*"([^"]*)"\s*\)')
CAGRI = re.compile(r'\bSKIzKodu\(')
KOD_BICIMI = re.compile(r"^[0-9A-Z]{8}$")


def main() -> int:
    kayit, hata = izler.kayit_oku()
    if kayit is None:
        print(f"🔴 ÖLÇÜLEMEDİ: kaynak izi kaydı okunamadı — {hata}. "
              '"bakamadım" ile "temiz" aynı değildir.')
        return 1
    kodlar = {r.get("kod") for r in kayit.get("kayitlar", [])}
    if len(kodlar) < 50:
        print(f"🔴 VAKUM: kayıtta yalnız {len(kodlar)} kod (≥50 beklenir).")
        return 1

    swift = sorted(IOS.rglob("*.swift"))
    if len(swift) < SWIFT_DIBI:
        print(f"🔴 VAKUM: {len(swift)} Swift dosyası (≥{SWIFT_DIBI} beklenir).")
        return 1

    kirmizi: list[str] = []

    # ── Swift'teki kodlar ────────────────────────────────────────────────
    cizilen: dict[str, set[str]] = {}          # swift yolu (göreli) → kodlar
    for p in swift:
        t = yorumsuz(p.read_text(encoding="utf-8", errors="ignore"))
        if "SKIzKodu(" not in t:
            continue
        rel = str(p.relative_to(KOK))
        bulunan = KOD.findall(t)
        for k in bulunan:
            if not KOD_BICIMI.match(k):
                kirmizi.append(f"Y1 {rel}: '{k}' 8 karakterlik iz kodu değil")
            elif k not in kodlar:
                kirmizi.append(f"Y1 {rel}: {k} kayıtta YOK")
        if bulunan:
            cizilen.setdefault(rel, set()).update(bulunan)
        if IZ_KLASORU not in p.parents:
            serbest = len(CAGRI.findall(t)) - len(bulunan)
            if serbest > 0:
                kirmizi.append(f"Y3 {rel}: {serbest} kodsuz SKIzKodu( çağrısı "
                               "(yalnız SK/KaynakIzi/ içinde olur)")
    swift_kod_sayisi = sum(len(v) for v in cizilen.values())
    if swift_kod_sayisi == 0:
        print("🔴 VAKUM: Swift'te hiç iz kodu yok — yüzey bağları sökülmüş.")
        return 1

    # ── Y2: tablo tazeliği + Y1 tablo kodları ────────────────────────────
    beklenen = izler.swift_uret(kayit)
    try:
        mevcut = izler.TABLO.read_text(encoding="utf-8")
    except OSError:
        mevcut = None
    tablo, cozulmeyen = izler.sayfa_tablosu(kayit)
    if mevcut is None:
        kirmizi.append("Y2 SKKaynakIziSayfalari.swift YOK — `python3 tools/kaynak-izi/izler.py --yaz`")
    elif mevcut != beklenen:
        kirmizi.append("Y2 SKKaynakIziSayfalari.swift kayıtla EŞİT DEĞİL (bayat ya da elle "
                       "düzenlenmiş) — `python3 tools/kaynak-izi/izler.py --yaz`")
    for s, ks in tablo.items():
        for k in ks:
            if k not in kodlar:
                kirmizi.append(f"Y1 tablo {s}: {k} kayıtta YOK")

    # ── Y4: ⓘ bölümü ve kök sahnesi gerçekten bağlı mı ───────────────────
    bilgi = yorumsuz(BILGI_SAYFASI.read_text(encoding="utf-8")) if BILGI_SAYFASI.is_file() else ""
    ibag = "SKKaynakIziSayfalari.kodlar(" in bilgi and "SKIzAkisi(" in bilgi
    if not ibag:
        kirmizi.append("Y4 SKBilgiSayfasi SOURCE TRACE bölümünü çizmiyor "
                       "(SKKaynakIziSayfalari.kodlar + SKIzAkisi) — ⓘ bağları kağıt üstünde")
    kokt = yorumsuz(KOK_KABUK.read_text(encoding="utf-8")) if KOK_KABUK.is_file() else ""
    if "SKIzBalonKatmani(sahne:" not in kokt or "skIzSahnesi" not in kokt:
        kirmizi.append("Y4 SK kökü iz sahnesini kurmuyor (SKIzBalonKatmani + skIzSahnesi) — "
                       "hiçbir kod çizilmez")

    # ── Y3: bağ defteri ──────────────────────────────────────────────────
    baglar, bhata = izler.baglar_oku()
    kirmizi += [f"Y3 {h}" for h in bhata]
    kullanimlar = {(r["kod"], u.get("dosya"), u.get("satir"))
                   for r in kayit.get("kayitlar", []) for u in (r.get("kullanim") or [])}
    defterde: dict[str, set[str]] = {}
    bagli_swift: set[tuple] = set()
    for b in baglar:
        anahtar = (b["kod"], b["dosya"], b["satir"])
        if anahtar not in kullanimlar:
            kirmizi.append(f"Y3 baglar.tsv:{b['no']} {b['kod']} @ {b['dosya']}:{b['satir']} "
                           "kayıtta böyle bir kullanım YOK")
            continue
        if b["kod"] not in cizilen.get(b["swift"], set()):
            kirmizi.append(f"Y3 baglar.tsv:{b['no']} {b['swift']} {b['kod']}'u ÇİZMİYOR")
            continue
        defterde.setdefault(b["swift"], set()).add(b["kod"])
        bagli_swift.add(anahtar)
    for rel, ks in sorted(cizilen.items()):
        for k in sorted(ks - defterde.get(rel, set())):
            if k in kodlar:
                kirmizi.append(f"Y3 {rel}: {k} çiziliyor ama baglar.tsv'de yok")

    # ── Y5: kapsam cırcırı ───────────────────────────────────────────────
    gorunen = izler.gorunen_ios(kayit)
    bagsiz = []
    ibaglar = 0
    for u in gorunen:
        anahtar = (u["kod"], u["dosya"], u["satir"])
        if u["dosya"].startswith(izler.BILGI_ONEK):
            s = izler.sayfa_bul(u["dosya"], u["satir"])
            if ibag and s is not None and u["kod"] in tablo.get(s, []):
                ibaglar += 1
                continue
        elif anahtar in bagli_swift:
            continue
        bagsiz.append(u)

    # ── Y7: ölçüm metni iki dilli, ekrana uygulama diliyle basılır ───────
    iz_kaynak = {p.name: yorumsuz(p.read_text(encoding="utf-8"))
                 for p in sorted(IZ_KLASORU.glob("*.swift"))}
    tumu = "\n".join(iz_kaynak.values())
    for tip in ("SKIzOlcum", "SKIzCanliYaniti"):
        m = re.search(r"struct\s+" + tip + r"\b[^{]*\{(.*?)\n\}", tumu, re.S)
        if not m:
            kirmizi.append(f"Y7 {tip} bulunamadı")
        elif not re.search(r"\blet\s+sonuc\s*:\s*SKIzIkiDil\b", m.group(1)):
            kirmizi.append(f"Y7 {tip}.sonuc iki dilli (SKIzIkiDil) değil — tek dilli ölçüm balona sızar")
    if re.search(r"\bsonuc\s*:\s*String\b", tumu):
        kirmizi.append("Y7 SK/KaynakIzi içinde tek dilli `sonuc: String` alanı var")
    if re.search(r"\.sonuc\)", tumu) or re.search(r"\\\(\s*\w+\.sonuc\s*\)", tumu):
        kirmizi.append("Y7 ölçüm `.sonuc` ham basılıyor — `.sonuc.yerel` olmalı")
    if not re.search(r"var\s+yerel\s*:\s*String\s*\{[^}]*AppLocale\.code", tumu, re.S):
        kirmizi.append("Y7 SKIzIkiDil.yerel dili AppLocale'den seçmiyor")

    # ── Y6: her bağsızın gerekçesi var, gerekçeler taze ────────────────
    gerekce, ghata = izler.bagsiz_oku()
    kirmizi += [f"Y6 {h}" for h in ghata]
    bagsiz_anahtar = {(u["kod"], u["dosya"], u["satir"]) for u in bagsiz}
    for u in bagsiz:
        if (u["kod"], u["dosya"], u["satir"]) not in gerekce:
            kirmizi.append(f"Y6 gerekçesiz bağsız: {u['kod']} {u['dosya']}:{u['satir']}")
    for a in sorted(set(gerekce) - bagsiz_anahtar):
        kirmizi.append(f"Y6 bayat gerekçe (bağlandı ya da kayıtta yok): {a[0]} {a[1]}:{a[2]}")

    # ── Y8: söz tutulur — OFFLINE'da "bir daha dokun" vaadi yok ─────────
    kodv = iz_kaynak.get("SKIzKodu.swift", "")
    if kodv.count('"sk.iz.ipucu"') != 1 or not re.search(
            r'if\s+depo\.durum\s*==\s*\.hazir\s*,\s*kayit\s*!=\s*nil\s*\{\s*'
            r'Text\(AppLocale\.t\("sk\.iz\.ipucu"', kodv):
        kirmizi.append('Y8 "TAP AGAIN: SOURCE TRACE" kayıt elde değilken de çiziliyor '
                       "(koşul `depo.durum == .hazir, kayit != nil` değil)")
    m = re.search(r"case\s+\.offline\s*:(.*?)case\s+\.hazir\s*:", kodv, re.S)
    if not m or '"sk.iz.offlineIpucu"' not in m.group(1):
        kirmizi.append("Y8 OFFLINE dalı dürüst satırı (sk.iz.offlineIpucu) basmıyor")
    m = re.search(r"a\.adim\s*=\s*2(.*?)\}\s*else\s*\{", kodv, re.S)
    if not m or "SKKaynakIziDeposu.ortak.yukle()" not in m.group(1):
        kirmizi.append("Y8 ikinci dokunuş kaydı yeniden istemiyor — 'bağlantı gelince' sözü tutulmaz")
    for d, yol in DIL.items():
        t = yol.read_text(encoding="utf-8") if yol.is_file() else ""
        m = re.search(r'^"sk\.iz\.offlineIpucu"\s*=\s*"([^"]*)";', t, re.M)
        if not m:
            kirmizi.append(f"Y8 {d}: sk.iz.offlineIpucu dizesi yok")
        elif not re.search(r"OFFLINE|ÇEVRİMDIŞI", m.group(1)) or re.search(r"TAP|DOKUN", m.group(1)):
            kirmizi.append(f"Y8 {d}: sk.iz.offlineIpucu OFFLINE demiyor ya da dokunuş vaat ediyor")

    # ── Y9: değerden ⓘ'ye yol — bağlı mı, ve hesapla kaç sayfaya varılır ──
    yol_bagli = True
    if not ("SKKaynakIziSayfalari.sayfalar(kod:" in kodv and "bilgiAc(SKBilgiIstegi(" in kodv
            and re.search(r"acik\.sahne\s*==\s*SKIzBalonu\.kokSahnesi", kodv)):
        kirmizi.append("Y9 balonun 2. kademesi ⓘ sayfalarını açmıyor "
                       "(sayfalar(kod:) + bilgiAc + kök sahnesi koşulu)")
        yol_bagli = False
    if not re.search(r"SKIzBalonKatmani\(sahne:[^\n]*\)(?:\s*//[^\n]*)*\s*"
                     r"\.environment\(\\\.skBilgiAc", KOK_KABUK.read_text(encoding="utf-8")
                     if KOK_KABUK.is_file() else ""):
        kirmizi.append("Y9 kök balon katmanına ⓘ açıcıyı (skBilgiAc) vermiyor — satır ölü düğme olur")
        yol_bagli = False
    if not re.search(r"SKIzAkisi\([^)]*\)\s*(?://[^\n]*\s*)*\.environment\(\\\.skIzSayfasi,\s*kimlik\)",
                     bilgi):
        kirmizi.append("Y9 ⓘ sayfası kendi kimliğini SOURCE TRACE kodlarına geçirmiyor (skIzSayfasi)")
    ters: dict[str, set[str]] = {}
    for s_, ks in tablo.items():
        for k in ks:
            ters.setdefault(k, set()).add(s_)
    giris = set()
    for b in baglar:
        yol = KOK / b["swift"]
        if yol.is_file() and ".skIzAltSahnesi(" not in yorumsuz(yol.read_text(encoding="utf-8")):
            giris.add(b["kod"])
    ulasilan: set[str] = set()
    if yol_bagli and ibag:
        bekleyen, gorulen = set(giris), set()
        while bekleyen:
            k = bekleyen.pop()
            gorulen.add(k)
            for s_ in ters.get(k, ()):
                if s_ not in ulasilan:
                    ulasilan.add(s_)
                    bekleyen |= set(tablo[s_]) - gorulen
    ulasilmaz = set(tablo) - ulasilan
    yazili: dict[str, str] = {}
    if not ULASILMAZ.is_file():
        kirmizi.append(f"Y9 defter yok: {ULASILMAZ.relative_to(KOK)}")
    else:
        for i, ham in enumerate(ULASILMAZ.read_text(encoding="utf-8").splitlines(), 1):
            if not ham.strip() or ham.lstrip().startswith("#"):
                continue
            p_ = ham.split("\t")
            if len(p_) < 2 or not p_[1].strip():
                kirmizi.append(f"Y9 ulasilmaz.tsv:{i} biçim bozuk (gerekçe boş olamaz)")
                continue
            yazili[p_[0].strip()] = p_[1].strip()
    for s_ in sorted(ulasilmaz - set(yazili)):
        kirmizi.append(f"Y9 dokunuşla varılamayan ⓘ sayfası gerekçesiz: {s_}")
    for s_ in sorted(set(yazili) - ulasilmaz):
        kirmizi.append(f"Y9 bayat gerekçe (sayfaya artık varılıyor ya da tabloda yok): {s_}")
    if len(ulasilan) < TABAN_ULASILAN:
        kirmizi.append(f"Y9 CIRCIR: dokunuşla varılan ⓘ sayfası {len(ulasilan)} < taban {TABAN_ULASILAN}")

    if kirmizi:
        print(f"🔴 KAYNAK İZİ KIRIK: {len(kirmizi)} ihlal")
        for s in kirmizi[:40]:
            print(f"   ✕ {s}")
        return 1

    print(f"   bağsız görünen iOS kullanımı ({len(bagsiz)}):")
    for u in bagsiz:
        print(f"   · {u['kod']} {u['dosya'][4:]}:{u['satir']} — "
              f"{gerekce.get((u['kod'], u['dosya'], u['satir']), '')[:90]}")
    if len(bagsiz) > TABAN:
        print(f"🔴 CIRCIR: bağsız görünen kullanım {len(bagsiz)} > taban {TABAN} — "
              "yeni bir gerçek-dünya sayısı kodsuz ekrana çıktı ya da bir bağ söküldü.")
        return 1
    if len(bagsiz) < TABAN:
        print(f"   ⓘ TABAN SIKILABİLİR: {len(bagsiz)} < {TABAN} (tools/numbers/kaynak_izi_guard.py TABAN)")
    print(f"✅ KAYNAK İZİ: {len(kodlar)} kayıt · Swift {swift_kod_sayisi} kod/{len(bagli_swift)} bağ · "
          f"ⓘ {len(tablo)} sayfa/{ibaglar} bağ · bağsız {len(bagsiz)} ≤ taban {TABAN} "
          f"(görünen {len(gorunen)}) · çözülmeyen ⓘ {len(cozulmeyen)} · "
          f"dokunuşla varılan ⓘ {len(ulasilan)}/{len(tablo)} (taban {TABAN_ULASILAN})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
