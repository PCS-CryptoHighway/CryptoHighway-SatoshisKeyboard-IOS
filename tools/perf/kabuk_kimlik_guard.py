#!/usr/bin/env python3
"""
KİMLİK NÖBETİ — aynı içerik iki dalda kurulmaz (uygulama geneli)
(2026-10-22, iOS Blok 381 · DERSLER KARAR 119 O1; Blok 384: rol kuralıyla
uygulama geneline genişledi; dal `sk-ios-kimlik-384`)

═══ KAPATILAN KUSUR (ölçüldü, Blok 371 karnesi `karne/ilk-371/SAYIM.md`) ═══
Pro › ACTIVITY ilk dokunuşta ActivityView iki kez kuruluyordu (R1: doğum 2,
ölüm 1, `fetchEquippedItems` 4; 2 koşu × EN/TR). Kök `SKUstCamYuvasi`:
`if icerikte { content.overlay(…) } else { content.safeAreaInset(…) }`.
`icerikte` (`cubukIcerikte`) çipe dokununca `true → false` döner; `content`
öteki dala geçer, SwiftUI onu YENİ kimlik sayar: alt ağacın bütün `@State`/
`@StateObject`ı sıfırlanır, her `.task` iki kez koşar (iptal edilen ilki de
ağ çağrısını yapıyordu). Dalsız ikiz (R4) ve Train yolu (R3): doğum 1, çağrı 2.
Düzeltme O1: `content` tek kez, dal yalnız bindirme/inset kapanışının içinde.
Blok 381 sonrası R1: doğum 1, çağrı 2 (4/4, `karne/ustcam-381/SAYIM.md`).

Blok 384 (rol kuralı, plan §0.3): aynı rol — "sarılan içerik, çalışma anında
dönen bir koşulun iki dalında" — üç yerde daha vardı ve O1'e geçti:
`SKSunumBilgiNabzi` (ⓘ modu aç/kapa: her ⓘ yeniden kuruluyordu) ·
`TorenVurusuModifier` (oyuncunun Hareket ayarı) · `AmbientBreath` (`gatesOpen`:
sahne aktif/pasif · Düşük Güç · Hareketi Azalt · ambient ayarı — uygulama arka
plana gidip dönünce sarılan alt ağaç yeniden kuruluyordu).

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 `CryptoHighway/**/*.swift` içindeki her `ViewModifier` gövdesinde
   (`func body(content: Content) -> some View`) `content` aynı `if/else`
   zincirinin ya da aynı `switch`in İKİ ayrı dalında geçmez.
Y1b Aynı yasa içerik SARAN görünümlerde: `struct X<…: View>: View`in
   içerik özelliği (`@ViewBuilder let f: (…) -> T` ya da `let f: T`, T görünüm
   tip parametresi) `body` içinde iki dalda geçmez.
   İstisna 1 — `if #available(…)` (koşul YALNIZ bu): işletim sistemi sürümü
   süreç boyunca değişmez. (`#if` derleme dalıdır, `if` sayılmaz.)
   İstisna 2 — ADLI istisnalar (`ISTISNALAR`, dosya · yapı · koşul metni +
   gerekçe): koşul bir ÖRNEĞİN ömrü boyunca sabittir (çağrı yerinde literal,
   `let` özellik ya da kökte bir kez konan ortam değeri). Koşul metni değişirse
   istisna tutmaz → kırmızı; istisnanın yeri kaybolursa → Y3 BAYAT.
Y2 `SKUstCamYuvasi` (O1 biçimi): gövdede `content` TAM BİR kez, hiçbir `{`
   bloğunun içinde değil (gövde derinliği 0); dal yalnız kapanışlarda:
   `.overlay(alignment: .top) {` içinde `if icerikte { SKSaatSeridi() }`,
   `.safeAreaInset(edge: .top, spacing: 0) {` içinde
   `if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }`. Eksiltme
   yok: saat şeridi ve üst cam ikisi de yerinde.
Y3 Adlı istisnaların her biri ağaçta bulunur (bayat istisna kırmızı); gerekçesi
   mekanik olarak denetlenebilenler denetlenir (Y4).
Y4 İstisna gerekçeleri hâlâ doğru: `.rdlTus(` çağrıları yalnız literal rol ·
   `SKAksiyonTusu` `boy:` yalnız `.esnek(`/`.sabit(` literali · `SignalYenileme`
   tek çağrı `acik: !gomulu` ve `gomulu` sabit özellik · `SKPiyasaBaslik`
   çağrıları `itilen: itilen` ve `itilen` sabit özellik · `zoomNamespace` ortamı
   tek yerde konur · `skIzSahnesi` ortamı yalnız kökte (`kokSahnesi`) ve
   `SKIzAltSahnesi`nde konur · `SKKlavyeNefesSurucusu(yuzey:` literal yüzey ya
   da sabit `yuzey` özelliği. "Sabit özellik" = görünüm yapısının sarmalayıcısız
   (`@State`/`@Binding`/`@Published`/`@Environment` … değil) `let`/`var`'ı, init
   dışında atanmaz: görünüm değer tipidir, örneğin ömrü boyunca değişmez.
Y5 Blok 384 O1 biçimleri (eksiltme yok):
   · `SKSunumBilgiNabzi`: `content` tek kez, derinlik 0; nabız `.background {
     if acik {` + `.overlay { if acik {` kapanışında; nabız sürücüsü
     `AmbientBreath` + `rdlVurgu` dolgusu + halka yerinde.
   · `TorenVurusuModifier`: `content` tek kez, derinlik 0; `keyframeAnimator`
     yerinde; Hareket ayarı (`EffectsSettings.motionOn`) kapanışın İÇİNDE
     okunur ve ölçek + halka ikisini de susturur; `azalt` yalnız ölçeği.
   · `AmbientBreath`: `content(` tek kez, hiçbir if/switch dalında değil (tek
     TimelineView kapanışının içinde); `TimelineView(.animation(
     minimumInterval: 1.0 / 20.0, paused: !gatesOpen))`; kapı kapalıyken
     faz 0.5 (dinlenme); dört kapı aynen + `onde` + `gorunur` (Blok 529-d1:
     görünmeyen kökte nefes sürmez; onAppear/onDisappear çifti yerinde).
Y0 VAKUM: kaynak klasörü, en az bir ViewModifier gövdesi, `SKUstCamYuvasi`
   ve Y5'in üç yapısı bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir.
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
KABUK = KAYNAK / "SK" / "Kabuk" / "SKKabuk.swift"
SUNUM = KAYNAK / "SK" / "Sunum" / "SKSunumPaneli.swift"
TOREN = KAYNAK / "Components" / "Common" / "TorenVurusu.swift"
NEFES = KAYNAK / "Utils" / "AmbientBreath.swift"
GOVDE = r"func body\(content: Content\) -> some View"
CONTENT = re.compile(r"\bcontent\b")
AVAILABLE = re.compile(r"#available\([^()]*\)")

# (dosya, yapı[.özellik], koşul metni) → gerekçe. Koşul bir örneğin ömrü boyunca sabit.
ISTISNALAR = {
    ("Extensions&Enums/RDLTus.swift", "RDLTusModifier", "rol"):
        "rol çağrı yerinde literal (`.rdlTus(.birincil)` …), örnek ömrü boyunca sabit (Y4).",
    ("SK/Bilesen/SKAksiyonTusu.swift", "SKAksiyonTusuBoyuModifier", "boy"):
        "boy çağrı yerinde `.esnek(…)`/`.sabit(…)` literali, örnek ömrü boyunca sabit (Y4).",
    ("Extensions&Enums/ZoomGecisi.swift", "ZoomKaynagi", "#available(iOS 18.0, *), let ns"):
        "OS sürümü + kökte bir kez konan `@Namespace` (MainTabView); konum başına sabit (Y4).",
    ("Extensions&Enums/ZoomGecisi.swift", "ZoomVarisi", "#available(iOS 18.0, *), let ns"):
        "OS sürümü + kökte bir kez konan `@Namespace` (MainTabView); konum başına sabit (Y4).",
    ("SK/KaynakIzi/SKIzKodu.swift", "SKIzAltSahnesi", "ust == nil"):
        "üst sahne ortamı kökte bir kez konur; nil olup olmaması ağaçtaki KONUMA bağlı, sabit (Y4).",
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", "SKPiyasaBaslik", "itilen && !kabukIcinde"):
        "`itilen` ekranın `let`i, `skKabukIcinde` konum ortamı; örnek ömrü boyunca sabit (Y4).",
    ("View/Main/Signal/Signal.swift", "SignalYenileme", "acik"):
        "`acik: !gomulu`, `gomulu` Signal'in `let`i; örnek ömrü boyunca sabit (Y4).",
    ("SK/Klavye/SKKlavyeKademeGorunumu.swift", "SKKlavyeNefesSurucusu.icerik", "yuzey"):
        "yüzey çağrı yerinde literal (`nefes_yerlesimi_guard` IZINLI), örnek ömrü boyunca sabit (Y4).",
}


_JETON = re.compile(r'//[^\n]*|/\*[\s\S]*?(?:\*/|\Z)|"(?:[^"\\]|\\.)*"?')
_MASKE = {}


def _maske_parca(m) -> str:
    s = m.group(0)
    if s.startswith('"'):
        return '"' + " " * max(0, len(s) - 2) + ('"' if len(s) >= 2 else "")
    return re.sub(r"[^\n]", " ", s)


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (uzunluk korunur)."""
    return _JETON.sub(_maske_parca, metin)


