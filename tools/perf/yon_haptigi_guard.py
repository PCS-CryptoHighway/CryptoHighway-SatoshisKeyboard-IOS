#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""YÖN-ÖLÇEKLİ GEÇİŞ — haptik zincirin yönünü söyler (indeks:8.3 · L3).

Zincir LFA( ItemTerminal( CryptoMarket ) ): sekme çubuğunda soldan sağa
gitmek İÇERİ girmektir. Doktrin §2.7 haptiğin bunu söylemesini istiyor —
içeri `.medium`, dışarı `.light`; *"içeri gitmek daha çok tutar."*

🔴 ÖNCESİ: `tabBinding` KOŞULSUZ `hapticFeedback()` çağırıyordu; her geçiş
aynı hissi veriyordu ve kapsama bilgisi parmağa hiç ulaşmıyordu.

⚠ VE DOKTRİN TABLOSU BU KALEMİ "ERTELENDİ" DİYE İŞARETLEMİŞTİ — ama aynı
tablo 1.4'ü (LFA tab tint = kuşanılan aksan) de ERTELENDİ diyordu ve o iş
`CHROME DALGA 6` altında ZATEN İNMİŞTİ (`currentTabTint` default dalı
`IdentitySet(rawValue: wornAmbienceRaw)?.accent` okuyor). Yani tablo bir
SNAPSHOT'tur, yürürlükteki bir veto değil; kararı ölçüm verir
([[feedback_karar_kaydi_once]] · [[feedback_satir_referansi_curur]]).

Dört yasa:
  Y1  TAŞIYICI: haptik YÖNE bağlı — `.medium` (içeri) ve `.light` (dışarı)
      ayrı ayrı geçiyor. Tek stil = yön bilgisi yok.
  Y2  Yön bir SIRA'dan türetilir ve sıra zincirin kendi düzenidir
      (`.activity → .streak → .lfa → .main → .pro`), elle yazılmış bir
      if-zinciri değil — yeni bir sekme eklendiği gün de doğru kalsın.
  Y3  BUILD 214 KURALI KORUNUR: `MainTabView` kökünde yeni bir reaktif
      kaynak (`@StateObject`/`@ObservedObject`/`@EnvironmentObject`)
      DOĞMAZ. Bu değişikliğin kendisi o kuralı çiğnemiyor (saf bir sabit
      dizi + var olan `@State`), ama kapı bunu ÖLÇEREK söyler.
  Y4  VAKUM: dosya/gövde okunamazsa KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TAB = KOK / "CryptoHighway/View/MainTabView.swift"
SIRA = [".activity", ".streak", ".lfa", ".main", ".pro"]
# Build 214 mandalı — bugün ölçülen reaktif kaynak sayısı. YALNIZ DÜŞER.
REAKTIF_TABAN = 2   # ÖLÇÜLDÜ 2026-09-09: kök struct'ta `router` + `disclaimerVM`


def _yorum_soy(kaynak: str) -> str:
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def main() -> int:
    if not TAB.exists():
        print("🔴 VAKUM: `MainTabView.swift` yok.")
        return 2
    kod = _yorum_soy(TAB.read_text(encoding="utf-8"))

    m = re.search(r"private\s+var\s+tabBinding\s*:\s*Binding<BottomTab>\s*\{",
                  kod)
    if not m:
        print("🔴 VAKUM: `tabBinding` bulunamadı — kapı ölçemez.")
        return 2
    bas = kod.find("{", m.end() - 1)
    d, son = 0, None
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                son = j
                break
    if son is None:
        print("🔴 VAKUM: `tabBinding` gövdesi kapanmıyor.")
        return 2
    govde = kod[bas:son + 1]
    ihlal = []

    # ═══ Y1 · TAŞIYICI — iki yön AYRI ════════════════════════════════════
    for stil, yon in ((".medium", "içeri"), (".light", "dışarı")):
        if not re.search(r"hapticFeedback\([^)]*" + re.escape(stil), govde):
            ihlal.append(
                "Sekme geçişi `%s` (%s) stilini HİÇ kullanmıyor — tek stille "
                "çalışan bir haptik kapsamanın yönünü parmağa söylemez."
                % (stil, yon))

    # ═══ Y2 · yön bir SIRA'dan türetilir ═════════════════════════════════
    if not re.search(r"\[\s*\.activity\s*,\s*\.streak\s*,\s*\.lfa\s*,"
                     r"\s*\.main\s*,\s*\.pro\s*\]", govde):
        ihlal.append(
            "Yön bir SIRA'dan türetilmiyor — zincir düzeni (%s) gövdede yok. "
            "Elle yazılmış dallar, yeni bir sekme eklendiği gün sessizce "
            "yanlış yön verir." % " → ".join(SIRA))
    elif not re.search(r"firstIndex\(of:", govde):
        ihlal.append("Sıra var ama İNDEKS karşılaştırması yok — yön ölçülmüyor.")

    # ═══ Y3 · build 214 mandalı ══════════════════════════════════════════
    #
    # 🔴 İLK YAZIMIM DOSYAYI SAYDI VE TABANI UYDURDU (2026-09-09).
    # `1` yazmıştım; gerçek sayı 4 çıktı ve kapı M0'da kırmızı yandı.
    # Sınıflandırınca 4'ün ne olduğu görüldü:
    #   • kök `struct MainTabView`: `router` + `disclaimerVM` = 2
    #   • dosya sonundaki AYRI modifier struct'ları: `lfaStore` + `coachmark`
    # İkinciler kuralın İHLALİ değil UYGULAMASIDIR — gözlemi kökün dışına
    # taşımak için bilerek ayrılmışlar ("modifier kendi @EnvironmentObject'unu
    # okur, sadece modifier gövdesi yeniden değerlendirilir").
    # Ham sayı ÖNCE sınıflandırılır ([[feedback_ham_sayi_yaniltir]]); ve bir
    # taban ÖLÇÜLÜR, tahmin edilmez ([[feedback_vakum_basari]]).
    m_kok = re.search(r"struct\s+MainTabView\s*:\s*View\s*\{", kod)
    if not m_kok:
        print("🔴 VAKUM: kök `struct MainTabView` bulunamadı — Y3 ölçemez.")
        return 2
    kb = kod.find("{", m_kok.end() - 1)
    dd, ks = 0, None
    for j in range(kb, len(kod)):
        if kod[j] == "{":
            dd += 1
        elif kod[j] == "}":
            dd -= 1
            if dd == 0:
                ks = j
                break
    if ks is None:
        print("🔴 VAKUM: kök struct kapanmıyor.")
        return 2
    reaktif = len(re.findall(
        r"@(StateObject|ObservedObject|EnvironmentObject)\b", kod[kb:ks + 1]))
    if reaktif > REAKTIF_TABAN:
        ihlal.append(
            "`MainTabView` kökünde %d reaktif kaynak var (taban %d) — build "
            "214 kuralı: kök hiçbir VM observe ETMEZ. Her yeni kaynak, tap "
            "yolunda bir AttributeGraph yeniden değerlendirmesidir."
            % (reaktif, REAKTIF_TABAN))

    if ihlal:
        print("🔴 YÖN HAPTİĞİ EKSİK — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ YÖN SÖYLENİYOR — geçiş haptiği zincir sırasından türetiliyor "
          "(içeri `.medium` · dışarı `.light`) · build 214 korunuyor "
          "(%d reaktif kaynak, taban %d)" % (reaktif, REAKTIF_TABAN))
    return 0


sys.exit(main())
