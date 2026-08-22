#!/usr/bin/env python3
"""
FORGE PARA BEYANI NÖBETİ — "gerçek para değildir" YÜZEYDE mi? (2026-08-22, PK-compliance-07)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`QuantumForgeView` para birimini HAM basıyor (`Text("P1X")` + Gold noktası),
yanında bir başarı YÜZDESİ, altında bir ateşleme butonu. Apple'ın
simulated-gambling incelemesinde savunmanın oturduğu tam yüzey burası — ve
o yüzeyde "P1X ve Gold gerçek para DEĞİLDİR" beyanı HİÇ YOKTU.

Beyan yazılmıştı ama ULAŞILAMIYORDU:
  · tek taşıyıcı `forge.tut.transparency.currency.*`
  · onu render eden TEK dosya `ForgeTutorialView.swift`
  · oraya YALNIZ "How it works" metin-linkiyle girilir
    (`.sheet(isPresented: $showForgeTutorial)`) → OPSİYONEL
  · otomatik tur da taşımıyor: `CoachmarkEngine` `case .forge` yalnız iki adım
    döndürüyor (`forge.hero` · `forge.guide`), para beyanı yok

═══ NİYE BU NÖBET KURULUM DEĞİL DAVRANIŞ ÖLÇER ══════════════════════════════
🔴 En kolay nöbet `'forge.compliance.currency' in src` olurdu ve ÜÇ ayrı yoldan
YALAN söylerdi — üçü de bu depoda kayıtlı sınıflar:

  1. YORUM KODU TAKLİT EDER. Anahtarı anlatan bir yorum satırı "beyan var"
     dedirtirdi. ([[feedback_vakum_basari]] — bir nöbet sınırı bir YORUM
     yüzünden 47 satır kaymıştı.) → yorumlar SÖKÜLÜR.
  2. SHEET'TEKİ BEYAN BEYAN DEĞİLDİR. Kusurun TA KENDİSİ buydu: metin bir
     `.sheet` kapağının arkasındaydı. Düz arama onu da sayardı ve nöbet
     doğduğu gün, kusur DURURKEN yeşil olurdu. → `.sheet` /
     `.fullScreenCover` kapanışları ve `#Preview` blokları SÖKÜLÜR.
  3. KOŞULLU BEYAN, GÖRÜNMEYEN BEYANDIR. Kalem beyanı
     `forge.chance.miss.cost`un yaşadığı karta koymayı söylüyordu; ölçüldü,
     o kart ÜÇ koşulun ardında (`selectedItem != nil` + `preview != nil` +
     `!isAtMaxLevel`) ve temiz kurulumda oyuncu `emptyState` görüyor. Beyan
     bir `if` dalının içindeyse Apple incelemesi onu hiç görmeyebilir.
     → render sitesini SARAN her blok ölçülür; biri koşulluysa KIRMIZI.

Ve `#if DEBUG` bölgeleri de sökülür: `-uiProbe` gövdesine konan bir beyan
Release'e DERLENMEZ — TestFlight'ta görünüp App Store'da kaybolurdu.

═══ TUTORIAL ANAHTARI BEYAN YERİNE GEÇMEZ ═══════════════════════════════════
`forge.tut.` öneki AÇIKÇA reddedilir. Sebep yapısaldır, üslup değil: o önek
opsiyonel bir rehberin sözleşmesidir ve rehber bir gün kısaltılsa/kaldırılsa
zorunlu beyan onunla birlikte sessizce gider. Beyanın KENDİ öneki olmalı:
`forge.compliance.`. (`forge.tut.*` DEĞİŞTİRİLMEDİ — rehber kendi işini
görmeye devam ediyor; bu nöbet oraya karışmaz, yalnız YERİNE GEÇMESİNİ
reddeder.)

═══ EN+TR LOCK-STEP — BURADA ZORUNLU ════════════════════════════════════════
`strings_doctor` eksik TR'yi C5'te LİSTELER ama BLOKLAMAZ (C5 bilgilendirici).
Bir compliance beyanının TR oyuncuda ham anahtar olarak ("forge.compliance.
currency") görünmesi, beyanın yokluğuyla aynı şeydir. Bu yüzden iki katalog
da burada ŞART koşulur ve taşıdıkları İDDİA aranır — sözcükler serbest,
iddia değil.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = IOS_KOK / "CryptoHighway"

YUZEY = SWIFT_KOK / "View" / "Main" / "Forge" / "QuantumForgeView.swift"
EN = SWIFT_KOK / "Localization" / "en.lproj" / "Localizable.strings"
TR = SWIFT_KOK / "Localization" / "tr.lproj" / "Localizable.strings"

ONEK = "forge.compliance."
TUTORIAL_ONEK = "forge.tut."

# Beyanı EKRANA BASAN çağrı biçimleri. `AppLocale.t(` üç aşırı yüklemeye
# sahip (key / key+args / key+value) — üçü de aynı `(` ile başlar.
RENDER = re.compile(
    r'(?:AppLocale\.t|LocalizedStringKey|Text|String\.localizedStringWithFormat)'
    r'\(\s*"(' + re.escape(ONEK) + r'[a-zA-Z0-9._]+)"'
)
TUT_RENDER = re.compile(
    r'(?:AppLocale\.t|LocalizedStringKey|Text)\(\s*"('
    + re.escape(TUTORIAL_ONEK) + r'[a-zA-Z0-9._]+)"'
)

# Bir `{`in KOŞULLU olduğunu söyleyen satır biçimi. SwiftUI ViewBuilder'da
# `if` / `else` / `guard` / `switch` / `case` HER ZAMAN kendi satırına başlar
# (bu dosyanın tamamında birebir doğrulandı), bu yüzden iddia satır BAŞINA
# çapalanır — ortada geçen bir `if` (ör. bir dize içinde) sayılmaz.
KOSULLU_BAS = re.compile(r'^\s*(?:\}\s*)?(?:if|else|guard|switch|for|while|case)\b')

# Beyanın KÖKÜ. `body` HER ZAMAN çizilir; bir yardımcı `var`/`func` ise ancak
# ÇAĞRILDIĞI yer kadar çizilir.
#
# 🔴 BU İKİ SATIR NÖBETİN EN BÜYÜK DELİĞİNİ KAPATIYOR — mutasyon turunda
# ölçüldü. Yalnız "koşullu mu" bakan bir nöbet, beyan `costAndChanceSection`a
# taşındığında YEŞİL kalırdı: o gövdenin saran blokları `private func … {` ·
# `HStack {` · `VStack {` — hiçbiri `if` DEĞİL. Oysa o bölüm
# `if let item = vm.selectedItem, let preview = vm.preview` dalının içinden
# çağrılıyor, yani temiz kurulumda (item seçilmemiş) HİÇ çizilmiyor. Ve kalemin
# tarif ettiği yerleşim TAM OLARAK orasıydı. Koşul zinciri ÇAĞRI GRAFİĞİNE
# kaçtığında satır-içi koşul araması körelir; bu yüzden kök ŞART koşulur.
KOK_TIP = re.compile(r'^\s*struct\s+QuantumForgeView\s*:\s*View\b')
KOK_GOVDE = re.compile(r'^\s*var\s+body\s*:\s*some\s+View\b')

ANAHTAR_SATIRI = re.compile(r'^\s*"([^"]+)"\s*=\s*"(.*)"\s*;\s*$')

# Beyanın taşıması ZORUNLU iddia. Sözcükler serbest, İDDİA değil: bu iki
# ibare kalkarsa ekranda "para birimi" kelimesi kalır ama "gerçek para
# DEĞİLDİR" hükmü gider — Apple incelemesinin aradığı tam cümle odur.
EN_IDDIA = "not real money"
TR_IDDIA = "gerçek para değildir"


# ══════════════════════════════════════════════════════════════════════════
# SÖKÜCÜLER
# ══════════════════════════════════════════════════════════════════════════

def kodu_ayikla(src: str) -> str:
    """Blok + satır yorumlarını söker; satır sayısını KORUR.

    Satır yorumu ararken tırnak sayısı tek ise `//` bir DİZENİN İÇİNDEDİR
    (ör. bir URL) ve kesilmez. Emsal: `simulated_kapsam_guard.py`.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", lambda m: "\n" * m.group(0).count("\n"), src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def _dize_atla(src: str, i: int) -> int:
    """`src[i]` bir `"` ise dizenin SONRASINI döndürür."""
    n = len(src)
    i += 1
    while i < n:
        if src[i] == "\\":
            i += 2
            continue
        if src[i] == '"':
            return i + 1
        i += 1
    return i


