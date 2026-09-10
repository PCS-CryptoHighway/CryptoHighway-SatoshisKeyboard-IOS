#!/usr/bin/env python3
"""
ÜÇ DUYU NÖBETİ — kazanım ANI göz + kulak + dokunuş taşır (2026-09-10)

═══ KURAL ═══════════════════════════════════════════════════════════════════
`anatomi-tuvali/SPEC.md §6.4`: *"Üç duyu kuralı: göz + kulak + dokunuş aynı
koşuldan doğar."* Bir kazanım törenini yalnız GÖZ yaşıyorsa o tören yarımdır.

═══ NİYE BÖYLE YAZILDI — bir yanlış teşhisin dersi ══════════════════════════
İlk plan `KokenMuhru`ya (kazanım mührü, envanter satırındaki brandGold rozet)
ses+haptik eklemekti: "mühür sessiz basılıyor". Ölçüm bunu ÇÜRÜTTÜ:
  · mühür bir DURUM işaretidir, bir OLAY değil — üretim ajanının kendi speci
    de öyle diyor: *"satır zaten listenin kendi varışıyla gelir, mühür onunla"*
  · onu KAZANDIRAN olay `LFAOmegatsuResultHost`ta yaşıyor ve orada
    12 ses + 21 haptik çağrısı var — olay ZATEN üç duyulu
  · liste hücresine `onAppear` sesi koymak her kaydırmada çalar: kayıtlı
    kural *"izole ses = gürültü"*
Yani kural doğruydu, hedef yanlıştı. Nöbet OLAY yüzeylerini sınar, durum
işaretlerini değil.

═══ YASALAR ══════════════════════════════════════════════════════════════
  Y1  `*Host.swift` dosyası `Color.brandGold` ÇİZİYORSA (= bir kazanım
      sunuyorsa) hem ses (`playEnhanced(` ya da `SFXManager.shared.play`)
      hem dokunuş (`haptic`) çağrısı taşımalı. Yorumlar AYIKLANIR.
  Y2  Kapsam ÖLÇÜLÜR: kaç host tarandı, kaçı kazanım sunuyor. Sıfır kazanım
      host'u = vakum, "temiz" değil.
  Y3  brandGold çizmeyen host (yükleme, deep-link, karşılama) kapsam DIŞI ve
      öyle SAYILIR — susarak değil, sınıflandırılarak.

⚠ Sınır YAZILI: bu nöbet "aynı KOŞULDAN doğar" cümlesinin ikinci yarısını
ölçmez — ses ile haptiğin aynı `if`/`onChange` içinde olduğunu değil,
dosyada VAR olduğunu sınar. Blok düzeyi eşleşme ayrı bir kalemdir.
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(KOK, "CryptoHighway")

# 🔴 İLK DESEN GEVŞEKTİ VE MUTASYON YAKALADI (2026-09-10): `play[A-Za-z]*\(`
# yeniden adlandırılmış `playEnhancedSESSIZ(`i de "ses" sayıyordu — var olmayan
# bir metot nöbeti geçiriyordu. Desen ÖLÇÜLEN metot adlarına çivilendi
# (`SFXManager` dış yüzeyi: playEnhanced · play · haptic). Yeni metot
# eklenirse buraya da eklenir; sezgi değil sözlük.
# Sözlük `Service/SFXManager.swift`ten ÖLÇÜLDÜ: haptic · play · playAttackThrottled
# · playEnhanced · playEquip. `play` tek başına yetmez: `playEquip(` bir törenin
# tek sesi olabilir ve `play\s*\(` onu görmez.
SES = re.compile(r"\bSFXManager\.shared\.(playEnhanced|playEquip|playAttackThrottled|play)\s*\(")
HAPTIK = re.compile(r"\bhaptic(Feedback)?\s*\(|haptic:\s*\.")
# 🔴 İLK ÇAPA DARDI VE EN ÖNEMLİ TÖRENİ KAÇIRDI (2026-09-10). Yalnız
# `brandGold` arıyordu; drop töreni (`LFAOmegatsuResultHost`, 12 ses + 21
# haptik) kodda `tierAncient` ve `brandAmber` kullanıyor, `brandGold`u yalnız
# YORUMDA anıyor — yorum ayıklanınca "altın çizmiyor" diye KAPSAM DIŞI kaldı.
# Nöbet en kazanımlı ekranı sınamıyordu ve yeşil yanıyordu.
# Sözlük ÖLÇÜLDÜ (`Extensions&Enums/Color.swift`): kazanım/forge kademeleri
# brandGold · tierAncient · tierParagon · tierPrimal · tierUltimate.
# ⚠ tierBasic/tierPremium/tierPro ABONELİK kademeleridir — SATIN ALMA yüzeyi,
# kazanım değil; altın yasası gereği kapsama GİREMEZLER. brandAmber uyarı
# aksanıdır, kazanım değil.
ALTIN = re.compile(r"\.(brandGold|tierAncient|tierParagon|tierPrimal|tierUltimate)\b")


def yorumsuz(kod: str) -> str:
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    return re.sub(r"//[^\n]*", "", kod)


def hostlar():
    for kok, _, dosyalar in os.walk(KAYNAK):
        for ad in dosyalar:
            if ad.endswith("Host.swift"):
                yield os.path.join(kok, ad)


def main() -> int:
    taranan, kazanim, ihlal, disi = 0, 0, [], []
    for yol in sorted(hostlar()):
        taranan += 1
        kod = yorumsuz(open(yol, encoding="utf-8", errors="replace").read())
        rel = os.path.relpath(yol, KAYNAK)
        if not ALTIN.search(kod):
            disi.append(rel)
            continue
        kazanim += 1
        ses, hap = bool(SES.search(kod)), bool(HAPTIK.search(kod))
        if not (ses and hap):
            eksik = [a for a, v in (("SES", ses), ("DOKUNUŞ", hap)) if not v]
            ihlal.append("Y1 %s brandGold çiziyor ama %s YOK — kazanım yalnız gözle yaşanıyor"
                         % (rel, "+".join(eksik)))

    if taranan == 0 or kazanim == 0:
        print("🔴 VAKUM: %d host tarandı, %d kazanım sunuyor — ölçüm yok." % (taranan, kazanim))
        return 1
    if ihlal:
        print("🔴 ÜÇ DUYU: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ ÜÇ DUYU — %d host tarandı · %d kazanım sunuyor, hepsi ses+dokunuş taşıyor · "
          "%d kapsam dışı (altın çizmiyor: %s)"
          % (taranan, kazanim, len(disi), ", ".join(os.path.basename(d).replace(".swift", "") for d in disi)))
    return 0


sys.exit(main())
