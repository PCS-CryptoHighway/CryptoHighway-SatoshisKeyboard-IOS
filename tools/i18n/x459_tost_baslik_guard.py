#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #459 · uygulama içi tost (`.showInAppToast`) başlığı ve gövdesi çözülmek zorunda.

═══ KUSUR NEYDİ (ölçüldü) ════════════════════════════════════════════════════
TF 2017 son tarama 10 (09b9ad0a, Release, TR, L): Classic › LFA, bakiye yetmezken ONE → tost başlığı
İngilizce «Action Rejected», gövde Türkçe. Kök: `LFAStore.swift` `"title": "Action Rejected"` sabit
İngilizce literal; tost host'u (`MainTabView` · `SKKokKatmani` → `ToastMessageView`) başlığı `Text(String)`
ile, yani TABLOYA BAKMADAN basar. Gövde anahtarlıydı (`lfa.onegetsu.insufficient`).

Rol kuralı: aynı tost yolundan geçen her başlık tarandı. Aynı kusur 7 yerde daha vardı:
`LFAViewModel` «Equip Failed» ×2 · «Unequip Failed» ×2 · `RefinementViewModel` «Quantum Reforge Unavailable» ·
`ShowcaseViewModel` «Showcase Failed» · `SignalViewModel` dört başlık («Positions Closed» · «Already
Following» · «Following» · «Signal Execute») + gövde sunucunun her dilde Türkçe `message`ı ·
`RealTimeService` yedek başlık «Notification». `alert_dili_guard` bunları görmüyordu: o `.alert(` ölçer,
tost bir alert değil bir `NotificationCenter` gönderisidir.