def _grup_sonu(src: str, acilis: int, ac: str, kapa: str) -> int:
    """`src[acilis] == ac` varsayar; eşleşen kapanışın SONRASINI döndürür."""
    derinlik, i, n = 0, acilis, len(src)
    while i < n:
        c = src[i]
        if c == '"':
            i = _dize_atla(src, i)
            continue
        if c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i + 1
        i += 1
    return n


MODAL = re.compile(r"\.(?:sheet|fullScreenCover|popover|alert|confirmationDialog)\s*\(")
ONIZLEME = re.compile(r"#Preview\b")


def modalleri_ayikla(src: str) -> str:
    """`.sheet(...) { … }` ve kardeşlerinin GÖVDESİNİ söker; satır sayısını korur.

    🔴 BU FONKSİYON OLMADAN NÖBET DOĞDUĞU GÜN YEŞİL DOĞARDI: kapatılan
    kusurun tanımı zaten "beyan bir sheet'in arkasında" idi.
    """
    cikti, i, n = [], 0, len(src)
    while i < n:
        m = MODAL.search(src, i)
        if not m:
            cikti.append(src[i:])
            break
        cikti.append(src[i:m.start()])
        # `(` grubunu geç → hemen ardından `{` geliyorsa o gövde de gider.
        paren_ac = m.end() - 1
        j = _grup_sonu(src, paren_ac, "(", ")")
        k = j
        while k < n and src[k] in " \t\n":
            k += 1
        son = _grup_sonu(src, k, "{", "}") if k < n and src[k] == "{" else j
        cikti.append("\n" * src[m.start():son].count("\n"))
        i = son
    return "".join(cikti)


