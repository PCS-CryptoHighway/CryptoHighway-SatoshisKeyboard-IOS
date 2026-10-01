#!/usr/bin/env python3
"""
HUKUKİ UNVAN PARİTESİ NÖBETİ — uygulama-içi sözleşme, SERVİS EDİLENLE aynı
tarafı adlandırmalı (2026-08-22, kalem PK-compliance-14)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Şirket unvanı depoda İKİ yazımla dolaşıyor ve bu bir kaza DEĞİL, sunucuda
ADLANDIRILMIŞ bir tasarım:
    legal.route.ts · COMPANY_LEGAL_NAME   = 'PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ'
    legal.route.ts · COMPANY_DISPLAY_NAME = 'PCS Yazılım Organizasyon Limited Şirketi'
Tescilli-ad / okunur-ad ayrımı standarttır. Kusur "iki yazım var" DEĞİLDİR —
kusur, aynı cümlenin İKİ KOPYASININ farklı yazımı seçmesidir.

ÖLÇÜLDÜ (2026-08-22): `TermsOfUseSheet.swift` §1 (EN **ve** TR) okunur biçimi
kullanıyordu; canlı /terms ve /terms?lang=tr ise tescilli unvanı basıyordu
(büyük-harfli unvan 3 kez, okunur biçim 0 kez). Yani paywall'dan açılan ve
oyuncunun KABUL ETTİĞİ Şartlar, Apple'ın ASC formundan gördüğü yayımlanmış
Şartlarla SÖZLEŞMENİN TARAFI üzerinde anlaşmıyordu. `PrivacyPolicySheet` ise
doğruydu (düz metin okunur, iletişim tescilli) — kusur TEK dosyadaydı.

🔴 REÇETE TERSİNE ÇEVRİLDİ: kalemin ilk hâli "hepsini büyük harfe çevir"
diyordu. Uygulansaydı Gizlilik sheet'i servis edilen /privacy'den AYRILIRDI —
kusur kapanmaz, YER DEĞİŞTİRİRDİ. Yön tek yönlüdür: uygulama-içi kopya servis
edilen metne uyar, tersi asla.

═══ 🔴 NEDEN AYRI NÖBET — KARDEŞ NÖBETLER BUNU GÖREMEZ ══════════════════════
İKİZ YARATMA yasağı gereği önce diskteki nöbetler tarandı: `tools/` altında
şirket unvanına bakan TEK bir dedektör yok (`grep 'PCS YAZILIM'` → kodda 0).
En yakın iki komşu FARKLI eksende ölçüyor:
  · `policy_notice_guard.py` → EKSEN: `POLICY_VERSION` akışı, yani metnin
    DEĞİŞTİĞİNİN bildirilmesi. Metnin NE DEDİĞİNE hiç bakmaz; iki kopya
    farklı taraf adı taşısa da o nöbet yeşil kalır.
  · `olu_yuzey_muhur_guard.py` → EKSEN: `struct X: View` yüzeylerinin doğum
    yeri. Hukuk metni bir yüzey değildir; kapsamına hiç girmez.
Bu nöbetin ekseni: AYNI cümlenin farklı kopyalarında şirket adının BİÇİMİ.
Yorum sökücü (`kodu_ayikla`) çoğaltılmadı, `muhur_envanter_guard`tan İTHAL
edildi — "yorum nedir" sorusunun bu depoda tek cevabı var.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. PARİTE (sert kapı): dört belgenin her biri için — Gizlilik EN/TR,
   Şartlar EN/TR — hem AÇILIŞ paragrafındaki hem İLETİŞİM bloğundaki unvan
   biçimi, SUNUCU kaynağı ile iOS sheet'inde AYNI olmalı.

   🔴 Kapı BİÇİMİ DAYATMAZ, PARİTEYİ dayatır. "Şartlar=tescilli,
   Gizlilik=okunur" bugünün DURUMUDUR; sunucu yarın kararını değiştirirse
   nöbet onu cezalandırmamalı, iOS'un PEŞİNDEN GELMEDİĞİNİ söylemelidir.
   Rol tablosu bu yüzden yalnız BASILIR, kapı yapılmaz.

2. KAÇAK BİÇİM: taranan yüzeylerde (iki sheet, iki Localizable.strings, iki
   ASC taslağı) unvanın tescilli/okunur DIŞINDA bir yazımı geçemez. Bu kural
   ASCII'ye düşürülmüş üçüncü bir biçimi gerçekten yakaladı
   (`privacy-policy.html` meta: "PCS Yazilim Organizasyon Limited Sirketi").

3. BEYAZ LİSTE ANAHTARA BAĞLANIR, DİZEYE DEĞİL — ve GEREKÇESİZ MUAFİYET
   YASAKTIR. `--strict` altında gerekçesi boş/yetersiz bir kalem kırmızıdır.

4. ASC taslakları (`AppStoreSubmission/*.html`) SERVİS EDİLMİYOR ve bu yüzden
   SİLİNMEDİ, MÜHÜRLENDİ ([[feedback_transform_dont_delete]] · Reader:
   "bişi kaldırma"). Nöbet mührün VARLIĞINI arar. Mühürlü taslağın metni
   dondurulmuş sayılır; parite kapısına ALINMAZ (donmuş kopyayı canlı metne
   uymaya zorlamak, mührün anlamını yok ederdi).

5. ÖLÇÜLEMEDİ ≠ TEMİZ: bir kaynak okunamazsa, bir belgede unvan HİÇ
   geçmiyorsa ya da `--canli` verilip ağ çekilemezse çıkış 1'dir.

═══ 🔴 CANLI KOL NEDEN VARSAYILAN DEĞİL ═════════════════════════════════════
`--canli` dört URL'yi çeker ve SERVİS EDİLENİ sunucu kaynağıyla karşılaştırır
(dağıtılmamış değişikliği yakalar). Varsayılan koşuda KAPALIDIR: `nobetler.sh`
62 nöbeti her turda koşar ve ağa bağlı tek bir nöbet, tüm süiti uçakta
kırmızıya çevirirdi. Kapalıyken bile parite kapısı İKİ BAĞIMSIZ KAYNAK
karşılaştırır — sunucu deposundaki TypeScript ile iOS deposundaki Swift.
`--canli` verildiğinde ağ hatası SESSİZ GEÇMEZ, kırmızıdır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ARAC_KOK = Path(__file__).resolve().parents[1]          # …/tools
IOS_KOK = ARAC_KOK.parent                               # …/CryptoHighwayIOS
sys.path.insert(0, str(ARAC_KOK / "numbers"))

from muhur_envanter_guard import kodu_ayikla  # noqa: E402  (İKİZ YARATMA: tek tanım)
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

# ── Kanonik iki biçim. Kaynağı `legal.route.ts`; burada yalnız KARŞILAŞTIRMA
#    için tutulur, karar için değil.
LEGAL = "PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ"
DISPLAY = "PCS Yazılım Organizasyon Limited Şirketi"
KISA = "PCS YAZILIM ORGANIZASYON"

# Unvanın HER yazımını yakalar (ASCII'ye düşmüş hâli dahil): "LİMİTED ŞİRKETİ"
# kuyruğu opsiyoneldir, yoksa kısaltılmış biçim yakalanır.
ANMA = re.compile(
    r"PCS\s+YAZ[Iİ]LIM\s+ORGAN[Iİ]ZASYON(?:\s+L[Iİ]M[Iİ]TED\s+[SŞ][Iİ]RKET[Iİ])?",
    re.IGNORECASE,
)
ILETISIM_ONCU = re.compile(r"(?:Company|Şirket\s+Ünvanı|Şirket\s+Unvanı)\s*:\s*$")

# ── BEYAZ LİSTE — anahtar ADINA bağlıdır, dize içeriğine değil.
#    `--strict`: gerekçesi boş/yetersiz kalem KIRMIZIDIR (madde 3).
BEYAZ_LISTE: dict[str, str] = {
    "auth.footer.builtBy": (
        "MARKA İMZASI, HUKUKİ TARAF BEYANI DEĞİL. Giriş ekranının altındaki tek "
        "satır: EN 'BUILT BY PCS YAZILIM ORGANIZASYON', TR 'PCS YAZILIM "
        "ORGANIZASYON YAPIMIDIR'. Hiçbir yükümlülük doğurmaz, hiçbir sözleşmenin "
        "tarafını göstermez ve bir hukuk belgesinin içinde yer almaz — yükümlülük "
        "doğuran her cümle (Şartlar §1, Gizlilik §1, iletişim blokları) tam unvanı "
        "taşır ve bu nöbetin PARİTE kapısı altındadır. 'LİMİTED ŞİRKETİ' kuyruğu "
        "burada bilerek düşürüldü: satır bir imzadır ve tam unvan onu bir feragate "
        "benzetirdi. Muafiyet TEK anahtara verilmiştir; metni değişse de kapsam "
        "büyümez, çünkü beyaz liste anahtar adına bağlıdır."
    ),
}
GEREKCE_ASGARI = 60  # karakter — "ok" ya da "gerekli" bir gerekçe değildir

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
LEGAL_REL = Path("src/features/app/legal.route.ts")

SHEETLER = IOS_KOK / "CryptoHighway" / "NewComponents" / "Sheets"
TERMS_SWIFT = SHEETLER / "TermsOfUseSheet.swift"
PRIVACY_SWIFT = SHEETLER / "PrivacyPolicySheet.swift"
STRINGS = [
    IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings",
    IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings",
]
TASLAKLAR = [
    IOS_KOK / "AppStoreSubmission" / "privacy-policy.html",
    IOS_KOK / "AppStoreSubmission" / "terms-of-use.html",
]

CANLI_URL = {
    "PRIVACY_EN": "https://api.cryptohighway.app/privacy",
    "PRIVACY_TR": "https://api.cryptohighway.app/privacy?lang=tr",
    "TERMS_EN": "https://api.cryptohighway.app/terms",
    "TERMS_TR": "https://api.cryptohighway.app/terms?lang=tr",
}

# Sunucu bloğu ↔ iOS sheet bloğu eşlemesi.
ESLEME = {
    "PRIVACY_EN": ("privacy", "en"),
    "PRIVACY_TR": ("privacy", "tr"),
    "TERMS_EN": ("terms", "en"),
    "TERMS_TR": ("terms", "tr"),
}


# ═══ SINIFLANDIRMA ═══════════════════════════════════════════════════════════

def bicim(ham: str) -> str:
    """Yakalanan yazımı sınıflandırır. Karşılaştırma boşluğa duyarsızdır."""
    n = re.sub(r"\s+", " ", ham).strip()
    if n == LEGAL:
        return "LEGAL"
    if n == DISPLAY:
        return "DISPLAY"
    if n.upper() == KISA:
        return "KISA"
    return "KAÇAK"


def html_kodu_ayikla(src: str) -> str:
    """HTML yorumlarını söker. `kodu_ayikla` `<!-- -->` bilmez; bu onun ikizi
    değil, EKSİK ALFABESİDİR — aynı ilkenin HTML harfi."""
    return re.sub(r"<!--[\s\S]*?-->", "", src)


def konumlar(metin: str) -> tuple[str | None, str | None, int]:
    """(açılış biçimi, iletişim biçimi, toplam anma) — bulunamazsa None."""
    ms = list(ANMA.finditer(metin))
    if not ms:
        return None, None, 0
    acilis = bicim(ms[0].group(0))
    iletisim = None
    for m in ms:
        onc = metin[max(0, m.start() - 80):m.start()]
        # Servis edilen HTML'de araya etiket girer: "…<br><br>Company: "
        onc = re.sub(r"<[^>]*>", "", onc)
        if ILETISIM_ONCU.search(onc):
            iletisim = bicim(m.group(0))
            break
    return acilis, iletisim, len(ms)


# ═══ KAYNAK AYRIŞTIRICILAR ═══════════════════════════════════════════════════

def sunucu_bloklari(ts: str) -> dict[str, str]:
    """`export const X: Section[] = [ … ];` bloklarını, sabitler YERİNE KONMUŞ
    hâlde döndürür. Yer değiştirme, TypeScript metnini servis edilen HTML ve
    Swift ile TEK bir çıkarıcıyla karşılaştırılabilir kılar."""
    ts = ts.replace("${COMPANY_LEGAL_NAME}", LEGAL).replace("${COMPANY_DISPLAY_NAME}", DISPLAY)
    out: dict[str, str] = {}
    for ad in ESLEME:
        m = re.search(rf"export const {ad}:\s*Section\[\]\s*=\s*\[", ts)
        if not m:
            continue
        son = ts.find("\n];", m.end())
        out[ad] = ts[m.end():son if son > 0 else len(ts)]
    return out


def swift_bloklari(kod: str) -> dict[str, str]:
    """`private var enSections: […] {` / `trSections` gövdeleri."""
    out: dict[str, str] = {}
    isaretler = list(re.finditer(r"private var (en|tr)Sections:\s*\[\w+\]\s*\{", kod))
    for i, m in enumerate(isaretler):
        son = isaretler[i + 1].start() if i + 1 < len(isaretler) else len(kod)
        out[m.group(1)] = kod[m.end():son]
    return out


def canli_cek(url: str) -> tuple[str | None, str]:
    import urllib.error
    import urllib.request
    try:
        istek = urllib.request.Request(url, headers={"User-Agent": "chw-unvan-nobeti/1"})
        with urllib.request.urlopen(istek, timeout=20) as y:
            if y.status != 200:
                return None, f"HTTP {y.status}"
            return y.read().decode("utf-8", "replace"), ""
    except Exception as e:  # ağ, TLS, zaman aşımı — hepsi "ölçemedim"dir
        return None, f"{type(e).__name__}: {e}"


# ═══ KARŞILAŞTIRICI — self-test bunu çağırır, kapı da bunu çağırır ══════════

def karsilastir(sunucu: dict[str, tuple], ios: dict[str, tuple], etiket: str) -> list[str]:
    """İki kaynağın (açılış, iletişim) biçimlerini karşılaştırır.
    🔴 Bu fonksiyon deponun DURUMUNU bilmez; yalnız iki sözlük alır. Vakum
    self-test'i onu SENTETİK sözlüklerle çağırır — böylece kapı 'bugün böyle'
    diye değil, 'dedektör çalışıyor' diye kanıtlanır."""
    ihlaller: list[str] = []
    for ad in sorted(sunucu):
        if ad not in ios:
            ihlaller.append(f"{ad}: iOS tarafı ÖLÇÜLEMEDİ — 'bakamadım' temiz değildir.")
            continue
        for i, konum in enumerate(("AÇILIŞ", "İLETİŞİM")):
            s, k = sunucu[ad][i], ios[ad][i]
            if s is None or k is None:
                ihlaller.append(
                    f"{ad} · {konum}: unvan HİÇ bulunamadı "
                    f"({etiket}={s or 'YOK'} · iOS={k or 'YOK'}) — belge sessizce boşalmış olabilir."
                )
                continue
            if s != k:
                ihlaller.append(
                    f"🔴 {ad} · {konum}: {etiket}='{s}' ama iOS='{k}' — aynı cümle, "
                    f"iki taraf adı. Yön tek: iOS servis edilene uyar."
                )
    return ihlaller


# ═══ 🔴 VAKUM SELF-TEST — DEDEKTÖRÜN ÇALIŞTIĞINI KANITLAR ═══════════════════

def dedektor_calisiyor_mu() -> list[str]:
    """Hepsi SENTETİK girdi. Hiçbiri depodaki dosyalara bakmaz; bu yüzden
    kusur düzeltildiğinde de, yeniden açıldığında da AYNI kalır — 'bugünün
    durumuna çapalanmış' bir vakum kontrolü, düzeltmeyi cezalandırırdı."""
    k: list[str] = []

    # 1. Sınıflandırıcı dört biçimi de ayırt ediyor mu?
    beklenen = {
        LEGAL: "LEGAL",
        DISPLAY: "DISPLAY",
        "BUILT BY PCS YAZILIM ORGANIZASYON": "KISA",
        "PCS Yazilim Organizasyon Limited Sirketi": "KAÇAK",  # ASCII'ye düşmüş
    }
    for ham, bek in beklenen.items():
        m = ANMA.search(ham)
        got = bicim(m.group(0)) if m else "YAKALANMADI"
        if got != bek:
            k.append(f"sınıflandırıcı kör: '{ham}' → {got}, beklenen {bek}")

    # 2. AYRIŞMA görülüyor mu? (yeşile takılı dedektör en tehlikelisidir)
    kirik = karsilastir(
        {"X": ("LEGAL", "LEGAL")}, {"X": ("DISPLAY", "LEGAL")}, "SENTETİK"
    )
    if not kirik:
        k.append("ayrışan sentetik çift İHLAL ÜRETMEDİ — karşılaştırıcı kör.")

    # 3. UYUŞMA yanlışlıkla ihlal saymıyor mu? (kırmızıya takılı dedektör de yalandır)
    if karsilastir({"X": ("LEGAL", "LEGAL")}, {"X": ("LEGAL", "LEGAL")}, "SENTETİK"):
        k.append("uyuşan sentetik çift ihlal ürettі — karşılaştırıcı kırmızıya takılı.")

    # 4. Konum çıkarıcı: açılış ≠ iletişim ayrımı gerçekten yapılıyor mu?
    sentetik = (
        f'content: "These Terms … operated by {DISPLAY} (\\"Company\\")."\n'
        f'content: """\n   Company: {LEGAL}\n   Email: x@y\n   """\n'
    )
    a, i, n = konumlar(sentetik)
    if (a, i) != ("DISPLAY", "LEGAL") or n != 2:
        k.append(f"konum çıkarıcı kör: açılış={a} iletişim={i} anma={n}, beklenen DISPLAY/LEGAL/2")

    # 5. BİR YORUM KODU TAKLİT EDEBİLİR — sökücü hem kör hem aşırı olmamalı.
    if ANMA.search(kodu_ayikla(f'// yasak biçim: {KISA} burada YALNIZ yorumda')):
        k.append("yorum sökücü kör: `//` içindeki unvan koda karışıyor.")
    if not ANMA.search(kodu_ayikla(f'let x = "{LEGAL}"')):
        k.append("yorum sökücü aşırı: koddaki unvanı da siliyor.")
    if ANMA.search(html_kodu_ayikla(f"<!-- {KISA} yalnız yorumda -->")):
        k.append("HTML yorum sökücü kör.")
    if not ANMA.search(html_kodu_ayikla(f"<p>{LEGAL}</p>")):
        k.append("HTML yorum sökücü aşırı: gövdeyi de siliyor.")

    # 6. BOŞLUK = ÖLÇÜLEMEDİ, temiz değil.
    if konumlar("burada hiç unvan yok")[0] is not None:
        k.append("boş girdi 'bulundu' sayılıyor — vakum koruması yok.")

    return k


