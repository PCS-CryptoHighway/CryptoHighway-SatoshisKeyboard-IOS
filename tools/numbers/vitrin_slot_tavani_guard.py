#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
VİTRİN SLOT TAVANI — 1.000 GOLD'LUK SLOT ATIL KALAMAZ (2026-09-09)

═══ KUSUR (ölçüldü, iddia değil) ══════════════════════════════════════════════
`ShowcaseManagement.swift` sunucu gerçeğini TEK yerde okuyordu (başlık:
`cosmeticVM.showcaseSlots` → "4-Slot Display"), buna karşılık DÖRT yerde sabit
sayı taşıyordu:

  · sayaç paydası      "N / <sabit>"
  · boş hâl hedefi     ZeroLaw.toTarget(<sabit>)
  · sergi önizlemesi   ForEach(0..<<sabit>)
  · seçim kilidi       isFull = selectedItemIds.count >= <sabit>
                       → .disabled(!isSelected && isFull) + .opacity(0.4)

Sonuç: oyuncu 1.000 Gold ödüyor, BAŞLIK "4-Slot Display" oluyor, SAYAÇ
"3 / 3" yazıyor ve dördüncü satır 0.4 opaklıkta ölü kalıyordu. Para
SÖYLENMEDEN kayboluyordu — ağırlık merdiveninin 1. basamağı.

⚠ Bu kusurun İKİZİ zaten kapatılmıştı: `ShowcaseViewModel.toggleItem`
2026-08-23'te `CosmeticViewModel.shared.showcaseSlots`e bağlandı ve kendi
başlığı *"ikizi burada duruyordu"* diye yazdı. Düzeltme ViewModel'e indi,
View'deki İKİZİ ayakta kaldı ([[feedback_ikiz_ekran]]).

═══ NİYE METİN ARAMASI DEĞİL, DAVRANIŞ ════════════════════════════════════════
🔴 *"Dosyada `3` geçiyor mu"* biçiminde bir nöbet SÜS olurdu
([[feedback_varlik_sorgusu_kordur]]): `3` bu dosyada opaklık değeri
(`opacity(0.3)`) olarak da, kusuru ANLATAN yorumda da geçiyor
([[feedback_yorum_kodu_taklit_eder]]).

Bu yüzden nöbet İFADEYİ KAYNAKTAN SÖKÜP ÜÇ NOKTADA ÇALIŞTIRIR:

    tavan=4, seçili=3  →  isFull YANLIŞ olmalı   (dördüncü satır AÇIK)
    tavan=4, seçili=4  →  isFull DOĞRU olmalı    (tavan gerçekten tutuyor)
    tavan=3, seçili=3  →  isFull DOĞRU olmalı    (taban davranış değişmedi)

Yani "sunucu 4 dedi, View hâlâ dördüncüyü kilitliyor mu" senaryosu
GERÇEKTEN kurulur — nöbet kusurun kendisini ölçer, sabitin SAYISINI değil.
Sabit `3` birinci noktada, sabit `99` ikinci ve üçüncüde düşer.

Aynı yöntem önizleme yuvası sayısına da uygulanır: `ForEach(0..<X)` aralığı
tavan kadar yuva çizmeli (tavan ∈ {3, 4, 6}).

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  Y1  TAVANIN TEK KAYNAĞI: `tavan` = `cosmeticVM.showcaseSlots`.
  Y2  KİLİT DAVRANIŞI: `isFull` üç noktada da doğru cevap verir.
  Y3  ÖNİZLEME: `ForEach` aralığı tavan kadar yuva çizer.
  Y4  SAYAÇLAR: payda ve `ZeroLaw.toTarget` sabit sayı taşımaz.
  Y5  VM İKİZİ: `ShowcaseViewModel.toggleItem` tavanı sunucudan okur.
  Y6  VAKUM: dosya yoksa / çapa ayrıştırılamazsa KIRMIZI (çıkış 2).
      "Sabit bulamadım" ile "dosyayı okuyamadım" ASLA aynı çıkış değildir.

Kullanım:  python3 tools/numbers/vitrin_slot_tavani_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
VIEW = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/ShowcaseManagement.swift"
VM = KOK / "CryptoHighway/ViewModel/ShowcaseViewModel.swift"

# Sunucu gerçeğinin TEK adı. Bu ad değişirse nöbet vakuma düşer, yeşile değil.
TAVAN_KAYNAGI = "cosmeticVM.showcaseSlots"
SECILI = "showcaseVM.selectedItemIds.count"


def vakum(mesaj):
    print("🔴 VAKUM: " + mesaj)
    print("   'Sabit bulamadım' ile 'dosyayı okuyamadım' AYRI şeylerdir;")
    print("   burada karıştırılmaz ([[feedback_vakum_basari]]).")
    return 2


