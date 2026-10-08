#!/usr/bin/env python3
"""
LFA SABİT AYNASI — iki depo aynı DONMUŞ sayıyı söylemeli (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Külliyatın en çok tekrarlanan doktrin kuralı "LFA MEKANİKLERİ DONUK"tur.
Ama LFA'nın sayıları İKİ AYRI DEPODA yaşıyor ve aralarında hiçbir kapı yoktu:

    sunucu  CryptoHighwayServer/src/features/lfa/lfa.config.ts
    iOS     CryptoHighway/Model/LFAStore.swift

Sunucu tarafı 2026-08-22'de `tests/lfa/lfa-freeze.test.ts` ile çivilendi.
Ama sunucu-içi bir freeze testi, İKİ deponun AYRIŞMASINI göremez: iOS'taki
`localCombo + 10` literali `11` olsaydı sunucu testi yeşil kalırdı ve oyuncu
her Onegetsu'da bir combo fazla görüp sunucu yanıtı gelince geri düşerdi
(görsel yalan, sonra sessiz rollback). Bu nöbet o boşluktur.

DENETLENEN İKİ AYNA:

  1) ONEGETSU COMBO  (İKİ iOS YÜZEYİ — bkz. [[feedback-ikiz-ekran]])
     iOS     `func sendOnegetsu()`     gövdesinde  `localCombo + 10`
     iOS     `func recordOmegatsuTap()` gövdesinde `localCombo + 10`
     sunucu  `LFA_CONFIG.ACTIONS.Onegetsu.combo`
     iOS bu sayıyı OPTİMİSTİK yazıyor (sunucu yanıtından önce ekranda).
     Ayrışırsa oyuncu YANLIŞ combo görür.
     ⚠ İKİSİ DE denetlenir. Aynı literal dosyada iki kez geçiyor ve ikisi de
     `sendRaw(.onegetsu)` yapıyor; yalnız birini çapalamak, ikizinde yaşayan
     kusuru kapıya görünmez kılardı. Boss fazındaki yüzey (`recordOmegatsuTap`)
     oyunun ZİRVE anı — yalanın en pahalı olduğu yer orası.

  2) ZİNCİR PENCERESİ (Ultimate → Omegatsu)
     iOS     `func openUltimateWindow()` / `func openOmegatsuWindow()` içinde
             `DispatchQueue.main.asyncAfter(deadline: .now() + 1.9, …)`
     sunucu  `LFA_CONFIG.DECAY_WINDOW_MS` (1900 ms)
     ⚠ BU EN SİNSİSİ: `DECAY_WINDOW_MS`in sunucuda TÜKETİCİSİ YOK (ölçüldü —
     `grep -rn DECAY_WINDOW_MS src/` yalnız tanımın kendisini döndürüyor).
     Yani sunucu değeri tek başına ÖLÜ; tek anlamı istemcinin aynası olması.
     Sunucu freeze testi 1900'ü çivilerse ve iOS 1.9'dan kayarsa, sunucu
     testi yeşil kalır ve çivilenen sayı kimsenin okumadığı bir sayı olur —
     "kapı var" ile "kapı ölçüyor" tam da burada ayrışır.

═══ NÖBETİN YÖNTEMİ ═════════════════════════════════════════════════════════
· iOS METİN olarak okunur, DERLENMEZ. Aksi hâlde bu nöbet iOS build'ine
  bağımlı olurdu ve CI'da "ölçemedim"i "uyumlu" sanmak kolaylaşırdı.
· Literal SEMBOLLE çapalanır (fonksiyon adı + brace eşleme), satır numarasıyla
  DEĞİL. `rawCombo = "\\(localCombo + 10)"` metni dosyada İKİ KEZ geçiyor —
  ikincisi `recordOmegatsuTap()` içinde. Dosya geneline regex atmak, yanlış
  fonksiyonu ölçüp `sendOnegetsu` bozulduğunda bile yeşil kalabilirdi.
· Yorumlar ayıklanır: yorumda geçen bir sayı ("+10 combo") kapıyı sahte yeşile
  boyardı. Ayıklayıcının kendisi de sınanır (DEDEKTÖR SAĞLAM).
· 🔴 VAKUM: "okuyamadım" ile "uyumlu" ASLA aynı şekle sahip olmaz. Dosya yok,
  sembol yok, literal çıkarılamadı — hepsi çıkış 1'dir, çıkış 0 DEĞİL.

⚠ KAPSAM — GÖRÜLMEYENLER ADIYLA YAZILIR (sessiz boşluk bırakmamak için):
· Diğer LFA sabitleri (BASE_DROP_RATES, DROP_BONUS_SCALAR, TIER_LEVEL_MAP,
  `scoreBN += 1n`) sunucu-içi kalemlerdir; `tests/lfa/lfa-freeze.test.ts`
  onları çiviler, bu nöbet göremez.
· `OMEGATSU_PHASE_MS` ↔ `LFACost.omegatsuPhaseMs` aynası zaten
  `tests/lfa/onegetsu-cost-mirror.test.ts` tarafından çivili — tekrarlanmadı.
· `func recordOmegatsuSwipe()` içindeki `localCombo + 30` DENETLENMİYOR.
  O sayı bir sabit AYNASI değil TÜREV: `ACTIONS.Dash.combo (3) × faz çarpanı`,
  ve faz çarpanı üçüncü bir dosyada (`lfa.redis.ts` `phaseBaseMul`) yaşıyor.
  Türevi burada yeniden hesaplamak, kodun kendi formülünü onaylatmak olurdu.

Çıkış kodu: ihlal ya da ölçememe varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
IOS_STORE = IOS_KOK / "CryptoHighway" / "Model" / "LFAStore.swift"
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]


def kodu_ayikla(src: str) -> str:
    """Blok yorumları ve `//` yorumlarını düşürür.

    `//` yalnız satırdaki tırnak sayısı ÇİFT iken kesilir — string içindeki
    `//` (URL vb.) korunur.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def govde(kod: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{ … }` bloğunu brace eşleyerek döndürür."""
    i = kod.find(imza)
    if i < 0:
        return None
    a = kod.find("{", i)
    if a < 0:
        return None
    d = 0
    for j in range(a, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[a : j + 1]
    return None


def main() -> int:
    # ── DEDEKTÖR SAĞLAM MI (kapının kendi körlüğü)
    if kodu_ayikla("// localCombo + 10").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk — sahte yeşil riski.")
        return 1
    if govde("func x() { let a = 1 }", "func x()") != "{ let a = 1 }":
        print("🔴 DEDEKTÖR KÖR: brace eşleyici bozuk.")
        return 1

    # ── KAYNAKLAR (VAKUM: bulunamayan her şey KIRMIZI)
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src").is_dir()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — ayna denetlenemez.")
        print("   'Ayrışma yok' burada iyi haber DEĞİLDİR.")
        return 1
    cfg_yolu = sunucu / "src" / "features" / "lfa" / "lfa.config.ts"
    if not cfg_yolu.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {cfg_yolu} yok.")
        return 1
    if not IOS_STORE.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {IOS_STORE} yok — iOS aynası okunamadı.")
        print("   Dosya taşındıysa bu nöbetin çapası güncellenmeli.")
        return 1

    cfg = kodu_ayikla(cfg_yolu.read_text(encoding="utf-8"))
    ios = kodu_ayikla(IOS_STORE.read_text(encoding="utf-8"))

    ihlaller: list[str] = []
    olculen: list[str] = []

    # ═══ AYNA 1 — ONEGETSU COMBO ═════════════════════════════════════════
    m = re.search(r"Onegetsu:\s*\{([^}]*)\}", cfg)
    if not m:
        ihlaller.append(
            "ÖLÇÜLEMEDİ: `lfa.config.ts` içinde `Onegetsu: { … }` bloğu yok — "
            "ACTIONS tablosu yeniden adlandırıldıysa nöbet güncellenmeli."
        )
        sunucu_combo = None
    else:
        c = re.search(r"combo:\s*(\d+)", m.group(1))
        if not c:
            ihlaller.append(
                f"ÖLÇÜLEMEDİ: `Onegetsu` bloğunda `combo:` yok → `{m.group(1).strip()[:60]}`"
            )
            sunucu_combo = None
        else:
            sunucu_combo = int(c.group(1))

    # İKİ iOS yüzeyi de okunur; biri eksikse o KIRMIZI'dır, diğeri onu affetmez.
    ios_combolar: dict[str, int] = {}
    # faz yüzeyi: (onegetsu_dali, normal_dali)
    faz_combolar: dict[str, tuple[int, int]] = {}
    # 🔴 ÇAPA GÜNCELLENDİ (2026-08-24): `recordOmegatsuTap` artık bölge parametresi
    # taşıyor (`onegetsu:`) ve faz içindeki iki aksiyonu AYIRIYOR. Nöbet doğru
    # davrandı — imza değişince "sembol çapası kayboldu" deyip SESSİZ YEŞİL
    # vermedi ([[feedback-satir-referansi-curur]]). Çapa parantez içeriğine
    # DEĞİL, fonksiyon ADINA bağlanır.
    for fn in ("func sendOnegetsu()", "func recordOmegatsuTap("):
        g = govde(ios, fn)
        if g is None:
            ihlaller.append(
                f"ÖLÇÜLEMEDİ: iOS'ta `{fn}` YOK — yeniden adlandırıldıysa bu nöbetin "
                "çapası kayboldu. Sembol çapası kaybolunca SESSİZ YEŞİL YOK."
            )
            continue
        # 🔴 İKİ YÜZEY ARTIK FARKLI ŞEY YAZIYOR — ve bu DOĞRU (2026-08-24):
        #   `sendOnegetsu()`        faz DIŞI  → Onegetsu.combo        =  10
        #   `recordOmegatsuTap(…)`  faz İÇİ   → bölgeye göre 100 / 10
        # Faz içinde sunucu 10× çarpan uyguluyor (`lfa.redis.ts` phaseBaseMul
        # = 10n + PRISM bonusu). Yani faz yüzeyinde beklenen sayı ÇARPILMIŞ
        # olandır; tek bir literal beklemek burada YANLIŞ olurdu.
        if fn.startswith("func recordOmegatsuTap"):
            tm = re.search(r"localCombo\s*\+\s*\(\s*onegetsu\s*\?\s*(\d+)\s*:\s*(\d+)\s*\)", g)
            if not tm:
                ozet = re.sub(r"\s+", " ", g).strip()[:90]
                ihlaller.append(
                    f"ÖLÇÜLEMEDİ: `{fn}` gövdesinde bölgeye bağlı combo yok "
                    "(`localCombo + (onegetsu ? N : M)` bekleniyor) — "
                    f"gövde: `{ozet}`"
                )
                continue
            faz_combolar[fn] = (int(tm.group(1)), int(tm.group(2)))
            continue

        lm = re.search(r"localCombo\s*\+\s*(\d+)", g)
        if not lm:
            # f-string içinde ters bölü yasak (py<3.12) — sadeleştirme dışarıda.
            ozet = re.sub(r"\s+", " ", g).strip()[:80]
            ihlaller.append(
                f"ÖLÇÜLEMEDİ: `{fn}` gövdesinde `localCombo + N` literali yok — "
                f"gövde: `{ozet}`"
            )
            continue
        ios_combolar[fn] = int(lm.group(1))

    # ── FAZ YÜZEYİ: sunucu çarpanıyla karşılaştır
    FAZ_CARPANI = 10          # lfa.redis.ts `phaseBaseMul = 10n + bonus`
    NORMAL_COMBO = 1          # lfa.config.ts ACTIONS.Normal.combo
    if sunucu_combo is not None and faz_combolar:
        for fn, (one_dali, normal_dali) in faz_combolar.items():
            beklenen_one = sunucu_combo * FAZ_CARPANI
            beklenen_normal = NORMAL_COMBO * FAZ_CARPANI
            if one_dali != beklenen_one:
                ihlaller.append(
                    f"FAZ ONEGETSU COMBO AYRIŞIYOR — `{fn}` içinde `+{one_dali}`, "
                    f"beklenen `{beklenen_one}` (sunucu combo {sunucu_combo} × faz {FAZ_CARPANI}). "
                    "Oyuncu boss fazının ZİRVESİNDE yanlış sayı görür."
                )
            if normal_dali != beklenen_normal:
                ihlaller.append(
                    f"FAZ NORMAL COMBO AYRIŞIYOR — `{fn}` içinde `+{normal_dali}`, "
                    f"beklenen `{beklenen_normal}` (Normal combo {NORMAL_COMBO} × faz {FAZ_CARPANI})."
                )

    if sunucu_combo is not None and ios_combolar:
        for fn, ios_combo in ios_combolar.items():
            if sunucu_combo != ios_combo:
                ihlaller.append(
                    f"ONEGETSU COMBO AYRIŞIYOR — sunucu `{sunucu_combo}`, "
                    f"iOS `{fn}` içinde `+{ios_combo}`. iOS bu sayıyı optimistik "
                    "yazıyor: oyuncu her Onegetsu'da yanlış combo görür, sunucu "
                    "yanıtı gelince sayı geri düşer."
                )
        if not any("ONEGETSU COMBO AYRIŞIYOR" in i for i in ihlaller):
            olculen.append(
                f"Onegetsu combo = {sunucu_combo} "
                f"(sunucu + {len(ios_combolar)} iOS yüzeyi)"
            )

    # ═══ AYNA 2 — ZİNCİR PENCERESİ ═══════════════════════════════════════
    dm = re.search(r"DECAY_WINDOW_MS:\s*(\d+)", cfg)
    if not dm:
        ihlaller.append("ÖLÇÜLEMEDİ: `lfa.config.ts` içinde `DECAY_WINDOW_MS` yok.")
        sunucu_ms = None
    else:
        sunucu_ms = int(dm.group(1))

    ios_pencereler: dict[str, float] = {}
    for fn in ("func openUltimateWindow()", "func openOmegatsuWindow()"):
        fg = govde(ios, fn)
        if fg is None:
            ihlaller.append(
                f"ÖLÇÜLEMEDİ: iOS'ta `{fn}` YOK — zincir penceresi çapası kayboldu."
            )
            continue
        am = re.search(r"\.now\(\)\s*\+\s*([0-9]+(?:\.[0-9]+)?)", fg)
        if not am:
            ihlaller.append(f"ÖLÇÜLEMEDİ: `{fn}` gövdesinde `.now() + N` yok.")
            continue
        ios_pencereler[fn] = float(am.group(1))

    if sunucu_ms is not None and ios_pencereler:
        beklenen_sn = sunucu_ms / 1000.0
        for fn, sn in ios_pencereler.items():
            # Kayan nokta: 1900/1000 = 1.9 tam çıkar, yine de tolerans dar tutulur.
            if abs(sn - beklenen_sn) > 1e-9:
                ihlaller.append(
                    f"ZİNCİR PENCERESİ AYRIŞIYOR — sunucu `DECAY_WINDOW_MS={sunucu_ms}` "
                    f"({beklenen_sn}s), iOS `{fn}` içinde `{sn}s`. Ultimate/Omegatsu "
                    "zinciri iki depoda farklı sürede kapanır."
                )
        if not any("ZİNCİR PENCERESİ" in i for i in ihlaller):
            olculen.append(
                f"zincir penceresi = {beklenen_sn}s "
                f"({len(ios_pencereler)} iOS fonksiyonunda da)"
            )

    # ── 🔴 VAKUM: hiçbir ayna ölçülemediyse "temiz" demek YALANDIR.
    if not ihlaller and not olculen:
        print("🔴 VAKUM: HİÇBİR ayna ölçülemedi ama ihlal de bulunamadı.")
        print("   Sıfır bulgu burada iyi haber DEĞİLDİR.")
        return 1

    if ihlaller:
        print(f"🔴 LFA SABİT AYNASI BOZUK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   🔗 sunucu çivisi: tests/lfa/lfa-freeze.test.ts")
        print("   ⚠ LFA MEKANİKLERİ DONUK — ayrışmayı 'iOS'u sunucuya uydur' diye")
        print("     çözmeden ÖNCE kaymanın kasıtlı olup olmadığı karara bağlanır.")
        return 1

    print(f"✅ LFA SABİT AYNASI TEMİZ ({len(olculen)} ayna)")
    for o in olculen:
        print(f"   · {o}")
    print("   ⚠ KAPSAM: yalnız BU İKİ ayna; diğer LFA sabitleri lfa-freeze.test.ts'te.")
    print("   ⚠ GÖRÜLMEYEN: `recordOmegatsuSwipe` `+30` (türev, sabit aynası değil).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
