#!/usr/bin/env python3
"""X476 GEÇİŞ DAR GÖZLEM — FUN ↔ RANKED geçişi (2026-11-26) · mutasyon: x476_gecis_dar_gozlem_mutasyon.py

Kaynak: sk-orkestra #476. Release, xctrace Time Profiler (attach, sorgusuz pencere, SpringBoard dokunuşu) + geçici
gövde sayacı. Debug'da görülen 0,6–1 sn duruş Release'te geçiş başına TEK ~45 ms'lik ana iş parçacığı patlaması
(120 Hz'de ~5 kare). Patlamada modla girdisi DEĞİŞMEYEN görünümler koşuyordu (geçiş başına): `SKBilgiDugmesi` 22 ·
`SKDunyaSekmesi` 5 · `SKKokKabuk` 1 · `SKSinyalSeridi` 1 · `DailyReturnSceneHost` 1. Üç kök:
  1. `MainFlowRouter.popToRoot()` yığın BOŞKEN de `@Published` alana yazıyordu (hap her basışta rayın kök çipine gider)
     → router'ı gözleyen her görünüm yeniden değerlendirildi.
  2. `SKKokKabuk` `SKKabukDurumu`nun TAMAMINI gözlüyordu: `mod` yazımı kökü koşturdu, kök ortam kapanışlarını yeniden
     kurdu (karşılaştırılamaz) → o anahtarları okuyan bütün ağaç yeniden koştu.
  3. `SKDunyaSekmesi` de tamamını gözlüyordu: beş dünyanın `NavigationStack` gövdesi birden koştu.
  4. `mod` kaydı (`UserDefaults`) `didSet`te, yani geçiş karesinin İÇİNDE yazılıyordu: yazımdan sonraki ilk ayar okuması
     cfprefsd ile eşitlenir, dil önbelleği (`UygulamaDili`) düşer — gövdelerdeki okumalar patlamanın ~%14'ünü yedi.
  5. `EffectsSettings.flag` her çağrıda `UserDefaults` sorguluyordu: ağır karedeki TEK `AmbientNabiz` gövdesinin
     `ambientOn` okuması geçiş başına 2–4 ms (o karedeki uygulama işinin en büyük tek kalemi).
Düzeltme: boş yığına yazılmaz (yan etki aynen çağrılır); kök ve sekme yalnız okudukları DİLİMİ gözler (`SKKabukDilimi`);
mod kaydı kısa süre ertelenir (son değer yazılır, uygulama öne çıkmayı bırakırken hemen yazılır); efekt bayrakları
bellekte tutulur, süreç içi her `UserDefaults` yazımında bayatlar (emsal `UygulamaDili.kod`, #478).

  D1 BOŞ YIĞIN YAYINSIZ — `popToRoot` `activePath.removeAll()`dan ÖNCE `guard !activePath.isEmpty` taşır ve boş dalda
     `yiginYazildi(activeTab, eski: [])` çağırır (tur sonu + bekleyen dokunuş sesi düşmez); korumasız `removeAll` yok.
  D2 KÖK DAR GÖZLER — `SKKokKabuk` `SKKabukDurumu`yu `@ObservedObject`/`@StateObject` ile GÖZLEMEZ; `SKKabukDilimi.kok`u
     gözler; `durum` gözlemsiz erişimdir (`{ .ortak }`). Kök Train pilini dilimin kendi alanından okur
     (`.onChange(of: dilim.trainPili)` → `dunyaYanEtkileri()`; gözlenen bağın okunan property'si, `kok_gozlem_guard`)
     ve o alan aynı tek kaynağı döndürür (`SKKabukDurumu.ortak.altPil[.train]`).
  D3 SEKME DAR GÖZLER — `SKDunyaSekmesi` de öyle; dilimi `SKKabukDilimi.dunya(dunya)` (kendi dünyası).
  D4 DİLİM DOĞRU — kök dilimi `$dunyaIstegi` + `$altPil` Train'i; dünya dilimi pil (terminal `$mod` · pro `$proPiyasa` ·
     öteki `$altPil[dunya]`) + `$rayCipi[dunya]` + `$cipAcilisi[dunya]`; yayın `removeDuplicates().dropFirst()` sonrası
     `objectWillChange.send()`.
  D5 KAPSAMA — gözlemsiz `durum`dan GÖVDEDE okunan her alan dilimin içindedir (yoksa görünüm bayat kalır):
     `SKDunyaSekmesi` yalnız `pilDegeri` / `rayCipi` / `cipAcilisi` okur; `SKKokKabuk` yalnız izinli alan ve çağrıları
     kullanır, `altPil`i yalnız `[.train]` ile. #527 (denetci-3): kök `pilDegeri(…)`ni yalnız OLAY İŞLEYİCİSİNDE okur
     (`.onChange` / `.onReceive` / `.onAppear` / `.onDisappear` / `.task` kapanışı · `Binding` `set:` · `Button` eylemi ·
     bunlardan çağrılan yöntem). Gövdede (`body`, hesaplanan `var`, `.onChange(of:)` argümanı) ya da gövdeden çağrılan
     bir yöntemde okursa kök okuduğu alanı yeniden gözler — kırmızı.
  D6 KAYIT KARENİN DIŞINDA — `mod` `didSet`i yalnız `modKaydiniErtele()` çağırır (doğrudan `yaz(` / `UserDefaults` yok);
     erteleme önceki bekleyeni iptal eder, `Task.sleep(for: Self.modKayitErtelemesi)` + `guard !Task.isCancelled` sonra
     `modKaydiniYaz()`; o da bekleyen varsa `yaz(SKDunya.terminal, mod.rawValue)` yazar (kayıt silinmedi); gözcü
     `willResignActiveNotification`ta `modKaydiniYaz()` çağırır; erteleme 50…1000 ms.
  D7 BAYRAK ÖNBELLEĞİ — `EffectsSettings.flag` önce belleği okur; `UserDefaults` okuması kilit DIŞINDA ve «yoksa
     AÇIK» kuralıyla (`object(forKey:) == nil ? true : bool(forKey:)`); değer yalnız nesil aynıysa yazılır; gözcü
     `UserDefaults.didChangeNotification` (`object: nil`, `queue: nil` → eşzamanlı) `bayraklariBayatla()` çağırır,
     o da nesli artırıp belleği boşaltır; gözcü ilk okumada kurulur (`_ = bayrakGozcusu`).
  D8 MOD DİLİMİ TEK YERDE (#526 · #527) — `SKKabukDilimi.mod` (mod dilimi) yalnız `CryptoHighway/SK/Terminal/SKAjanDunyasi.swift`te gözlenir;
     başka bir Swift dosyasında (`CryptoHighway/**`, yorum ve dize dışı) `SKKabukDilimi.mod` ya da
     tür adı yazılmamış `.mod` (`ObservedObject(wrappedValue: .mod)`, `dilim: .mod`) geçerse kırmızı — kök ya da sekme mod dilimini gözlerse her `mod` yazımında yeniden koşar.
  V1 ÖLÇÜLEBİLİRLİK — dört dosya okunur, gövdeler bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X476_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X476_KOK") or Path(__file__).resolve().parents[2])
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
KABUK = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
DURUM = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
EFEKT = "CryptoHighway/Utils/EffectsSettings.swift"
YASALAR = ["D1", "D2", "D3", "D4", "D5", "D6", "D7", "D8", "V1"]
MOD_DILIMI_EVI = "CryptoHighway/SK/Terminal/SKAjanDunyasi.swift"  # yol (aynı adlı başka dosya ev değildir)

KOK_IZINLI = {"dunyaIstegi", "dunyaIstegiAlindi", "bekleyenAcilisiKos", "altPil", "pilDegeri", "cipSec", "sec",
              "acikCipiKapat"}
SEKME_IZINLI = {"pilDegeri", "rayCipi", "cipAcilisi"}


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str) -> str:
    """`bas` ile başlayan ilk süslü bloğun gövdesi (yoksa boş)."""
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i + len(bas) - 1)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return ""


ISLEYICI = re.compile(r"\.(?:onChange|onReceive|onAppear|onDisappear|task)\b|\b(?:set|action|perform):\s*(?=\{)|\bButton\s*(?=[({])")


def sozcuksuz(t: str) -> str:
    """Swift metnini TEK geçişte ayrıştırır (#527 denetci-3): `//` ve iç içe `/* */` yorumları silinir (satır sonları
    kalır); `"…"` · `\"\"\"…\"\"\"` · `#"…"#` · `##"…"##` dizelerinin içeriği `x` olur (# sayısıyla eşleşir). Aradeğer
    (`\\(…)`, raw dizede `\\#(…)`) içi okunur ve yine ayrıştırılır. Yorumdaki tırnak dize açmaz, dizedeki `//` yorum açmaz."""
    return _sozcuk(t, 0, False)[0]


def _sozcuk(t: str, i: int, aradeger: bool) -> tuple[str, int]:
    """`aradeger` ise eşsiz ilk `)`de durur (dize/yorum içindeki parantez sayılmaz); (çıktı, `)`in konumu)."""
    out, n, d = [], len(t), 0
    while i < n:
        c = t[i]
        if t.startswith("//", i):
            j = t.find("\n", i)
            i = n if j < 0 else j
            continue
        if t.startswith("/*", i):
            k, i = 1, i + 2
            while i < n and k:
                if t.startswith("/*", i):
                    k, i = k + 1, i + 2
                elif t.startswith("*/", i):
                    k, i = k - 1, i + 2
                else:
                    if t[i] == "\n":
                        out.append("\n")
                    i += 1
            out.append(" ")
            continue
        rx = re.match(r"(#+)/", t[i:i + 64]) if c == "#" else None
        if rx:  # regex literali `#/…/#` (# sayısıyla): içerik `x`, satır sonları kalır
            kapa_rx = "/" + rx.group(1)
            j = t.find(kapa_rx, i + len(rx.group(0)))
            j = n if j < 0 else j
            out.append(rx.group(0) + "".join("\n" if ch == "\n" else "x" for ch in t[i + len(rx.group(0)):j]) + kapa_rx)
            i = j + len(kapa_rx)
            continue
        m = re.match(r'(#*)("{3}|")', t[i:i + 64]) if c in '#"' else None  # keşif süzgeci tek üç-tırnağı docstring sayar
        if not m:
            if aradeger and c == "(":
                d += 1
            elif aradeger and c == ")":
                if d == 0:
                    return "".join(out), i
                d -= 1
            out.append(c)
            i += 1
            continue
        h, tirnak = m.group(1), m.group(2)
        kapa, ara, kacis = tirnak + h, "\\" + h + "(", "\\" + h
        out.append(m.group(0))
        i += len(m.group(0))
        while i < n:
            if t.startswith(kapa, i):
                out.append(kapa)
                i += len(kapa)
                break
            if tirnak == '"' and t[i] == "\n":
                break
            if t.startswith(ara, i):
                ic, son = _sozcuk(t, i + len(ara), True)
                out.append(ara + ic + ")")
                i = son + 1
                continue
            if t.startswith(kacis, i) and i + len(kacis) < n:
                out.append("x" * (len(kacis) + 1))
                i += len(kacis) + 1
                continue
            out.append("\n" if t[i] == "\n" else "x")
            i += 1
    return "".join(out), n


def kapanis_sonu(t: str, j: int, ac: str, kapa: str) -> int:
    """`t[j] == ac` ise eşi `kapa`nın konumu (yoksa -1)."""
    d = 0
    for k in range(j, len(t)):
        if t[k] == ac:
            d += 1
        elif t[k] == kapa:
            d -= 1
            if d == 0:
                return k
    return -1


def isleyicisiz(t: str) -> str:
    """Olay işleyicisi KAPANIŞLARI boşaltılır; argümanlar (`.onChange(of: …)`, `.task(id: …)`) gövdede kalır — onlar her
    gövdede okunur (argümandaki `perform:` / `action:` / `set:` kapanışı yine işleyicidir). `Button(… action: …) { … }`
    biçiminde arkadaki kapanış ETİKETTİR, gövdede koşar → boşaltılmaz; `Button { eylem } label: { … }` ve
    `Button("x") { eylem }` biçiminde ilk kapanış eylemdir. Girdi `sozcuksuz` geçmiş olmalı."""
    out, i = [], 0
    while True:
        m = ISLEYICI.search(t, i)
        if not m:
            out.append(t[i:])
            return "".join(out)
        k = m.end()
        while k < len(t) and t[k].isspace():
            k += 1
        etiket_kapanisi = False
        if k < len(t) and t[k] == "(" and not m.group(0).rstrip().endswith(":"):
            arg_son = kapanis_sonu(t, k, "(", ")")
            if arg_son < 0:
                out.append(t[i:])
                return "".join(out)
            arg = t[k + 1:arg_son]
            out.append(t[i:k] + "(" + isleyicisiz(arg) + ")")
            etiket_kapanisi = m.group(0).startswith("Button") and re.search(r"\baction\s*:", arg) is not None
            k = arg_son + 1
            while k < len(t) and t[k].isspace():
                k += 1
        else:
            out.append(t[i:k])
        if k < len(t) and t[k] == "{" and not etiket_kapanisi:
            son = kapanis_sonu(t, k, "{", "}")
            if son < 0:
                out.append(t[k:])
                return "".join(out)
            out.append("{}")
            k = son + 1
        i = k


def kok_pil_govde_okumalari(kokk: str) -> list[str]:
    """`SKKokKabuk`ta gövde zamanında (`body` + hesaplanan `var`) okunan `pilDegeri`; yöntemler zincirle izlenir
    (çağrı da parantezsiz başvuru da — `.map(pilF)`)."""
    yontem: dict[str, str] = {}
    for m in re.finditer(r"\bfunc\s+(\w+)\s*\(", kokk):
        g = blok(kokk[m.start():], f"func {m.group(1)}(")
        yontem.setdefault(m.group(1), "")
        yontem[m.group(1)] += g
    degisken: dict[str, str] = {}
    for m in re.finditer(r"\bvar\s+(\w+)\s*:\s*[^={\n]+\{", kokk):
        if m.group(1) != "durum":
            son = kapanis_sonu(kokk, m.end() - 1, "{", "}")
            degisken[m.group(1)] = kokk[m.end():son] if son > 0 else ""
    pil = re.compile(r"\.pilDegeri\b")
    lekeli = {ad for ad, g in yontem.items() if pil.search(g)}
    while True:
        yeni = {ad for ad, g in yontem.items() if ad not in lekeli and any(re.search(rf"\b{x}\b", g) for x in lekeli)}
        if not yeni:
            break
        lekeli |= yeni
    bulgu = []
    for ad, g in sorted(degisken.items()):
        r = isleyicisiz(g)
        if pil.search(r):
            bulgu.append(f"`SKKokKabuk.{ad}` gövdede `pilDegeri` okuyor")
        for x in sorted(lekeli):
            if re.search(rf"\b{x}\b", r):
                bulgu.append(f"`SKKokKabuk.{ad}` gövdede `{x}`e başvuruyor — o `pilDegeri` okur")
    return bulgu


def sikis(t: str) -> str:
    return re.sub(r"\s+", "", t)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    try:
        router = yorumsuz((KOK / ROUTER).read_text(encoding="utf-8"))
        kabuk = sozcuksuz((KOK / KABUK).read_text(encoding="utf-8"))  # yorum + dize tek geçişte (#527)
        durum = yorumsuz((KOK / DURUM).read_text(encoding="utf-8"))
        efekt = yorumsuz((KOK / EFEKT).read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"dosya okunamadı: {e.filename}")
        return rapor(yasa)

    pop = blok(router, "func popToRoot() {")
    kokk = blok(kabuk, "struct SKKokKabuk: View {")
    sekme = blok(kabuk, "private struct SKDunyaSekmesi: View {")
    dilim = blok(durum, "final class SKKabukDilimi: ObservableObject {")
    if not pop or not kokk or not sekme:
        yasa["V1"].append("`popToRoot` / `SKKokKabuk` / `SKDunyaSekmesi` gövdesi bulunamadı")
        return rapor(yasa)

    # D1
    p = sikis(pop)
    i_g, i_r = p.find("guard!activePath.isEmptyelse{"), p.find("activePath.removeAll()")
    if i_r < 0:
        yasa["D1"].append("`popToRoot` yığını boşaltmıyor (`activePath.removeAll()` yok)")
    if i_g < 0 or (i_r >= 0 and i_g > i_r):
        yasa["D1"].append("`popToRoot` boş yığına yazıyor: `activePath.removeAll()`dan önce `guard !activePath.isEmpty` yok")
    elif "yiginYazildi(activeTab,eski:[])" not in blok(pop[pop.find("guard"):], "else {").replace(" ", ""):
        yasa["D1"].append("boş dalda `yiginYazildi(activeTab, eski: [])` çağrılmıyor — tur sonu / bekleyen dokunuş sesi düşer")
    if p.count("activePath.removeAll()") > 1:
        yasa["D1"].append("`popToRoot` içinde birden çok `activePath.removeAll()`")

    # D2 · D3
    gozlem = re.compile(r"@(ObservedObject|StateObject)\b[^\n]*\bSKKabukDurumu\b")
    for ad, govde, kod, beklenen in (
        ("SKKokKabuk", kokk, "D2", "@ObservedObjectprivatevardilim=SKKabukDilimi.kok"),
        ("SKDunyaSekmesi", sekme, "D3", "@ObservedObjectprivatevardilim:SKKabukDilimi"),
    ):
        if gozlem.search(govde) or re.search(r"@(ObservedObject|StateObject)\s+(private\s+)?var\s+durum\b", govde):
            yasa[kod].append(f"`{ad}` `SKKabukDurumu`nun TAMAMINI gözlüyor — her `mod` yazımında yeniden koşar")
        if beklenen not in sikis(govde):
            yasa[kod].append(f"`{ad}` dilimini gözlemiyor (`@ObservedObject private var dilim…SKKabukDilimi`)")
        if "privatevardurum:SKKabukDurumu{.ortak}" not in sikis(govde):
            yasa[kod].append(f"`{ad}`: `durum` gözlemsiz tek kaynak erişimi değil (`private var durum: SKKabukDurumu {{ .ortak }}`)")
    if ".onChange(of:dilim.trainPili){_,_indunyaYanEtkileri()}" not in sikis(kokk):
        yasa["D2"].append("kök Train pilini dilimden izlemiyor (`.onChange(of: dilim.trainPili) { _, _ in dunyaYanEtkileri() }`) — "
                          "Dōjō ambiyansı pil değişiminde dönmez")
    if "vartrainPili:String?{SKKabukDurumu.ortak.altPil[.train]}" not in sikis(dilim):
        yasa["D2"].append("`SKKabukDilimi.trainPili` tek kaynaktan Train pilini döndürmüyor")
    if "_dilim=ObservedObject(wrappedValue:SKKabukDilimi.dunya(dunya))" not in sikis(sekme):
        yasa["D3"].append("`SKDunyaSekmesi` dilimi KENDİ dünyasından kurmuyor (`SKKabukDilimi.dunya(dunya)`)")

    # D4
    if not dilim:
        yasa["D4"].append("`SKKabukDilimi` sınıfı yok")
    else:
        d = sikis(dilim)
        kokd = sikis(blok(dilim, "static let kok: SKKabukDilimi = {"))
        dund = sikis(blok(dilim, "static func dunya(_ dunya: SKDunya) -> SKKabukDilimi {"))
        if "d.$dunyaIstegi" not in kokd or "d.$altPil.map{$0[.train]}" not in kokd:
            yasa["D4"].append("kök dilimi `$dunyaIstegi` + `$altPil.map { $0[.train] }` taşımıyor")
        for parca, ne in (("case.terminal:pil=d.$mod.map{", "terminal pili `$mod`"),
                          ("case.pro:pil=d.$proPiyasa.map{", "pro pili `$proPiyasa`"),
                          ("default:pil=d.$altPil.map{$0[dunya]}", "öteki dünyaların pili `$altPil[dunya]`"),
                          ("d.$rayCipi.map{$0[dunya]}", "açık çip `$rayCipi[dunya]`"),
                          ("d.$cipAcilisi.map{$0[dunya]}", "çip açılışı `$cipAcilisi[dunya]`")):
            if parca not in dund:
                yasa["D4"].append(f"dünya dilimi eksik: {ne}")
        if "Dunya(pil:$0,cip:$1,acilis:$2)" not in dund or "letpil:String?;letcip:String?;letacilis:Int?" not in d:
            yasa["D4"].append("dünya dilimi üç değeri (`pil` · `cip` · `acilis`) karşılaştırmıyor")
        if ".removeDuplicates().dropFirst().sink{[weakself]_inself?.objectWillChange.send()}" not in d:
            yasa["D4"].append("yayın `removeDuplicates().dropFirst()` + `objectWillChange.send()` değil "
                              "(her yazımda ya da hiç yayınlamaz)")

    # D5
    for ad, govde, izinli in (("SKDunyaSekmesi", sekme, SEKME_IZINLI), ("SKKokKabuk", kokk, KOK_IZINLI)):
        for alan in sorted(set(re.findall(r"\bdurum\.(\w+)", govde)) - izinli):
            yasa["D5"].append(f"`{ad}` gözlemsiz `durum.{alan}` okuyor — dilimde yok, görünüm bayat kalır "
                              "(dilime ekle ya da izinli listeyi gerekçesiyle genişlet)")
    for b in kok_pil_govde_okumalari(kokk):
        yasa["D5"].append(b + " — kök okuduğu alanı yeniden gözler (yalnız olay işleyicisinde izinli, #527)")
    for m in re.finditer(r"\bdurum\.altPil\b(.{0,9})", kokk):
        if not m.group(1).startswith("[.train]"):
            yasa["D5"].append("`SKKokKabuk` `durum.altPil`i `[.train]` dışında okuyor — kök dilimi yalnız Train pilini izler")

    # D6
    kd = blok(durum, "final class SKKabukDurumu: ObservableObject {")
    m = re.search(r"@Published var mod: SKMod \{\s*didSet \{([^}]*)\}", kd)
    if not m:
        yasa["D6"].append("`@Published var mod: SKMod { didSet { … } }` bulunamadı")
    else:
        if m.group(1).strip() != "modKaydiniErtele()":
            yasa["D6"].append("`mod` `didSet`i yalnız `modKaydiniErtele()` çağırmıyor — kayıt geçiş karesinin içinde yazılır")
    ert = blok(kd, "private func modKaydiniErtele() {")
    yaz_ = blok(kd, "func modKaydiniYaz() {")
    if not ert or not yaz_:
        yasa["D6"].append("`modKaydiniErtele` / `modKaydiniYaz` gövdesi yok")
    else:
        e = sikis(ert)
        i_c, i_t = e.find("bekleyenModKaydi?.cancel()"), e.find("bekleyenModKaydi=Task{")
        if i_c < 0 or i_t < 0 or i_c > i_t:
            yasa["D6"].append("erteleme önceki bekleyeni iptal etmiyor — hızlı dizide eski değer sonradan yazılabilir")
        i_s, i_g, i_y = (e.find("try?awaitTask.sleep(for:Self.modKayitErtelemesi)"), e.find("guard!Task.isCancelledelse{return}"),
                         e.find("self?.modKaydiniYaz()"))
        if min(i_s, i_g, i_y) < 0 or not (i_s < i_g < i_y):
            yasa["D6"].append("erteleme `Task.sleep` → `guard !Task.isCancelled` → `modKaydiniYaz()` sırasını taşımıyor")
        if "yaz(" in e.replace("modKaydiniYaz(", "") or "UserDefaults" in e:
            yasa["D6"].append("erteleme gövdesi kaydı doğrudan yazıyor")
        y = sikis(yaz_)
        if "yaz(SKDunya.terminal,mod.rawValue)" not in y:
            yasa["D6"].append("`modKaydiniYaz` modu yazmıyor (`yaz(SKDunya.terminal, mod.rawValue)`) — kayıt silinmiş olur")
        if not y.startswith("guardbekleyenModKaydi!=nilelse{return}") or "bekleyenModKaydi=nil" not in y:
            yasa["D6"].append("`modKaydiniYaz` bekleyeni denetleyip düşürmüyor (çift yazım / süresiz bekleyen)")
    if not re.search(r"forName:\s*UIApplication\.willResignActiveNotification[^{]*\{[^}]*\{\s*self\?\.modKaydiniYaz\(\)\s*\}", kd):
        yasa["D6"].append("uygulama öne çıkmayı bırakırken bekleyen kayıt yazılmıyor (`willResignActiveNotification` → `modKaydiniYaz()`)")
    ms = re.search(r"static let modKayitErtelemesi: Duration = \.milliseconds\((\d+)\)", kd)
    if not ms:
        yasa["D6"].append("`modKayitErtelemesi` sabiti (`Duration = .milliseconds(N)`) yok")
    elif not (50 <= int(ms.group(1)) <= 1000):
        yasa["D6"].append(f"`modKayitErtelemesi` {ms.group(1)} ms — 50…1000 dışında")

    # D7
    fl = blok(efekt, "private static func flag(_ key: String) -> Bool {")
    by = blok(efekt, "static func bayraklariBayatla() {")
    if not fl or not by:
        yasa["D7"].append("`EffectsSettings.flag` / `bayraklariBayatla` gövdesi yok")
    else:
        f = sikis(fl)
        sira = [f.find(x) for x in ("_=bayrakGozcusu", "bayrakKilidi.lock()", "ifletb=bayrakBellegi[key]{bayrakKilidi.unlock()returnb}",
                                    "letokunan=bayrakNesli", "bayrakKilidi.unlock()letd=UserDefaults.standard",
                                    "letb=d.object(forKey:key)==nil?true:d.bool(forKey:key)", "bayrakKilidi.lock()ifbayrakNesli==okunan{bayrakBellegi[key]=b}bayrakKilidi.unlock()returnb")]
        if min(sira) < 0 or sira != sorted(sira):
            yasa["D7"].append("`flag` gövdesi önbellek sözleşmesini taşımıyor (gözcü → bellek → nesil → kilit dışı okuma, «yoksa AÇIK» → "
                              "nesil aynıysa yaz)")
        b = sikis(by)
        if "bayrakNesli&+=1" not in b or "bayrakBellegi.removeAll(" not in b or not b.startswith("bayrakKilidi.lock()"):
            yasa["D7"].append("`bayraklariBayatla` nesli artırıp belleği boşaltmıyor — ayar düğmesi bayat kalır")
    if not re.search(r"bayrakGozcusu: NSObjectProtocol = NotificationCenter\.default\.addObserver\(\s*forName: UserDefaults\.didChangeNotification,"
                     r"\s*object: nil,\s*queue: nil\s*\)\s*\{ _ in bayraklariBayatla\(\) \}", efekt):
        yasa["D7"].append("gözcü `UserDefaults.didChangeNotification` (`object: nil`, `queue: nil`) → `bayraklariBayatla()` değil "
                          "(başka örnekten yazım kaçar ya da bayatlama geç gelir)")

    # D8 — açık ad (`SKKabukDilimi.mod`, `: SKKabukDilimi = .mod`) VE tür adı yazılmamış üye (`ObservedObject(wrappedValue:
    # .mod)`, `SKDunyaSekmesi(dilim: .mod)`). Yalın `.mod`: önünde tanımlayıcı / `)` / `]` / `?` / `!` / `"` yok (üye erişimi
    # değil), ardından harf-rakam ya da `(` yok (`SKAjanEylem.mod(hedef)` ilişkili değerli başka bir case). Depoda bugün
    # yalın `.mod` yalnız o case'tir (`SKAjan.swift:409`, `SKAjanDurumu.swift:101`). Satır başı zincir (`\n    .mod`) de
    # sayılır: `mod` adlı bir değiştirici/özellik yok. Yasa `SKKabukDilimi` `static let mod` taşıdıkça açıktır.
    statik = set(re.findall(r"\bstatic\s+(?:let|var|func)\s+(\w+)", dilim)) if dilim else set()
    acik_ad = re.compile(r"\bSKKabukDilimi\s*\.\s*mod\b")
    yalin = re.compile(r"(?<![A-Za-z0-9_)\]?!\"])\.mod(?![A-Za-z0-9_])(?!\s*\()")
    for f in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        yol = str(f.relative_to(KOK))
        if yol == MOD_DILIMI_EVI:
            continue
        try:
            t = sozcuksuz(f.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError) as e:
            yasa["V1"].append(f"okunamadı: {yol} ({e})")
            continue
        if acik_ad.search(t) or ("mod" in statik and yalin.search(t)):
            yasa["D8"].append(f"`{yol}` `SKKabukDilimi.mod` gözlüyor — mod dilimi yalnız `{MOD_DILIMI_EVI}`te")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X476 GEÇİŞ DAR GÖZLEM (FUN ↔ RANKED)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · boş yığına yazım yok · kök ve dünya sekmesi yalnız kendi dilimini gözler · dilim okunan her alanı kapsar · mod kaydı karenin dışında · efekt bayrakları önbellekli, yazımda bayatlar · mod dilimi yalnız ajan dünyasında")
    return 0


if __name__ == "__main__":
    sys.exit(main())
