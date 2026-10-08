#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÜL RAFI — THE ASH SHELF · iOS içerik nöbeti (2026-09-10).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Sunucu tarafı ZATEN çivili: `tests/icerik/kul-rafi-nobet.test.ts` (8 yasa,
30 iddia, 7 mutasyon + kontrol, M0 30/30 — 2026-09-10'da bu makinede yeniden
koşuldu). Bu nöbet ONUN İKİZİ DEĞİLDİR: iOS'a inen AYNAYI çiviler. Ayna
(`ContentPacks/kul-rafi/*.pending`) elle yazılmaz; sunucu bildiriminden
türetilir. Kural bir yerde durur, ayna onun peşinden gider.

Denetlediği yüzey:
  ContentPacks/kul-rafi/AshShelf.en.strings.pending
  ContentPacks/kul-rafi/AshShelf.tr.strings.pending
  ContentPacks/kul-rafi/MantraVault.ash.swift.pending
  CryptoHighway/**/AshShelf*.swift            (yüzey doğduğunda — bugün 0)
  <sunucu>/src/content/kul-rafi/kul-rafi.icerik.ts   (tek gerçek kaynak)

═══ SEKİZ YASA + VAKUM ═════════════════════════════════════════════════════
 Y0  KANALSIZ İÇERİK YOK — kaynaktaki her kalem KANALLAR kümesinden bir kanal
     taşır; taşımayan kalem için üreteç DURUR ve bu nöbet KIRMIZI yanar.
     Bilinmeyen kimlik de aynı kapıdan geçer: yeni kalem sessizce dışarıda
     kalamaz.
 Y1  AYNA ≡ KAYNAK — diskteki üç bekleyen dosya, kaynaktan YENİDEN türetilenle
     anahtar→(değer,[K]) düzeyinde birebir. Aynayı elle düzeltmek KIRMIZI.
     (Bayt değil, ÇÖZÜMLENMİŞ karşılaştırma: yorum/sıra serbesttir.)
 Y2  KANAL CANLI — `resolveTieredDrop` TANIM olarak (lfa.drop.ts) ve
     `resolveDrop(userId` ÇAĞRI olarak (lfa.socket.ts) bulunur; yorumlar
     ayıklanır ([[feedback_yorum_kodu_taklit_eder]]). Faz bayrağı tohumunda
     DROP/LFA_ anahtarı YOK (bayraksız). Sunucu deposu bulunamazsa KIRMIZI —
     bakılmayan yer yeşil sayılmaz ([[feedback_vakum_basari]]).
 Y3  DİL PARİTESİ + [K] — EN ve TR anahtar kümeleri birebir; [K] mühürleri
     iki dosyada aynı ve [K] değeri TR'de de EN kalır.
 Y4  YASAK SÖZLÜK — kaynağın kendi YASAK_ACILIYET / YASAK_ZAR /
     YASAK_SAKINLESTIRME listeleri, aynadaki HER değerde + mantrada 0 isabet.
     (Liste elle kopyalanmaz, kaynaktan okunur.)
 Y5  AD ÇAKIŞMASI — canlı EN tablosunda `ash.` ad alanı YALNIZ bizim
     anahtarlar (blok eklendiğinde değerleri de aynı olmalı); başka bir
     anahtarın değerinde "ASH SHELF" yok. Ölçüldü (2026-09-10): canlı tabloda
     ve Swift literal'lerinde `ash`/`shelf` 0 isabet — ad boş.
 Y6  HAREKET KAPISI — AshShelf*.swift doğduğunda: doğrudan `withAnimation(`
     YASAK (Reduce Motion kapısını atlar), `repeatForever` ⇒ aynı dosyada
     `onDisappear`, `.easeInOut(duration: 0.3)` kaçağı YOK. Yorumlar ayıklanır.
 Y7  PARK ≡ METİN — kaynakta PARK olan kapı için `ash.gate.<id>.parked`
     anahtarı VAR ve ≥20 karakter (kapalı kapı SEBEBİNİ oyuncuya söyler);
     CANLI olan kapı için o anahtar YOK (bayat park cümlesi yalandır).
 Y8  MANTRA KAPISI (2026-09-15 · 21.268) — kül mantrası `MantraVault.earnable`a
     ancak KİLİDİNİ AÇAN YOLLA BİRLİKTE girer: kasanın KODUNDA
     `EarnableMantra(id: "ash"` varsa aynı kodda `unlock("ash")` da olmalı.
     Sebep: profil kartı "MANTRAS EARNED x/N" paydasını `earnable.count`tan
     okur — yolsuz satır her oyuncuya kazanılamayan bir mantra vaat eder.
     Kilit SUNUCUNUN kül sayacından okunur: kül yalnız SPLIT'le ve yalnız
     hiçbir ödeme rayının ulaşamadığı parçada doğar (`kul-kaynagi.ts#splitKapisi`).
     Ölçüldü (2026-09-15): bugün SPLIT eylemi de kül sayacı da YOK (şema · uç ·
     iOS 0 isabet) — mantra zincirin ilk değil SON halkasıdır. `quantity`den
     hesaplanan bir kilit Gold ile alınan kopyaları sayar ve mantrayı SATILIR
     yapar; o anlam bu nöbetin gözü değil, kilidi yazanın sözleşmesidir.
     Kasa okunamazsa ya da `EarnableMantra(` 0 ise KIRMIZI (vakum).
 VAKUM — 0 anahtar / 0 yasak kelime / 0 kaynak kalemi taranmışsa yeşil YALAN.

