"""
MUTASYON SINAVI — en_cogul_guard.py (iOS Blok 156, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Yeşil kalması gerekenler (`yasa=None`) nöbetin
fiil / sıra-sayı / yorum / veri satırına takılmadığını ölçer.

⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
⚠ Koşarken aynı ağaçta düzenleme ya da derleme yapma: mutant okunur.
"""
from __future__ import annotations

import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
YER = UYG / "Localization"
NOBET = Path(__file__).with_name("en_cogul_guard.py")
ISTISNA = Path(__file__).with_name("en_cogul_istisna.txt")
BUYUK_TABAN = Path(__file__).with_name("en_cogul_buyuk_taban.txt")
L_EN = YER / "en.lproj" / "Localizable.strings"
L_TR = YER / "tr.lproj" / "Localizable.strings"
LSD_EN = YER / "en.lproj" / "Localizable.stringsdict"
MF_SD_EN = YER / "en.lproj" / "SKMergeFall.stringsdict"
MF_SD_TR = YER / "tr.lproj" / "SKMergeFall.stringsdict"
KANIT_SD_TR = YER / "tr.lproj" / "Kanit.stringsdict"
KANIT_EN = YER / "en.lproj" / "Kanit.strings"
SICIL_EN = YER / "en.lproj" / "Sicil.strings"
STREAK = UYG / "View" / "Main" / "Streak" / "StreakHubView.swift"
BTC_EKRAN = UYG / "SK" / "BtcFall" / "SKBtcFallEkrani.swift"
FOOTING_METIN = UYG / "Components" / "Footing" / "FootingMetin.swift"
AV = UYG / "Components" / "LFAGame" / "AvDefteri" / "AvDefteriCekirdegi.swift"
DERS_KARTI = UYG / "SK" / "Train" / "SKDersKarti.swift"
LEADER = UYG / "View" / "Main" / "LeaderBoard" / "LeaderBoard.swift"
RECORDHALL = UYG / "Components" / "RecordHall" / "RecordHallView.swift"
RECORDHALL_METIN = UYG / "Components" / "RecordHall" / "RecordHallMetin.swift"

