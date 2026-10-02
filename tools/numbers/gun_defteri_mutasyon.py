#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GÜN DEFTERİ — MUTASYON SINAVI (2026-09-11).

Bir nöbetin yeşil yanması, onun GÖRDÜĞÜNÜ kanıtlamaz. Bu koşucu kuralları
tek tek BOZAR ve her bozmanın KENDİ yasasını kırdığını ölçer; ayrıca üç
KONTROL örneğiyle nöbetin gereksiz yere kırmızı yanmadığını gösterir.

═══ İKİ TASARIM KARARI ═════════════════════════════════════════════════════
① SAHNE KOPYASI — mutasyon CANLI depoda yapılmaz. Her mutasyon geçici bir
   ağaca (`<tmp>/…`) TAM kopya çıkarır ve nöbeti ORADA koşar. Sebep: bu
   depoda aynı anda başka oturumlar çalışıyor; `finally` ile geri alma
   sözü, süreç öldürülürse TUTULMAZ ([[feedback_kapi_kanit_imha]]).
② KARNE AKARAK YAZILIR — her satır diske yazılır ve `flush` edilir. Süreç
   ortada ölürse ne koştuğu yine görünür.

Kullanım: python3 tools/numbers/gun_defteri_mutasyon.py
Karne   : reports/gun-defteri-mutasyon-<tarih>.txt
"""
from __future__ import annotations

import datetime as dt
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KARNE = KOK / f"reports/gun-defteri-mutasyon-{dt.date.today().isoformat()}.txt"
KALICI_KARNE = KOK / "ContentPacks/gun-defteri/MUTASYON-KARNESI.txt"

# Sahneye taşınan dosyalar (nöbetin dokunduğu her şey).
TASINANLAR = [
    "tools/numbers/gun_defteri_icerik_guard.py",
    "tools/numbers/gun_defteri_ayna_okur.py",
    # iOS-KOPRU-18 (2026-10-01): ayna okuyucu sunucu kökünü `tools/ortak`tan
    # bulur; sahnede yoksa M00 `ModuleNotFoundError` ile KIRMIZI düşüyordu.
    "tools/ortak/sunucu_kok.py",
    "tools/ortak/sunucu_koprusu.sh",
    # M1-B1 (2026-09-21): Y3 token çözümü `tools/ortak/rdl_tokenlari`dan;
    # o modül tema dosyalarını da okur.
    "tools/ortak/rdl_tokenlari.py",
    "CryptoHighway/Extensions&Enums/SKTema.swift",
    "CryptoHighway/Extensions&Enums/TemaYonetici.swift",
    "tools/numbers/gun_defteri_probe.swift",
    "ContentPacks/gun-defteri/gun-defteri-icerik.json",
    "ContentPacks/gun-defteri/DayLedger.en.strings.pending",
    "ContentPacks/gun-defteri/DayLedger.tr.strings.pending",
    "CryptoHighway/Components/DayLedger/DayLedgerReading.swift",
    "CryptoHighway/Extensions&Enums/Color.swift",
    "CryptoHighway/Extensions&Enums/RDLMotion.swift",
    "CryptoHighway/Service/BackendService/DailyChallengeService.swift",
    "CryptoHighway/Service/BackendService/SeasonService.swift",
    "CryptoHighway/Service/BackendService/StatisticsService.swift",
    "CryptoHighway/Model/SignalProgress.swift",
    "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift",
]
VARLIK_DIZINI = "CryptoHighway/Assets.xcassets/Colors"

JSON_YOLU = "ContentPacks/gun-defteri/gun-defteri-icerik.json"
CEKIRDEK_YOLU = "CryptoHighway/Components/DayLedger/DayLedgerReading.swift"
EN_YOLU = "ContentPacks/gun-defteri/DayLedger.en.strings.pending"
TR_YOLU = "ContentPacks/gun-defteri/DayLedger.tr.strings.pending"


def sahne_kur(hedef: Path) -> None:
    for yol in TASINANLAR:
        kaynak = KOK / yol
        varis = hedef / yol
        varis.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(kaynak, varis)
    # Varlık kataloğu: yalnız KLASÖR ADLARI okunur (token çözümü) — içerik değil.
    for colorset in (KOK / VARLIK_DIZINI).glob("*.colorset"):
        (hedef / VARLIK_DIZINI / colorset.name).mkdir(parents=True, exist_ok=True)


def nobeti_kos(sahne: Path) -> tuple[int, str]:
    s = subprocess.run(
        [sys.executable, str(sahne / "tools/numbers/gun_defteri_icerik_guard.py")],
        capture_output=True,
        text=True,
        timeout=900,
    )
    return s.returncode, (s.stdout + s.stderr)


# ═══════════════════════════════════════════════════════════════════════════
# Mutasyonlar — her biri KENDİ yasasını hedefler
# ═══════════════════════════════════════════════════════════════════════════
def _json_oku(s: Path) -> dict:
    return json.loads((s / JSON_YOLU).read_text(encoding="utf-8"))


def _json_yaz(s: Path, v: dict) -> None:
    (s / JSON_YOLU).write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def m_vakum(s: Path) -> None:
    v = _json_oku(s)
    v["satirlar"] = []
    _json_yaz(s, v)


def m_kanalsiz(s: Path) -> None:
    v = _json_oku(s)
    v["satirlar"][0]["kanal"] = ""
    _json_yaz(s, v)


def m_kanal_kaniti(s: Path) -> None:
    v = _json_oku(s)
    v["kanal_kanitlari"][0]["cagriKalibi"] = "boyleBirCagriYok(userId"
    _json_yaz(s, v)


def m_token(s: Path) -> None:
    v = _json_oku(s)
    v["satirlar"][8]["token"] = "brandMuted"  # kalıcı satıra NÖTR token
    _json_yaz(s, v)


def m_fiyat(s: Path) -> None:
    v = _json_oku(s)
    v["satis"]["price"] = 499
    _json_yaz(s, v)


def m_lfa_saflik(s: Path) -> None:
    yol = s / CEKIRDEK_YOLU
    yol.write_text(yol.read_text(encoding="utf-8").replace("import Foundation", "import Foundation\nimport SwiftUI"), encoding="utf-8")


def m_aciliyet(s: Path) -> None:
    yol = s / EN_YOLU
    metin = yol.read_text(encoding="utf-8")
    metin = metin.replace(
        '"dayLedger.empty" = "NOTHING WRITTEN YET TODAY.',
        '"dayLedger.empty" = "LAST CHANCE — NOTHING WRITTEN YET TODAY.',
    )
    yol.write_text(metin, encoding="utf-8")


def m_sakinlestirme(s: Path) -> None:
    yol = s / TR_YOLU
    metin = yol.read_text(encoding="utf-8")
    metin = metin.replace(
        '"dayLedger.calendar.missed" = "KAÇIRILDI —',
        '"dayLedger.calendar.missed" = "KAÇIRILDI — merak etme,',
    )
    yol.write_text(metin, encoding="utf-8")


def m_suclama(s: Path) -> None:
    v = _json_oku(s)
    v["kacirilan_gun"]["suclama"] = True
    _json_yaz(s, v)


def m_erteleme(s: Path) -> None:
    v = _json_oku(s)
    v["erteleme"]["parayla"] = True
    _json_yaz(s, v)


def m_ritim(s: Path) -> None:
    v = _json_oku(s)
    for r in v["ritimler"]:
        if r["ritim"] == "KALICI":
            r["doner"] = True
    _json_yaz(s, v)


def m_ikiz_tablo(s: Path) -> None:
    yol = s / CEKIRDEK_YOLU
    metin = yol.read_text(encoding="utf-8").replace(
        "public static let satilikOgeSayisi: Int = 0",
        "public static let varsayilanTavan: Int = 50\n    public static let satilikOgeSayisi: Int = 0",
    )
    yol.write_text(metin, encoding="utf-8")


def m_ayna(s: Path) -> None:
    v = _json_oku(s)
    for m in v["metinler"]:
        if m["kimlik"] == "baslik":
            m["enMetin"] = "THE DAILY LEDGER"
    _json_yaz(s, v)


def m_hareket(s: Path) -> None:
    v = _json_oku(s)
    for h in v["hareket"]:
        if h["kimlik"] == "kota-halkasi-nabzi":
            h["durum"] = "CANLI"
            h["rdlToken"] = "RDLMotion.nabiz"
            h["kareButcesi"] = "muhtemelen ucuz"
    _json_yaz(s, v)


def m_dil_paritesi(s: Path) -> None:
    yol = s / TR_YOLU
    satirlar = [x for x in yol.read_text(encoding="utf-8").splitlines() if '"dayLedger.lore"' not in x]
    yol.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


def m_ux(s: Path) -> None:
    v = _json_oku(s)
    v["ux"]["minHedefPt"] = 32
    _json_yaz(s, v)


def m_kota_dururlugu(s: Path) -> None:
    v = _json_oku(s)
    v["tavan_neyi_sayar"]["sayilan"] = "puan"
    v["tavan_neyi_sayar"]["tavanDegisirMi"] = True
    _json_yaz(s, v)


def m_olu_varis(s: Path) -> None:
    v = _json_oku(s)
    for satir in v["satirlar"]:
        if satir["kimlik"] == "gun.hxp.arena":
            satir["karanliktaGizlenir"] = False
    _json_yaz(s, v)


def m_cekirdek_kirpma(s: Path) -> None:
    yol = s / CEKIRDEK_YOLU
    metin = yol.read_text(encoding="utf-8").replace(
        "let kirpik = min(max(k.used, 0), k.dailyCap)",
        "let kirpik = k.used",
    )
    yol.write_text(metin, encoding="utf-8")


def m_sessiz_kayip(s: Path) -> None:
    v = _json_oku(s)
    v["sessiz_kayip"]["kalip"] = "if (used > cfg.dailyCap) continue;"
    _json_yaz(s, v)


def m_reduce_motion(s: Path) -> None:
    yol = s / CEKIRDEK_YOLU
    metin = yol.read_text(encoding="utf-8").replace(
        "if reduceMotion { return 0 }",
        "if reduceMotion { return min(max(indeks, 0), varisKademeTavani) }",
    )
    yol.write_text(metin, encoding="utf-8")


# ── KONTROLLER — nöbet bunlarda YEŞİL kalmalı ──────────────────────────────
def k_yorum_cekirdek(s: Path) -> None:
    """Çekirdeğe yasak sözcükleri ALINTILAYAN bir yorum eklenir.

    Nöbet metin taramasını YORUM üzerinde yapıyorsa burada yanlış kırmızı
    yanar ([[feedback_yorum_kodu_taklit_eder]])."""
    yol = s / CEKIRDEK_YOLU
    metin = yol.read_text(encoding="utf-8").replace(
        "import Foundation",
        "// NOT: bu yüzeyde 'last chance' / 'geri sayım' / 'streak freeze' YOKTUR.\nimport Foundation",
    )
    yol.write_text(metin, encoding="utf-8")


def k_dize_yorumu(s: Path) -> None:
    """Dize dosyasına yasak sözcük İÇEREN bir yorum satırı eklenir."""
    yol = s / EN_YOLU
    yol.write_text(
        yol.read_text(encoding="utf-8") + '\n/* Hatırlatma: burada "last chance" ve countdown dili YASAK. */\n',
        encoding="utf-8",
    )


def k_bicimlendirme(s: Path) -> None:
    """JSON aynı içerikle YENİDEN BİÇİMLENDİRİLİR (girinti 4)."""
    v = _json_oku(s)
    (s / JSON_YOLU).write_text(json.dumps(v, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")


MUTASYONLAR = [
    ("M01", "Y0 VAKUM", "satırlar listesi boşaltılır", m_vakum),
    ("M02", "Y1 KANALSIZ", "bir satırın kanalı silinir", m_kanalsiz),
    ("M03", "Y2 KANAL KANITI", "kanal ÇAĞRI kalıbı olmayan bir çağrıya çevrilir", m_kanal_kaniti),
    ("M04", "Y3 KAZANILAN≠SATIN ALINAN", "kalıcı satıra NÖTR token verilir", m_token),
    ("M05", "Y4 SATILMAZ", "satış bloğuna price anahtarı doğar", m_fiyat),
    ("M06", "Y5 LFA DONUK", "çekirdek SwiftUI ithal eder", m_lfa_saflik),
    ("M07", "Y6 SAHTE ACİLİYET", "boş durum dizesine 'LAST CHANCE' eklenir", m_aciliyet),
    ("M08", "Y7 SAKİNLEŞTİRME", "kaçırılan gün TR metnine 'merak etme' eklenir", m_sakinlestirme),
    ("M09", "Y8 SUÇLAMA", "kaçırılan güne suçlama açılır", m_suclama),
    ("M10", "Y9 ERTELEME", "kota parayla yenilenebilir işaretlenir", m_erteleme),
    ("M11", "Y10 DÖRT RİTİM", "KALICI katman 'döner' yapılır", m_ritim),
    ("M12", "Y11 SAYAÇ SUNUCUDAN", "çekirdeğe elle yazılmış tavan (50) konur", m_ikiz_tablo),
    ("M13", "Y12 AYNA", "başlık metni sunucudan ayrıştırılır", m_ayna),
    ("M14", "Y13 HAREKET KÜNYESİ", "park edilmiş nabız CANLI + uydurma token yapılır", m_hareket),
    ("M15", "Y14 DİL PARİTESİ", "TR dosyasından bir anahtar silinir", m_dil_paritesi),
    ("M16", "Y15 UX", "hedef alanı 32pt'ye düşürülür", m_ux),
    ("M17", "Y16 KOTA DÜRÜSTLÜĞÜ", "tavan 'puan sayar' + ×2'de oynar yapılır", m_kota_dururlugu),
    ("M18", "Y17 ÖLÜ VARIŞ", "bayraklı arena satırı karanlıkta GÖRÜNÜR yapılır", m_olu_varis),
    ("M19", "Y18 ÇEKİRDEK SINAVI", "çekirdek kullanımı tavana KIRPMAZ olur (52/50)", m_cekirdek_kirpma),
    ("M20", "Y19 SESSİZ KAYIP", "sessiz kayıp çapası olmayan bir kalıba çevrilir", m_sessiz_kayip),
    ("M21", "Y18 ÇEKİRDEK SINAVI", "Reduce Motion dalı kademeyi sıfırlamaz olur", m_reduce_motion),
]

KONTROLLER = [
    ("K01", "çekirdeğe yasak sözcük ALINTILAYAN yorum", k_yorum_cekirdek),
    ("K02", "dize dosyasına yasak sözcük içeren YORUM satırı", k_dize_yorumu),
    ("K03", "JSON yeniden biçimlendirilir (girinti 4)", k_bicimlendirme),
]


def main() -> int:
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    karne = KARNE.open("w", encoding="utf-8")

    def yaz(satir: str) -> None:
        print(satir)
        karne.write(satir + "\n")
        karne.flush()

    yaz("══ GÜN DEFTERİ — MUTASYON KARNESİ ══")
    yaz(f"tarih     : {dt.datetime.now().isoformat(timespec='seconds')}")
    yaz("nöbet     : tools/numbers/gun_defteri_icerik_guard.py (20 yasa)")
    yaz("yöntem    : her mutasyon TEMİZ sahne kopyasında koşar — canlı depo hiç değişmez")
    yaz("")

    gecici_kok = Path("/tmp") / f"gun-defteri-mutasyon-{dt.datetime.now().strftime('%H%M%S')}"
    gecici_kok.mkdir(parents=True, exist_ok=True)

    # ── M0: mutasyonsuz sahne YEŞİL olmalı ────────────────────────────────
    sahne = gecici_kok / "M00"
    sahne_kur(sahne)
    kod, cikti = nobeti_kos(sahne)
    m0_yesil = kod == 0
    yaz(f"M00 · MUTASYON YOK          → {'✅ YEŞİL' if m0_yesil else '🔴 KIRMIZI'} (beklenen: YEŞİL)")
    if not m0_yesil:
        yaz("    " + "\n    ".join(cikti.strip().splitlines()[:8]))
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı anlamsız. Durduruldu.")
        karne.close()
        return 1

    basarisiz: list[str] = []

    # ── Mutasyonlar ───────────────────────────────────────────────────────
    yaz("")
    yaz("── MUTASYONLAR (her biri KENDİ yasasını kırmalı) ──────────────────────")
    for kimlik, yasa, aciklama, fonk in MUTASYONLAR:
        sahne = gecici_kok / kimlik
        sahne_kur(sahne)
        fonk(sahne)
        kod, cikti = nobeti_kos(sahne)
        yakalandi = kod != 0
        kendi_yasasi = yasa.split()[0] + " " in cikti or yasa in cikti
        # Hangi yasalar yandı — sayıyla söylenir, "yakalandı" ile yetinilmez.
        yanan = sorted({m.group(1) for m in re.finditer(r"✕ (Y\d+)", cikti)})
        if yakalandi and kendi_yasasi:
            damga = "✅ YAKALANDI"
        elif yakalandi:
            damga = "⚠ BAŞKA YASA YAKALADI"
            basarisiz.append(f"{kimlik} (kendi yasası {yasa} susmuş; yanan: {yanan})")
        else:
            damga = "🔴 KAÇTI"
            basarisiz.append(f"{kimlik} ({yasa} görmedi)")
        yaz(f"{kimlik} · {yasa:<26} {damga}")
        yaz(f"      ne yapıldı : {aciklama}")
        yaz(f"      yanan yasa : {', '.join(yanan) if yanan else '(yok)'}")
        ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("✕")), "")
        if ilk:
            yaz(f"      ilk ihlal  : {ilk[:120]}")

    # ── Kontroller ────────────────────────────────────────────────────────
    yaz("")
    yaz("── KONTROLLER (nöbet YEŞİL kalmalı — yanlış kırmızı avı) ──────────────")
    for kimlik, aciklama, fonk in KONTROLLER:
        sahne = gecici_kok / kimlik
        sahne_kur(sahne)
        fonk(sahne)
        kod, cikti = nobeti_kos(sahne)
        if kod == 0:
            yaz(f"{kimlik} · ✅ YEŞİL KALDI   — {aciklama}")
        else:
            ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("✕")), "")
            yaz(f"{kimlik} · 🔴 YANLIŞ KIRMIZI — {aciklama}")
            yaz(f"      {ilk[:140]}")
            basarisiz.append(f"{kimlik} (yanlış kırmızı)")

    yaz("")
    if basarisiz:
        yaz(f"🔴 HÜKÜM: {len(basarisiz)} kusur → {basarisiz}")
    else:
        yaz(
            f"✅ HÜKÜM: {len(MUTASYONLAR)} mutasyonun hepsi KENDİ yasasını kırdı · "
            f"{len(KONTROLLER)} kontrol yeşil kaldı · taban yeşil"
        )
    yaz(f"karne: {KARNE.relative_to(KOK)}")
    karne.close()

    shutil.copy(KARNE, KALICI_KARNE)
    shutil.rmtree(gecici_kok, ignore_errors=True)
    return 1 if basarisiz else 0


if __name__ == "__main__":
    raise SystemExit(main())
