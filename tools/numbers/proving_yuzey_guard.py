#!/usr/bin/env python3
"""SINANMA DEFTERİ YÜZEYİ — NÖBET (2026-09-12).

Sunucu yarısı bugün indi (`UserReforgeAttempt` + `GET /refinement/proving`).
Bu nöbet EKRANIN o zemine SADIK kaldığını çiviler.

  Y1 EKRAN ULAŞILABİLİR   görünüm + rota vakası + itme + eşleme + ÇAĞIRAN
  Y2 SAYI BURADA HESAPLANMAZ  eşik/bant/formül ekranda YOK — sunucudan gelir
  Y3 NULL BİR HÂLDİR      `?? 0` ile sıfıra düşürme YOK ("%0 gösterildi" yalanı)
  Y4 ALTIN KAZANIMA BAĞLI brandGold yalnız `kanitDili` dalında
  Y5 SATILMAZ             fiyat/paket/satın alma sözlüğü ekranda YOK
  Y6 HAREKET KAPISI       RDLMotion token'ı · çıplak süre YOK · repeatForever YOK
  Y7 SESSİZ DÜŞÜŞ YOK     okuma düşerse "defter boş" DENMEZ; hata bloğu var
  Y8 DİZE PARİTESİ        en ↔ tr anahtar kümeleri AYNI · yedek tablo en ile aynı
  Y9 VAKUM                taranan kümeler BOŞ değil (boşa bakan yasa kördür)

⚠ KAPSAM SINIRI: Y1'in "çağıran" yarısı bir METİN ÇİVİSİDİR — ekranın
  GERÇEKTEN açıldığını sınamaz, yalnız girişin kaynaktan SESSİZCE
  KAYBOLMASINI yakalar ([[feedback_varlik_sorgusu_kordur]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools"))
# 🔴 KENDİ DESENİMİ YAZMIYORUM. `.strings` ayrıştırması TEK YERDE
#    (`tools/ortak/kaynak.py`): çıpasız bir desen YORUMLANMIŞ kayıtları CANLI
#    sayar ve bu depoda gerçekten 8'er ölü anahtar var. Aynı kusur bu oturumda
#    zaten üç kez doğdu ([[feedback_hatirlamak_mekanizma_degil]]).
from ortak.kaynak import strings_kayitlari  # noqa: E402
GORUNUM = KOK / "CryptoHighway/Components/Proving/ProvingLedgerView.swift"
METIN = KOK / "CryptoHighway/Components/Proving/ProvingMetin.swift"
SERVIS = KOK / "CryptoHighway/Service/BackendService/ProvingService.swift"
VM = KOK / "CryptoHighway/ViewModel/ProvingViewModel.swift"
ROUTER = KOK / "CryptoHighway/Routing/MainFlowRouter.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Proving.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Proving.strings"

# 🔴 TEKLİF ŞEKLİ — KÖK DEĞİL. `price`/`fiyat` köklerini aramak yanlış alarm
#    verir: bir likidasyon defterinde KAPANIŞ FİYATI bir satış değil bir
#    PİYASA GERÇEĞİDİR (2026-09-12: nöbet `closePrice` ve `fiyat(_:)`
#    yüzünden kendi ekranını yaktı). Aranan şey bir TEKLİFTİR.
SATIS_SOZLUGU = [
    "buy now", "purchase for", "unlock for", "paywall",
    "satın al", "abonelik", "hemen al", "kilidi aç",
    "$", "€", "₺",
]


def yorumsuz(m: str) -> str:
    m = re.sub(r"/\*[\s\S]*?\*/", "", m)
    return re.sub(r"^\s*//.*$", "", m, flags=re.M)


def anahtarlar(p: Path) -> set:
    """CANLI anahtarlar — yorumlanmış satırlar SAYILMAZ."""
    return set(strings_kayitlari(p.read_text(encoding="utf-8")).keys())


def main() -> int:
    ihlal: list[str] = []

    for p in (GORUNUM, METIN, SERVIS, VM, EN, TR):
        if not p.exists():
            print(f"🔴 Y1 DOSYA YOK: {p.relative_to(KOK)}")
            return 1

    gorunum = yorumsuz(GORUNUM.read_text(encoding="utf-8"))
    router = yorumsuz(ROUTER.read_text(encoding="utf-8"))

    # ── Y1 ──────────────────────────────────────────────────────────────────
    for parca, ad in [("case provingLedger", "rota vakası"),
                      ("func pushProvingLedger()", "itme"),
                      ("case .provingLedger: ProvingLedgerView()", "görünüm eşlemesi")]:
        if parca not in router:
            ihlal.append(f"Y1 · {ad} YOK ({parca})")
    # 🔴 DEBUG ROTASI OYUNCU YOLU DEĞİLDİR. `-uiProbe` tablosundaki
    #    `case "proving": router.pushProvingLedger()` satırı bir NÖBET
    #    kısayoludur; onu "ulaşılabilir" saymak, oyuncu girişi sökülse bile
    #    yasayı YEŞİL tutardı (2026-09-12: mutasyon M1 tam bu yüzden kaçtı —
    #    probe rotasını eklediğim an yasa körleşti).
    cagiranlar = []
    for sw in KOK.joinpath("CryptoHighway").rglob("*.swift"):
        if sw.name == "MainFlowRouter.swift":
            continue
        for satir in yorumsuz(sw.read_text(encoding="utf-8", errors="replace")).splitlines():
            if "pushProvingLedger()" not in satir:
                continue
            if re.match(r'\s*case\s+"', satir):
                continue  # probe/rota tablosu — oyuncu yolu DEĞİL
            cagiranlar.append(sw.name)
            break
    if not cagiranlar:
        ihlal.append("Y1 · EKRAN OYUNCUYA ULAŞILAMAZ — `pushProvingLedger()` "
                     "yalnız debug rotasından çağrılıyor (ya da hiç)")

    # ── Y2 — eşik/formül ekranda OLAMAZ ─────────────────────────────────────
    for kalip, ad in [(r"\bsqrt\b", "bant formülü"), (r"1\.96", "z katsayısı"),
                      (r"\benAzDeneme\s*[=<>]", "eşik karşılaştırması"),
                      (r"\b(19|33|73|289)\b", "merdiven eşiği sabiti")]:
        if re.search(kalip, gorunum):
            ihlal.append(f"Y2 · ekranda {ad} var — sayı SUNUCUDAN gelir, burada hesaplanmaz")

    # ── Y3 — null sıfıra düşürülemez ────────────────────────────────────────
    for alan in ("gosterilen", "senin", "bantPuan"):
        if re.search(rf"{alan}\s*\?\?\s*0", gorunum):
            ihlal.append(f"Y3 · `{alan} ?? 0` — boş defter '%0 gösterildi' diye okunur")

    # ── Y4 — altın yalnız kanıt dalında ─────────────────────────────────────
    altin = len(re.findall(r"brandGold", gorunum))
    if altin == 0:
        ihlal.append("Y4 · VAKUM: ekranda hiç `brandGold` yok — kanıt kademesi işaretsiz")
    elif not re.search(r"kanitDili\s*\?\s*Color\.brandGold", gorunum):
        ihlal.append("Y4 · `brandGold` `kanitDili` dalına bağlı DEĞİL")

    # ── Y5 — satılmaz ───────────────────────────────────────────────────────
    # ⚠ KAPSAM: OYUNCUNUN OKUDUĞU METİN. Kod adları (`closePrice` · `fiyat`)
    #   taranmaz — onlar oyuncuya görünmez ve tarandıklarında yasa hem yanlış
    #   alarm verir hem de asıl kusuru kaçırır: `.strings` içine giren gerçek
    #   bir teklif cümlesi Swift kaynağında HİÇ geçmez.
    oyuncu_metni = " ".join(
        strings_kayitlari(EN.read_text(encoding="utf-8")).values()
    ) + " " + " ".join(
        strings_kayitlari(TR.read_text(encoding="utf-8")).values()
    )
    # ⚠ BİÇİM BELİRTEÇLERİ ÖNCE SÖKÜLÜR: `%1$@` içindeki `$` bir para birimi
    #   DEĞİL bir yer tutucudur. İlk yazımda nöbet tam bu yüzden yandı — ham
    #   dize taraması sözdizimini içerik sandı.
    dusuk = re.sub(r"%\d*\$?[@a-zA-Z%]", " ", oyuncu_metni).lower()
    for k in SATIS_SOZLUGU:
        if k in ("$", "€", "₺"):
            # Para İŞARETİ ancak bir SAYIYA bitişikse bir FİYATTIR.
            if re.search(rf"\{k}\s?\d", dusuk):
                ihlal.append(f"Y5 · fiyat etiketi OYUNCU METNİNDE: '{k}<sayı>'")
            continue
        if k in dusuk:
            ihlal.append(f"Y5 · satış/teklif sözlüğü OYUNCU METNİNDE: '{k}'")

    # ── Y6 — hareket kapısı ─────────────────────────────────────────────────
    if "RDLMotion.honest(" not in gorunum:
        ihlal.append("Y6 · Reduce Motion kapısı (`RDLMotion.honest`) YOK")
    if re.search(r"withAnimation\(\s*\.(easeInOut|easeOut|spring)\s*\(", gorunum):
        ihlal.append("Y6 · çıplak süreli animasyon — RDLMotion token'ı kullanılmalı")
    if "repeatForever" in gorunum:
        ihlal.append("Y6 · `repeatForever` — süreklilik yasağı")

    # ── Y7 — sessiz düşüş yok ───────────────────────────────────────────────
    if "hataMesaji" not in gorunum:
        ihlal.append("Y7 · hata bloğu YOK — okuma düşünce 'defter boş' görünür")

    # ── Y8 — dize paritesi ──────────────────────────────────────────────────
    en, tr = anahtarlar(EN), anahtarlar(TR)
    if en != tr:
        eksik = sorted(en - tr)[:3]
        fazla = sorted(tr - en)[:3]
        ihlal.append(f"Y8 · en↔tr parite bozuk (tr'de yok: {eksik} · en'de yok: {fazla})")
    yedek = set(re.findall(r'"([^"]+)":\s*"', METIN.read_text(encoding="utf-8")))
    if yedek != en:
        ihlal.append(f"Y8 · yedek tablo en ile ayrışmış ({len(yedek)} ↔ {len(en)})")

    # ── Y9 — vakum ──────────────────────────────────────────────────────────
    if len(en) < 20:
        ihlal.append(f"Y9 · VAKUM: yalnız {len(en)} anahtar — nöbet kör")
    if len(gorunum) < 1000:
        ihlal.append("Y9 · VAKUM: görünüm dosyası çok kısa")

    if ihlal:
        print("🔴 SINANMA DEFTERİ YÜZEYİ — KUSURLU")
        for i in ihlal:
            print(f"   ✕ {i}")
        return 1

    print("✅ SINANMA DEFTERİ YÜZEYİ — TEMİZ (dokuz yasa)")
    print(f"   dize: {len(en)} anahtar · en↔tr parite tam · yedek tablo aynı")
    print(f"   çağıran: {', '.join(sorted(set(cagiranlar)))}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