═══ YASALAR ════════════════════════════════════════════════════════════════════
  T1 BAŞLIK — `CryptoHighway/**` içindeki her `.showInAppToast` gönderisinin `"title":` ifadesi (yorum ve
     `#Preview` dışı) dize literali taşımaz; `AppLocale.t(…)` argümanları, sözlük indisi ve karşılaştırma literali sayılmaz.
  T2 İZ — başlık bir ad ise (`title`, `safeTitle` …): aynı fonksiyonda o ada literal atanmaz
     (`ad = "…"` · `?? "…"`); ad fonksiyon parametresiyse aynı dosyadaki çağrılarda `title: "…"` yok.
  T3 GÖVDE — `"message":` ifadesi harf taşıyan dize literali olmaz.
  T4 ÇAPA — 13 yeni anahtar EN + TR bayt bayt; `LFAStore` reddi `lfa.action.rejected.title` okur;
     `SignalViewModel` gövdesi sunucunun `result.message`ını basmaz.
  T5 DEFTER — `x459_onaysiz_tr.txt` 13 TR satırının özetini taşır (KARAR 81 c: yazan kendini onaylamaz);
     defterdeki özet tablodaki bayta eşit değilse 🔴 (TR sessizce değişmez).
  T6 POP — her `RealizePayload(` (merkez kutlama yazısı) heroText/subtitle/header literal taşımaz; ad yolu
     (`c.hero`) aynı fonksiyonda demet literalinden gelmez. İstisna: FOUNDER (OZEL, KARAR 121 a) · GOLD ([K]).
  T7 VİTRİN (#459 son kapı, 2026-11-23) — Signal pop'unun Debug ölçüm kökü `SKX459PopVitrini`:
     (a) dosya baştan sona `#if DEBUG` … `#endif`, arada `#else`/`#endif` yok (Release'te iz 0);
     (b) `AppCoordinator` kökü `if SKX459PopVitrini.acik {` açık bir `#if DEBUG` bloğunun içinde; ad yalnız bu iki dosyada;
     (c) vitrin GERÇEK yoldan çizer: `RealizePopHost()` + `.realizePop` gönderisi (elle `RealizePopView(` yok);
     (d) vitrinin anahtarları + yükü SignalViewModel'in APPLIED_FIRST_TIME / ROTATED_TO_NEW_SIGNAL dallarıyla aynı
         (`signal.pop.applied|rotated.hero|sub`, `.medium` · `.gain` · `.silent`); vitrinin tek farkı `duration: Self.ekrandaKalma` (≥ 600 sn).
  V  VAKUM — gönderi ≥ 40 · başlık ifadesi ≥ 40 · okunamayan dosya 🔴.

İSTİSNA (gerekçeli, dar): `Utils/MantraVault.swift` «Mantra earned» — kazanılmış mantra tostu; gövdesi
`MantraVault.earnable` (`[K-BLOK]`, «BİLEREK ÇEVRİLMEZ», GÖRSEL TUR 3 kararı) — başlık tek başına
çevrilirse tost iki dilli olur. Karar dersten gelene dek tek parça EN kalır; istisna burada adıyla durur.

Koşum: python3 tools/i18n/x459_tost_baslik_guard.py · Mutasyon: `x459_tost_baslik_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X459_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
LOC = U / "Localization"
DEFTER = KOK / "tools" / "i18n" / "x459_onaysiz_tr.txt"

ISTISNA = {("Utils/MantraVault.swift", '"Mantra earned"')}
# T6 istisnaları — pop yazısında İngilizce kalan ÖZEL AD / [K] (gerekçe dosyada, iddia değil):
#   «FOUNDER»  — kurucu töreninin adı; `tools/i18n/ek_391_guard.py` OZEL kümesi (KARAR 121 a: kademe/ürün adı, TR'de de adıyla).
#   «… GOLD»   — para birimi adı; tr Localizable «Market uyarıları · FOUNDER töreni …» bloğu `[K]: GOLD`.
POP_ISTISNA = {
    ("View/MainTabView.swift", '"FOUNDER"'): 2,
    ("Components/Animations/BalanceDeltaWatcher.swift", '"+\\(pretty) GOLD"'): 1,
}
# `ComboTier.label` (MASSIVE … ABSOLUTE, `tier.label`) call-site'ta literal değildir; tanımı `LFAPlayView.swift`
# `i18n:[K] — TÖREN DAMGASI (LFA DONUK)` mührü altında — bu nöbet ona dokunmaz.
POP_ALANLAR = ("heroText", "subtitle", "header")

CAPA = {
    "lfa.action.rejected.title": ("Action Rejected", "Hamle reddedildi"),
    "lfa.equip.failed": ("Equip Failed", "Eşya kuşanılamadı"),
    "lfa.unequip.failed": ("Unequip Failed", "Eşya çıkarılamadı"),
    "errors.refinement.unavailableTitle": ("Quantum Reforge Unavailable", "Quantum Reforge yapılamadı"),
    "showcase.save.failTitle": ("Showcase Failed", "Vitrin kaydedilemedi"),
    "signal.execute.soldAll.title": ("Positions Closed", "Pozisyonlar kapandı"),
    "signal.execute.soldAll.body": ("All signal positions have been closed.", "Tüm sinyal pozisyonları kapatıldı."),
    "signal.execute.alreadyApplied.title": ("Already Applied", "Zaten uygulandı"),
    "signal.execute.alreadyApplied.body": ("You've already applied this signal.", "Bu sinyali zaten uygulamışsın."),
    "signal.execute.following.title": ("Following", "Takiptesin"),
    "signal.execute.following.body": ("You are following the current signal.", "Güncel sinyali takip ediyorsun."),
    "signal.execute.done.title": ("Signal Executed", "Sinyal uygulandı"),
    "signal.execute.done.body": ("Signal action completed.", "Sinyal işlemi tamamlandı."),
    # T6 — Signal kutlama pop'u (`.realizePop`)
    "signal.pop.applied.hero": ("STREAK EXECUTED", "STREAK UYGULANDI"),
    "signal.pop.applied.sub": ("POSITIONS OPENED", "POZİSYONLAR AÇILDI"),
    "signal.pop.scaled.hero": ("BALANCE ADDED", "BAKİYE EKLENDİ"),
    "signal.pop.scaled.sub": ("MARGIN SCALED", "TEMİNAT ARTIRILDI"),
    "signal.pop.rotated.hero": ("STREAK ROTATED", "STREAK TAŞINDI"),
    "signal.pop.rotated.sub": ("NEW SIGNAL", "YENİ SİNYAL"),
    "signal.pop.reopened.hero": ("POSITIONS REOPENED", "POZİSYONLAR YENİDEN AÇILDI"),
}

POST = re.compile(r"NotificationCenter\.default\.post\s*\(")
DIZE = re.compile(r'"((?:[^"\\]|\\.)*)"')
# Çözücü çağrıları: `AppLocale.t(…)` · `SKKabukMetin.t(…)` · `<Tip>.t(…)` — argümanları anahtardır, görünen metin değil.
APPLOCALE = re.compile(r"\b[A-Z]\w*\.(?:t|plural|cogul)\(")
# Görünen metin olmayan literaller: sözlük indisi `["title"]` · karşılaştırma `== "KOD"` / `"KOD" ==`.
ANAHTAR_LIT = re.compile(r'\[\s*"(?:[^"\\]|\\.)*"\s*\]|[=!]=\s*"(?:[^"\\]|\\.)*"|"(?:[^"\\]|\\.)*"\s*[=!]=')
SATIR = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def yorum_soy(s: str) -> str:
    """Yorumları boşlukla doldurur (satır yapısı korunur); dize içi `//` korunur."""
    o, i, n, d = [], 0, len(s), "k"
    while i < n:
        c, c2 = s[i], s[i:i + 2]
        if d == "k":
            if c2 == "//":
                d = "s"; o.append("  "); i += 2; continue
            if c2 == "/*":
                d = "b"; o.append("  "); i += 2; continue
            if c == '"':
                d = "d"
            o.append(c); i += 1; continue
        if d == "s":
            o.append("\n" if c == "\n" else " ")
            if c == "\n":
                d = "k"
            i += 1; continue
        if d == "b":
            if c2 == "*/":
                d = "k"; o.append("  "); i += 2; continue
            o.append("\n" if c == "\n" else " "); i += 1; continue
        if c == "\\" and i + 1 < n:
            o.append(s[i:i + 2]); i += 2; continue
        if c in '"\n':
            d = "k"
        o.append(c); i += 1
    return "".join(o)


def eslesen(s: str, ac: int, a: str = "(", k: str = ")") -> int:
    """`s[ac] == a` ise eşleşen kapanışın indeksi; dize içi parantez sayılmaz."""
    d, i, n, dize = 0, ac, len(s), False
    while i < n:
        c = s[i]
        if dize:
            if c == "\\":
                i += 2; continue
            if c == '"':
                dize = False
        elif c == '"':
            dize = True
        elif c == a:
            d += 1
        elif c == k:
            d -= 1
            if d == 0:
                return i
        i += 1
    return n


def preview_disi(s: str) -> str:
    o, i = [], 0
    for m in re.finditer(r"#Preview\b[^{]*\{", s):
        if m.start() < i:
            continue
        o.append(s[i:m.start()])
        j = eslesen(s, m.end() - 1, "{", "}")
        o.append("\n" * s[m.start():j + 1].count("\n"))
        i = j + 1
    o.append(s[i:])
    return "".join(o)


def ifade(s: str, bas: int) -> str:
    """`bas`tan derinlik-0 virgülüne ya da kapanışa kadar ifade."""
    d, i, n, dize = 0, bas, len(s), False
    while i < n:
        c = s[i]
        if dize:
            if c == "\\":
                i += 2; continue
            if c == '"':
                dize = False
        elif c == '"':
            dize = True
        elif c in "([{":
            d += 1
        elif c in ")]}":
            if d == 0:
                break
            d -= 1
        elif c == "," and d == 0:
            break
        i += 1
    return s[bas:i].strip()


def applocale_soy(e: str) -> str:
    while True:
        m = APPLOCALE.search(e)
        if not m:
            return e
        j = eslesen(e, m.end() - 1)
        e = e[:m.start()] + "□" + e[j + 1:]


def harfli_literal(e: str) -> list[str]:
    out = []
    for m in DIZE.finditer(ANAHTAR_LIT.sub("□", applocale_soy(e))):
        v = re.sub(r"\\\((?:[^()]|\([^()]*\))*\)", "", m.group(1))
        # Tek harf metin değildir (` \(n.adet)x` çarpan glifi).
        if len(re.findall(r"[A-Za-zÇĞİÖŞÜçğıöşü]", v)) >= 2:
            out.append(m.group(0))
    return out


def kapsayan_fonksiyon(s: str, poz: int) -> tuple[str, str, str]:
    """(ad, imza, gövde) — `poz`u içeren en yakın `func`."""
    en = ("", "", "")
    for m in re.finditer(r"\bfunc\s+(\w+)\s*(?:<[^>]*>)?\s*\(", s[:poz]):
        ip = eslesen(s, m.end() - 1)
        g = s.find("{", ip)
        if g < 0 or g > poz:
            continue
        gs = eslesen(s, g, "{", "}")
        if gs > poz:
            en = (m.group(1), s[m.start():g], s[g:gs + 1])
    return en


def tablo(dil: str) -> dict[str, str]:
    f = LOC / f"{dil}.lproj" / "Localizable.strings"
    return {m.group(1): m.group(2) for m in SATIR.finditer(f.read_text(encoding="utf-8"))}


def main() -> int:
    hata: list[str] = []
    gonderi = baslik = izlenen = istisna = 0
    dosyalar = sorted(U.rglob("*.swift"))
    if len(dosyalar) < 500:
        hata.append(f"V Swift dosyası az okundu ({len(dosyalar)})")
    for f in dosyalar:
        try:
            ham = f.read_text(encoding="utf-8")
        except OSError as e:
            hata.append(f"V {f} okunamadı: {e}")
            continue
        if ".showInAppToast" not in ham:
            continue
        rel = str(f.relative_to(U))
        s = preview_disi(yorum_soy(ham))
        for m in POST.finditer(s):
            son = eslesen(s, m.end() - 1)
            cagri = s[m.start():son + 1]
            if ".showInAppToast" not in cagri:
                continue
            gonderi += 1
            satir = s[:m.start()].count("\n") + 1
            for alan, yasa in (('"title"', "T1"), ('"message"', "T3")):
                tm = re.search(re.escape(alan) + r"\s*:\s*", cagri)
                if not tm:
                    continue
                e = ifade(cagri, tm.end())
                if alan == '"title"':
                    baslik += 1
                lit = harfli_literal(e)
                if lit:
                    if alan == '"title"' and (rel, lit[0]) in ISTISNA:
                        istisna += 1
                        continue
                    if alan == '"message"' and any(r == rel for r, _ in ISTISNA):
                        continue
                    hata.append(f"{yasa} {rel}:{satir} {alan} sabit literal {lit[0][:50]}")
                    continue
                if alan != '"title"' or not re.fullmatch(r"[A-Za-z_]\w*", e):
                    continue
                # T2 — ad izlenir
                izlenen += 1
                fad, imza, govde = kapsayan_fonksiyon(s, m.start())
                for am in re.finditer(r"\b" + re.escape(e) + r"\s*(?::\s*String\s*)?=\s*([^\n]*)", govde):
                    if harfli_literal(am.group(1)):
                        hata.append(f"T2 {rel}:{satir} `{e}` fonksiyonda literal alıyor: {am.group(1).strip()[:60]}")
                if fad and re.search(r"\b" + re.escape(e) + r"\s*:\s*String", imza):
                    for cm in re.finditer(r"\b" + re.escape(fad) + r"\s*\(", s):
                        if s[max(0, cm.start() - 5):cm.start()].endswith("func "):
                            continue
                        arg = s[cm.end():eslesen(s, cm.end() - 1)]
                        km = re.search(r"\b" + re.escape(e) + r"\s*:\s*", arg)
                        if km and harfli_literal(ifade(arg, km.end())):
                            cs = s[:cm.start()].count("\n") + 1
                            hata.append(f"T2 {rel}:{cs} `{fad}({e}: …)` sabit literal başlık")

    # T6 — `RealizePayload(` (merkez pop: kutlama yazısı) hero/subtitle/header literal taşımaz; ad yolu (`c.hero`)
    # ise aynı fonksiyonda `= ("…"` demet literali yok.
    pop = pop_ad = 0
    pop_ist: dict = {}
    for f in dosyalar:
        try:
            ham = f.read_text(encoding="utf-8")
        except OSError:
            continue
        if "RealizePayload(" not in ham:
            continue
        rel = str(f.relative_to(U))
        s = preview_disi(yorum_soy(ham))
        for m in re.finditer(r"\bRealizePayload\s*\(", s):
            son = eslesen(s, m.end() - 1)
            c = s[m.start():son + 1]
            satir = s[:m.start()].count("\n") + 1
            pop += 1
            for alan in POP_ALANLAR:
                tm = re.search(r"\b" + alan + r"\s*:\s*", c)
                if not tm:
                    continue
                e = ifade(c, tm.end())
                lit = harfli_literal(e)
                if lit:
                    if (rel, lit[0]) in POP_ISTISNA:
                        pop_ist[(rel, lit[0])] = pop_ist.get((rel, lit[0]), 0) + 1
                        continue
                    hata.append(f"T6 {rel}:{satir} pop {alan} sabit literal {lit[0][:50]}")
                    continue
                if re.fullmatch(r"[a-z_]\w*\.\w+", e):
                    pop_ad += 1
                    _, _, govde = kapsayan_fonksiyon(s, m.start())
                    for am in re.finditer(r"\b\w+\s*=\s*\(\s*([^\n]*)", govde):
                        if harfli_literal(am.group(1)):
                            hata.append(f"T6 {rel}:{satir} pop `{e}` demet literalinden geliyor: {am.group(1).strip()[:60]}")
    if pop < 10:
        hata.append(f"V pop vakumu: RealizePayload {pop} (taban ≥ 10)")
    if pop_ist != POP_ISTISNA:
        hata.append(f"V pop istisnası bayat: {pop_ist} ≠ {POP_ISTISNA}")

    # T4 — çapa
    try:
        en, tr = tablo("en"), tablo("tr")
    except OSError as e:
        print(f"🔴 V tablo okunamadı: {e}")
        return 1
    for k, (be, bt) in CAPA.items():
        if en.get(k) != be:
            hata.append(f"T4 EN {k} «{en.get(k)}» ≠ «{be}»")
        if tr.get(k) != bt:
            hata.append(f"T4 TR {k} «{tr.get(k)}» ≠ «{bt}»")
    try:
        lfa = yorum_soy((U / "Model/LFAStore.swift").read_text(encoding="utf-8"))
        sig = yorum_soy((U / "ViewModel/SignalViewModel.swift").read_text(encoding="utf-8"))
    except OSError as e:
        lfa = sig = ""
        hata.append(f"V çapa dosyası okunamadı: {e}")
    if '"title": AppLocale.t("lfa.action.rejected.title")' not in lfa:
        hata.append("T4 LFAStore ONE reddi `lfa.action.rejected.title` okumuyor")
    if "result.message" in sig:
        hata.append("T4 SignalViewModel tost gövdesi sunucunun `result.message`ını basıyor (sunucu her dilde TR yazar)")

    # T5 — defter
    try:
        defter = [l.split("\t") for l in DEFTER.read_text(encoding="utf-8").splitlines()
                  if l.strip() and not l.startswith("#")]
    except OSError as e:
        defter = []
        hata.append(f"V defter okunamadı: {e}")
    dk = {r[1]: r for r in defter if len(r) >= 5}
    for k in CAPA:
        v = tr.get(k, "")
        oz = hashlib.sha256(v.encode("utf-8")).hexdigest()[:12]
        r = dk.get(k)
        if not r:
            hata.append(f"T5 defterde yok: {k}")
        elif r[3] != oz or r[4] != str(len(v.encode("utf-8"))):
            hata.append(f"T5 {k} defter özeti ({r[3]}) tablodaki bayta ({oz}) eşit değil")

    # T7 — #459 pop vitrini (Debug ölçüm kökü)
    vt_say = 0
    try:
        vit = (U / "Components/Animations/SKX459PopVitrini.swift").read_text(encoding="utf-8")
        koord = (U / "Coordinators/AppCoordinator.swift").read_text(encoding="utf-8")
    except OSError as e:
        vit = koord = ""
        hata.append(f"T7 vitrin/AppCoordinator okunamadı: {e}")
    if vit:
        kod = [l.strip() for l in vit.splitlines() if l.strip() and not l.strip().startswith("//")]
        if not kod or kod[0] != "#if DEBUG" or kod[-1] != "#endif":
            hata.append("T7a vitrin dosyası `#if DEBUG` … `#endif` ile sarılı değil (Release'e sızar)")
        elif any(l.startswith(("#else", "#elseif", "#endif")) for l in kod[1:-1]):
            hata.append("T7a vitrin dosyasında arada `#else`/`#endif` var (bir kısmı Release'e derlenir)")
        vs = yorum_soy(vit)
        if "RealizePopHost()" not in vs or "name: .realizePop" not in vs:
            hata.append("T7c vitrin gerçek yolu (`RealizePopHost()` + `.realizePop` gönderisi) kullanmıyor")
        if "RealizePopView(" in vs:
            hata.append("T7c vitrin `RealizePopView`i elle çiziyor (host yolu atlanır)")
        for alan, beklenen in (("magnitude", ".medium"), ("tone", ".gain"), ("sound", ".silent"), ("duration", "Self.ekrandaKalma")):
            if not re.search(r"\b" + alan + r"\s*:\s*" + re.escape(beklenen) + r"\b", vs):
                hata.append(f"T7d vitrin yükü `{alan}: {beklenen}` değil")
        if '"signal.pop.\\(anahtar).hero"' not in vs or '"signal.pop.\\(anahtar).sub"' not in vs \
                or 'hal == "tasindi" ? "rotated" : "applied"' not in vs:
            hata.append("T7d vitrin anahtarları `signal.pop.<applied|rotated>.hero|sub` değil")
        if not re.search(r"static let ekrandaKalma: TimeInterval = (\d+)\n", vs) or \
                int(re.search(r"static let ekrandaKalma: TimeInterval = (\d+)", vs).group(1)) < 600:
            hata.append("T7d vitrin ekranda kalma süresi < 600 sn (kare yakalanamaz)")
        vt_say += 1
    if koord:
        ks = koord.splitlines()
        yigin: list[str] = []
        bulundu = False
        for l in ks:
            t = l.strip()
            if t.startswith("#if"):
                yigin.append(t)
            elif t.startswith("#endif") and yigin:
                yigin.pop()
            elif t.startswith(("#else", "#elseif")) and yigin:
                yigin[-1] = "#else"
            if "if SKX459PopVitrini.acik {" in t:
                bulundu = True
                if "#if DEBUG" not in yigin:
                    hata.append("T7b AppCoordinator `SKX459PopVitrini.acik` dalı `#if DEBUG` dışında (Release'e sızar)")
                break
        if not bulundu:
            hata.append("T7b AppCoordinator vitrin kökü (`if SKX459PopVitrini.acik {`) yok")
        disarida = [str(f.relative_to(U)) for f in dosyalar
                    if f.name not in ("SKX459PopVitrini.swift", "AppCoordinator.swift")
                    and "SKX459PopVitrini" in f.read_text(encoding="utf-8", errors="replace")]
        if disarida:
            hata.append(f"T7b vitrin adı başka dosyada: {disarida}")
    for anahtar, eylem in (("applied", "APPLIED_FIRST_TIME"), ("rotated", "ROTATED_TO_NEW_SIGNAL")):
        if not re.search(r'case "' + eylem + r'":\s*celebration = \(AppLocale\.t\("signal\.pop\.' + anahtar
                         + r'\.hero"\), AppLocale\.t\("signal\.pop\.' + anahtar + r'\.sub"\)\)', sig):
            hata.append(f"T7d SignalViewModel {eylem} dalı vitrinin anahtarıyla (`signal.pop.{anahtar}`) aynı değil")
    if not re.search(r"RealizePayload\(\s*heroText: c\.hero,\s*subtitle: c\.sub,\s*magnitude: \.medium,\s*"
                     r"tone: \.gain,\s*sound: \.silent\s*\)", sig):
        hata.append("T7d SignalViewModel pop yükü vitrinle aynı değil (`.medium` · `.gain` · `.silent`, süre varsayılan)")

    if gonderi < 40 or baslik < 40:
        hata.append(f"V vakum: gönderi {gonderi} · başlık {baslik} (taban ≥ 40)")
    if istisna != len(ISTISNA):
        hata.append(f"V istisna {istisna}/{len(ISTISNA)} — istisna bayatladıysa listeden sil")

    if hata:
        print("🔴 x459_tost_baslik_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x459_tost_baslik_guard — T1 {gonderi} tost gönderisi, {baslik} başlık sabit literal 0 "
          f"(istisna {istisna}: MantraVault [K-BLOK]) · T2 {izlenen} ad izlendi · T3 gövde literal 0 · "
          f"T4 {len(CAPA)} anahtar EN+TR bayt · T5 defter {len(dk)} satır özet eşit · "
          f"T6 {pop} pop yükü, sabit literal 0 (istisna FOUNDER ×2 · GOLD ×1), {pop_ad} ad izlendi · "
          f"T7 pop vitrini DEBUG, kök DEBUG içinde, gerçek host yolu, yük Signal'le aynı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
