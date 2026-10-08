#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE WAY IN (kilit/anahtar ağı) nöbetinin MUTASYON SINAVI (2026-09-11).

Her mutasyon KENDİ yasasını kırar; KONTROL örnekleri yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/kilit-anahtar-agi/yedek/` altına yazılır ve her adım sonunda
  oradan geri yüklenir; süreç ortada ölse bile ağaç yedekten elle onarılır.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ SUNUCU DOSYASI DA MUTASYONA GİRER (YASA-16): `badge.service.ts` yedeklenir,
  bir adım için bozulur, hemen geri yüklenir. Yedeğin yolu raporun başındadır.
⚠ Nöbet her adımda çekirdeği DERLER — bir adım ≈ 5-10 s.
"""
import json
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kilit_anahtar_agi_icerik_guard.py"
ICERIK = KOK / "ContentPacks/kilit-anahtar-agi/kilit-anahtar-agi-icerik.json"
EN = KOK / "ContentPacks/kilit-anahtar-agi/KeyNetwork.en.strings.pending"
TR = KOK / "ContentPacks/kilit-anahtar-agi/KeyNetwork.tr.strings.pending"
CEKIRDEK = KOK / "CryptoHighway/Components/KeyNetwork/KilitAgiCekirdegi.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")
SUNUCU = next((a for a in SUNUCU_ADAYLARI if (a / "src/features/lfa").is_dir()), None)
SRV_BADGE = (SUNUCU / "src/features/lfa/badge/badge.service.ts") if SUNUCU else None

KARNE = KOK / "karne/kilit-anahtar-agi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"

HEDEFLER = [h for h in (ICERIK, EN, TR, CEKIRDEK, SRV_BADGE) if h is not None]


def yedekle():
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / (h.name + ".orijinal"))


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(YEDEK / (h.name + ".orijinal"), h)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def json_oku():
    return json.loads(ICERIK.read_text(encoding="utf-8"))


def json_yaz(v):
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def kapi(v, kimlik):
    return next(k for k in v["kapilar"] if k["id"] == kimlik)


def degistir(yol: Path, eski: str, yeni: str):
    m = yol.read_text(encoding="utf-8")
    if eski not in m:
        raise RuntimeError(f"mutasyon hedefi bulunamadı: {yol.name}: {eski[:60]}")
    yol.write_text(m.replace(eski, yeni, 1), encoding="utf-8")


# ── mutasyonlar (her biri KENDİ yasasını kırar) ─────────────────────────────

def m01():  # YASA-1
    v = json_oku(); kapi(v, "kapi.ucuncu_yuva").pop("kanal", None); json_yaz(v)


def m02():  # YASA-2
    v = json_oku()
    v["kanal_kaniti"]["lfa-dusus"]["rol"] = r"origin:\s*'SATIN_ALINDI'"
    json_yaz(v)


def m03():  # YASA-3 (eşik aynası)
    v = json_oku(); kapi(v, "kapi.ucuncu_yuva")["esik"] = 4; json_yaz(v)


def m04():  # YASA-3 (fiyat aynası)
    v = json_oku(); kapi(v, "kapi.terminal")["fiyat_gold"] = 25; json_yaz(v)


def m05():  # YASA-3 (görev aynası)
    v = json_oku(); v["gorev_serisi"]["satirlar"][0]["gold"] = 500; json_yaz(v)


def m06():  # YASA-4 (ölü defter ekrana)
    v = json_oku()
    kapi(v, "kapi.ucuncu_yuva")["anahtar_EN"] = "Equip FIRE_MASTER + APS_MASTER + OMEGATSU_MASTER."
    json_yaz(v)


def m07():  # YASA-5 (sahte ilerleme)
    v = json_oku(); kapi(v, "kapi.ucuncu_yuva")["ilerleme_birimi"] = "dusus_sansi"; json_yaz(v)


def m08():  # YASA-6 (aciliyet)
    degistir(EN, '"wayin.lede" = "Every door here names its key and counts your steps.";',
                 '"wayin.lede" = "Last chance — every door here names its key.";')


def m09():  # YASA-8 (rakam dizede)
    degistir(EN, 'The Caravan lists one for %d Gold.', 'The Caravan lists one for 30 Gold.')


def m10():  # YASA-9 (kazanılan = satın alınan)
    v = json_oku(); kapi(v, "kapi.terminal")["gorsel_dil"]["teslim_edilmis"] = "brandGold"; json_yaz(v)


def m11():  # YASA-9 (çekirdek altını teslim edilene veriyor) + YASA-17 sınavı düşer
    degistir(CEKIRDEK, 'tokenTeslimEdilmis = "kervanAltini"', 'tokenTeslimEdilmis = "brandGold"')


def m12():  # YASA-10 (Reduce Motion kapısını atlayan çağrı)
    v = json_oku()
    v["hareket"]["anlar"][0]["cagri"] = "withAnimation(.easeInOut(duration: 0.3))"
    json_yaz(v)


def m13():  # YASA-10 (olmayan döngüyü durdurma iddiası)
    v = json_oku(); v["hareket"]["onDisappear_iddiasi"] = True; json_yaz(v)


def m14():  # YASA-11 (44pt)
    v = json_oku(); v["ux"]["min_hedef_pt"] = 30; json_yaz(v)


def m15():  # YASA-12 (ikinci ZeroLaw sözlüğü)
    degistir(CEKIRDEK, 'public static let tokenKilitli = "brandMuted"',
                       'public static let tokenKilitli = "brandMuted"\n'
                       '    public static let bosKelime = "NOT YET"')


def m16():  # YASA-13 (referans IP'si)
    degistir(EN, '"wayin.gate.slot.opens" = "The set badge and its passive.";',
                 '"wayin.gate.slot.opens" = "The set badge, or a Growth Gift pack.";')


def m17():  # YASA-14 (çekirdek saf değil)
    degistir(CEKIRDEK, "import Foundation", "import Foundation\nimport SwiftUI")


def m18():  # YASA-15 ([K] damgası çevrildi)
    degistir(TR, '/* [K] */ "wayin.mantra" = "Every door says what opens it. — The Reader";',
                 '/* [K] */ "wayin.mantra" = "Her kapı kendisini neyin açtığını söyler. — The Reader";')


def m19():  # YASA-16 (SESSİZ KAYIP geri gelir: yanıtta equippedCount kalmaz)
    degistir(SRV_BADGE, "equippedCount: slot.equippedItems.length,", "")


def m20():  # YASA-17 (çekirdek sınavı düşer: oran kırpılmaz)
    degistir(CEKIRDEK, "return min(max(ham, 0), 1)", "return ham")


# ── kontroller (yeşil KALMALI) ──────────────────────────────────────────────

def k01():
    """Defter alanı eklemek nöbeti kızdırmaz — bilinmeyen alan yasa değildir."""
    v = json_oku(); v["kontrol_notu"] = "bu alan hiçbir yasaya dokunmaz"; json_yaz(v)


def k02():
    """Görünen metni yeniden yazmak (yasak sözlük yok, rakam yok) meşrudur."""
    degistir(EN, '"wayin.opens.label" = "OPENS";', '"wayin.opens.label" = "WHAT OPENS";')


def k03():
    """YORUM KODU DEĞİLDİR: çekirdeğin yorumunda `Timer` geçmesi ihlal değildir.
    (Bu nöbet ilk koşumunda tam bu yüzden kendi başlığına kırmızı yakmıştı.)"""
    degistir(CEKIRDEK, "import Foundation",
             "// kontrol: Timer · DispatchQueue · withAnimation( — yorumda geçer, kod değil\nimport Foundation")


def k04():
    """Kenar defterine bir UYARI notu eklemek rolü değiştirmez."""
    v = json_oku(); v["agin_kenarlari"][0]["not"] = "salt-okur"; json_yaz(v)


MUTASYONLAR = [
    ("M01", "YASA-1", "rozet kapısının kanalı silindi", m01),
    ("M02", "YASA-2", "LFA düşüş kanalının ROLÜ yanlış desene çevrildi", m02),
    ("M03", "YASA-3", "rozet eşiği 3 → 4 (sunucu aynası kırıldı)", m03),
    ("M04", "YASA-3", "Keyboard fiyatı 30 → 25", m04),
    ("M05", "YASA-3", "daily_omegatsu_1 ödülü 150 → 500", m05),
    ("M06", "YASA-4", "ölü defterin üçlüsü koşul diye yazıldı", m06),
    ("M07", "YASA-5", "çubuk düşüş şansını göstermeye çevrildi", m07),
    ("M08", "YASA-6", "'Last chance' aciliyet dili eklendi", m08),
    ("M09", "YASA-8", "fiyat rakamı dizeye gömüldü", m09),
    ("M10", "YASA-9", "teslim edilmiş kopyaya brandGold verildi", m10),
    ("M11", "YASA-9", "çekirdek teslim edileni altına boyadı", m11),
    ("M12", "YASA-10", "Reduce Motion kapısını atlayan çağrı yazıldı", m12),
    ("M13", "YASA-10", "repeatForever yokken onDisappear iddia edildi", m13),
    ("M14", "YASA-11", "hedef alanı 44 → 30pt", m14),
    ("M15", "YASA-12", "çekirdeğe ikinci ZeroLaw sözlüğü kopyalandı", m15),
    ("M16", "YASA-13", "referans IP'si ('Growth Gift') metne girdi", m16),
    ("M17", "YASA-14", "çekirdeğe SwiftUI import edildi", m17),
    ("M18", "YASA-15", "[K] doktrin damgası TR'de çevrildi", m18),
    ("M19", "YASA-16", "sunucu yanıtından equippedCount SÖKÜLDÜ (sessiz kayıp geri geldi)", m19),
    ("M20", "YASA-17", "çekirdekte oran kırpması söküldü (sınav düşer)", m20),
]

KONTROLLER = [
    ("K01", "defter alanı eklendi", k01),
    ("K02", "görünen etiket yeniden yazıldı", k02),
    ("K03", "çekirdeğin YORUMUNA yasak jetonlar yazıldı", k03),
    ("K04", "kenar defterine salt-okur notu eklendi", k04),
]


def main() -> int:
    if SUNUCU is None:
        print("🔴 sunucu ağacı yok — YASA-16 mutasyonu koşturulamaz; sınav yarım olamaz")
        return 1
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"THE WAY IN — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz(f"sunucu: {SUNUCU.name if SUNUCU else '—'}")   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
    yaz("")

    kod, cikti = nobet_kos()
    yaz(f"M0 (mutasyonsuz) → {'YEŞİL' if kod == 0 else 'KIRMIZI'} · {cikti.strip().splitlines()[-1][:120]}")
    if kod != 0:
        yaz("🔴 M0 kırmızı — mutasyon sınavı anlamsız, durdu")
        return 1
    yaz("")

    kacan, tutmayan = [], []
    for ad, yasa, aciklama, fn in MUTASYONLAR:
        geri_yukle()
        try:
            fn()
        except RuntimeError as e:
            yaz(f"{ad} · {yasa} · HEDEF YOK → {e}")
            kacan.append(ad)
            continue
        kod, cikti = nobet_kos()
        ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and yasa in s]
        if kod != 0 and ilgili:
            yaz(f"{ad} · {yasa} · KIRDI ✅ — {aciklama}")
            yaz(f"      ↳ {ilgili[0][:150]}")
        elif kod != 0:
            yaz(f"{ad} · {yasa} · kırmızı ama BAŞKA yasadan ⚠ — {aciklama}")
            yaz(f"      ↳ {[s[:110] for s in cikti.splitlines() if s.startswith('🔴')][:2]}")
            tutmayan.append(ad)
        else:
            yaz(f"{ad} · {yasa} · KAÇTI 🔴 — {aciklama} (nöbet yeşil kaldı)")
            kacan.append(ad)

    yaz("")
    for ad, aciklama, fn in KONTROLLER:
        geri_yukle()
        try:
            fn()
        except RuntimeError as e:
            yaz(f"{ad} · KONTROL HEDEFİ YOK → {e}")
            kacan.append(ad)
            continue
        kod, cikti = nobet_kos()
        if kod == 0:
            yaz(f"{ad} · KONTROL YEŞİL ✅ — {aciklama}")
        else:
            yaz(f"{ad} · KONTROL KIRMIZI 🔴 — {aciklama} (yanlış alarm)")
            kacan.append(ad)

    geri_yukle()
    kod, cikti = nobet_kos()
    yaz("")
    yaz(f"geri yükleme sonrası → {'YEŞİL' if kod == 0 else 'KIRMIZI'} · {cikti.strip().splitlines()[-1][:120]}")
    yaz(f"SONUÇ: {len(MUTASYONLAR)} mutasyon · {len(KONTROLLER)} kontrol · "
        f"kaçan {len(kacan)} · yanlış-yasa {len(tutmayan)}")
    return 0 if (not kacan and kod == 0) else 1


# 🔴 KEŞİF DESENİ BİLEREK KIRIK: `tools/nobetler.sh` nöbeti MEKANİK tanır —
# `sys.exit(main())` deseni taşıyan her `tools/**/*.py` bir nöbettir ve suitte
# PARALEL koşar. Bu betik ise kaynak ağacını (JSON · strings · Swift · sunucu
# TS) YAZAR; paralel koşsaydı komşu nöbetlerin okuduğu dosyayı oyardı — ölçülmüş
# bir kusur (TestFlight 347 kapısı). Desen kırık ⇒ dosya YARDIMCI kovasına düşer:
# koşulmaz ama SAYILIR. Elle koşum:
#     python3 tools/numbers/kilit_anahtar_agi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    raise SystemExit(_kod)