def onizlemeyi_ayikla(src: str) -> str:
    """`#Preview { … }` bloklarını söker — önizleme oyuncunun gördüğü yer değil."""
    cikti, i, n = [], 0, len(src)
    while i < n:
        m = ONIZLEME.search(src, i)
        if not m:
            cikti.append(src[i:])
            break
        cikti.append(src[i:m.start()])
        acilis = src.find("{", m.end())
        if acilis < 0:
            i = m.end()
            continue
        son = _grup_sonu(src, acilis, "{", "}")
        cikti.append("\n" * src[m.start():son].count("\n"))
        i = son
    return "".join(cikti)


def debugi_ayikla(src: str) -> str:
    """`#if DEBUG … #endif` bölgelerini söker.

    🔴 `-uiProbe` gövdesine konan bir beyan Release'e DERLENMEZ: TestFlight'ta
    görünür, App Store yapısında YOKTUR. Nöbetin göremeyeceği en sessiz kaçış
    yolu budur.
    """
    cikti, derinlik, dusuruluyor, dusme_derinligi = [], 0, False, 0
    for satir in src.split("\n"):
        s = satir.strip()
        if s.startswith("#if"):
            derinlik += 1
            if not dusuruluyor and "DEBUG" in s:
                dusuruluyor, dusme_derinligi = True, derinlik
            cikti.append("")
            continue
        if s.startswith("#endif"):
            if dusuruluyor and derinlik == dusme_derinligi:
                dusuruluyor = False
            derinlik = max(0, derinlik - 1)
            cikti.append("")
            continue
        cikti.append("" if dusuruluyor else satir)
    return "\n".join(cikti)


def saran_bloklar(src: str, hedef: int) -> list[str]:
    """`hedef` konumunu saran AÇIK blokların `{` satırlarını döndürür."""
    yigin: list[str] = []
    i, n = 0, len(src)
    while i < n and i < hedef:
        c = src[i]
        if c == '"':
            i = _dize_atla(src, i)
            continue
        if c == "{":
            bas = src.rfind("\n", 0, i) + 1
            yigin.append(src[bas:i + 1])
        elif c == "}":
            if yigin:
                yigin.pop()
        i += 1
    return yigin


def katalog(p: Path) -> dict[str, str]:
    tablo: dict[str, str] = {}
    for satir in p.read_text(encoding="utf-8", errors="replace").split("\n"):
        m = ANAHTAR_SATIRI.match(satir)
        if m:
            tablo[m.group(1)] = m.group(2)
    return tablo


# ══════════════════════════════════════════════════════════════════════════
# VAKUM — DEDEKTÖR ÇALIŞIYOR MU? (SENTETİK girdi; GÜNÜN DURUMU ölçülmez)
# ══════════════════════════════════════════════════════════════════════════

