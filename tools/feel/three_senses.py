#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÜÇ-DUYU DOKTORU — her ses çağrısının haptik eşliği var mı, yoksa NEDEN yok.

    python3 tools/feel/three_senses.py            # rapor
    python3 tools/feel/three_senses.py --strict   # yeni istisna varsa exit 1

═══════════════════════════════════════════════════════════════════════════════
NEDEN VAR (2026-08-17)

Plan `KATMAN 1.5 §3 (c)` kalemini *"üç-duyu tek tablosu + uyum turu"* diye AÇIK
taşıyordu. Tablo çıkarıldı ve **borç bulunamadı**: 208 ses çağrısının uyumu
zaten tamdı. Ama asıl bulgu tabloda değil, TABLOYU ÇIKARMA DENEMESİNDEYDİ —

🔴 **NAİF GREP BU KALEMDE DÖRT KEZ YANILTTI.** `playEnhanced(...)` çağrılarını
"haptic: parametresi var mı" diye taramak **107 sahte boşluk** üretti. Çünkü
haptik bu depoda ALTI ayrı yoldan gelebiliyor:

  1. `playEnhanced(x, haptic: .y)`          — aynı çağrıda
  2. `playEnhanced(x, haptic: kosul ? a : b)` — ternary (regex'i kaçırır)
  3. bir SONRAKİ satırda `HapticManager.fire(.heavy)`
  4. adlandırılmış yardımcı: `signatureHaptic(for: line)`
  5. buton sarmalayıcısı: `NewActionButton(emitDefaultHaptic: true)`
  6. AYRI bir döngüde, saniyeler sonra: Primal zirvesinde
     `for i in 1...5 { asyncAfter(1.5 + i*0.3) { UIImpactFeedbackGenerator... } }`

(6) tek başına pencereli taramayı bile yanıltır — bu yüzden aşağıdaki tarama
**dosya-içi bağlam** kullanır, tek satır değil.

Bu alet o denemenin kalıcı hâlidir: bir sonraki tur aynı sahte 107'yi yeniden
keşfetmesin ve GERÇEK bir gerileme olduğunda sussun diye. `strings_doctor`
neyse bu da odur — denetim değil CIRCIR.

═══════════════════════════════════════════════════════════════════════════════
NE **DEĞİL**

Bu alet "her sese haptik" demez. Söylemesi yanlış olurdu ve RDL bunu açıkça
yasaklıyor: **ŞERİT katmanı (tab bar / navigatör) titremez.** Sekme sesi
haptiksizdir ve öyle KALMALIDIR. Alet yalnız şunu sorar:

    "Haptiksiz bir ses çağrısı EKLENDİ mi ve gerekçesi YAZILDI mı?"

Gerekçe `three_senses_allow.txt`e yazılır. Boş gerekçe kabul edilmez.

İZİN BİÇİMİ (üç parça, satır numarası YOK):

    <dosya yolu> | <ses çağrısının kendisi> | gerekçe

⚠ DÜRÜST SINIR: anahtar imza-tabanlı olduğu için AYNI dosyadaki BİREBİR AYNI
çağrı tek anahtara iner. Yani `TerminalMerchantsCard`taki iki `.tab` çağrısı
tek satırla kapanır — ve o dosyaya eklenecek ÜÇÜNCÜ bir aynı çağrı da sessizce
kapsanır. Bu bilinçli bir takas: satır-tabanlı anahtar iki turda iki kez
bayatladı (yorum eklemek bile kaydırıyordu) ve sürekli yanlış-sebeple kırılan
bir kapı, görmezden gelinen bir kapıya dönüşür. Hassasiyetten bir tutam verip
SAĞLAMLIK alındı.
"""

import io
import os
import re
import sys

KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "CryptoHighway")
IZIN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "three_senses_allow.txt")

# 🔴 KÖR NOKTA KAPANDI (2026-08-17): regex yalnız `play(` ve `playEnhanced(`
# arıyordu; `SFXManager` DÖRT ayrı çalma ailesi sunuyor ve alet ikisini HİÇ
# görmüyordu — en çok da `playAttackThrottled`ı, yani OYUNUN EN SIK ÇALAN SESİNİ
# (tap yolu). V12 landing'inde yakalandı: yeni bir ses çağrısı eklendi ama sayı
# 208'de KALDI. Ölçemediği şeyi ölçtüğünü sanan alet, en tehlikeli alettir.
SES = re.compile(r"SFXManager\.shared\.play\w*\(")

# Haptiğin gelebileceği ALTI yol (yukarıdaki gerekçede sayıldı).
HAPTIK = re.compile(
    r"haptic:"                                   # 1 + 2 (ternary dâhil)
    r"|HapticManager\.fire"                      # 3
    r"|hapticFeedback\("                         # 3
    r"|signatureHaptic\("                        # 4
    r"|emitDefaultHaptic:\s*true"                # 5
    r"|UIImpactFeedbackGenerator"                # 6
    r"|UINotificationFeedbackGenerator"          # 6
    r"|SFXManager\.shared\.haptic\("
    # 7 — ÖNCEDEN YARATILMIŞ generator ÖRNEĞİ üzerinden çağrı. 2026-08-17'de
    #     bulundu: `haptic.impactOccurred()` · `heavyHaptic` · `lightFeedback` ·
    #     `heavyFeedback`. Tip adını (UIImpact...) aramak YETMİYOR çünkü
    #     örnek başka yerde kurulup burada YALNIZ çağrılıyor.
    r"|\.impactOccurred\(|\.notificationOccurred\(|\.selectionChanged\("
    # 8 — HAPTİĞİ KENDİ İÇİNDE TAŞIYAN ses API'si: `playEquip` tier'a göre
    #     yükselen seremoni çalıyor (Standard klik → Primal "üçlü titreşim
    #     kaskadı"). Çağrı yerinde ayrı haptik BEKLENMEZ.
    r"|SFXManager\.shared\.playEquip\("
)

# Pencere DEĞİL, BLOK: ses çağrısını çevreleyen kapanış/fonksiyon gövdesi
# kabaca ±BAGLAM satırdır. Primal kaskadı (6) bu yüzden geniş tutuldu.
BAGLAM = 24


def kod_satirlari(metin):
    """Yorumlar ölçüme girmez: bu depo kararlarını yorumda uzun uzun yazıyor ve
    o yorumlar haptik çağrılarını ALINTILIYOR (bkz. TerminalActionPanel:37-38).
    Yorumu kanıt saymak, olmayan bir haptiği var göstermek olurdu."""
    out = []
    for l in metin.split("\n"):
        t = l.strip()
        out.append("" if (t.startswith("//") or t.startswith("*") or t.startswith("/*")) else l)
    return out


# ── İZİN ANAHTARI: dosya + ÇAĞRININ KENDİSİ, satır numarası DEĞİL.
#
# 🔴 İLK TASARIM SATIR NUMARASINA ÇİVİLİYDİ VE İKİ TURDA İKİ KEZ BAYATLADI
# (2026-08-17): yalnızca bir YORUM eklemek `LFAPlayView`in satırlarını kaydırdı,
# izin satırı geçersizleşti, kapı kırıldı. Kapı doğru şeyi söylüyordu ama
# YANLIŞ SEBEPLE — ve böyle bir kapı zamanla "görmezden gelinen kapı" olur.
# Anahtar artık taşınmaya dayanıklı: aynı dosyada aynı ses çağrısı.
def izin_anahtari(rel_yol, cagri_metni):
    return f"{rel_yol}|{cagri_metni.strip()}"


def izinleri_oku():
    izin = {}
    if not os.path.exists(IZIN):
        return izin
    for satir in io.open(IZIN, encoding="utf-8"):
        s = satir.strip()
        if not s or s.startswith("#"):
            continue
        # Biçim: <dosya> | <çağrı> | gerekçe   (üç parça)
        parcalar = [p.strip() for p in s.split("|")]
        if len(parcalar) < 3:
            continue
        yol, cagri, gerekce = parcalar[0], parcalar[1], "|".join(parcalar[2:]).strip()
        if not gerekce:
            continue
        izin[izin_anahtari(yol, cagri)] = gerekce
    return izin


def tara():
    sesli = 0
    hapticsiz = []
    for d, _, fs in os.walk(KOK):
        for f in sorted(fs):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(d, f)
            satirlar = kod_satirlari(io.open(p, encoding="utf-8").read())
            for i, l in enumerate(satirlar):
                if not SES.search(l):
                    continue
                sesli += 1
                blok = "\n".join(satirlar[max(0, i - BAGLAM):i + BAGLAM + 1])
                if not HAPTIK.search(blok):
                    rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
                    cagri = l.strip()
                    # (anahtar, gösterilecek konum, çağrı metni)
                    hapticsiz.append((izin_anahtari(rel, cagri), f"{rel}:{i + 1}", cagri[:78]))
    return sesli, hapticsiz


# ── SINIF 2: ömür döngüsü. §4.14.D'nin adıyla verdiği otomatik kapı:
#    "repeatForever ⇒ aynı dosyada onDisappear var mı".
#    Gerekçe [[feedback-animation-lifecycle]]: onDisappear'sız sonsuz animasyon
#    ekrandan çıktıktan sonra da dönmeye devam eder — görünmeyen pil vergisi.
def omur_dongusu():
    kirik, saglam = [], []
    for d, _, fs in os.walk(KOK):
        for f in sorted(fs):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(d, f)
            tam = "\n".join(kod_satirlari(io.open(p, encoding="utf-8").read()))
            n = len(re.findall(r"repeatForever", tam))
            if not n:
                continue
            rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
            (saglam if "onDisappear" in tam else kirik).append((rel, n))
    return saglam, kirik


# ── SINIF 3: IŞIK sütunu — BİLGİ, kapı DEĞİL.
#    "Görsel var mı" mekanik olarak kesin cevaplanamaz (her SwiftUI değişikliği
#    bir şeyi görsel olarak oynatır). O yüzden bu sütun RAPORLANIR, build
#    KIRMAZ — ölçemediğim şeye kapı koymak, kapıyı değersizleştirir.
GORSEL = re.compile(
    r"withAnimation|showInAppToast|RealizePop|realizePop|Celebration"
    r"|Overlay|Popup|doctrineStrike|NotificationCenter\.default\.post"
)


def isik_sutunu():
    ile, ilesiz = 0, []
    for d, _, fs in os.walk(KOK):
        for f in sorted(fs):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(d, f)
            satirlar = kod_satirlari(io.open(p, encoding="utf-8").read())
            for i, l in enumerate(satirlar):
                if not SES.search(l):
                    continue
                blok = "\n".join(satirlar[max(0, i - BAGLAM):i + BAGLAM + 1])
                if GORSEL.search(blok):
                    ile += 1
                else:
                    rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
                    ilesiz.append(f"{rel}:{i + 1}")
    return ile, ilesiz


def main():
    strict = "--strict" in sys.argv
    sesli, hapticsiz = tara()
    izin = izinleri_oku()

    print(f"\n═══ ÜÇ-DUYU DOKTORU")
    print(f"    ses çağrısı: {sesli}  ·  haptik eşlikli: {sesli - len(hapticsiz)}"
          f"  ·  haptiksiz: {len(hapticsiz)}")

    gerekcesiz = [x for x in hapticsiz if x[0] not in izin]
    kayip_izin = [k for k in izin if k not in {x[0] for x in hapticsiz}]

    if hapticsiz:
        print("\n─── HAPTİKSİZ SES ÇAĞRILARI\n")
        for anahtar, konum, cagri in hapticsiz:
            g = izin.get(anahtar)
            isaret = "✅" if g else "🔴"
            print(f"  {isaret} {konum}")
            print(f"      {cagri}")
            if g:
                print(f"      gerekçe: {g}")

    if kayip_izin:
        print("\n─── ⚠ BAYAT İZİN SATIRI (o site artık haptiksiz değil ya da silindi)\n")
        for k in kayip_izin:
            print(f"  {k.replace('|', '  →  ')}")
        print("  → `tools/feel/three_senses_allow.txt`ten düşülmeli (bayat izin,"
              "\n    gerçek bir gerilemeyi gizleyebilir).")

    if gerekcesiz:
        print(f"\n🔴 GEREKÇESİZ {len(gerekcesiz)} SİTE — her biri ya haptik alacak ya"
              "\n   `tools/feel/three_senses_allow.txt`e GEREKÇESİYLE yazılacak.")
        print("   'Her sese haptik' KURAL DEĞİLDİR (şerit titremez); kural şudur:"
              "\n   haptiksizlik bir KARAR olmalı, kaza değil.")
        if strict:
            return 1
    else:
        print("\n✅ Gerekçesiz haptiksiz ses çağrısı yok.")

    # ── SINIF 2 — ÖMÜR DÖNGÜSÜ (kapı)
    saglam, kirik = omur_dongusu()
    toplam = sum(n for _, n in saglam) + sum(n for _, n in kirik)
    print(f"\n─── ÖMÜR DÖNGÜSÜ  ·  repeatForever {toplam} isabet /"
          f" {len(saglam) + len(kirik)} dosya")
    if kirik:
        print("\n🔴 `onDisappear` TAŞIMAYAN dosyalar — ekrandan çıkınca animasyon DÖNMEYE DEVAM EDER:\n")
        for f, n in kirik:
            print(f"   {n}×  {f}")
    else:
        print("   ✅ repeatForever taşıyan her dosyada `onDisappear` var.")

    # ── SINIF 3 — IŞIK (bilgi)
    isikli, isiksiz = isik_sutunu()
    print(f"\n─── IŞIK SÜTUNU (bilgi, kapı değil)  ·  görsel eşlikli {isikli}"
          f" · eşliksiz {len(isiksiz)}")
    if isiksiz:
        print("   ⓘ Eşliksiz sayılanların çoğu MEŞRUDUR (sekme sesi görsel istemez);"
              "\n     bu sütun kapı DEĞİL çünkü 'görsel var mı' mekanik olarak kesin"
              "\n     cevaplanamaz. Ölçemediğim şeye kapı koymak kapıyı değersizleştirir.")

    if strict and (kayip_izin or kirik):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
