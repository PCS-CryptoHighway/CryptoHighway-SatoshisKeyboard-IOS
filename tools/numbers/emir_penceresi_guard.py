#!/usr/bin/env python3
"""
EMİR PENCERESİ — İSTEMCİ İLE SUNUCU AYNI ŞEYİ Mİ SÖYLÜYOR (PK-compliance-31)

═══ KAPATILAN KUSUR ═══════════════════════════════════════════════════════
`PriceSheet` oyuncuya bir emir son-kullanma penceresi seçtiriyor (hazır
seçenekler + serbest `custom` tamburu). Sunucuda bu pencereleri TANIMLAYAN
hiçbir şey YOKTU: şema herhangi bir gelecek ISO tarihini kabul ediyordu.
Kanon 2026-09-07'de kuruldu (`emir-penceresi.ts`) — ama iki yüzeyin
AYRIŞMADIĞINI ölçen bir kapı olmadan kanon bir gün sessizce ikiye ayrılır.

Bu nöbet o kapıdır ve İKİ DEPOYU birden okur.

═══ NE ÖLÇÜLÜYOR ═════════════════════════════════════════════════════════
  K1 Tambur aralıkları sunucu tavanını AŞMAZ. İstemci 30g/23s/59d üretebilir;
     sunucu tavanı 31 gün. Tambur büyütülürse (ör. 0…60 gün) oyuncu, sunucunun
     REDDEDECEĞİ bir pencere seçebilir — emri kaydettiğini sanıp kaybeder.
     Bu tam olarak 2026-08'de yaşanan kusurun (`0/0/0` seçimi) büyük kardeşi.
  K2 En kısa seçilebilir pencere sunucunun alt sınırından KISA DEĞİL.
     Tambur dakika 0…59 ve 0/0/0 yasak ⇒ en kısa 1 dakika; sunucu da 1 dakika.
  K3 Hazır seçenekler (`ExpiryType`) sunucunun tanıdığı pencerelerle EŞLEŞİR.

⚠ NE ÖLÇMÜYOR — dürüstçe: bu nöbet METİN okur, çalışan uygulamayı değil.
İstemci tamburu okuyup başka bir tarih GÖNDERİRSE burası yeşil kalır; onu
sunucu şeması keser (`emir-penceresi.test.ts`). İki kapı çakışmaz, tamamlar
([[feedback_arac_kapsami]] — aracın kapsamı varlığından ayrıdır).

MUTASYON KANITI:
  MO1 tambur gün aralığı 0…60'a çıkar          → 🔴 K1
  MO2 sunucu tavanı düşürülür (kanon dosyası)   → 🔴 K1 (ayrışma iki yönlü)
  MO3 `ExpiryType`e sunucuda olmayan bir seçenek eklenir → 🔴 K3
  MO4 dedektör körleştirilir (kanon yolu bozulur) → 🔴 vakum
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
SUNUCU = ortak_kok("ev")
KANON = SUNUCU / "src/features/marketplace/deployment/emir-penceresi.ts"
SHEET = IOS_KOK / "CryptoHighway/NewComponents/Sheets/PriceSheet.swift"

# `ExpiryType` sabitleri ↔ sunucu penceresi (saniye). `never`/`custom` ayrı.
HAZIR = {
    "tenMin": 10 * 60,
    "oneHour": 60 * 60,
    "oneDay": 24 * 60 * 60,
    "threeDays": 3 * 24 * 60 * 60,
    "sevenDays": 7 * 24 * 60 * 60,
}


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(
        l for l in metin.split("\n")
        if not l.strip().startswith(("//", "///"))
    )


def main() -> int:
    hata = []

    # 🔴 VAKUM — iki dosya da okunabilmeli; biri yoksa kapı ÖLÇMEZ.
    for p, ad in ((KANON, "sunucu kanonu"), (SHEET, "PriceSheet")):
        if not p.exists():
            print(f"🔴 VAKUM: {ad} bulunamadı → {p}")
            print("   İki depo okunamadan 'ayrışma yok' denemez.")
            return 1
    if len(HAZIR) != 5:
        print(f"🔴 VAKUM: hazır pencere sözlüğü {len(HAZIR)}/5 — kapı ölçmüyor")
        return 1

    kanon = KANON.read_text(encoding="utf-8")
    sheet = yorumsuz(SHEET.read_text(encoding="utf-8"))

    def sunucu_sabiti(ad):
        m = re.search(r"export const %s\s*=\s*([^;]+);" % re.escape(ad), kanon)
        if not m:
            return None
        ifade = m.group(1).split("//")[0].strip()
        if not re.fullmatch(r"[\d\s*+]+", ifade):
            return None
        return eval(ifade)  # yalnız rakam ve * + — desen yukarıda kısıtlı

    max_sn = sunucu_sabiti("EMIR_PENCERESI_MAX_SN")
    min_sn = sunucu_sabiti("EMIR_PENCERESI_MIN_SN")
    if max_sn is None or min_sn is None:
        print("🔴 VAKUM: sunucu sınırları okunamadı — sabit adı değişmiş olabilir")
        return 1

    # ── K1 · tambur aralıkları sunucu tavanını aşmıyor ────────────────────
    tambur = {}
    for birim, desen in (("gun", r"items:\s*Array\(0\.\.\.(\d+)\),\s*\n\s*unit:\s*\"days\""),
                         ("saat", r"items:\s*Array\(0\.\.\.(\d+)\),\s*\n\s*unit:\s*\"hrs\""),
                         ("dakika", r"items:\s*Array\(0\.\.\.(\d+)\),\s*\n\s*unit:\s*\"min\"")):
        m = re.search(desen, sheet)
        if not m:
            hata.append(f"K1 VAKUM: `{birim}` tamburu bulunamadı — desen bayatlamış olabilir")
        else:
            tambur[birim] = int(m.group(1))

    if len(tambur) == 3:
        en_uzun = tambur["gun"] * 86400 + tambur["saat"] * 3600 + tambur["dakika"] * 60
        if en_uzun > max_sn:
            hata.append(
                f"K1 AYRIŞMA: istemci {en_uzun}s pencere ürettirebiliyor, sunucu tavanı "
                f"{max_sn}s. Oyuncu emri KAYDETTİĞİNİ sanıp reddedilir — sessiz kayıp."
            )
        # K2 · en kısa seçilebilir (0/0/0 yasak ⇒ 1 dakika)
        if tambur["dakika"] >= 1 and min_sn > 60:
            hata.append(
                f"K2 AYRIŞMA: istemci 1 dakikalık pencere seçtirebiliyor ama sunucu "
                f"alt sınırı {min_sn}s — oyuncunun seçebildiği bir pencere REDDEDİLİR."
            )

    # ── K3 · hazır seçenekler eşleşiyor ───────────────────────────────────
    m = re.search(r"enum ExpiryType: String, CaseIterable \{([\s\S]*?)\n\s*\}", sheet)
    if not m:
        hata.append("K3 VAKUM: `ExpiryType` bulunamadı — sheet yeniden yazılmış olabilir")
    else:
        durumlar = set(re.findall(r"case\s+(\w+)\s*=", m.group(1)))
        beklenen = set(HAZIR) | {"never", "custom"}
        fazla = durumlar - beklenen
        eksik = beklenen - durumlar
        if fazla:
            hata.append(
                f"K3 AYRIŞMA: `ExpiryType`te sunucunun TANIMADIĞI seçenek(ler): "
                f"{sorted(fazla)}. Yeni bir pencere iki yerde birden doğmalı."
            )
        if eksik:
            hata.append(f"K3 AYRIŞMA: `ExpiryType`ten düşen seçenek(ler): {sorted(eksik)}")

    if hata:
        print("🔴 EMİR PENCERESİ AYRIŞMASI — %d KUSUR" % len(hata))
        for h in hata:
            print(f"   · {h}")
        print("\n   İstemci ile sunucu aynı pencereyi başka türlü tanımlarsa,")
        print("   oyuncu emrini kaydettiğini sanıp KAYBEDER.")
        return 1

    print(
        "✅ emir penceresi hizalı — tambur %dg/%ds/%dd ≤ sunucu tavanı %d gün · "
        "%d hazır seçenek + never + custom"
        % (tambur.get("gun", 0), tambur.get("saat", 0), tambur.get("dakika", 0),
           max_sn // 86400, len(HAZIR))
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