═══ ÖRTÜLER (yalnız mutasyon sınavı için — canlı koşumda YOK) ═════════════
  KUL_RAFI_KAYNAK          bildirim .ts yolu
  KUL_RAFI_SUNUCU          kanal kanıtı için sunucu kökü
  KUL_RAFI_BEKLEYEN_DIZIN  bekleyen üçlünün dizini
  KUL_RAFI_CANLI_EN        canlı EN Localizable yolu
  KUL_RAFI_SWIFT_KOK       AshShelf*.swift aranacak kök
  KUL_RAFI_MANTRA_KASASI   MantraVault.swift yolu (Y8)
Her örtü çıktıda `⚠ ÖRTÜ` satırıyla BASILIR; örtülü koşum kanonik koşum değildir.

═══ MUTASYON KANITI (karne/kul-rafi/ + ContentPacks/kul-rafi/mutasyon-karnesi-*.txt) ═
  MA1 kaynak kopyasında `tanim` kanalsız kalır          → 🔴 Y0
  MA2 yalnız ayna: EN alt başlık yeniden yazılır        → 🔴 Y1
  MA3 sunucu kökü yok edilir                             → 🔴 Y2
  MA4 TR'den bir anahtar silinir                         → 🔴 Y3
  MA5 kaynak+ayna birlikte: EN'e "random" sızar          → 🔴 Y4 (tek başına)
  MA6 canlı tabloya yabancı `ash.foreign` girer          → 🔴 Y5
  MA7 AshShelfProbe.swift doğrudan withAnimation( taşır   → 🔴 Y6
  MA8 kaynak+ayna birlikte: SPLIT PARK'a döner, sebep YOK → 🔴 Y7 (tek başına)
  MA9 dize deseni körleştirilir (VAKUM)                  → 🔴 (yeşil DÖNMEMELİ)
  MK1 EN aynasına yorum + satır sırası değişir           → 🟢 KALMALI
  MK2 Swift YORUMUNDA withAnimation(                      → 🟢 KALMALI
  MA10 kasaya kül mantrası girer, kilit yolu YOK         → 🔴 Y8
  MA11 kasa dosyası yok edilir (vakum)                   → 🔴 Y8
  MK3 kasaya kül mantrası + unlock("ash") yolu            → 🟢 KALMALI
  MK4 kül mantrası kasada yalnız YORUMDA                  → 🟢 KALMALI
"""
import importlib.util
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "ContentPacks/kul-rafi"
URETEC_YOLU = PAKET / "gen_kul_rafi_strings.py"

DIZE_DESENI = re.compile(
    r'^\s*(?:/\*\s*kanal:\s*(?P<kanal>[A-Z_]+)\s*\*/\s*)?'
    r'(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?'
    r'"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;'
)
CANLI_DIZE = re.compile(r'^\s*"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;')


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def ortu(ad, varsayilan):
    v = os.environ.get(ad)
    if v:
        print(f"⚠ ÖRTÜ {ad}={v}")
        return Path(v)
    return varsayilan


def uretec_yukle():
    spec = importlib.util.spec_from_file_location("gen_kul_rafi_strings", URETEC_YOLU)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def yorumsuz_swift(kaynak: str) -> str:
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(s for s in kaynak.splitlines() if not s.lstrip().startswith("//"))


def coz(s: str) -> str:
    return s.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")


def dizeleri_oku(yol: Path):
    """anahtar → (değer, [K]) — yorumlar ve sıra dikkate alınmaz."""
    tablo = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            tablo[m.group("anahtar")] = (coz(m.group("deger")), m.group("muhur") is not None)
    return tablo


def mantra_oku(yol: Path):
    govde = yol.read_text(encoding="utf-8")
    m = {}
    for alan in ("id", "text", "earnedBy"):
        e = re.search(alan + r'\s*:\s*"((?:[^"\\]|\\.)*)"', govde)
        if e:
            m[alan] = coz(e.group(1))
    return m


def kosu():
    ihlaller = []
    sayac = {"anahtar": 0, "yasak": 0, "kalem": 0, "swift": 0}
    uretec = uretec_yukle()

    bekleyen = ortu("KUL_RAFI_BEKLEYEN_DIZIN", PAKET)
    EN, TR, MANTRA = (bekleyen / uretec.EN_AD, bekleyen / uretec.TR_AD, bekleyen / uretec.MANTRA_AD)
    canli_en = ortu("KUL_RAFI_CANLI_EN", KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings")
    swift_kok = ortu("KUL_RAFI_SWIFT_KOK", KOK / "CryptoHighway")
    kaynak_ortu = os.environ.get("KUL_RAFI_KAYNAK")
    sunucu_ortu = os.environ.get("KUL_RAFI_SUNUCU")
    if kaynak_ortu:
        print(f"⚠ ÖRTÜ KUL_RAFI_KAYNAK={kaynak_ortu}")
    if sunucu_ortu:
        print(f"⚠ ÖRTÜ KUL_RAFI_SUNUCU={sunucu_ortu}")

    # ── Y0 · kaynak okunur, kanalsız/bilinmeyen kalem üreteçten GEÇMEZ ────
    turetilen, bildirim = None, None
    try:
        kaynak = uretec.kaynak_bul(kaynak_ortu)
        bildirim = uretec.bildirim_oku(kaynak)
        sayac["kalem"] = len(bildirim["metinler"]) + len(bildirim["esikler"]) + len(bildirim["kapilar"])
        sayac["kaynak"] = _gorunen_yol(kaynak)   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
        turetilen = uretec.turet(bildirim)
    except uretec.Hata as e:
        ihlaller.append(f"Y0 · kaynak/kanal kapısı: {e}")

    # ── disk aynası ───────────────────────────────────────────────────────
    disk = {}
    for etiket, yol in (("EN", EN), ("TR", TR)):
        if not yol.exists():
            ihlaller.append(f"Y1 · ayna dosyası YOK: {_gorunen_yol(yol)}")
            continue
        disk[etiket] = dizeleri_oku(yol)
        sayac["anahtar"] += len(disk[etiket])
    disk_mantra = mantra_oku(MANTRA) if MANTRA.exists() else None
    if disk_mantra is None:
        ihlaller.append(f"Y1 · mantra dosyası YOK: {_gorunen_yol(MANTRA)}")

    # ── Y1 · AYNA ≡ KAYNAK ────────────────────────────────────────────────
    if turetilen is not None:
        for etiket in ("EN", "TR"):
            if etiket not in disk:
                continue
            beklenen = turetilen[etiket.lower()]
            for eksik in sorted(set(beklenen) - set(disk[etiket])):
                ihlaller.append(f"Y1 · {etiket}: kaynakta var, aynada YOK — {eksik}")
            for fazla in sorted(set(disk[etiket]) - set(beklenen)):
                ihlaller.append(f"Y1 · {etiket}: aynada var, kaynakta YOK — {fazla}")
            for anahtar in sorted(set(beklenen) & set(disk[etiket])):
                if disk[etiket][anahtar] != beklenen[anahtar]:
                    ihlaller.append(f"Y1 · {etiket}: ayna kaynaktan SAPMIŞ — {anahtar}")
        if disk_mantra is not None:
            for alan in ("id", "text", "earnedBy"):
                if disk_mantra.get(alan) != turetilen["mantra"].get(alan):
                    ihlaller.append(f"Y1 · mantra.{alan} kaynaktan SAPMIŞ")

    # ── Y2 · KANAL CANLI (rol sorgusu, çok-aday kök) ──────────────────────
    adaylar = [Path(sunucu_ortu)] if sunucu_ortu else list(uretec.KAYNAK_ADAYLARI)
    kok = next((k for k in adaylar if (k / "src/features/lfa/lfa.drop.ts").exists()), None)
    if kok is None:
        ihlaller.append("Y2 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI; bakılmayan yer yeşil sayılmaz")
    else:
        sayac["sunucu"] = kok.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        drop = uretec.yorumsuz((kok / "src/features/lfa/lfa.drop.ts").read_text(encoding="utf-8", errors="replace"))
        if not re.search(r"(?:async\s+)?function\s+resolveTieredDrop\s*\(", drop):
            ihlaller.append("Y2 · lfa.drop.ts: `resolveTieredDrop` TANIMI yok")
        if not re.search(r"quantity:\s*\{\s*increment:\s*1\s*\}", drop):
            ihlaller.append("Y2 · lfa.drop.ts: mükerrer kopyayı doğuran `quantity: { increment: 1 }` yok")
        sock = kok / "src/features/lfa/lfa.socket.ts"
        if not sock.exists() or not re.search(r"resolveDrop\s*\(\s*userId", uretec.yorumsuz(sock.read_text(encoding="utf-8", errors="replace"))):
            ihlaller.append("Y2 · lfa.socket.ts: `resolveDrop(userId` ÇAĞRISI yok (varlık ≠ rol)")
        bayrak = kok / "src/features/configuration/feature-flag.service.ts"
        if bayrak.exists():
            govde = bayrak.read_text(encoding="utf-8", errors="replace")
            b0, b1 = govde.find("PHASE_FLAG_SEED"), govde.find("export function rolloutBucket")
            anahtarlar = re.findall(r"key:\s*'([A-Z_0-9]+)'", govde[b0:b1] if 0 <= b0 < b1 else govde)
            if len(anahtarlar) < 5:
                ihlaller.append("Y2 · faz bayrağı tohumu okunamadı (kapsam <5) — bayraksızlık KANITLANAMADI")
            for a in anahtarlar:
                if re.search(r"DROP|^LFA_", a):
                    ihlaller.append(f"Y2 · kanal bayrak arkasına girmiş: {a}")
        else:
            ihlaller.append("Y2 · feature-flag.service.ts yok — bayraksızlık KANITLANAMADI")

    # ── Y3 · PARİTE + [K] ─────────────────────────────────────────────────
    if "EN" in disk and "TR" in disk:
        en, tr = disk["EN"], disk["TR"]
        for eksik in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y3 · TR'de EKSİK anahtar: {eksik}")
        for fazla in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y3 · EN'de EKSİK anahtar: {fazla}")
        for a in sorted(set(en) & set(tr)):
            (ed, em), (td, tm) = en[a], tr[a]
            if em != tm:
                ihlaller.append(f"Y3 · {a}: [K] mührü iki dosyada AYRIŞIYOR")
            elif em and ed != td:
                ihlaller.append(f"Y3 · {a}: [K] damgası TR'de ÇEVRİLMİŞ — damga EN kalır")

    # ── Y4 · YASAK SÖZLÜK (kaynaktan okunur) ──────────────────────────────
    if bildirim is not None:
        metinler = []
        for etiket in ("EN", "TR"):
            for a, (d, _) in disk.get(etiket, {}).items():
                metinler.append((f"{etiket}/{a}", d))
        if disk_mantra:
            for alan in ("text", "earnedBy"):
                if disk_mantra.get(alan):
                    metinler.append((f"mantra.{alan}", disk_mantra[alan]))
        for liste_adi, etiket in (("YASAK_ACILIYET", "sahte aciliyet"), ("YASAK_ZAR", "zar dili"), ("YASAK_SAKINLESTIRME", "sakinleştirme")):
            kelimeler = bildirim["yasak"].get(liste_adi, [])
            sayac["yasak"] += len(kelimeler)
            for yer, metin in metinler:
                alt = metin.lower()
                for k in kelimeler:
                    if k.lower() in alt:
                        ihlaller.append(f"Y4 · {yer}: {etiket} — '{k}'")

    # ── Y5 · AD ÇAKIŞMASI (canlı tablo) ───────────────────────────────────
    if canli_en.exists():
        bizim = disk.get("EN", {})
        for satir in canli_en.read_text(encoding="utf-8", errors="replace").splitlines():
            m = CANLI_DIZE.match(satir)
            if not m:
                continue
            a, d = m.group("anahtar"), coz(m.group("deger"))
            if a.startswith("ash."):
                if a not in bizim:
                    ihlaller.append(f"Y5 · canlı tabloda YABANCI `ash.` anahtarı: {a}")
                elif bizim[a][0] != d:
                    ihlaller.append(f"Y5 · canlı tablo bizim anahtarı FARKLI değerle taşıyor: {a}")
            elif re.search(r"\bash shelf\b", d, re.I):
                ihlaller.append(f"Y5 · başka anahtarın değerinde 'ASH SHELF': {a} — tek mekaniğe iki ad")
    else:
        ihlaller.append(f"Y5 · canlı EN tablosu YOK: {_gorunen_yol(canli_en)}")

    # ── Y6 · HAREKET KAPISI (yüzey doğduğunda) ────────────────────────────
    if swift_kok.exists():
        for swift in sorted(swift_kok.rglob("AshShelf*.swift")):
            sayac["swift"] += 1
            kod = yorumsuz_swift(swift.read_text(encoding="utf-8", errors="replace"))
            if re.search(r"\bwithAnimation\s*\(", kod):
                ihlaller.append(f"Y6 · {swift.name}: doğrudan `withAnimation(` — RDLMotion.honest/akici kapısını atlar")
            if "repeatForever" in kod and "onDisappear" not in kod:
                ihlaller.append(f"Y6 · {swift.name}: `repeatForever` var, `onDisappear` YOK")
            if re.search(r"easeInOut\s*\(\s*duration:\s*0\.3\s*\)", kod):
                ihlaller.append(f"Y6 · {swift.name}: `.easeInOut(duration: 0.3)` kaçağı — token'dan gelmeli")

    # ── Y7 · PARK ≡ METİN ─────────────────────────────────────────────────
    if bildirim is not None and "EN" in disk:
        for g in bildirim["kapilar"]:
            kid = str(g.get("kimlik", "")).lower()
            anahtar = f"ash.gate.{kid}.parked"
            if g.get("durum") == "PARK":
                d = disk["EN"].get(anahtar, ("", False))[0]
                if len(d.strip()) < 20:
                    ihlaller.append(f"Y7 · {g.get('kimlik')} PARK ama oyuncuya SEBEP yok — `{anahtar}` eksik/kısa")
            elif anahtar in disk["EN"]:
                ihlaller.append(f"Y7 · {g.get('kimlik')} CANLI ama bayat park cümlesi duruyor — `{anahtar}`")

    # ── Y8 · MANTRA KAPISI (kasa + kilit yolu) ────────────────────────────
    kasa = ortu("KUL_RAFI_MANTRA_KASASI", KOK / "CryptoHighway/Utils/MantraVault.swift")
    if not kasa.exists():
        ihlaller.append(f"Y8 · MantraVault.swift YOK: {_gorunen_yol(kasa)} — kasa okunamadı, bakılmayan yer yeşil sayılmaz")
    else:
        kasa_kod = yorumsuz_swift(kasa.read_text(encoding="utf-8", errors="replace"))
        sayac["mantra"] = len(re.findall(r"\bEarnableMantra\s*\(", kasa_kod))
        if sayac["mantra"] == 0:
            ihlaller.append("Y8 · MantraVault.swift'te `EarnableMantra(` 0 — kasa deseni kör")
        kul_id = (disk_mantra or {}).get("id") or "ash"
        if re.search(r'\bEarnableMantra\s*\(\s*id:\s*"' + re.escape(kul_id) + r'"', kasa_kod):
            if not re.search(r'\bunlock\s*\(\s*"' + re.escape(kul_id) + r'"\s*\)', kasa_kod):
                ihlaller.append(
                    f'Y8 · `{kul_id}` mantrası kasada ama kilidi açan `unlock("{kul_id}")` yolu YOK — '
                    "profil kartının MANTRAS EARNED paydası kazanılamayan bir mantrayla büyür"
                )

    return ihlaller, sayac


def main():
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("KÜL RAFI — THE ASH SHELF · iOS içerik nöbeti")
    print(f"  kaynak kalem: {sayac.get('kalem', 0)} · ayna anahtar: {sayac.get('anahtar', 0)} · yasak kelime: {sayac.get('yasak', 0)} · swift: {sayac.get('swift', 0)} · kasa mantra: {sayac.get('mantra', 0)}")
    print(f"  kaynak: {sayac.get('kaynak', '—')}")
    print(f"  kanal kanıtı kökü: {sayac.get('sunucu', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("anahtar", 0) == 0 or sayac.get("yasak", 0) == 0 or sayac.get("kalem", 0) == 0:
        print("🔴 VAKUM — hiçbir anahtar/yasak kelime/kaynak kalemi taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — sekiz yasa tutuyor · {sayac['anahtar']} anahtar · ayna ≡ kaynak")
    return 0


if __name__ == "__main__":
    sys.exit(main())