MUTASYONLAR = [
    ("M1 yeni EN şablon tekilsiz doğar ('%d ghosts')", "E1", L_EN,
     '"highway.archive.waiting.one" = "1 reward still waiting";',
     '"highway.archive.waiting.one" = "1 reward still waiting";\n"m.test.ghosts" = "%d ghosts left";'),
    ("M2 stringsdict'e taşınan anahtar .strings'e geri döner (TR)", "E3", L_TR,
     '"highway.archive.waiting.one" =',
     '"road.break.days" = "%d gün.";\n"highway.archive.waiting.one" ='),
    ("M3 EN tekil biçim düşer ('1 merges')", "E2", MF_SD_EN,
     "\t\t\t<key>one</key>\n\t\t\t<string>%d merge</string>\n", ""),
    ("M4 TR'ye EN kopyası tekil biçim girer", "E2", MF_SD_TR,
     "\t\t\t<key>other</key>\n\t\t\t<string>%d birleşme</string>\n",
     "\t\t\t<key>one</key>\n\t\t\t<string>%d merge</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%d birleşme</string>\n"),
    ("M4b KARAR 114 b istisnası bayatlar (TR closeAll `one` düşer)", "E2", L_TR.with_suffix(".stringsdict"),
     "<key>one</key>\n\t\t\t<string>%d pozisyonunu güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.</string>\n", ""),
    ("M5 TR tablosunda anahtar eksik (TR oyuncusu ham anahtar görür)", "E2", KANIT_SD_TR,
     "<key>kanit.gilt.chains</key>", "<key>kanit.gilt.chainz</key>"),
    ("M6 çağrı çoğul yardımcısını atlar (String(format: t()))", "E4", BTC_EKRAN,
     'SKBtcFallMetin.cogul("btcfall.hud.counts", oyun.birlesme, oyun.dusus)',
     'String(format: SKBtcFallMetin.t("btcfall.hud.counts"), oyun.birlesme, oyun.dusus)'),
    ("M7 çağrı AppLocale.t ile okur", "E4", STREAK,
     'AppLocale.plural("road.break.days", brk.days)', 'AppLocale.t("road.break.days", brk.days)'),
    ("M8 EN yedeğe tekilsiz eski metin döner", "E5", FOOTING_METIN,
     '    static let tablo = "Footing"\n',
     '    static let tablo = "Footing"\n    static let ek: [String: String] = [\n        "footing.result.full": "Set. All %d pieces.",\n    ]\n'),
    ("M9 istisna bayatlar (metin değişti, istisna kaldı)", "E6", L_EN,
     '"inventory.filter.empty.title" = "No %@ items yet";', '"inventory.filter.empty.title" = "Nothing in %@ yet";'),
    ("M10 kardeş istisnasının tekil anahtarı silinir", "E6", L_EN,
     '"highway.archive.waiting.one" = "1 reward still waiting";\n', ""),
    ("M11 server istisnası Server aynası olmayan anahtara yazılır", "E6", ISTISNA,
     "inventory.filter.empty.title | Localizable | ad |", "inventory.filter.empty.title | Localizable | server |"),
    ("M12 istisna satırı biçimsiz", "E6", ISTISNA,
     "uyanis.sonuc.yuzdelik | SKUyanis | yuzde |", "uyanis.sonuc.yuzdelik | SKUyanis | yüzde |"),
    ("M13 Localizable stringsdict'in yarısı kaybolur (vakum)", "E7", LSD_EN,
     "<key>a11y.chains.of</key>", "<key>a11y.chains.of</key>"),
    # E8 (2026-11-01): büyük harfli etiket çoğulları dondurulmuş tabanda.
    ("M14 yeni BÜYÜK harf şablon tekilsiz doğar ('%2$@ ROUNDS')", "E8", L_EN,
     '"highway.archive.waiting.one" = "1 reward still waiting";',
     '"highway.archive.waiting.one" = "1 reward still waiting";\n"m.test.rounds" = "%1$@ CANDLES · %2$@ LAPS";'),
    # E8 triyajı (2026-11-01): çapa tabanda kalan ölü anahtar `boards.reward.places` (founder.stat.plays stringsdict'e taşındı).
    ("M15 taban satırı erir ama defterde kalır", "E8", YER / "en.lproj" / "ParallelLanes.strings",
     '"boards.reward.places" = "%d PLACES TO THE REWARD RANGE";', '"boards.reward.places" = "REWARD RANGE · %d AWAY";'),
    ("M16 taban satırı biçimsiz", "E8", BUYUK_TABAN,
     "ParallelLanes | boards.reward.places", "ParallelLanes boards.reward.places"),
    # P06 kapanış Z1 (2026-11-01): parçalı alım kart süresi Server çoğulu (`kart.yayma.<aralik>`), çoğul yolundan.
    ("M17 kart yayma süresi çoğul yolunu atlar (AppLocale.t)", "E4", DERS_KARTI,
     'case "1d": return AppLocale.plural("sk.train.kart.yayma.1d", p, y.parca)',
     'case "1d": return AppLocale.t("sk.train.kart.yayma.1d", p, y.parca)'),
    # E8 triyajı (2026-11-01): `sabit` istisnası kanıtsız olamaz; büyük harf çoğulu çoğul yolundan geçer.
    ("M18 sabit istisnası kanıtsız (dosya:satır yok)", "E6", ISTISNA,
     "tally.source.gild | Tally | sabit | ustaEsik 25 (IdentityAppearanceSlot.swift:116); çağrı TallySeridi.swift:325",
     "tally.source.gild | Tally | sabit | ustaEsik 25, hep böyle"),
    ("M19 büyük harf çoğulu çoğul yolunu atlar (lfa.rank.above.you)", "E4", LEADER,
     'Text(AppLocale.plural("lfa.rank.above.you", me.rank, me.score))',
     'Text(String(format: AppLocale.t("lfa.rank.above.you"), me.rank, me.score))'),
    # E9 (2026-11-02, KUYRUK-549): tabandaki ölü anahtar bir ekranda çağrılırsa kırmızı (önce stringsdict).
    ("M20 ölü taban anahtarı ekrana bağlanır (recordhall.day.chains)", "E9", RECORDHALL,
     'sayac: RecordHallMetin.tf("recordhall.pattern.empty.days.count", have))',
     'sayac: RecordHallMetin.tf("recordhall.day.chains", have))'),
    ("K4 EN yedek sözlük satırı çağrı sayılmaz (ölü anahtar)", None, RECORDHALL_METIN,
     '"recordhall.day.chains": "%d CHAINS",',
     '"recordhall.day.chains":   "%d CHAINS",'),
    ("K1 fiil yanlış pozitif değildir ('%@ holds')", None, KANIT_EN,
     '"kanit.title"', '"m.test.fiil" = "%@ holds the line";\n"kanit.title"'),
    ("K2 sıra-sayı yanlış pozitif değildir ('Tier %d rewards')", None, SICIL_EN,
     '"sicil.title"', '"m.test.sira" = "Tier %d rewards lock";\n"sicil.title"'),
    ("K3 anahtarı VERİ olarak taşıyan satır çağrı sayılmaz", None, AV,
     'anahtar: fark <= 0 ? "hunt.distance.inRange.board" : "hunt.distance.places")',
     'anahtar: fark <= 0 ? "hunt.distance.inRange.board" : "hunt.distance.places") // t("hunt.distance.places") değil'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def vakum_mutanti(ham: str) -> str:
    """M13: EN Localizable.stringsdict'ten Blok 156'nın 29 girişini sil (vakum)."""
    import re
    blok = ham.split("<!-- iOS Blok 156", 1)
    if len(blok) != 2:
        return ham
    return blok[0] + "</dict>\n</plist>\n" if re.search(r"</plist>\s*$", blok[1]) else ham


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        mutant = vakum_mutanti(ham) if ad.startswith("M13") else ham.replace(eski, yeni)
        try:
            yol.write_text(mutant, encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc == 1 and f"🔴 {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        if not tamam:
            print("   " + cikti.strip().replace("\n", "\n   ")[:600])
        kotu += 0 if tamam else 1
    rc, _ = kos()
    if rc != 0:
        print("🔴 son ağaç yeşil değil")
        kotu += 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
