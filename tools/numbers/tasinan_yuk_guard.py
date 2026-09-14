#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TAŞINAN YÜK (ekran kendi sözünü tutuyor mu, hâlâ MOTORA bağlı mı)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Reader: *"lfa equipment sayfasını geçiştirdin, hâlâ Authenticity yok;
yaptıkların iyileştirdi ama True Authenticity sağlamadı."*

Haklıydı ve kusur biçimde değildi: sayfanın BAŞLIĞI *"Loadout & Stats —
Earned gear. SHARPER CHAINS"* diye söz veriyor, ama sayfa üç eşyayı YALITIK
birer sayıyla gösterip zincire ne olduğunu HİÇ söylemiyordu. Yan yana üç
sayı bir ENVANTERDİR; LOADOUT ise SONUCU OLAN bir yapılandırmadır.

`TasinanYuk` o eksik cümleyi kurar: PLAY'e basıldığında motorun yüklediği
üç girdiyi, çıplak hâlleriyle birlikte gösterir.

⚠ BU NÖBETİN ASIL İŞİ ŞERİDİN GÜZELLİĞİ DEĞİL, DOĞRULUĞUDUR. Şerit
  "motorun yüklediği" diyorsa o zincir AYAKTA olmalıdır. Zincir koparsa
  (ör. `LFAButton` bu üç değeri artık geçirmezse) şerit sessizce bir YALANA
  dönüşür: ekranda sayı durur, koşuda karşılığı kalmaz. Kodun çalışması
  iddiasının doğru kalmasını garanti ETMEZ.

═══ YASALAR ════════════════════════════════════════════════════════════════
  L1  ZİNCİR AYAKTA.  `LFAViewModel`in üç girdisi (`cpsMaxLimit` ·
      `mugetsuMultiplier` · `cpsPerTrigger`) hâlâ `LFAButton` üzerinden
      `LFAStore.configureEquipmentStats`e gidiyor olmalı.
  L2  ŞERİT MOTORDAN OKUR. `TasinanYuk` çağrısı bu üç VM alanını alır —
      ara bir kopya ya da elle yazılmış sayı DEĞİL.
  L3  ŞERİT TAKILI. Tanımlı ama hiçbir yerde çizilmeyen bileşen, verilmiş
      sayılmaz ("var olmak anlamlı olmak değildir").
  L4  ÇIPLAK SAYIYLA YAZILMAZ (ZERO LAW). Çıplaklık testi "yok VEYA ≤ 0"
      olmalı; `== nil` yetmez — motor `.some(0)` döndürebiliyor ve şerit
      ilk karede cyan bir "0" bastı, yani "sıfırlık bir yığın taşıyorsun"
      dedi. Sıfır bir taşıma değil, TAŞIMAMANIN adıdır.
  L5  BAŞLIK KAPSAM İDDİA ETMEZ. Şerit "eşyalarının TÜM etkisi bu" diyemez
      (`KunyeEtkiDali` sunucuda sekiz dal taşır, iOS üçünü okur). Başlıkta
      ALL/TOTAL/EVERY/TÜM/TOPLAM geçemez.
  L6  İKİ DİL EŞİT. EN ve TR tabloları aynı anahtar kümesini taşır ve
      `YukMetin.enYedek` EN tablosuyla BİREBİR aynıdır.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Dosyaların biri yoksa nöbet ÖLÇÜM YAPMAZ — "ihlal bulamadım" ile
      "aramadım" aynı şekle sahip olamaz.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

SERIT = KAYNAK / "Components/LFAGame/Loadout/TasinanYuk.swift"
METIN = KAYNAK / "Components/LFAGame/Loadout/YukMetin.swift"
YUVA = KAYNAK / "Components/LFAGame/LFAItemEquipSection.swift"
VM = KAYNAK / "ViewModel/LFAViewModel.swift"
TUS = KAYNAK / "Components/Signal/LFAButton.swift"
STORE = KAYNAK / "Model/LFAStore.swift"
EN = KAYNAK / "Localization/en.lproj/Loadout.strings"
TR = KAYNAK / "Localization/tr.lproj/Loadout.strings"

GIRDILER = ("cpsMaxLimit", "mugetsuMultiplier", "cpsPerTrigger")
KAPSAM_SOZU = ("ALL ", "TOTAL", "EVERY", "TÜM ", "TOPLAM", "COMPLETE")


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def oku(p: Path):
    return suz(p.read_text(encoding="utf-8"))


def anahtarlar(p: Path):
    return {m.group(1) for m in re.finditer(r'^\s*"([^"]+)"\s*=', p.read_text(encoding="utf-8"), re.M)}


