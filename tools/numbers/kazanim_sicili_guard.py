#!/usr/bin/env python3
"""
KAZANIM SİCİLİ NÖBETİ (2026-09-10) — "PROOF SHELF" yüzeyinin altı yasası.

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Kazanım sicili, oyunun tek KANIT yüzeyi: rafa yalnız oyuncunun KAZANDIĞI
satır düşer. Bu yüzeyin bozulma biçimleri ekranda bağırmaz — hepsi sessizdir:

  · bir gün birileri "raf boş görünüyor" diye kanalı OLMAYAN dördüncü bir hat
    ekler ve raf ölü içerikle dolar,
  · biri satın alınan satıra da altın verir ve kanıt ile mülk aynı dile düşer,
  · biri "Sezon 3 · Rütbe 12" gibi sunucunun HİÇ YAZMADIĞI bir etiketi
    istemcide üretir — bu bir kanıt uydurmaktır,
  · biri boş kaideye geri sayım koyar ve şeffaf kural sahte baskıya döner,
  · biri kaideyi "nefes ettirir" ve ölçülmemiş bir kare maliyeti girer.

Beşi de derlemeyi kırmaz, testi kırmaz, ekranda güzel görünür. Nöbet bu beşi
(+ kendi körlüğünü) ölçer.

═══ YASALAR ═════════════════════════════════════════════════════════════════
Y0 ADAY KÜMESİ DİSKTEN — yüzey dosyaları her koşuda ağaçtan çıkarılır ve
   TABAN sayının altına düşemez. Kendi kurulumunu ölçmeyen kapı, kapı değildir.
   Sunucu deposu bulunamazsa nöbet KIRMIZI yanar — "ölçemedim" bir başarı
   değildir ([[feedback_vakum_basari]], [[feedback_kapi_kanit_imha]]).
Y1 KANALSIZ İÇERİK YOK — `SicilHatti`in her hattı bir `kanalKaynagi` taşır;
   o dosya SUNUCUDA gerçekten vardır, hattın kazanım izini İÇİNDE yazar ve
   BAŞKA bir modül tarafından import edilir (yani ÇAĞIRANI vardır).
Y2 KAZANILAN ≠ SATIN ALINAN — kanıt çipi gövdesinde altın ZORUNLU, nötr özet
   gövdesinde altın ailesinden HİÇBİR token olamaz. İki dil iki ayrı gövdede
   durur; ayrımı anlatan bir yorum değil, ölçülen iki gövde vardır.
Y3 ETİKETİ SUNUCU YAZAR — canlı etiket sözlüğü BEŞ cümledir; sayı ya da
   içerik değişirse KIRMIZI (bilinçle güncellenir). Ve istemci tarafında
   etiket-biçimli hiçbir sabit metin bulunamaz.
Y4 SAHTE ACİLİYET YOK — ne kodda ne İKİ dil tablosunda geri sayım / son şans
   kelime ailesi. Kıtlık ancak kural şeffafsa statüdür.
Y5 HAREKET RDL'DEN GEÇER — çıplak `withAnimation` / ham süre / `repeatForever`
   / `TimelineView` / `Canvas` yok. `repeatForever` bir gün girerse
   `onDisappear` ZORUNLU olur.

⚠ YORUM AYIKLANIR — bu dosyadaki her metin araması ÖNCE yorumları söker.
Kusuru ANLATAN yorum kusurun metnini alıntılar ([[feedback_yorum_kodu_taklit_eder]]);
ayıklanmasaydı Y3 kendi künyesindeki sözlük alıntısına takılırdı.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SRC = IOS_KOK / "CryptoHighway"

# ── Y0: aday kümesi diskten ──────────────────────────────────────────────────
SICIL_DIZIN = SRC / "Components" / "Sicil"
EK_DOSYALAR = [
    SRC / "Model" / "KazanimIzi.swift",
    SRC / "View" / "Main" / "Profile" / "ProfileSubViews" / "KazanimSiciliView.swift",
]
TABAN_DOSYA_SAYISI = 5  # 2026-09-10 ölçümü. Düşerse yüzey sessizce kaybolmuştur.

# ⚠ AYRI TABLO — gerekçe `SicilMetin.swift` künyesinde: 2026-09-10'da bu
# yüzeyin anahtarları `Localizable.strings`e eklendi ve paralel bir oturum
# dakikalar içinde iki dosyayı da baştan yazınca blok İZ BIRAKMADAN kayboldu.
# Kural değişmedi (gerçek `.strings` + gerçek EN↔TR paritesi); yalnız çakışma
# yüzeyi sıfırlandı.
TABLOLAR = {
    "en": SRC / "Localization" / "en.lproj" / "Sicil.strings",
    "tr": SRC / "Localization" / "tr.lproj" / "Sicil.strings",
}
YEDEK_DOSYASI = SRC / "Components" / "Sicil" / "SicilMetin.swift"

# ── Y1: hat → (sunucu dosyası, kazanım izi) ─────────────────────────────────
HAT_IZ = {"zincir": "EARNED_DROP", "esik": "EARNED_RANK", "acilis": "EARNED_EVENT"}

# ── Y3: canlı etiket sözlüğü (2026-09-10 ölçümü, TAM) ───────────────────────
SOZLUK_TABANI = {
    "LFA düşüşü",
    "LFA düşüşü · <dropTier>",
    "Sıralama · <tier.tierName>",
    "İlk 10.000 oyuncu",
    "Abonelik",
}
IZ_KODLARI = ("EARNED_DROP", "EARNED_RANK", "EARNED_EVENT", "GRANT_SUB",
              "PURCHASED_CASH", "PURCHASED_GOLD", "UNKNOWN")
# Sözlüğün TANIMLANDIĞI yerler yazıcı değildir; taranmazlar.
SOZLUK_TANIMI = ("kazanim.ts", "kazanim.db.ts", "user.item.types.ts")
# İstemcide etiket ÜRETMEK yasak — bu desenlerden biri koda girerse kırmızı.
ETIKET_DESENLERI = [
    r"LFA\s+düşüşü", r"Sıralama\s*·", r"İlk\s*10\.000", r"Abonelik",
    r"Sezon\s*\d", r"Rütbe\s*\d", r"Season\s*\d", r"Rank\s*\d",
]

# ── Y2 ──────────────────────────────────────────────────────────────────────
ALTIN_AILESI = ("brandGold", "brandAmber", "brandAmberBright", "FFD700", "FBBF24")
KANIT_GOVDESI = "sicilRozeti"
NOTR_GOVDESI = "notrOzet"

# ── Y4 ──────────────────────────────────────────────────────────────────────
ACELE_KELIMELERI = [
    "countdown", "last chance", "hurry", "ends in", "expires", "limited time",
    "only .* left", "act now", "son şans", "acele", "son gün", "süre doluyor",
    "kalan süre", "bitiyor", "kaçırma",
]

# ── Y5 ──────────────────────────────────────────────────────────────────────
HAREKET_KACAKLARI = [
    (r"withAnimation\s*\(", "çıplak withAnimation — Reduce Motion kapısını atlar"),
    (r"\.easeInOut\s*\(\s*duration", "ham süre — RDLMotion token'ı kullan"),
    (r"\.easeOut\s*\(\s*duration", "ham süre — RDLMotion token'ı kullan"),
    (r"\.linear\s*\(\s*duration", "ham süre — RDLMotion token'ı kullan"),
    (r"TimelineView\s*<", "kare-başına-iş sınıfı — taban ölçümü yok"),
    (r"\bCanvas\s*\(", "kare-başına-iş sınıfı — taban ölçümü yok"),
]

ihlaller: list[str] = []


# ═══ YORUM AYIKLAYICI ════════════════════════════════════════════════════════
def yorumsuz(metin: str) -> str:
    """`//` ve `/* */` yorumlarını söker, string literalleri KORUR."""
    cikti, i, n = [], 0, len(metin)
    while i < n:
        c = metin[i]
        if c == '"':
            cikti.append(c)
            i += 1
            while i < n:
                cikti.append(metin[i])
                if metin[i] == "\\":
                    if i + 1 < n:
                        cikti.append(metin[i + 1])
                        i += 2
                        continue
                elif metin[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        if c == "`":  # TS template literal
            cikti.append(c)
            i += 1
            while i < n:
                cikti.append(metin[i])
                if metin[i] == "\\" and i + 1 < n:
                    cikti.append(metin[i + 1])
                    i += 2
                    continue
                if metin[i] == "`":
                    i += 1
                    break
                i += 1
            continue
        if c == "'":  # TS tek tırnak
            cikti.append(c)
            i += 1
            while i < n:
                cikti.append(metin[i])
                if metin[i] == "\\" and i + 1 < n:
                    cikti.append(metin[i + 1])
                    i += 2
                    continue
                if metin[i] == "'":
                    i += 1
                    break
                i += 1
            continue
        if c == "/" and i + 1 < n and metin[i + 1] == "/":
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and metin[i + 1] == "*":
            derinlik, i = 1, i + 2
            while i < n and derinlik:
                if metin.startswith("/*", i):
                    derinlik += 1
                    i += 2
                elif metin.startswith("*/", i):
                    derinlik -= 1
                    i += 2
                else:
                    if metin[i] == "\n":
                        cikti.append("\n")
                    i += 1
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


def stringsiz(metin: str) -> str:
    """String literallerinin İÇİNİ boşaltır — 'bu dosya gerçekten ÇAĞIRIYOR mu'
    sorusu için. Bir katalog dosyası çağrının METNİNİ taşıyabilir; çağrının
    KENDİSİNİ taşımaz ([[feedback_varlik_sorgusu_kordur]])."""
    metin = re.sub(r"'(?:\\.|[^'\\])*'", "''", metin)
    metin = re.sub(r'"(?:\\.|[^"\\])*"', '""', metin)
    metin = re.sub(r"`(?:\\.|[^`\\])*`", "``", metin)
    return metin


def govde(metin: str, ad: str) -> str | None:
    """`ad` sembolünün süslü-parantez dengeli gövdesi (yorumsuz metin üstünde)."""
    m = re.search(r"(?:func|var)\s+" + re.escape(ad) + r"\b", metin)
    if not m:
        return None
    i = metin.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(metin):
        if metin[j] == "{":
            derinlik += 1
        elif metin[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[i:j + 1]
        j += 1
    return None


# ═══ SUNUCU DEPOSU — FAIL-CLOSED ═════════════════════════════════════════════
def sunucu_kokunu_bul() -> Path | None:
    adaylar = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    tabani = IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer"
    adaylar.append(tabani)
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar.extend(sorted(p for p in wt.iterdir() if p.is_dir()))
    for aday in adaylar:
        if (aday / "src" / "features" / "user" / "item" / "kazanim.ts").is_file():
            return aday
    return None


def main() -> int:
    # ── Y0 ──────────────────────────────────────────────────────────────────
    adaylar = sorted(SICIL_DIZIN.glob("*.swift")) if SICIL_DIZIN.is_dir() else []
    adaylar += [p for p in EK_DOSYALAR if p.is_file()]
    if len(adaylar) < TABAN_DOSYA_SAYISI:
        ihlaller.append(
            f"Y0 ADAY KÜMESİ: {len(adaylar)} dosya bulundu, taban {TABAN_DOSYA_SAYISI}. "
            f"Kazanım sicili yüzeyi küçülmüş ya da taşınmış — yeni taban ELLE yazılır."
        )
        for satir in ihlaller:
            print("❌ " + satir)
        return 1

    swift = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in adaylar}
    tum_swift = "\n".join(swift.values())

    sunucu = sunucu_kokunu_bul()
    if sunucu is None:
        print("❌ Y0 SUNUCU DEPOSU BULUNAMADI — kanal kanıtı ölçülemedi.")
        print("   Nöbet SESSİZCE GEÇMEZ: ölçemediğini 'temiz' saymak vakum başarısıdır.")
        print("   Çözüm: CHW_SERVER=<CryptoHighwayServer yolu> ile koş.")
        return 1
    ssrc = sunucu / "src"

    # ── Y1: kanalsız içerik yok ─────────────────────────────────────────────
    model = swift.get(SRC / "Model" / "KazanimIzi.swift", "")
    kanal_govdesi = govde(model, "kanalKaynagi") or ""
    for hat, iz in HAT_IZ.items():
        m = re.search(r"case\s+\." + hat + r":\s*return\s+\"([^\"]+)\"", kanal_govdesi)
        if not m or not m.group(1).strip():
            ihlaller.append(f"Y1 KANALSIZ HAT: `.{hat}` bir `kanalKaynagi` taşımıyor — kanalsız içerik ÜRETİLMEZ.")
            continue
        yol = sunucu / m.group(1)
        if not yol.is_file():
            ihlaller.append(f"Y1 KANAL YOK: `.{hat}` → {m.group(1)} sunucuda BULUNAMADI.")
            continue
        gövde_ts = yorumsuz(yol.read_text(encoding="utf-8"))
        if iz not in gövde_ts:
            ihlaller.append(f"Y1 KANAL YAZMIYOR: {m.group(1)} içinde `{iz}` yok — hattı dolduran yazıcı değil.")
        modul = yol.stem
        cagiran = False
        for ts in ssrc.rglob("*.ts"):
            if ts == yol:
                continue
            if re.search(r"""(from|require\()\s*['"][^'"]*""" + re.escape(modul) + r"""['"]""",
                         yorumsuz(ts.read_text(encoding="utf-8"))):
                cagiran = True
                break
        if not cagiran:
            ihlaller.append(f"Y1 ÇAĞIRANI YOK: {m.group(1)} hiçbir modülden import edilmiyor — ölü kanal.")

    # ── Y2: kazanılan ≠ satın alınan ────────────────────────────────────────
    kanit = govde(tum_swift, KANIT_GOVDESI)
    notr = govde(tum_swift, NOTR_GOVDESI)
    if kanit is None:
        ihlaller.append(f"Y2 KANIT GÖVDESİ YOK: `{KANIT_GOVDESI}` bulunamadı — rozet dili ölçülemiyor.")
    elif not any(t in kanit for t in ALTIN_AILESI):
        ihlaller.append(f"Y2 KANIT SÖNÜK: `{KANIT_GOVDESI}` altın taşımıyor — kazanılan kendi dilini kaybetti.")
    if notr is None:
        ihlaller.append(f"Y2 NÖTR GÖVDE YOK: `{NOTR_GOVDESI}` bulunamadı — ayrım ölçülemiyor.")
    else:
        for t in ALTIN_AILESI:
            if t in notr:
                ihlaller.append(f"Y2 DİL KARIŞTI: `{NOTR_GOVDESI}` içinde `{t}` — satın alınan kanıt dilini giydi.")
    if "rozetBasar" not in tum_swift:
        ihlaller.append("Y2 SEÇİCİ YOK: rafa düşen satırlar `rozetBasar` ile ayıklanmıyor.")

    # ── Y3: etiketi sunucu yazar ────────────────────────────────────────────
    bulunan: set[str] = set()
    yazici_sayisi = 0
    for ts in ssrc.rglob("*.ts"):
        if ts.name in SOZLUK_TANIMI:
            continue
        ham_metin = yorumsuz(ts.read_text(encoding="utf-8"))
        # 🔴 YALNIZ GERÇEK YAZICILAR — bir katalog/mühür dosyası çağrının
        # METNİNİ string olarak taşıyabilir; o dosya etiket YAZMAZ.
        if not re.search(r"\b(kazanimIziniYukselt|addUserItemByCode)\s*\(", stringsiz(ham_metin)):
            continue
        yazici_sayisi += 1
        for satir in ham_metin.splitlines():
            if not any(f"'{k}'" in satir or f'"{k}"' in satir for k in IZ_KODLARI):
                continue
            for ham in re.findall(r"'([^']*)'|\"([^\"]*)\"|`([^`]*)`", satir):
                deger = next((d for d in ham if d), "")
                if not deger or re.fullmatch(r"[A-Z][A-Z0-9_]*", deger):
                    continue
                if any(k in deger for k in IZ_KODLARI):
                    continue
                bulunan.add(re.sub(r"\$\{([^}]*)\}", r"<\1>", deger))
    if yazici_sayisi == 0:
        ihlaller.append("Y3 YAZICI YOK: sunucuda hiçbir dosya kazanım etiketi yazmıyor — sözlük ölçülemedi.")
    if bulunan != SOZLUK_TABANI:
        eksik, fazla = SOZLUK_TABANI - bulunan, bulunan - SOZLUK_TABANI
        ihlaller.append(
            "Y3 SÖZLÜK DEĞİŞTİ: canlı etiket kümesi tabandan ayrıştı. "
            f"EKSİK={sorted(eksik)} FAZLA={sorted(fazla)} — istemci bu cümleleri yankılar, "
            "değişim BİLİNÇLE tabana yazılır."
        )
    for p, metin in swift.items():
        for desen in ETIKET_DESENLERI:
            for m in re.finditer(r"\"[^\"]*\"", metin):
                if re.search(desen, m.group(0)):
                    ihlaller.append(
                        f"Y3 İSTEMCİ ETİKET ÜRETTİ: {p.name} → {m.group(0)[:48]} "
                        "— bu cümleyi sunucu yazar, istemci yalnız yankılar."
                    )

    # ── Y4: sahte aciliyet yok ──────────────────────────────────────────────
    metinler = [(p.name, metin) for p, metin in swift.items()]
    for ad, yol in TABLOLAR.items():
        if not yol.is_file():
            ihlaller.append(f"Y4 TABLO YOK: {ad} Localizable.strings bulunamadı.")
            continue
        sicil_satirlari = [s for s in yol.read_text(encoding="utf-8").splitlines()
                           if s.strip().startswith('"sicil.')]
        if not sicil_satirlari:
            ihlaller.append(f"Y4 TABLO BOŞ: {ad} tablosunda hiç `sicil.` anahtarı yok.")
        metinler.append((f"{ad}.strings", "\n".join(sicil_satirlari)))
    for ad, metin in metinler:
        for kelime in ACELE_KELIMELERI:
            if re.search(kelime, metin, re.IGNORECASE):
                ihlaller.append(f"Y4 SAHTE ACİLİYET: {ad} → “{kelime}” — geri sayım/son şans dili YASAK.")

    # ── Y5: hareket RDL'den geçer ───────────────────────────────────────────
    for p, metin in swift.items():
        for desen, sebep in HAREKET_KACAKLARI:
            if re.search(desen, metin):
                ihlaller.append(f"Y5 HAREKET KAÇAĞI: {p.name} → {sebep}.")
        if "repeatForever" in metin and "onDisappear" not in metin:
            ihlaller.append(f"Y5 SÖNMEYEN DÖNGÜ: {p.name} → `repeatForever` var, `onDisappear` yok.")

    # ── EN/TR paritesi (boş kaidenin dört parçasının dördüncüsü) ────────────
    if all(y.is_file() for y in TABLOLAR.values()):
        kumeler = {}
        for ad, yol in TABLOLAR.items():
            kumeler[ad] = set(re.findall(r'^"(sicil\.[A-Za-z.]+)"',
                                         yol.read_text(encoding="utf-8"), re.MULTILINE))
        if kumeler["en"] != kumeler["tr"]:
            fark = kumeler["en"] ^ kumeler["tr"]
            ihlaller.append(f"Y4 DİL PARİTESİ: tek tabloda duran anahtarlar → {sorted(fark)}")

    # ── Y6: YEDEK BİR AYNADIR ───────────────────────────────────────────────
    # `SicilMetin.enYedek` tablo ulaşılamazsa basılan hâldir. İki kopya bir
    # kural değil bir AYNADIR ve ancak EŞİTLERSE öyle kalır: biri düzeltilip
    # öteki unutulursa, oyuncu tablosuz cihazda ESKİ cümleyi görür.
    if YEDEK_DOSYASI.is_file() and TABLOLAR["en"].is_file():
        yedek_metin = YEDEK_DOSYASI.read_text(encoding="utf-8")
        blok = re.search(r"enYedek[^=]*=\s*\[(.*?)\n\s*\]", yedek_metin, re.DOTALL)
        yedek = dict(re.findall(r'"([^"]+)"\s*:\s*"((?:\\.|[^"\\])*)"', blok.group(1))) if blok else {}
        tablo = dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:\\.|[^"\\])*)"\s*;',
                                TABLOLAR["en"].read_text(encoding="utf-8"), re.MULTILINE))
        if not yedek:
            ihlaller.append("Y6 YEDEK OKUNAMADI: `SicilMetin.enYedek` sözlüğü ayrıştırılamadı.")
        elif yedek != tablo:
            fark = sorted(set(yedek) ^ set(tablo)) or \
                sorted(k for k in yedek if tablo.get(k) != yedek[k])
            ihlaller.append(f"Y6 AYNA ÇATLADI: `enYedek` ↔ en/Sicil.strings ayrıştı → {fark}")

    if ihlaller:
        print(f"❌ KAZANIM SİCİLİ NÖBETİ — {len(ihlaller)} ihlal")
        for satir in ihlaller:
            print("   • " + satir)
        return 1

    print("✅ KAZANIM SİCİLİ NÖBETİ TEMİZ")
    print(f"   Y0 aday kümesi   : {len(adaylar)} dosya (taban {TABAN_DOSYA_SAYISI}) · sunucu: {sunucu.name}")
    print(f"   Y1 kanal kanıtı  : {len(HAT_IZ)} hat, hepsi canlı yazıcıya ve çağıranına bağlı")
    print(f"   Y2 görsel ayrım  : `{KANIT_GOVDESI}` altın · `{NOTR_GOVDESI}` nötr")
    print(f"   Y3 etiket sözlüğü: {len(SOZLUK_TABANI)} canlı cümle, istemcide üretim yok")
    print("   Y4 aciliyet      : geri sayım/son şans dili yok · EN↔TR parite tam")
    print("   Y5 hareket       : RDLMotion dışı hareket yok · repeatForever yok")
    print("   Y6 yedek aynası  : `SicilMetin.enYedek` ↔ en/Sicil.strings birebir")
    return 0


if __name__ == "__main__":
    sys.exit(main())