# ═══ KAPI ════════════════════════════════════════════════════════════════════

def main() -> int:
    ap = argparse.ArgumentParser(description="Hukuki unvan paritesi nöbeti")
    ap.add_argument("--strict", action="store_true",
                    help="beyaz liste gerekçelerini ve ASC taslak mühürlerini de dayat")
    ap.add_argument("--canli", action="store_true",
                    help="servis edilen /privacy + /terms belgelerini de çek ve karşılaştır")
    args = ap.parse_args()

    # ── 0. Dedektör kanıtı ÖNCE. Kör bir dedektörün 'temiz' demesi yalandır.
    kor = dedektor_calisiyor_mu()
    if kor:
        print("🔴 DEDEKTÖR KÖR — nöbet kendi çalıştığını kanıtlayamadı:")
        for s in kor:
            print(f"   ✕ {s}")
        return 1

    ihlaller: list[str] = []

    # ── 1. SUNUCU (referans, salt okunur)
    sunucu_kok = next((a for a in SUNUCU_ADAYLARI if (a / LEGAL_REL).exists()), None)
    if sunucu_kok is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — parite denetlenemez.")
        return 1
    ts = kodu_ayikla((sunucu_kok / LEGAL_REL).read_text(encoding="utf-8"))
    bloklar = sunucu_bloklari(ts)
    eksik = [a for a in ESLEME if a not in bloklar]
    if eksik:
        print(f"🔴 VAKUM: sunucu belge bloğu bulunamadı: {', '.join(eksik)}")
        print("   `legal.route.ts` yeniden yapılandırılmışsa nöbet güncellenmelidir;")
        print("   sessizce 'karşılaştıracak bir şey yok' demek YALAN olurdu.")
        return 1
    sunucu = {a: konumlar(b)[:2] for a, b in bloklar.items()}

    # ── 2. iOS sheet'ler
    for y in (TERMS_SWIFT, PRIVACY_SWIFT):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok.")
            return 1
    sheet_bloklari = {
        "terms": swift_bloklari(kodu_ayikla(TERMS_SWIFT.read_text(encoding="utf-8"))),
        "privacy": swift_bloklari(kodu_ayikla(PRIVACY_SWIFT.read_text(encoding="utf-8"))),
    }
    ios: dict[str, tuple] = {}
    for ad, (sheet, dil) in ESLEME.items():
        blok = sheet_bloklari[sheet].get(dil)
        if blok is None:
            print(f"🔴 VAKUM: {sheet} sheet'inde `{dil}Sections` bulunamadı.")
            return 1
        ios[ad] = konumlar(blok)[:2]

    ihlaller += karsilastir(sunucu, ios, "SUNUCU")

    # ── 3. CANLI kol (opsiyonel; verilirse ağ hatası SESSİZ GEÇMEZ)
    canli: dict[str, tuple] = {}
    if args.canli:
        for ad, url in CANLI_URL.items():
            govde, hata = canli_cek(url)
            if govde is None:
                print(f"🔴 ÖLÇÜLEMEDİ: {url} çekilemedi ({hata}).")
                print("   `--canli` verildi; 'bakamadım' ile 'temiz' aynı değildir.")
                return 1
            canli[ad] = konumlar(govde)[:2]
        ihlaller += karsilastir(canli, ios, "CANLI")
        for ad in sorted(canli):
            if canli[ad] != sunucu[ad]:
                ihlaller.append(
                    f"🔴 {ad}: SERVİS EDİLEN ({canli[ad]}) ile sunucu KAYNAĞI "
                    f"({sunucu[ad]}) ayrışıyor — dağıtılmamış değişiklik olabilir."
                )

    # ── 4. KAÇAK BİÇİM taraması (tescilli/okunur dışında bir yazım)
    taranan: list[tuple[str, str]] = []
    for y in (TERMS_SWIFT, PRIVACY_SWIFT):
        taranan.append((str(y), kodu_ayikla(y.read_text(encoding="utf-8"))))
    for y in STRINGS:
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y} yok.")
            return 1
        taranan.append((str(y), kodu_ayikla(y.read_text(encoding="utf-8"))))
    for y in TASLAKLAR:
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y} yok — mühürlü taslak sessizce kaybolmuş.")
            return 1
        taranan.append((str(y), html_kodu_ayikla(y.read_text(encoding="utf-8"))))

    kullanilan_muafiyet: set[str] = set()
    for yol, metin in taranan:
        for m in ANMA.finditer(metin):
            b = bicim(m.group(0))
            if b in ("LEGAL", "DISPLAY"):
                continue
            satir_bas = metin.rfind("\n", 0, m.start()) + 1
            satir = metin[satir_bas:metin.find("\n", m.start())]
            anahtar_m = re.match(r'\s*"([^"]+)"\s*=', satir)
            anahtar = anahtar_m.group(1) if anahtar_m else None
            if anahtar and anahtar in BEYAZ_LISTE:
                kullanilan_muafiyet.add(anahtar)
                continue
            ihlaller.append(
                f"🔴 KAÇAK BİÇİM ({b}) — {Path(yol).name}: '{m.group(0)}'"
                + (f" · anahtar `{anahtar}` beyaz listede DEĞİL" if anahtar
                   else " · anahtarsız yüzey, muafiyet verilemez")
            )

    # ── 5. Beyaz liste hijyeni (madde 3) — GEREKÇESİZ MUAFİYET YASAK
    for anahtar, gerekce in BEYAZ_LISTE.items():
        if len(gerekce.strip()) < GEREKCE_ASGARI:
            mesaj = (f"beyaz liste kalemi `{anahtar}` GEREKÇESİZ "
                     f"({len(gerekce.strip())} karakter, asgari {GEREKCE_ASGARI}) — "
                     f"muafiyet yazılı gerekçe olmadan verilemez.")
            if args.strict:
                ihlaller.append("🔴 " + mesaj)
            else:
                print(f"   ⚠ {mesaj}")

    # ── 6. ASC taslakları MÜHÜRLÜ mü (madde 4)
    for y in TASLAKLAR:
        ham = y.read_text(encoding="utf-8")
        muhur = [b for b in re.findall(r"<!--[\s\S]*?-->", ham) if "MÜHÜR" in b]
        if not muhur:
            ihlaller.append(
                f"🔴 {y.name} MÜHÜRSÜZ — servis edilmeyen bir hukuk taslağı, kaydı "
                f"olmadan 'unutulmuş ikiz' ile aynı şekle sahiptir."
            )
            continue
        blok = "\n".join(muhur)
        if not re.search(r"\d{4}-\d{2}-\d{2}", blok):
            ihlaller.append(f"{y.name} mührü TARİHSİZ.")
        if "legal.route.ts" not in blok:
            ihlaller.append(f"{y.name} mührü kanonik kaynağı (`legal.route.ts`) göstermiyor.")

    # ── HÜKÜM
    if ihlaller:
        print(f"🔴 HUKUKİ UNVAN PARİTESİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ HUKUKİ UNVAN PARİTESİ TEMİZ")
    for ad in sorted(sunucu):
        c = f" · canlı={canli[ad][0]}" if ad in canli else ""
        print(f"   · {ad:<10} açılış={sunucu[ad][0]:<7} iletişim={sunucu[ad][1]:<7} = iOS{c}")
    print(f"   · kaçak biçim yok ({len(taranan)} yüzey tarandı) · ASC taslakları mühürlü")
    if kullanilan_muafiyet:
        print(f"   · gerekçeli muafiyet: {', '.join(sorted(kullanilan_muafiyet))}")
    if not args.canli:
        print("   ⓘ canlı kol kapalı (ağa bağlı süit kırılganlığı) — `--canli` ile koşulur")
    return 0


if __name__ == "__main__":
    sys.exit(main())