def _swifti_pythona(ifade, tavan, secili):
    """Swift boolean/aralık ifadesini Python'da ÇALIŞTIRILABİLİR hâle getir.

    ⚠ DAR VE KASITLI: yalnız bu iki çapada geçen sözdizimi çevrilir
    (`tavan`, seçili sayacı, `max(...)`, `&&`, `||`, karşılaştırmalar).
    Tanınmayan bir jeton kalırsa `eval` PATLAR ve nöbet vakuma düşer —
    sessizce yanlış cevap vermektense gürültülü ölmek yeğdir.
    """
    p = ifade.strip()
    p = p.replace(SECILI, str(secili))
    p = re.sub(r"\btavan\b", str(tavan), p)
    p = p.replace("&&", " and ").replace("||", " or ").replace("!", " not ")
    return p


def _calistir(ifade, tavan, secili):
    p = _swifti_pythona(ifade, tavan, secili)
    if re.search(r"[A-Za-z_]", p.replace("max", "").replace("min", "")
                 .replace("and", "").replace("or", "").replace("not", "")):
        raise ValueError("çevrilemeyen jeton: " + p)
    return eval(p, {"__builtins__": {}}, {"max": max, "min": min})


def main():
    for ad, p in (("vitrin ekranı", VIEW), ("vitrin ViewModel'i", VM)):
        if not p.exists():
            return vakum("%s dosyası yok — %s" % (ad, p))

    kod = yorumsuz(VIEW.read_text(encoding="utf-8"))
    vm_kod = yorumsuz(VM.read_text(encoding="utf-8"))
    ihlal = []

    # ═══ Y1 · TAVANIN TEK KAYNAĞI ════════════════════════════════════════
    m = re.search(r"var\s+tavan\s*:\s*Int\s*\{([^}]*)\}", kod)
    if m is None:
        return vakum("`var tavan: Int { … }` çapası YOK — ekran tavanı tek "
                     "kaynaktan okumuyor ya da ad değişmiş; ölçüm anlamsız.")
    if TAVAN_KAYNAGI not in m.group(1):
        ihlal.append(
            "`tavan` sunucudan okumuyor (gövde: %r). Tavanın TEK kaynağı "
            "`%s` olmalı; ikinci bir kaynak, ödenmiş slotu sessizce öldürür."
            % (m.group(1).strip(), TAVAN_KAYNAGI))

    # ═══ Y2 · KİLİT DAVRANIŞI ════════════════════════════════════════════
    m = re.search(r"let\s+isFull\s*=\s*([^\n]+)", kod)
    if m is None:
        return vakum("`let isFull = …` çapası YOK. Seçim kilidini taşıyan "
                     "ifade bulunamadı; kilit ölçülemez.")
    isfull_ifade = m.group(1).strip()

    # Kilidin GERÇEKTEN kapıyı sürdüğü doğrulanır: `isFull` yalnız
    # tanımlanıp kullanılmıyorsa ölçüm boşa çıkar.
    # ⚠ İLK `.disabled(` DEĞİL, HEPSİ: bu ekranda üç ayrı kapı var (kaydet
    #   butonu · satın alma şeridi · seçim satırı). İlkine bakmak, doğru
    #   kapıyı hiç görmeden hüküm vermekti — ilk koşuda tam bu oldu.
    kapilar = re.findall(r"\.disabled\(([^\n]*)\)", kod)
    if not kapilar:
        return vakum("Ekranda HİÇ `.disabled(` yok — seçim kapısı ölçülemiyor.")
    if not any("isFull" in k for k in kapilar):
        ihlal.append(
            "`isFull` hiçbir `.disabled(...)` kapısını sürmüyor (%d kapı "
            "tarandı) — kilit ölçülüyor ama bir şeyi kilitlemiyor."
            % len(kapilar))

    try:
        senaryolar = [
            # (tavan, seçili, beklenen, cümle)
            (4, 3, False, "sunucu 4 slot verdi, 3'ü doluyken DÖRDÜNCÜ satır "
                          "hâlâ kilitli — ödenmiş slot ATIL. Kusurun ta kendisi."),
            (4, 4, True, "sunucu 4 slot verdi ve 4'ü doluyken kilit AÇIK — "
                         "tavan hiç tutmuyor, sınırsız seçim."),
            (3, 3, True, "taban 3 slotta 3'ü doluyken kilit AÇIK — taban "
                         "davranış bozuldu (regresyon)."),
        ]
        for tavan, secili, beklenen, cumle in senaryolar:
            sonuc = _calistir(isfull_ifade, tavan, secili)
            if bool(sonuc) != beklenen:
                ihlal.append("KİLİT (tavan=%d, seçili=%d): %s  [ifade: %s]"
                             % (tavan, secili, cumle, isfull_ifade))
    except Exception as e:  # çevrilemeyen ifade → ölçüm YOK, yeşil DEĞİL
        return vakum("`isFull` ifadesi çalıştırılamadı (%s): %s" % (e, isfull_ifade))

    # ═══ Y3 · ÖNİZLEME YUVA SAYISI ═══════════════════════════════════════
    # ⚠ `[^,]+` YETMEZ: aralık `max(0, tavan)` gibi KENDİ virgülünü
    #   taşıyabilir. Argüman parantez derinliği 0'daki virgüle kadar okunur —
    #   ilk denemede tam bu yüzden vakuma düştü (ve yeşile DEĞİL, doğru dal).
    i = kod.find("ForEach(0..<")
    if i == -1:
        return vakum("`ForEach(0..<` çapası YOK — sergi önizlemesinin yuva "
                     "sayısı ölçülemiyor.")
    j, derinlik = i + len("ForEach(0..<"), 0
    while j < len(kod):
        if kod[j] == "(":
            derinlik += 1
        elif kod[j] == ")":
            if derinlik == 0:
                break
            derinlik -= 1
        elif kod[j] == "," and derinlik == 0:
            break
        j += 1
    aralik = kod[i + len("ForEach(0..<"):j].strip()
    try:
        for tavan in (3, 4, 6):
            ust = _calistir(aralik, tavan, 0)
            if ust != tavan:
                ihlal.append(
                    "ÖNİZLEME (tavan=%d): %d yuva çiziliyor. Satın alınan yuva "
                    "önizlemede HİÇ görünmez.  [aralık: %s]" % (tavan, ust, aralik))
    except Exception as e:
        return vakum("`ForEach` aralığı çalıştırılamadı (%s): %s" % (e, aralik))

    # ═══ Y4 · SAYAÇLAR SABİT TAŞIMAZ ═════════════════════════════════════
    # Payda: `"\(...count) / \(tavan)"` — sabit sayı olamaz.
    for m in re.finditer(re.escape(SECILI) + r"\)\s*/\s*([^\"]+)\"", kod):
        payda = m.group(1).strip()
        if "tavan" not in payda:
            ihlal.append("SAYAÇ PAYDASI sabit: %r — başlık '4-Slot Display' "
                         "derken sayaç '3 / 3' yazar." % payda)
    for m in re.finditer(r"ZeroLaw\.toTarget\(([^)]*)\)", kod):
        hedef = m.group(1).strip()
        if "tavan" not in hedef:
            ihlal.append("`ZeroLaw.toTarget(%s)` sabit hedef taşıyor — boş "
                         "vitrinde ödenmiş tavan yalanlanır." % hedef)
    # `showcase.limit.count` biçim argümanı da tavandan gelmeli.
    m = re.search(r'showcase\.limit\.count"\s*\)\s*,\s*([^)]*)\)', kod)
    if m is None:
        return vakum("`showcase.limit.count` biçim çağrısı ayrıştırılamadı.")
    if "tavan" not in m.group(1):
        ihlal.append("`showcase.limit.count` sayacı sabit taşıyor: %r"
                     % m.group(1).strip())

    # ═══ Y5 · VM İKİZİ AYAKTA KALMASIN ═══════════════════════════════════
    m = re.search(r"func\s+toggleItem\s*\([^)]*\)\s*\{", vm_kod)
    if m is None:
        return vakum("`ShowcaseViewModel.toggleItem` çapası YOK.")
    govde = vm_kod[m.end():]
    derinlik, son = 1, len(govde)
    for i, ch in enumerate(govde):
        if ch == "{":
            derinlik += 1
        elif ch == "}":
            derinlik -= 1
            if derinlik == 0:
                son = i
                break
    govde = govde[:son]
    if "CosmeticViewModel.shared.showcaseSlots" not in govde:
        ihlal.append(
            "`toggleItem` tavanı sunucudan okumuyor — 2026-08-23'te kapatılan "
            "İKİZ geri gelmiş. View düzelse bile seçim burada kilitlenir.")

    if ihlal:
        print("🔴 VİTRİN SLOT TAVANI KIRILDI — %d ihlal:" % len(ihlal))
        for s in ihlal:
            print("   ✕ " + s)
        print("   Oyuncu 1.000 Gold ödüyor ve karşılığını GÖREMİYOR: para")
        print("   SÖYLENMEDEN kayboluyor (ağırlık merdiveni 1. basamak).")
        return 1

    print("✅ Vitrin tavanı sunucudan: kilit 3 senaryoda doğru "
          "(4/3→açık · 4/4→kapalı · 3/3→kapalı) · önizleme tavan kadar yuva "
          "(3·4·6) · sayaç paydası ve ZeroLaw hedefi türetilmiş · VM ikizi ayakta")
    return 0


sys.exit(main())
