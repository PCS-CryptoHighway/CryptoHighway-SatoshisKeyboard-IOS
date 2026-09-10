#!/usr/bin/env python3
"""
VOICEOVER KUMANDA NÖBETİ — her dokunuş yüzeyi kör oyuncuya da bir şey SÖYLER (15.4 · 15.1, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
U-5 (2026-08-27): 93 `onTapGesture` yüzeyi VoiceOver'a "düğme" olarak tanıtılmıyordu.
12.2 turu çoğunu `.accessibilityAddTraits(.isButton)` ile kapattı ama ölçülmemişti:
2026-09-10'da 85 yüzeyin 17'si hâlâ sessizdi — 11'i tören/menü ARKA PLANI (gören
oyuncu dokunup kapatır, kör oyuncunun kaçış yolu YOKTU: iki-parmak Z hiçbir şey
yapmıyordu), 4'ü gerçek kumanda (MineRift gövde/avatar ×3 · limit fiyat alanı),
1'i kaydırıcı (`a11y:[YOK]` deyip bırakılmıştı — şimdi AYARLANABİLİR), 1'i tek
satırlık klavye kapatma. Yorum "hatırlatır", nöbet ÖLÇER.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Her `.onTapGesture` yüzeyi şu beş sınıftan BİRİNE düşer:
    · TANITILMIŞ  zincirinde `.accessibilityAddTraits(.isButton)` · `.accessibilityLabel(`
                  · `.accessibilityAdjustableAction` · `.accessibilityHidden(true)` var
    · KLAVYE      closure gövdesi yalnız klavye/odak kapatmadır (`hideKeyboard()` · `x = false/nil`)
    · ÖNİZLEME    `#Preview` gövdesinde
    · MUAF        3 satır üstünde `a11y:[YOK] — <gerekçe>` (mandallı, aşağıda)
    · ARKA PLAN   alıcı bir `Color` ya da zincirde `ignoresSafeArea` → Y2
  Y1  Beşine de düşmeyen yüzey = SESSİZ → kırmızı.
  Y2  ARKA PLAN yüzeyi taşıyan dosyada `.accessibilityAction(.escape` OLMALI
      (kaçış, arka plana dokunmanın erişilebilir ikizidir).
  Y3  VAKUM: toplam yüzey < 40 → tarayıcı bozuk, ölçüm yok.
  Y4  MANDAL: `a11y:[YOK]` muafiyeti sayısı ≤ taban (`voiceover_kumanda_taban.txt`);
      muafiyet bir BORÇTUR, ölçülmeden büyüyemez. Sayı tabanın altına inerse taban
      AYNI commit'te indirilir (mandal yalnız düşer).
Yorumlar sökülerek ölçülür (a11y:[YOK] satırı hariç — o yorumun kendisi ölçülür).
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "voiceover_kumanda_taban.txt")
HOOK = re.compile(r"\.accessibility(AddTraits\(\s*\.isButton|Label\(|AdjustableAction|Hidden\(\s*true)")
KLAVYE = re.compile(r"^\s*(hideKeyboard\(\)|\w+\s*=\s*(false|nil))\s*$")
MUAF = re.compile(r"a11y:\[YOK\]\s*—\s*\S")


def kapanis(L, i):
    d = 0; basladi = False
    for j in range(i, len(L)):
        for ch in L[j]:
            if ch == "{":
                d += 1; basladi = True
            elif ch == "}":
                d -= 1
        if basladi and d == 0:
            return j
    return i


def yorum_disi(l):
    return l.split("//")[0] if not l.strip().startswith("//") else ""


def main() -> int:
    sessiz, arka_plan_dosya, muaf, toplam = [], set(), [], 0
    for kok, _, fs in os.walk(KAYNAK):
        for f in fs:
            if not f.endswith(".swift"):
                continue
            yol = os.path.join(kok, f)
            L = open(yol, encoding="utf-8", errors="replace").read().split("\n")
            rel = os.path.relpath(yol, KAYNAK)
            for i, l in enumerate(L):
                if ".onTapGesture" not in yorum_disi(l):
                    continue
                toplam += 1
                ad = f"{rel}:{i+1}"
                k = kapanis(L, i)
                if k == i:
                    ic = l[l.find("{") + 1: l.rfind("}")]
                    govde = [x.strip() for x in ic.split(";") if x.strip()]
                else:
                    govde = [x for x in L[i+1:k] if yorum_disi(x).strip()]
                zincir = []
                j = k + 1
                while j < len(L) and (L[j].strip().startswith(".") or L[j].strip().startswith("//")):
                    zincir.append(yorum_disi(L[j])); j += 1
                j = i - 1
                while j >= 0 and (L[j].strip().startswith(".") or L[j].strip().startswith("//")):
                    zincir.append(yorum_disi(L[j])); j -= 1
                alici = L[j].strip() if j >= 0 else ""
                ust = "\n".join(L[max(0, i-3):i])
                if "#Preview" in "\n".join(L[max(0, i-15):i]):
                    continue
                if govde and all(KLAVYE.match(x) for x in govde):
                    continue
                if MUAF.search(ust):
                    muaf.append(ad); continue
                if any(HOOK.search(x) for x in zincir):
                    continue
                if alici.startswith("Color") or any("ignoresSafeArea" in x for x in zincir):
                    arka_plan_dosya.add(yol); continue
                sessiz.append(ad)
    ihlal = []
    if toplam < 40:
        ihlal.append("Y3 VAKUM: yalnız %d onTapGesture bulundu (≥40 beklenir) — tarayıcı yola çıkmamış" % toplam)
    for s in sessiz:
        ihlal.append("Y1 SESSİZ `%s` — kör oyuncu için ne düğme ne etiket ne kaçış" % s)
    for yol in sorted(arka_plan_dosya):
        if ".accessibilityAction(.escape" not in open(yol, encoding="utf-8", errors="replace").read():
            ihlal.append("Y2 ARKA PLAN `%s` — dokunup kapatma var, VoiceOver kaçışı (.escape) YOK" % os.path.relpath(yol, KAYNAK))
    try:
        taban = int(open(TABAN).read().strip())
    except Exception:
        ihlal.append("Y4 taban dosyası okunamadı: %s" % TABAN); taban = None
    if taban is not None and len(muaf) > taban:
        ihlal.append("Y4 MANDAL: a11y:[YOK] muafiyeti %d > taban %d — muafiyet ölçülmeden büyüdü: %s" % (len(muaf), taban, " ".join(muaf)))
    if ihlal:
        print("🔴 VOICEOVER KUMANDA: %d ihlal" % len(ihlal))
        for s in ihlal[:25]:
            print("   ✕ %s" % s)
        return 1
    dusebilir = " · ⚠ mandal düşebilir (%d < taban %d)" % (len(muaf), taban) if len(muaf) < taban else ""
    print("✅ VOICEOVER KUMANDA — %d dokunuş yüzeyi · sessiz 0 · arka plan %d dosya kaçışlı · muaf %d/%d%s"
          % (toplam, len(arka_plan_dosya), len(muaf), taban, dusebilir))
    return 0


sys.exit(main())
