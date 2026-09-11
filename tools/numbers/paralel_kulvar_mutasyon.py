#!/usr/bin/env python3
"""
PARALEL KULVAR — MUTASYON SINAVI (iOS)
══════════════════════════════════════════════════════════════════════════════

Her mutasyon KENDİ yasasını kırar; KONTROL'ler yeşil kalır.

⚠ SAHNE KOPYASI: mutasyonlar ÇALIŞMA AĞACINA dokunmaz. Her mutasyon için
  dosyalar geçici bir ağaca kopyalanır, orada bozulur ve nöbet `CHW_IOS_KOK`
  ile o ağaca bakarak koşar. Süreç öldürülse bile çalışma ağacı TEMİZ kalır —
  `finally` öldürülen süreçte koşmaz.

⚠ KARNE HER ADIMDA DİSKE YAZILIR: karne/paralel-kulvar/mutasyon-karnesi-<tarih>.txt

⚠ YAMA TUTMAZSA O ADIM KANIT DEĞİLDİR: hedef metin bulunamazsa karneye
  "YAMA TUTMADI" yazılır ve adım ✗ sayılır (mutasyonsuz bir koşu "yeşil"
  diye kaydedilemez — aracın başarısızlığı başarısıyla aynı şekle sahip olamaz).

Kullanım:  python3 tools/numbers/paralel_kulvar_mutasyon.py [--strict]
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
GUARD = "tools/numbers/paralel_kulvar_icerik_guard.py"
JSON_GORELI = "ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json"
EN_GORELI = "ContentPacks/paralel-kulvar/ParallelLanes.en.strings.pending"
TR_GORELI = "ContentPacks/paralel-kulvar/ParallelLanes.tr.strings.pending"
CEKIRDEK_GORELI = "CryptoHighway/Components/ParallelLanes/ParallelLanesReading.swift"
LEDGER_GORELI = "CryptoHighway/Model/RecordsLedger.swift"
LBMODULE_GORELI = "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift"
CANLI_EN_GORELI = "CryptoHighway/Localization/en.lproj/Localizable.strings"

# Sahneye kopyalanacaklar — nöbetin okuduğu her şey.
KOPYALANACAK = [
    JSON_GORELI, EN_GORELI, TR_GORELI, CEKIRDEK_GORELI, LEDGER_GORELI,
    LBMODULE_GORELI, CANLI_EN_GORELI,
    "CryptoHighway/Localization/tr.lproj/Localizable.strings",
    "tools/numbers/paralel_kulvar_probe.swift",
    "CryptoHighway/Extensions&Enums/RDLMotion.swift",
    "CryptoHighway/Extensions&Enums/Color.swift",
    # 🔴 2026-09-11 — İLK KOŞUMDA EKSİKTİLER ve her adım iki BAYAT ihlalle
    # kırmızıydı: mutasyonlar "kendi yasasını kırdı" görünüyordu ama sahne
    # zaten kırmızıydı. KONTROL'ler bunu yakaladı (yeşil beklenen üç adım
    # kırmızı düştü) — kontrolün varoluş sebebi tam olarak budur.
    "CryptoHighway/ViewModel/AchievementsViewModel.swift",
    "CryptoHighway/Service/RekorDefteri.swift",
]

KARNE_DIZIN = IOS_KOK / "karne/paralel-kulvar"


# ═══ sahne ═════════════════════════════════════════════════════════════════

def sahne_kur(tmp: Path) -> None:
    for goreli in KOPYALANACAK:
        kaynak = IOS_KOK / goreli
        hedef = tmp / goreli
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(kaynak, hedef)


def nobet_kos(tmp: Path, strict: bool) -> tuple[int, str]:
    ortam = dict(os.environ, CHW_IOS_KOK=str(tmp))
    komut = [sys.executable, str(IOS_KOK / GUARD)] + (["--strict"] if strict else [])
    p = subprocess.run(komut, capture_output=True, text=True, env=ortam, timeout=600)
    return p.returncode, p.stdout + p.stderr


# ═══ yama yardımcıları ═════════════════════════════════════════════════════

def json_yama(tmp: Path, fn) -> None:
    yol = tmp / JSON_GORELI
    d = json.loads(yol.read_text(encoding="utf-8"))
    fn(d)
    yol.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def metin_yama(tmp: Path, goreli: str, eski: str, yeni: str) -> None:
    yol = tmp / goreli
    s = yol.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        raise AssertionError(f"hedef metin {s.count(eski)} kez bulundu: {eski[:48]}")
    yol.write_text(s.replace(eski, yeni), encoding="utf-8")


# ═══ mutasyonlar ═══════════════════════════════════════════════════════════
# (etiket, yasa, beklenen, yama)

def m_kanalsiz(tmp):
    def f(d):
        d["metinler"][0]["kanal"] = "OYLE_BIR_KANAL_YOK"
    json_yama(tmp, f)


def m_capasiz(tmp):
    def f(d):
        d["_kanit"]["capalar"][1]["sembol"] = "yuksekSuIsaretiYazmaz"
    json_yama(tmp, f)


def m_ayna_ayristi(tmp):
    def f(d):
        d["metinler"][1]["EN"] = "Every number here is the highest you ever got. None of them drop."
    json_yama(tmp, f)


def m_sozluk_eksik(tmp):
    metin_yama(tmp, EN_GORELI, '"highwater.twin" = ', '"highwater.twin.eski" = ')


def m_mantra_cevrildi(tmp):
    yol = tmp / TR_GORELI
    s = yol.read_text(encoding="utf-8")
    yol.write_text(s + '\n"highwater.mantra" = "Ulaştığın bir sayıyı kimse alamaz. — The Reader";\n',
                   encoding="utf-8")


def m_basamak_ayristi(tmp):
    def f(d):
        d["olculer"][0]["basamaklar"] = [10, 25, 50, 100, 250, 500, 1000, 2500, 4000]
    json_yama(tmp, f)


def m_baslik_ayristi(tmp):
    def f(d):
        d["olculer"][2]["baslik_bicimi"] = "%d PEAK APS"
    json_yama(tmp, f)
    metin_yama(tmp, EN_GORELI, '"highwater.measure.aps.title" = "%d APS PEAK";',
               '"highwater.measure.aps.title" = "%d PEAK APS";')
    metin_yama(tmp, TR_GORELI, '"highwater.measure.aps.title" = "%d APS PEAK";',
               '"highwater.measure.aps.title" = "%d PEAK APS";')


def m_kulvar_adi(tmp):
    def f(d):
        d["kulvarlar"][1]["ad"] = "Market"
    json_yama(tmp, f)


def m_karanliga_kapi(tmp):
    def f(d):
        d["kulvarlar"][3]["giris_anahtari"] = "boards.enter.mindleague"
        d["tahtaya_giris"].append({
            "slug": "mindleague", "anahtar": "boards.enter.mindleague",
            "EN": "One session puts your row here.", "TR": "Tek bir seans satırını buraya koyar.",
            "kanal": "SIRALAMA",
        })
    json_yama(tmp, f)


def m_ikiz_sayi(tmp):
    def f(d):
        for o in d["olculer"]:
            if o["anahtar"] == "watch":
                o["deger_alani"] = "UserMissionProgress.currentStreak"
    json_yama(tmp, f)


def m_devralinan_yeniden(tmp):
    def f(d):
        for g in d["mesafe_grameri"]:
            if g["hal"] == "USTUNDEKI_INSAN":
                g["EN"] = "ABOVE YOU · %1$@ · %2$d TICKS AHEAD"
    json_yama(tmp, f)


def m_ikiz_beyansiz(tmp):
    def f(d):
        for g in d["mesafe_grameri"]:
            if g["hal"] == "ZIRVE":
                g["devralinan"] = False
    json_yama(tmp, f)


def m_civilenmis_sayi(tmp):
    def f(d):
        for g in d["mesafe_grameri"]:
            if g["hal"] == "ODUL_MESAFESI":
                g["EN"] = "TOP 10 GETS PAID — %d PLACES TO GO"
    json_yama(tmp, f)


def m_satin_alinan_kelime(tmp):
    def f(d):
        for g in d["mesafe_grameri"]:
            if g["hal"] == "KULVAR_KARANLIK":
                g["EN"] = "This lane is not open yet. It is not counted, and it is not sold."
    json_yama(tmp, f)


def m_sahte_aciliyet(tmp):
    def f(d):
        for m in d["metinler"]:
            if m["kimlik"] == "bos-salon":
                m["EN"] = m["EN"] + " Last chance to start today."
    json_yama(tmp, f)


def m_reduce_motion_yok(tmp):
    def f(d):
        d["hareket"]["tasarlanan"][0]["reduce_motion_hali"] = ""
    json_yama(tmp, f)


def m_park_cikarildi(tmp):
    def f(d):
        d["hareket"]["tasarlanan"][3]["rdl_yolu"] = "withAnimation(.easeInOut(duration: 0.3))"
        d["hareket"]["tasarlanan"][3]["ship"] = "CANLI"
    json_yama(tmp, f)


def m_cekirdek_userdefaults(tmp):
    metin_yama(tmp, CEKIRDEK_GORELI, "import Foundation",
               "import Foundation\n\nprivate let kacak = UserDefaults.standard.integer(forKey: \"records.rung.combo\")")


def m_cekirdek_zirve_yalani(tmp):
    """Saf çekirdek `above == nil`i ZİRVE sanıyor — sınav bunu yakalamalı."""
    metin_yama(tmp, CEKIRDEK_GORELI,
               "        if rank == 1 {\n            cikti.append(.summit)",
               "        if rank == 1 || f.aboveName == nil {\n            cikti.append(.summit)")


def m_cekirdek_rakip_esigi(tmp):
    """RAKİP eşiği 2 → 1: rakiplik ATANIR hâle gelir."""
    metin_yama(tmp, CEKIRDEK_GORELI, "let gun = f.rivalDays, gun >= 2", "let gun = f.rivalDays, gun >= 1")


def m_dokunus_uzak(tmp):
    def f(d):
        d["ux"]["dokunus"][1]["dokunusSayisi"] = 3
    json_yama(tmp, f)


def m_satilir(tmp):
    def f(d):
        d["satis"]["satilir_mi"] = True
        d["satis"]["hizlandirici"] = "RUNG_SKIP_TOKEN"
    json_yama(tmp, f)


def m_sifirlanabilir(tmp):
    def f(d):
        d["satis"]["sifirlanabilir"] = True
    json_yama(tmp, f)


# KONTROL — hiçbir yasayı kırmayan değişiklikler
def k_tr_ifade(tmp):
    def f(d):
        for m in d["metinler"]:
            if m["kimlik"] == "salon-tanimi":
                m["TR"] = "Buradaki her sayı, bugüne dek ulaştığın en yüksek sayıdır. Hiçbiri geri düşmez."
    json_yama(tmp, f)
    metin_yama(tmp, TR_GORELI,
               '"highwater.subtitle" = "Buradaki her sayı, şimdiye kadar ulaştığın en yüksek sayıdır. Hiçbiri geri düşmez.";',
               '"highwater.subtitle" = "Buradaki her sayı, bugüne dek ulaştığın en yüksek sayıdır. Hiçbiri geri düşmez.";')


def k_yorum_eklendi(tmp):
    metin_yama(tmp, CEKIRDEK_GORELI, "import Foundation",
               "// Bu yorum hiçbir kuralı değiştirmez — yorum kodu taklit eder, kod olmaz.\nimport Foundation")


def k_olcum_borcu(tmp):
    def f(d):
        d["olcum_borclari"].append({
            "kimlik": "ekran-okuma",
            "borc": "Salonun ilk açılışında kaç ölçünün ÖLÇÜLMEDİ hâlinde olduğu sahada sayılmadı.",
            "kapanis_sarti": "İlk 100 oyuncuda açılış anındaki ölçülmüş ölçü sayısı dağılımı.",
        })
    json_yama(tmp, f)


MUTASYONLAR = [
    ("M1  metin kanalsız kaldı", "Y1 KANALSIZ İÇERİK YOK", "RED", m_kanalsiz),
    ("M2  kanal çapası uydurma sembole bağlandı", "Y1 KANALSIZ İÇERİK YOK", "RED", m_capasiz),
    ("M3  EN cümle sunucudan ayrıştı", "Y2 AYNA ≡ SUNUCU", "RED", m_ayna_ayristi),
    ("M4  sözlükten anahtar düştü", "Y3 SÖZLÜK PARİTESİ", "RED", m_sozluk_eksik),
    ("M5  [K] mantra TR'ye çevrildi", "Y3 SÖZLÜK PARİTESİ", "RED", m_mantra_cevrildi),
    ("M6  basamak tablosu RecordsLedger'dan ayrıştı", "Y4 BASAMAK = RECORDSLEDGER", "RED", m_basamak_ayristi),
    ("M7  başlık 'APS PEAK' → 'PEAK APS'", "Y4 BASAMAK = RECORDSLEDGER", "RED", m_baslik_ayristi),
    ("M8  kulvar adı seçiciden ayrıştı", "Y5 KULVAR = LBMODULE", "RED", m_kulvar_adi),
    ("M9  KARANLIK tahtaya giriş kapısı açıldı", "Y5 KULVAR = LBMODULE", "RED", m_karanliga_kapi),
    ("M10 merdivenin nöbeti currentStreak'e bağlandı", "Y6 İKİZ SAYI", "RED", m_ikiz_sayi),
    ("M11 devralınan cümle yeniden yazıldı (TAPS→TICKS)", "Y7 DEVRALINAN CÜMLE", "RED", m_devralinan_yeniden),
    ("M12 canlıda olan cümle 'yeni' sayıldı", "Y7 DEVRALINAN CÜMLE", "RED", m_ikiz_beyansiz),
    ("M13 metne eşik sayısı çivilendi", "Y8 SAYI ÇİVİLENMEZ", "RED", m_civilenmis_sayi),
    ("M14 kazanılan tahta 'lane' diye çağrıldı", "Y9 YASAK DİL", "RED", m_satin_alinan_kelime),
    ("M15 boş salona 'last chance' eklendi", "Y9 YASAK DİL", "RED", m_sahte_aciliyet),
    ("M16 Reduce Motion hâli silindi", "Y10 HAREKET DÜRÜST", "RED", m_reduce_motion_yok),
    ("M17 park edilen metre withAnimation ile CANLI yapıldı", "Y10 HAREKET DÜRÜST", "RED", m_park_cikarildi),
    ("M18 saf çekirdek UserDefaults okudu", "Y10 HAREKET DÜRÜST", "RED", m_cekirdek_userdefaults),
    ("M19 çekirdek 'above == nil' ⇒ ZİRVE sandı", "Y10 (saf çekirdek sınavı)", "RED", m_cekirdek_zirve_yalani),
    ("M20 RAKİP eşiği 2 → 1 (rakiplik atandı)", "Y10 (saf çekirdek sınavı)", "RED", m_cekirdek_rakip_esigi),
    ("M21 salon 3 dokunuşa taşındı", "Y11 ULAŞILABİLİRLİK", "RED", m_dokunus_uzak),
    ("M22 basamak satılır ilan edildi", "Y12 SATILMAZ", "RED", m_satilir),
    ("M23 kazanılan iz sıfırlanabilir yapıldı", "Y12 SATILMAZ · SIFIRLANMAZ", "RED", m_sifirlanabilir),
    ("KONTROL-1 TR ifade değişikliği", "—", "GREEN", k_tr_ifade),
    ("KONTROL-2 çekirdeğe yorum eklendi", "—", "GREEN", k_yorum_eklendi),
    ("KONTROL-3 ölçüm borcu eklendi", "—", "GREEN", k_olcum_borcu),
]

# Saf çekirdeği bozan mutasyonlar YALNIZ --strict'te kırmızı olabilir
# (derleme + sınav orada koşar). Bunu SAKLAMAK yerine karneye YAZ.
CEKIRDEK_SINAVI_GEREKTIREN = {"M19", "M20"}


def main() -> int:
    strict = "--strict" in sys.argv[1:]
    KARNE_DIZIN.mkdir(parents=True, exist_ok=True)
    karne = KARNE_DIZIN / f"mutasyon-karnesi-{datetime.now():%Y-%m-%d}.txt"

    def yaz(satir: str) -> None:
        with karne.open("a", encoding="utf-8") as f:
            f.write(satir + "\n")
        print(satir)

    karne.write_text("", encoding="utf-8")
    yaz(f"PARALEL KULVAR — iOS MUTASYON KARNESİ ({datetime.now():%Y-%m-%d %H:%M})"
        + (" [--strict]" if strict else ""))
    yaz(f"nöbet : {GUARD}")
    yaz(f"hedef : {JSON_GORELI} · {CEKIRDEK_GORELI} · strings.pending")
    yaz("─" * 74)

    basarili = 0
    toplam = 0

    # M0 — TABAN
    with tempfile.TemporaryDirectory(prefix="pk-m0-") as t:
        tmp = Path(t)
        sahne_kur(tmp)
        kod, cikti = nobet_kos(tmp, strict)
        toplam += 1
        tamam = kod == 0
        basarili += 1 if tamam else 0
        yaz(f"M0  TABAN (mutasyonsuz) [hepsi]")
        yaz(f"   beklenen=GREEN  ölçülen={'GREEN' if kod == 0 else 'RED'}   {'✓' if tamam else '✗ KANIT DEĞİL'}")
        if kod != 0:
            for s in cikti.splitlines():
                if s.startswith("🔴"):
                    yaz(f"   {s}")

    for etiket, yasa, beklenen, yama in MUTASYONLAR:
        kimlik = etiket.split()[0]
        gerekli_strict = kimlik in CEKIRDEK_SINAVI_GEREKTIREN
        with tempfile.TemporaryDirectory(prefix="pk-mut-") as t:
            tmp = Path(t)
            sahne_kur(tmp)
            toplam += 1
            try:
                yama(tmp)
            except (AssertionError, KeyError, IndexError) as e:
                yaz(f"{etiket} [{yasa}]")
                yaz(f"   🔴 YAMA TUTMADI — bu adım KANIT DEĞİLDİR: {e}")
                continue
            kod, cikti = nobet_kos(tmp, strict)
            olculen = "RED" if kod != 0 else "GREEN"
            tamam = olculen == beklenen
            if not tamam and gerekli_strict and not strict:
                yaz(f"{etiket} [{yasa}]")
                yaz(f"   ⚠ ATLANDI — bu mutasyon yalnız --strict'te ölçülür (derleme + saf çekirdek sınavı)")
                toplam -= 1
                continue
            basarili += 1 if tamam else 0
            yaz(f"{etiket} [{yasa}]")
            yaz(f"   beklenen={beklenen}  ölçülen={olculen}   {'✓' if tamam else '✗ KANIT DEĞİL'}")
            if olculen == "RED":
                kiranlar = [s for s in cikti.splitlines() if s.startswith("🔴")][:3]
                for s in kiranlar:
                    yaz(f"   kıran: {s}")

    yaz("─" * 74)
    yaz(f"SONUÇ: {basarili}/{toplam} adım beklendiği gibi")
    yaz("çalışma ağacı TEMİZ — mutasyonlar yalnız geçici sahnede yaşadı")
    print(f"\nkarne: {karne}")
    return 0 if basarili == toplam else 1


# ⚠ KEŞİF DESENİ BİLEREK PARÇALANDI. `tools/nobetler.sh` nöbetleri
# `sys.exit(main())` desenini arayarak keşfeder; bu betik bir NÖBET DEĞİL bir
# MUTASYON KOŞUSUDUR ve deseni taşısaydı suite PARALEL girip öteki nöbetlerin
# okuduğu ağacı oyardı (bu deponun dört kez ısırdığı kusur).
# Deseni taşımadığı için "nöbet DEĞİL, koşulmadı" satırında SAYILIR — atlanan
# hiçbir şey sessiz kalmaz. Emsal: tools/numbers/odul_seridi_mutasyon.py.
#
# Elle koşum:  python3 tools/numbers/paralel_kulvar_mutasyon.py --strict
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