def maskeli(p: Path) -> str:
    """Dosyanın maskeli metni — dosya başına bir kez okunur."""
    if p not in _MASKE:
        _MASKE[p] = maskele(p.read_text(encoding="utf-8", errors="replace"))
    return _MASKE[p]


def kapanis(metin: str, ac: int) -> int:
    """`metin[ac] == '{'` → eşleşen `}`ün indeksi (yoksa -1)."""
    d = 0
    for j in range(ac, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return j
    return -1


def govdeler(metin: str):
    """ViewModifier gövdeleri: (satır, yapı adı, içerik deseni, gövde başı, gövde sonu)."""
    for m in re.finditer(GOVDE, metin):
        ac = metin.find("{", m.end())
        son = kapanis(metin, ac) if ac >= 0 else -1
        if son < 0:
            continue
        adlar = re.findall(r"struct (\w+)(?:<[^>]*>)?\s*:\s*ViewModifier", metin[:m.start()])
        yield metin[:m.start()].count("\n") + 1, (adlar[-1] if adlar else "?"), CONTENT, ac + 1, son


def saricilar(metin: str):
    """İçerik saran görünümler: (satır, `Yapı.özellik`, desen, body başı, body sonu)."""
    for sm in re.finditer(r"struct (\w+)<([^>]*)>\s*:\s*View\s*\{", metin):
        tipler = set(re.findall(r"(\w+)\s*:\s*View\b", sm.group(2)))
        if not tipler:
            continue
        ac = sm.end() - 1
        son = kapanis(metin, ac)
        if son < 0:
            continue
        g = metin[ac:son]
        tip = "|".join(sorted(tipler))
        ozellikler = set(re.findall(r"(?:let|var) (\w+)\s*:\s*\([^)]*\)\s*->\s*(?:" + tip + r")\b", g)) \
            | set(re.findall(r"(?:let|var) (\w+)\s*:\s*(?:" + tip + r")\s*$", g, re.M))
        bm = re.search(r"var body: some View \{", g)
        if not bm or not ozellikler:
            continue
        bac = ac + g.find("{", bm.end() - 1)
        bson = kapanis(metin, bac)
        for oz in sorted(ozellikler):
            yield (metin[:sm.start()].count("\n") + 1, f"{sm.group(1)}.{oz}",
                   re.compile(r"\b" + oz + r"\b"), bac + 1, bson)


def dallar(govde: str):
    """Gövdedeki her if/else zinciri ve switch: (tür, koşul, [dal metinleri])."""
    sonuc = []
    for m in re.finditer(r"(?<![#\w])(if|switch)\b", govde):
        once = govde[:m.start()].rstrip()
        if m.group(1) == "if" and re.search(r"(?<![#\w])else$", once):
            continue  # `else if` zincirin parçası; zinciri baştaki `if` okur
        ac = govde.find("{", m.end())
        if ac < 0:
            continue
        kosul = re.sub(r"\s+", " ", govde[m.end():ac]).strip()
        son = kapanis(govde, ac)
        if son < 0:
            continue
        if m.group(1) == "switch":
            ic = govde[ac + 1:son]
            parca = re.split(r"(?m)^\s*(?:case\b|default\s*:)", ic)
            sonuc.append(("switch", kosul, parca[1:]))
            continue
        kollar = [govde[ac + 1:son]]
        j = son + 1
        while True:
            e = re.match(r"\s*else\s*", govde[j:])
            if not e:
                break
            j += e.end()
            if govde.startswith("if", j) and not re.match(r"\w", govde[j + 2:j + 3]):
                ac2 = govde.find("{", j)
            elif govde.startswith("{", j):
                ac2 = j
            else:
                break
            son2 = kapanis(govde, ac2)
            if son2 < 0:
                break
            kollar.append(govde[ac2 + 1:son2])
            j = son2 + 1
        sonuc.append(("if", kosul, kollar))
    return sonuc


def derinlik0(govde: str, konum: int) -> bool:
    return govde[:konum].count("{") == govde[:konum].count("}")


def yapi_govdesi(metin: str, imza: str):
    """`imza`dan sonraki ilk `{ … }` (maskeli metinde) ya da None."""
    m = re.search(imza, metin)
    if not m:
        return None
    ac = metin.find("{", m.end() - 1)
    son = kapanis(metin, ac) if ac >= 0 else -1
    return metin[ac + 1:son] if son >= 0 else None


def tek_content(ad: str, govde: str, desen, ihlaller, derinlik: bool = True):
    """İçerik tam bir kez; `derinlik` ise gövde derinliği 0, değilse hiçbir if/switch dalında değil."""
    konumlar = [x.start() for x in desen.finditer(govde)]
    if len(konumlar) != 1:
        ihlaller.append(f"Y5 `{ad}` gövdesinde içerik {len(konumlar)} kez (tam 1).")
    elif derinlik and not derinlik0(govde, konumlar[0]):
        ihlaller.append(f"Y5 `{ad}` içeriği bir blok/dal içinde çiziyor (gövde derinliği 0 değil).")
    elif not derinlik and any(desen.search(k) for _, _, kollar in dallar(govde) for k in kollar):
        ihlaller.append(f"Y5 `{ad}` içeriği bir if/switch dalında çiziyor.")


def main() -> int:
    ihlaller = []
    dosyalar = sorted(KAYNAK.rglob("*.swift")) if KAYNAK.is_dir() else []
    if not dosyalar or not KABUK.is_file():
        print("🔴 KİMLİK İHLALİ: Y0 kaynak klasörü / SKKabuk.swift bulunamadı — vakum.")
        return 1
    toplam = surum = 0
    kullanilan = set()
    ust = None
    for p in dosyalar:
        m = maskeli(p)
        rel = str(p.relative_to(KAYNAK))
        for satir, ad, desen, bas, son in list(govdeler(m)) + list(saricilar(m)):
            toplam += 1
            g = m[bas:son]
            if ad == "SKUstCamYuvasi" and p == KABUK:
                ust = g
            for tur, kosul, kollar in dallar(g):
                icerenler = sum(1 for k in kollar if desen.search(k))
                if icerenler < 2:
                    continue
                if tur == "if" and AVAILABLE.fullmatch(kosul):
                    surum += 1
                    continue
                if (rel, ad, kosul) in ISTISNALAR:
                    kullanilan.add((rel, ad, kosul))
                    continue
                ihlaller.append(f"Y1 {p.relative_to(KOK)}:{satir} `{ad}`: içerik aynı `{tur} {kosul}` yapısının "
                                f"{icerenler} dalında — koşul dönünce alt ağaç yeni kimlikle yeniden kurulur.")
    if toplam == 0 or ust is None:
        print(f"🔴 KİMLİK İHLALİ: Y0 gövde {toplam} · `SKUstCamYuvasi` {'yok' if ust is None else 'var'} — vakum.")
        return 1

    # Y2 — SKUstCamYuvasi O1 biçimi.
    konumlar = [x.start() for x in CONTENT.finditer(ust)]
    if len(konumlar) != 1:
        ihlaller.append(f"Y2 `SKUstCamYuvasi` gövdesinde `content` {len(konumlar)} kez (tam 1).")
    elif not derinlik0(ust, konumlar[0]):
        ihlaller.append("Y2 `SKUstCamYuvasi` `content`i bir blok/dal içinde çiziyor (gövde derinliği 0 değil).")
    duz = re.sub(r"\s+", " ", ust)
    for kalip in (r"\.overlay\(alignment: \.top\) \{ if icerikte \{ SKSaatSeridi\(\) \} \}",
                  r"\.safeAreaInset\(edge: \.top, spacing: 0\) \{ if !icerikte \{ SKUstCam\(dunya: dunya, etkinCip: etkinCip\) \} \}"):
        if not re.search(kalip, duz):
            ihlaller.append(f"Y2 `SKUstCamYuvasi`: `{kalip.replace(chr(92), '')}` yok — dal kapanışın içinde değil ya da öğe eksik.")

    # Y3 — bayat istisna.
    for anahtar in sorted(set(ISTISNALAR) - kullanilan):
        ihlaller.append(f"Y3 adlı istisna BAYAT: {anahtar[0]} `{anahtar[1]}` `{anahtar[2]}` ağaçta yok — "
                        "kod düzeldiyse istisnayı sil, koşul değiştiyse gerekçeyi yeniden kur.")

    # Y4 — istisna gerekçeleri.
    def sabit_ozellik(metin: str, ad: str) -> bool:
        """`let/var ad:` bildirimlerinin hepsi sarmalayıcısız ve init dışında `ad =` ataması yok."""
        bildirim = re.findall(r"(?m)^[ \t]*((?:@\w+[^\n]*?)?)\b(?:let|var) " + ad + r"\s*:", metin)
        if not bildirim or any(x.strip() for x in bildirim):
            return False
        atamalar = re.findall(r"(?<![\w.])(?:self\.)?" + ad + r"\s*=(?!=)", metin)
        return len(atamalar) <= len(re.findall(r"self\." + ad + r"\s*=\s*" + ad + r"\b", metin))
    def tum(desen):
        for p in dosyalar:
            for no, s in enumerate(maskeli(p).split("\n"), 1):
                if re.search(desen, s):
                    yield p, no, s
    for p, no, s in tum(r"\.rdlTus\("):
        if not re.search(r"\.rdlTus\(\.(birincil|ikincil|ucuncul)\)", s) and "func rdlTus" not in s:
            ihlaller.append(f"Y4 {p.relative_to(KOK)}:{no}: `.rdlTus(` literal rol almıyor — RDLTus istisnasının gerekçesi düştü.")
    for p, no, s in tum(r"\bboy: "):
        if re.search(r"SKAksiyonTusu|asgariYukseklik|genislik:", s) or "SKAksiyonTusu(" in s:
            if not re.search(r"boy: \.(esnek|sabit)\(", s) and "boy: SKAksiyonTusuBoyu" not in s and "boy: boy" not in s:
                ihlaller.append(f"Y4 {p.relative_to(KOK)}:{no}: `SKAksiyonTusu` `boy:` literal değil — istisnanın gerekçesi düştü.")
    sy = [(p, no, s) for p, no, s in tum(r"SignalYenileme\(")]
    sig = maskeli(KAYNAK / "View/Main/Signal/Signal.swift")
    if len(sy) != 1 or "acik: !gomulu" not in sy[0][2] or not sabit_ozellik(sig, "gomulu"):
        ihlaller.append("Y4 `SignalYenileme` tek çağrı `acik: !gomulu` + sabit `gomulu` değil — istisnanın gerekçesi düştü.")
    for p, no, s in tum(r"SKPiyasaBaslik\(itilen:"):
        if "SKPiyasaBaslik(itilen: itilen," not in s or not sabit_ozellik(maskeli(p), "itilen"):
            ihlaller.append(f"Y4 {p.relative_to(KOK)}:{no}: `SKPiyasaBaslik` `itilen` ekranın sabit özelliği değil — istisnanın gerekçesi düştü.")
    zn = [x for x in tum(r"\.environment\(\\\.zoomNamespace,")]
    if len(zn) != 1:
        ihlaller.append(f"Y4 `zoomNamespace` ortamı {len(zn)} yerde konuyor (tam 1, kök) — Zoom istisnasının gerekçesi düştü.")
    for p, no, s in tum(r"\.environment\(\\\.skIzSahnesi,"):
        if "SKIzBalonu.kokSahnesi" not in s and not (p.name == "SKIzKodu.swift" and "skIzSahnesi, ad)" in s):
            ihlaller.append(f"Y4 {p.relative_to(KOK)}:{no}: `skIzSahnesi` kök/alt sahne dışında konuyor — istisnanın gerekçesi düştü.")
    for p, no, s in tum(r"SKKlavyeNefesSurucusu\(yuzey:"):
        if not re.search(r"SKKlavyeNefesSurucusu\(yuzey: \.(envanter|ors|karne)\)", s) and not (
                "SKKlavyeNefesSurucusu(yuzey: yuzey)" in s and sabit_ozellik(maskeli(p), "yuzey")):
            ihlaller.append(f"Y4 {p.relative_to(KOK)}:{no}: `SKKlavyeNefesSurucusu` yüzeyi literal değil — istisnanın gerekçesi düştü.")

    # Y5 — Blok 384 O1 biçimleri.
    sun = yapi_govdesi(maskele(SUNUM.read_text(encoding="utf-8")) if SUNUM.is_file() else "",
                       r"struct SKSunumBilgiNabzi: ViewModifier \{[\s\S]*?" + GOVDE + r" \{")
    tor = yapi_govdesi(maskele(TOREN.read_text(encoding="utf-8")) if TOREN.is_file() else "",
                       r"struct TorenVurusuModifier<Tetik: Equatable>: ViewModifier \{[\s\S]*?" + GOVDE + r" \{")
    nef = yapi_govdesi(maskele(NEFES.read_text(encoding="utf-8")) if NEFES.is_file() else "",
                       r"struct AmbientBreath<Content: View>: View \{[\s\S]*?var body: some View \{")
    if sun is None or tor is None or nef is None:
        print("🔴 KİMLİK İHLALİ: Y0 `SKSunumBilgiNabzi` / `TorenVurusuModifier` / `AmbientBreath` gövdesi bulunamadı — vakum.")
        return 1
    tek_content("SKSunumBilgiNabzi", sun, CONTENT, ihlaller)
    sd = re.sub(r"\s+", " ", sun)
    if not re.search(r"\.background \{ if acik \{ SKSunumBilgiNabziArka\(\) \} \}", sd) \
            or not re.search(r"\.overlay \{ if acik \{ SKSunumBilgiNabziHalka\(\) \} \}", sd) \
            or "let acik = SKSunumDurumu.ortak.bilgiModu" not in sd:
        ihlaller.append("Y5 `SKSunumBilgiNabzi`: nabız `.background { if acik {` + `.overlay { if acik {` kapanışında değil.")
    sunum_m = re.sub(r"\s+", " ", maskele(SUNUM.read_text(encoding="utf-8")))
    # 543-b (2026-11-01): ⓘ nabzı `AmbientNabiz` katman kipinde — dolgu 0.18 ↔ 0.40 (eski
    # `rdlVurgu.opacity(0.18 + 0.22 * faz)`), halka 1 pt, ölçek 1 + 0.35 × faz, opaklık 1 − faz.
    for p_ in ("AmbientNabiz(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu, renk: .rdlVurgu, "
               "bicim: .nokta(dip: 0.18, tepe: 0.40))",
               "AmbientNabiz(screenKey: anahtar, period: SKCanliRozeti.nabizPeriyodu, renk: .rdlVurgu, "
               "bicim: .halka(cizgi: 1, olcek: 0.35))"):
        if p_ not in sunum_m:
            ihlaller.append(f"Y5 ⓘ nabzı eksildi: `{p_}` yok.")
    tek_content("TorenVurusuModifier", tor, CONTENT, ihlaller)
    td = re.sub(r"\s+", " ", tor)
    if ".keyframeAnimator(" not in td or "let acik = EffectsSettings.motionOn" not in td \
            or ".scaleEffect(acik && yolAlsin ? kare.olcek : 1.0)" not in td or ".opacity(acik ? kare.halka : 0)" not in td:
        ihlaller.append("Y5 `TorenVurusuModifier`: Hareket ayarı kapanışın içinde ölçek + halkayı susturmuyor ya da tören eksik.")
    tek_content("AmbientBreath", nef, re.compile(r"\bcontent\("), ihlaller, derinlik=False)
    nd = re.sub(r"\s+", " ", nef)
    if "TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: !gatesOpen))" not in nd \
            or "gatesOpen ? (sin(2 * .pi * t / period) + 1) / 2 : 0.5" not in nd:
        ihlaller.append("Y5 `AmbientBreath`: tek TimelineView (`paused: !gatesOpen`) + kapalıyken faz 0.5 biçimi değil.")
    nefes_m = re.sub(r"\s+", " ", maskele(NEFES.read_text(encoding="utf-8")))
    for kapi in ("EffectsSettings.ambientOn", "!reduceMotion", "!ProcessInfo.processInfo.isLowPowerModeEnabled",
                 "&& onde", "&& gorunur", ".onAppear { gorunur = true }", ".onDisappear { gorunur = false }"):
        if kapi not in nefes_m:
            ihlaller.append(f"Y5 `AmbientBreath` kapısı eksildi: `{kapi}`.")

    if ihlaller:
        print(f"🔴 KİMLİK İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: DERSLER KARAR 119 (O1) + rol kuralı · iOS 371/381 karneleri · DURUM.md › Blok 381 · 384.")
        return 1
    print(f"✅ KİMLİK TEMİZ: {len(dosyalar)} dosya · {toplam} gövde (ViewModifier + içerik saran) · içerik iki dalda 0 "
          f"(`#available` {surum} · adlı istisna {len(kullanilan)}/{len(ISTISNALAR)}, gerekçeler tutuyor) · "
          "`SKUstCamYuvasi` O1 · ⓘ nabzı · tören · AmbientBreath O1")
    return 0


sys.exit(main())