def dedektor_saglam() -> str | None:
    """Bozuksa gerekçeyi döndürür, sağlamsa None.

    🔴 Her iddia SENTETİK metin üzerinde sınanır. Bir kapı bugünkü koda
    çapalanırsa (`expect(KONUM).toBe(-1)` sınıfı) düzeltmeyi CEZALANDIRIR;
    burada ölçülen tek şey dedektörün kendisidir.
    """
    yem_dogru = 'Text(AppLocale.t("forge.compliance.currency"))'
    if not RENDER.search(yem_dogru):
        return "gerçek beyan çağrısı yakalanamıyor"

    # Tutorial anahtarı beyan SAYILMAMALI — kusurun bugünkü hâli tam buydu.
    if RENDER.search('Text(AppLocale.t("forge.tut.transparency.currency.desc"))'):
        return "tutorial anahtarı beyan sayılıyor (forge.tut.* reddedilmiyor)"
    if not TUT_RENDER.search('Text(AppLocale.t("forge.tut.transparency.currency.desc"))'):
        return "tutorial dedektörü kör — 'yerine geçme' hiç ölçülemez"

    # 1) YORUM KODU TAKLİT EDER.
    if RENDER.search(kodu_ayikla("// " + yem_dogru)):
        return "yorum sökücü bozuk — yorumdaki beyan sayılıyor"
    if not RENDER.search(kodu_ayikla(yem_dogru)):
        return "yorum sökücü fazla yiyor — gerçek satır kayboluyor"

    # 2) SHEET GÖVDESİ SÖKÜLÜYOR MU — ve YALNIZ o mu?
    yem_sheet = (
        "VStack {\n"
        f"    {yem_dogru}\n"
        "}\n"
        ".sheet(isPresented: $showForgeTutorial) {\n"
        f"    {yem_dogru}\n"
        "}\n"
    )
    kalan = modalleri_ayikla(yem_sheet)
    if len(RENDER.findall(kalan)) != 1:
        return (f"modal sökücü bozuk — sheet'li yemde {len(RENDER.findall(kalan))} "
                "beyan kaldı, 1 beklenir (ya hiç sökmüyor ya gövdeyi de yiyor)")
    if len(RENDER.findall(modalleri_ayikla(f"VStack {{\n    {yem_dogru}\n}}\n"))) != 1:
        return "modal sökücü modalsız gövdeyi yiyor"

    # 3) `#if DEBUG` bölgesi sökülüyor mu — ve YALNIZ o mu?
    yem_debug = (
        f"{yem_dogru}\n#if DEBUG\n{yem_dogru}\n#endif\n"
    )
    if len(RENDER.findall(debugi_ayikla(yem_debug))) != 1:
        return "DEBUG sökücü bozuk — Release'e derlenmeyen beyan sayılıyor"

    # 4) KOŞUL DEDEKTÖRÜ — iki yönde de sınanır.
    kosullu = (
        "VStack {\n"
        "    if vm.effectiveChance < 100 {\n"
        f"        {yem_dogru}\n"
        "    }\n"
        "}\n"
    )
    ix = kosullu.index('"forge.compliance')
    if not any(KOSULLU_BAS.search(b) for b in saran_bloklar(kosullu, ix)):
        return "koşul dedektörü kör — `if` dalındaki beyan koşulsuz sayılıyor"

    kosulsuz = f"VStack {{\n    {yem_dogru}\n}}\n"
    ix2 = kosulsuz.index('"forge.compliance')
    if any(KOSULLU_BAS.search(b) for b in saran_bloklar(kosulsuz, ix2)):
        return "koşul dedektörü GEVŞEK — koşulsuz beyanı koşullu sayıyor"

    # Bir DİZE içindeki `if` koşul sanılmamalı (aksi hâlde nöbet rastgele kızarır).
    yem_dize = 'VStack {\n    Text(verbatim: "if you fire {")\n' + f"    {yem_dogru}\n}}\n"
    ix3 = yem_dize.index('"forge.compliance')
    if any(KOSULLU_BAS.search(b) for b in saran_bloklar(yem_dize, ix3)):
        return "koşul dedektörü dizedeki `if`i koşul sayıyor"

    # 5) KÖK DEDEKTÖRÜ — `body` mi, yoksa bir yardımcı gövde mi?
    govde = ("struct QuantumForgeView: View {\n"
             "    var body: some View {\n"
             "        VStack {\n"
             f"            {yem_dogru}\n"
             "        }\n    }\n}\n")
    if kok_dogru(govde, govde.index('"forge.compliance')) is not None:
        return "kök dedektörü GEVŞEK DEĞİL, KÖR — `body` içindeki beyanı reddediyor"

    yardimci = ("struct QuantumForgeView: View {\n"
                "    var body: some View {\n"
                "        VStack { costAndChanceSection(preview: p) }\n    }\n"
                "    private func costAndChanceSection(preview: P) -> some View {\n"
                "        HStack {\n"
                f"            {yem_dogru}\n"
                "        }\n    }\n}\n")
    if kok_dogru(yardimci, yardimci.index('"forge.compliance')) is None:
        return ("kök dedektörü kör — yardımcı gövdeye taşınan beyan `body` "
                "sayılıyor (koşul zinciri ÇAĞRI GRAFİĞİNE kaçar)")

    return None


