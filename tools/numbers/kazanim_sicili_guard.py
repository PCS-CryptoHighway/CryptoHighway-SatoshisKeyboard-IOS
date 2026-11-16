#!/usr/bin/env python3
"""
KAZANIM SİCİLİ NÖBETİ (2026-09-10) — "PROOF SHELF" yüzeyinin dokuz yasası.

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Kazanım sicili, oyunun tek KANIT yüzeyi: rafa yalnız oyuncunun KAZANDIĞI
satır düşer. Bu yüzeyin bozulma biçimleri ekranda bağırmaz — hepsi sessizdir:

  · bir gün birileri "raf boş görünüyor" diye kanalı OLMAYAN dördüncü bir hat
    ekler ve raf ölü içerikle dolar,
  · biri satın alınan satıra da altın verir ve kanıt ile mülk aynı dile düşer,
  · biri "Sezon 3 · Rütbe 12" gibi sunucunun HİÇ YAZMADIĞI bir etiketi
    istemcide üretir — bu bir kanıt uydurmaktır,
  · biri boş kaideye geri sayım koyar ve şeffaf kural sahte baskıya döner,
  · biri kaideyi "nefes ettirir" ve ölçülmemiş bir kare maliyeti girer,
  · biri rafın hat adını sahnedeki addan ayırır ve aynı parça iki adla gezer,
  · biri rafın kapısını yanlış tabloyla çözer ve Profile satırı ham anahtar
    basar ("sicil.title") — build yeşil, kapı adı yok,
  · biri kayıt perdesine kendi rotasını yazar ve kapalı kapıya düğme koyar.

Hiçbiri derlemeyi kırmaz, testi kırmaz, ekranda güzel görünür. Nöbet bu
sekizi (+ kendi körlüğünü) ölçer.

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
   / `TimelineView` / `Canvas` / `asyncAfter` yok. `repeatForever` bir gün
   girerse `onDisappear` ZORUNLU olur. Perdeyi PARMAK açar, saat değil.
Y6 YEDEK BİR AYNADIR — `SicilMetin.enYedek` ↔ `en.lproj/Sicil.strings`
   birebir; biri düzeltilip öteki unutulursa tablosuz cihaz ESKİ cümleyi görür.
Y7 BİR KANALIN TEK ADI — rafın hat sözlüğü envanter sahnesindeki
   `KokenKanali`nin AYNASIDIR: case adları aynı, ham iz aynı, sunucu yazarı
   aynı, EN hat adı (`sicil.line.*`) `KokenKanali.ad` ile birebir. Aynı parça
   sahnede bir adla, rafta başka bir adla GEZEMEZ (T18 dersi; ve "eşik" bu
   depoda L2 ekonomik kapı demek — rafın sıralama hattı o adı taşıyamaz).
Y8 KAPI ADI ÇÖZÜLÜR — Sicil yüzeyi DIŞINDAKİ hiçbir Swift dosyası bir
   `"sicil.` anahtarını `SicilMetin.t(`/`SicilMetin.tf(` dışında bir yolla
   çözemez. `AppLocale.t("sicil.title")` Localizable'a bakar, orada anahtar
   yok, ekrana ham anahtar düşer (2026-09-10'da Profile satırında ÖLÇÜLDÜ).
Y9 KAPI HARİTADAN YÜRÜR — kayıt perdesinin kapısı `KokenKapisi` haritasından
   gelir (`kayitKapisi` gövdesinde `guard kapi.acikMi else { return nil }`),
   perde dosyası rota BİLMEZ (`router`/`push` yok) ve kapalı kapıya düğme
   çizilmez (`kapiBlogu`: tek `Button`, `if let kapiyaGit` altında).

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
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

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

# Y7 / Y8 / Y9 çapaları — Sicil yüzeyinin DIŞINDA duran, ama rafın kendisini
# tanımlayan iki dosya: envanter sahnesinin kanal sözlüğü ve rafın giriş kapısı.
IKIZ_DOSYASI = SRC / "Components" / "Inventory" / "KokenKapisi.swift"
GIRIS_DOSYASI = SRC / "View" / "Main" / "Profile" / "Profile.swift"

# ── Y1: hat → kazanım izi (case adları `KokenKanali` ile BİREBİR — Y7) ──────
HAT_IZ = {"dusus": "EARNED_DROP", "rutbe": "EARNED_RANK", "olay": "EARNED_EVENT"}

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
    (r"asyncAfter\s*\(", "zamanlayıcı — perdeyi parmak açar, saat değil"),
]

# ── Y8 ──────────────────────────────────────────────────────────────────────
# `"sicil.` anahtarı yalnız `SicilMetin.t(` / `SicilMetin.tf(` ile çözülür.
YANLIS_COZUM = re.compile(r'(?<!SicilMetin\.t\()(?<!SicilMetin\.tf\()"sicil\.[A-Za-z.]+"')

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


def _dengeli(metin: str, baslangic: int) -> str | None:
    """`baslangic`tan itibaren ilk `{`den süslü-parantez dengeli gövde."""
    i = metin.find("{", baslangic)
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


def govde(metin: str, ad: str) -> str | None:
    """`ad` sembolünün süslü-parantez dengeli gövdesi (yorumsuz metin üstünde)."""
    m = re.search(r"(?:func|var)\s+" + re.escape(ad) + r"\b", metin)
    if not m:
        return None
    return _dengeli(metin, m.end())


def enum_govdesi(metin: str, ad: str) -> str | None:
    m = re.search(r"\benum\s+" + re.escape(ad) + r"\b", metin)
    if not m:
        return None
    return _dengeli(metin, m.end())


def case_harita(govde_metni: str) -> dict[str, str]:
    """`case .x: return "..."` / `case .x: return .y` → {x: değer}."""
    harita = {}
    for m in re.finditer(r"case\s+\.(\w+):\s*return\s+(?:\"([^\"]+)\"|\.(\w+))", govde_metni):
        harita[m.group(1)] = m.group(2) if m.group(2) is not None else m.group(3)
    return harita


def strings_tablosu(yol: Path) -> dict[str, str]:
    # Satır başı `/* [K] */` mührü CANLI kayıttır (`tools/ortak/kaynak.py` `_STRINGS`;
    # Onay 288 NOT-3: `sicil.mantra` mührü bu biçimde) — desen onu da okur.
    return dict(re.findall(r'^(?:/\*[^\n]*?\*/[ \t]*)?"([^"]+)"\s*=\s*"((?:\\.|[^"\\])*)"\s*;',
                           yol.read_text(encoding="utf-8"), re.MULTILINE))


# ═══ SUNUCU DEPOSU — FAIL-CLOSED ═════════════════════════════════════════════
def sunucu_kokunu_bul() -> Path | None:
    adaylar = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    tabani = ortak_kok("kardes")
    adaylar.append(tabani)
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar.extend(sorted(p for p in wt.iterdir() if p.is_dir()))
    for aday in adaylar:
        if (aday / "src" / "features" / "user" / "item" / "kazanim.ts").is_file():
            return aday
    return None


def dedektor_sinavi() -> str | None:
    """Kendi ayrıştırıcıları bilinen örnekte kör mü — kör nöbet yeşil kalır."""
    if case_harita('case .a: return "x"\ncase .b: return .y') != {"a": "x", "b": "y"}:
        return "case ayrıştırıcı kör"
    if not YANLIS_COZUM.search('AppLocale.t("sicil.title")'):
        return "Y8 dedektörü bilinen-kötü örneği yakalamıyor"
    if YANLIS_COZUM.search('SicilMetin.t("sicil.title")') or YANLIS_COZUM.search('SicilMetin.tf("sicil.x", 1)'):
        return "Y8 dedektörü doğru çözümü de yakalıyor"
    if enum_govdesi("enum A { case x }\nenum B { case y }", "B") != "{ case y }":
        return "enum gövde okuyucu kör"
    return None


def main() -> int:
    kor = dedektor_sinavi()
    if kor:
        print(f"❌ Y0 DEDEKTÖR KÖR: {kor}")
        return 1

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
    for capa in (IKIZ_DOSYASI, GIRIS_DOSYASI):
        if not capa.is_file():
            print(f"❌ Y0 ÇAPA YOK: {capa.relative_to(IOS_KOK)} — Y7/Y8 ölçülemedi; 'ihlal yok' bir cevap değil.")
            return 1

    swift = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in adaylar}
    tum_swift = "\n".join(swift.values())
    model = swift.get(SRC / "Model" / "KazanimIzi.swift", "")
    ekran = swift.get(EK_DOSYALAR[1], "")
    perde = swift.get(SICIL_DIZIN / "SicilDetaySheet.swift", "")

    sunucu = sunucu_kokunu_bul()
    if sunucu is None:
        print("❌ Y0 SUNUCU DEPOSU BULUNAMADI — kanal kanıtı ölçülemedi.")
        print("   Nöbet SESSİZCE GEÇMEZ: ölçemediğini 'temiz' saymak vakum başarısıdır.")
        print("   Çözüm: SK_SUNUCU_WORKTREE=<kardeş klasör> ya da CHW_SERVER=<sunucu kökü> ile koş.")
        return 1
    ssrc = sunucu / "src"

    # ── Y1: kanalsız içerik yok ─────────────────────────────────────────────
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
    en_tablo: dict[str, str] = {}
    if YEDEK_DOSYASI.is_file() and TABLOLAR["en"].is_file():
        yedek_metin = YEDEK_DOSYASI.read_text(encoding="utf-8")
        blok = re.search(r"enYedek[^=]*=\s*\[(.*?)\n\s*\]", yedek_metin, re.DOTALL)
        yedek = dict(re.findall(r'"([^"]+)"\s*:\s*"((?:\\.|[^"\\])*)"', blok.group(1))) if blok else {}
        en_tablo = strings_tablosu(TABLOLAR["en"])
        if not yedek:
            ihlaller.append("Y6 YEDEK OKUNAMADI: `SicilMetin.enYedek` sözlüğü ayrıştırılamadı.")
        elif yedek != en_tablo:
            fark = sorted(set(yedek) ^ set(en_tablo)) or \
                sorted(k for k in yedek if en_tablo.get(k) != yedek[k])
            ihlaller.append(f"Y6 AYNA ÇATLADI: `enYedek` ↔ en/Sicil.strings ayrıştı → {fark}")

    # ── Y7: BİR KANALIN TEK ADI — raf, `KokenKanali`nin aynasıdır ───────────
    ikiz = yorumsuz(IKIZ_DOSYASI.read_text(encoding="utf-8"))
    kanal_enum = enum_govdesi(ikiz, "KokenKanali") or ""
    hat_enum = enum_govdesi(model, "SicilHatti") or ""
    iz_enum = enum_govdesi(model, "KazanimIzi") or ""
    kk_ham = dict(re.findall(r"case\s+(\w+)\s*=\s*\"(EARNED_\w+)\"", kanal_enum))
    # Blok 139: `KokenKanali.ad` artık `SicilMetin.t(adKey)` — sahne adı rafın
    # ANAHTARINDAN okunur; EN adı tablodan çözülür, anahtar `SicilHatti.adKey`le aynı.
    kk_adkey = case_harita(govde(kanal_enum, "adKey") or "")
    kk_ad_okur = "SicilMetin.t(adKey)" in (govde(kanal_enum, "ad") or "")
    kk_ad = {h: en_tablo.get(k) for h, k in kk_adkey.items()} if kk_ad_okur else {}
    kk_yazar = case_harita(govde(kanal_enum, "sunucuYazari") or "")
    sh_iz = case_harita(govde(hat_enum, "iz") or "")
    sh_yazar = case_harita(govde(hat_enum, "kanalKaynagi") or "")
    sh_adkey = case_harita(govde(hat_enum, "adKey") or "")
    iz_ham = dict(re.findall(r"case\s+(\w+)\s*=\s*\"(\w+)\"", iz_enum))
    if not (kk_ham and kk_ad and kk_yazar and sh_iz and sh_yazar and sh_adkey and iz_ham):
        ihlaller.append(
            "Y7 SÖZLÜK OKUNAMADI: `KokenKanali` (ad/sunucuYazari) ya da `SicilHatti` "
            f"(iz/kanalKaynagi/adKey) ayrıştırılamadı — kk={len(kk_ham)}/{len(kk_ad)}/{len(kk_yazar)} "
            f"sh={len(sh_iz)}/{len(sh_yazar)}/{len(sh_adkey)} — 0 'temiz' değil KÖRDÜR."
        )
    else:
        if set(sh_iz) != set(kk_ham):
            ihlaller.append(
                f"Y7 CASE ADLARI AYRIŞTI: SicilHatti={sorted(sh_iz)} KokenKanali={sorted(kk_ham)} "
                "— iki enum, TEK sözlük; hat adı sahnedeki addan kopamaz."
            )
        for hat, iz_case in sh_iz.items():
            if hat not in kk_ham:
                continue
            if iz_ham.get(iz_case) != kk_ham[hat]:
                ihlaller.append(f"Y7 İZ AYRIŞTI: `.{hat}` rafta {iz_ham.get(iz_case)} sahnede {kk_ham[hat]}.")
            if sh_yazar.get(hat) != kk_yazar.get(hat):
                ihlaller.append(
                    f"Y7 YAZAR AYRIŞTI: `.{hat}` rafta {sh_yazar.get(hat)} sahnede {kk_yazar.get(hat)} "
                    "— aynı kanal iki ayrı sunucu dosyası beyan edemez."
                )
            if kk_adkey.get(hat) != sh_adkey.get(hat):
                ihlaller.append(
                    f"Y7 HAT ANAHTARI AYRIŞTI: `.{hat}` rafta `{sh_adkey.get(hat)}` sahnede `{kk_adkey.get(hat)}` "
                    "— aynı parça iki dilde de tek adla gezer, iki anahtarla değil."
                )
            en_ad = en_tablo.get(sh_adkey.get(hat, ""), None)
            if en_ad != kk_ad.get(hat):
                ihlaller.append(
                    f"Y7 HAT ADI AYRIŞTI: `.{hat}` rafta “{en_ad}” sahnede “{kk_ad.get(hat)}” "
                    "— aynı parça iki adla gezemez (`sicil.line.*` ↔ `KokenKanali.ad`)."
                )
        if HAT_IZ != {h: iz_ham.get(c, "") for h, c in sh_iz.items()}:
            ihlaller.append(f"Y7 NÖBET TABANI ESKİDİ: HAT_IZ={HAT_IZ} ↔ model={ {h: iz_ham.get(c) for h, c in sh_iz.items()} }.")

    # ── Y8: kapı adı çözülür — Sicil dışındaki dosyalar `SicilMetin.t` kullanır
    aday_kumesi = set(adaylar)
    for p in sorted(SRC.rglob("*.swift")):
        if p in aday_kumesi:
            continue
        metin = yorumsuz(p.read_text(encoding="utf-8"))
        if '"sicil.' not in metin:
            continue
        # `adKey` anahtar sözlüğüdür; dosya onu `SicilMetin.t(adKey)` ile okuyorsa
        # gövdesindeki anahtarlar kapıdan geçer (Blok 139, `KokenKanali`).
        if "SicilMetin.t(adKey)" in metin:
            ak = govde(metin, "adKey")
            if ak:
                metin = metin.replace(ak, "")
        for m in YANLIS_COZUM.finditer(metin):
            ihlaller.append(
                f"Y8 KAPI ADI ÇÖZÜLMEDİ: {p.name} → {m.group(0)} `SicilMetin.t(` dışında bir yolla "
                "çözülüyor — Localizable'da anahtar yok, ekrana ham anahtar düşer."
            )
    giris = yorumsuz(GIRIS_DOSYASI.read_text(encoding="utf-8"))
    if 'SicilMetin.t("sicil.row")' not in giris:   # X60-C4: satır kendi satır anahtarı (Onay 260)
        ihlaller.append("Y8 GİRİŞ KAPISI YOK: Profile.swift rafın satırını `SicilMetin.t(\"sicil.row\")` ile adlandırmıyor.")

    # ── Y9: kapı haritadan yürür — perde rota bilmez, kapalı kapıya düğme yok
    kapi_govdesi = govde(ekran, "kayitKapisi")
    if kapi_govdesi is None:
        ihlaller.append("Y9 KAPI FONKSİYONU YOK: `kayitKapisi` bulunamadı — kayıt perdesinin kapısı haritasız.")
    else:
        if not re.search(r"guard\s+kapi\.acikMi\s+else\s*\{\s*return\s+nil\s*\}", kapi_govdesi):
            ihlaller.append("Y9 KAPALI KAPI AÇILDI: `kayitKapisi` `guard kapi.acikMi else { return nil }` taşımıyor — `.yok` kapıya düğme doğar.")
        if re.search(r"router\.push", kapi_govdesi):
            ihlaller.append("Y9 KENDİ ROTASI: `kayitKapisi` kendi `router.push`unu yazıyor — harita `KokenKapisi.yurut`tadır.")
    if re.search(r"\brouter\b|\.push[A-Z]\w*\(", perde):
        ihlaller.append("Y9 PERDE ROTA BİLİYOR: SicilDetaySheet `router`/`push` taşıyor — perde yalnız verilen kapıyı yürütür.")
    blok = govde(perde, "kapiBlogu")
    if blok is None:
        ihlaller.append("Y9 KAPI BLOĞU YOK: SicilDetaySheet `kapiBlogu` taşımıyor.")
    else:
        if "if let kapiyaGit" not in blok:
            ihlaller.append("Y9 KAPI KOŞULSUZ: `kapiBlogu` `if let kapiyaGit` altında değil — kapalı kapıya düğme çizilir.")
        # `Button {` bildirimi sayılır — `ScaleButtonStyle` / `.isButton` sözcük
        # eşleşmesidir, düğme değildir ([[feedback_ham_sayi_yaniltir]]).
        dugme_sayisi = len(re.findall(r"\bButton\s*\{", blok))
        if dugme_sayisi != 1:
            ihlaller.append(f"Y9 DÜĞME SAYISI: `kapiBlogu` {dugme_sayisi} `Button {{` taşıyor, tam 1 olmalı.")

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
    print("   Y5 hareket       : RDLMotion dışı hareket yok · repeatForever yok · asyncAfter yok")
    print("   Y6 yedek aynası  : `SicilMetin.enYedek` ↔ en/Sicil.strings birebir")
    print(f"   Y7 tek sözlük    : {len(sh_iz)} hat `KokenKanali` ile birebir (case · iz · yazar · ad)")
    print("   Y8 kapı adı      : `\"sicil.` yalnız `SicilMetin.t` ile çözülüyor · Profile satırı adlı")
    print("   Y9 kapı haritası : `kayitKapisi` → `KokenKapisi`; perde rota bilmez; kapalı kapıya düğme yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