def main() -> int:
    # ── V1 VAKUM ─────────────────────────────────────────────────────────
    for p in (SERIT, METIN, YUVA, VM, TUS, STORE, EN, TR):
        if not p.exists():
            print(f"🔴 V1 DOSYA YOK: {p.relative_to(KOK)} — ölçüm yapılamaz.")
            return 1

    serit, metin, yuva = oku(SERIT), oku(METIN), oku(YUVA)
    vm, tus, store = oku(VM), oku(TUS), oku(STORE)
    hata = 0

    # ── L1 — zincir ayakta ───────────────────────────────────────────────
    for ad in GIRDILER:
        if not re.search(rf"\bvar\s+{ad}\b", vm):
            print(f"🔴 L1 ZİNCİR KOPTU: `LFAViewModel.{ad}` YOK.")
            hata = 1
        if not re.search(rf"\b{ad}\s*:\s*lfaVM\.{ad}\b", tus):
            print(f"🔴 L1 ZİNCİR KOPTU: `LFAButton` artık `{ad}`i geçirmiyor.")
            print("   Şerit 'motorun yüklediği' diyor; zincir koparsa bu bir YALANDIR.")
            hata = 1
    if "func configureEquipmentStats(" not in store:
        print("🔴 L1 ZİNCİR KOPTU: `LFAStore.configureEquipmentStats` YOK.")
        hata = 1

    # ── L2 — şerit motordan okur ─────────────────────────────────────────
    for alan, arg in (("cpsMaxLimit", "tapTavani"),
                      ("mugetsuMultiplier", "omegatsuCarpani"),
                      ("cpsPerTrigger", "atesYigini")):
        if not re.search(rf"{arg}\s*:\s*lfaVM\.{alan}\b", yuva):
            print(f"🔴 L2 ŞERİT MOTORDAN OKUMUYOR: `{arg}` artık `lfaVM.{alan}` değil.")
            hata = 1

    # ── L3 — şerit takılı ────────────────────────────────────────────────
    if "TasinanYuk(" not in yuva:
        print("🔴 L3 ŞERİT TAKILI DEĞİL — tanımlı ama çizilmiyor.")
        hata = 1

    # ── L4 — çıplak sayıyla yazılmaz (ZERO LAW) ──────────────────────────
    if re.search(r"atesYigini\s*==\s*nil\s*\)", serit) and "(atesYigini ?? 0) <= 0" not in serit:
        print("🔴 L4 ZERO LAW: çıplaklık testi yalnız `== nil` — motor `.some(0)`")
        print("   döndürdüğünde şerit cyan bir '0' basar ve 'sıfırlık bir yığın")
        print("   taşıyorsun' der. Sıfır bir taşıma değil, TAŞIMAMANIN adıdır.")
        hata = 1
    for arg, taban in (("tapTavani", "Self.tapCiplak"), ("omegatsuCarpani", "Self.omegatsuCiplak")):
        if not re.search(rf"{arg}\s*<=\s*{taban}", serit):
            print(f"🔴 L4 ZERO LAW: `{arg}` çıplaklık testi tabanına bağlı değil.")
            hata = 1

    # ── L5 — başlık kapsam iddia etmez ───────────────────────────────────
    baslik = ""
    m = re.search(r'"loadout\.title":\s*"([^"]*)"', metin)
    if m:
        baslik = m.group(1).upper()
    if not baslik:
        print("🔴 L5 BAŞLIK OKUNAMADI — `loadout.title` yedeği yok.")
        hata = 1
    else:
        for söz in KAPSAM_SOZU:
            if söz in baslik:
                print(f"🔴 L5 KAPSAM İDDİASI: başlıkta '{söz.strip()}' geçiyor → '{baslik}'")
                print("   Şerit iOS motorunun ÜÇ girdisini gösterir; sunucu SEKİZ dal")
                print("   taşır. Başlık bir KAYNAK beyanıdır, kapsam iddiası değil.")
                hata = 1

    # ── L6 — iki dil eşit ────────────────────────────────────────────────
    en, tr = anahtarlar(EN), anahtarlar(TR)
    if en != tr:
        print(f"🔴 L6 DİL AYRIŞTI: yalnız EN {sorted(en - tr)} · yalnız TR {sorted(tr - en)}")
        hata = 1
    yedek = set(re.findall(r'"([^"]+)":\s*"', metin))
    if yedek != en:
        print(f"🔴 L6 YEDEK AYRIŞTI: `enYedek` ile EN tablosu farklı — "
              f"yalnız yedek {sorted(yedek - en)} · yalnız tablo {sorted(en - yedek)}")
        print("   Yedek, tablo bulunamayınca EKRANA ÇIKAN metindir; ayrışması")
        print("   'çeviri yokken farklı bir oyun' demektir.")
        hata = 1

    if not hata:
        print(f"✅ TAŞINAN YÜK SAĞLAM — zincir ayakta (3 girdi) · şerit takılı · "
              f"{len(en)} anahtar EN=TR=yedek · başlık '{baslik}'")
    return hata


sys.exit(main())