def kok_dogru(src: str, hedef: int) -> str | None:
    """Beyan `QuantumForgeView.body` kökünde mi? Değilse gerekçeyi döndürür."""
    yigin = saran_bloklar(src, hedef)
    if len(yigin) < 2:
        return "hiçbir tipin/gövdenin içinde değil"
    if not KOK_TIP.search(yigin[0]):
        return f"en dış blok `struct QuantumForgeView` değil: {yigin[0].strip()}"
    if not KOK_GOVDE.search(yigin[1]):
        return (f"`var body` içinde değil, yardımcı gövdede: {yigin[1].strip()} "
                "— yardımcı yalnız ÇAĞRILDIĞI kadar çizilir")
    return None


def main() -> int:
    if (sebep := dedektor_saglam()) is not None:
        print(f"🔴 DEDEKTÖR KÖR: {sebep}. 'Yeşil' burada iyi haber DEĞİLDİR.")
        return 1

    for p in (YUZEY, EN, TR):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok — 'bakamadım' ≠ 'temiz'.")
            return 1

    ham = YUZEY.read_text(encoding="utf-8", errors="replace")

    # 🔴 VAKUM: dosya gerçekten okundu mu? Boş/kırpık dosyada her arama 0 döner
    # ve 0 ihlal "temiz" gibi görünür ([[feedback_vakum_basari]]).
    if len(ham) < 20_000 or "struct QuantumForgeView" not in ham:
        print(f"🔴 VAKUM: {YUZEY.name} {len(ham)} bayt ve/veya "
              "`struct QuantumForgeView` yok — iddia bayat, sembol yeniden çapalanmalı.")
        return 1

    ihlaller: list[str] = []

    kod = debugi_ayikla(onizlemeyi_ayikla(kodu_ayikla(ham)))
    kalici = modalleri_ayikla(kod)

    # ── 1) KALICI GÖVDEDE BEYAN VAR MI?
    bulgular = list(RENDER.finditer(kalici))
    if not bulgular:
        modaldeki = RENDER.findall(kod)
        tut = TUT_RENDER.findall(kod)
        ek = ""
        if modaldeki:
            ek = (" Beyan yalnız bir MODAL/ÖNİZLEME/DEBUG gövdesinde bulundu "
                  f"({', '.join(sorted(set(modaldeki)))}) — kapağın arkasındaki "
                  "beyan beyan değildir.")
        elif tut:
            ek = (f" Yalnız tutorial anahtarı var ({', '.join(sorted(set(tut)))}) — "
                  "opsiyonel rehberin sözleşmesi zorunlu beyanın yerine geçmez.")
        ihlaller.append(
            f"🔴 {YUZEY.name} KALICI gövdesinde `{ONEK}*` beyanı RENDER EDİLMİYOR. "
            "Ekran P1X + Gold + başarı yüzdesi + ateşleme butonu basıyor; "
            "'gerçek para değildir' hükmü Apple simulated-gambling incelemesinin "
            "aradığı tam cümledir." + ek
        )

    # ── 2) BEYAN KOŞULSUZ MU — VE KÖKÜ `body` Mİ?
    #
    # İki iddia BİRLİKTE gerekir. Yalnız "koşulsuz" yetmez: yardımcı bir
    # gövdenin içi de koşulsuz görünür ama o gövde koşullu ÇAĞRILIYOR olabilir
    # (`costAndChanceSection` tam olarak öyle). Yalnız "body'de" de yetmez:
    # body'nin İÇİNDE de `if` dalları var. İkisi birlikte "her oyuncu, her
    # durumda görür" demektir — kalemin KARE KAPISININ yapısal karşılığı.
    saglam = [m for m in bulgular
              if not any(KOSULLU_BAS.search(b) for b in saran_bloklar(kalici, m.start()))
              and kok_dogru(kalici, m.start()) is None]
    for m in bulgular:
        kosullar = [b.strip() for b in saran_bloklar(kalici, m.start())
                    if KOSULLU_BAS.search(b)]
        if kosullar:
            ihlaller.append(
                f"🔴 `{m.group(1)}` KOŞULLU bir dalın içinde: "
                + " ⟶ ".join(kosullar)
                + ". Beyan yalnız bazı oyunculara görünür — temiz kurulumda "
                "`emptyState` görülür, Primal tavanda `primalMaxSection` görülür."
            )
        elif (sebep := kok_dogru(kalici, m.start())) is not None:
            ihlaller.append(
                f"🔴 `{m.group(1)}` `QuantumForgeView.body` kökünde DEĞİL — {sebep}. "
                "Gövdenin içi koşulsuz görünse de gövde KOŞULLU çağrılıyor "
                "olabilir: `costAndChanceSection` `if let item = vm.selectedItem` "
                "dalından çağrılır ve temiz kurulumda HİÇ çizilmez."
            )
    if bulgular and not saglam:
        ihlaller.append(
            "🔴 HİÇBİR beyan 'her oyuncu, her durumda görür' testini geçmedi — "
            "Apple incelemesi ekranı yeni kurulumda açar."
        )

    # ── 3) EN + TR LOCK-STEP (strings_doctor C5 BLOKLAMIYOR — burada bloklar)
    anahtarlar = sorted({m.group(1) for m in bulgular})
    en_tablo, tr_tablo = katalog(EN), katalog(TR)

    # 🔴 VAKUM: katalog ayrıştırıcısı çalıştı mı? Boş sözlük her anahtarı
    # "eksik" gösterirdi; tersi de olur — `strings_doctor` bu depoda bir kez
    # SİLİNMİŞ tabloyu boş sözlük sayıp exit 0 vermişti.
    if len(en_tablo) < 500 or len(tr_tablo) < 500:
        print(f"🔴 VAKUM: katalog ayrıştırıcısı EN {len(en_tablo)} / TR "
              f"{len(tr_tablo)} anahtar okudu — desen körelmiş.")
        return 1

    for k in anahtarlar:
        for ad, tablo, iddia in (("EN", en_tablo, EN_IDDIA), ("TR", tr_tablo, TR_IDDIA)):
            deger = tablo.get(k)
            if deger is None:
                ihlaller.append(
                    f"🔴 `{k}` {ad} kataloğunda YOK — oyuncu ekranda ham anahtarı "
                    "okur. Bu, beyanın yokluğuyla aynı şeydir (strings_doctor C5 "
                    "bunu LİSTELER ama BLOKLAMAZ)."
                )
            elif iddia.casefold() not in deger.casefold():
                ihlaller.append(
                    f"🔴 `{k}` {ad} değeri hükmü taşımıyor (aranan: \"{iddia}\") → "
                    f"\"{deger[:70]}\". Sözcükler serbest, İDDİA değil."
                )

    if ihlaller:
        print(f"🔴 FORGE PARA BEYANI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ FORGE PARA BEYANI TEMİZ")
    print(f"   · kalıcı gövdede {len(bulgular)} beyan: {', '.join(anahtarlar)}")
    print(f"   · {len(saglam)}/{len(bulgular)} beyan `body` kökünde ve KOŞULSUZ "
          "(item seçimi / effectiveChance dalı / tier'dan BAĞIMSIZ)")
    print("   · modal · #Preview · #if DEBUG gövdeleri sökülerek ölçüldü")
    print(f"   · EN+TR lock-step: iddia \"{EN_IDDIA}\" / \"{TR_IDDIA}\" iki katalogda da")
    print(f"   · `{TUTORIAL_ONEK}*` beyan yerine SAYILMADI (rehber ayrı iş)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
