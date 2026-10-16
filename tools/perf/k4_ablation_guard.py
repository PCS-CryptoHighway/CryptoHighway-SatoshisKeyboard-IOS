#!/usr/bin/env python3
"""
K4 ABLATION ANAHTARLARI NÖBETİ — ölçüm anahtarları ürüne sızamaz, kopyalar özgünden sapamaz
(2026-10-16, iOS Blok 365 · K4 · Ö3; dal `sk-ios-ilk-365`)

═══ KONU ═══════════════════════════════════════════════════════════════
`CryptoHighway/SK/Kabuk/SKK4Ablation.swift` ve ürün dosyalarındaki yuvalar
Pro / Activity ilk dokunuş takılmasının alt ağaç paylarını ablation ile
ölçer (mimari not `IOS-O3-TIP-AZALTMA-MIMARI-NOTU.md` §6 K4). Bu bir ÖLÇÜM
aracıdır: Release'te derlenmez; DEBUG'da varsayılan kapalıdır; derleme
zamanı anahtarlarının `#else` dalı ürünün özgün metnidir; struct kopyaları
özgün metinle birebirdir. Nöbet bunu yapısal olarak tutar.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 Yardımcı dosya baştan sona `#if DEBUG || SK_K4_ABLATION` … `#endif`
   içindedir (ilk kod satırı koşul, son kod satırı `#endif`).
Y2 Yardımcıya her atıf (`SKK4Ablation` · `SKK4Sayac` · `.k4Kart(` ·
   `.k4ActivityIsaret(` · `K4DunyaGovdesi` · `K4NotrOda` · `K4ProListeSekmesi`) yardımcı dosya dışında YALNIZ
   `#if DEBUG || SK_K4_ABLATION` ya da bir K4 derleme bayrağının (`SK_K4_FC_DUZ`
   · `SK_K4_DUNYA_STRUCT` · `SK_K4_SEKME_STRUCT`) `#if` dalı içindedir
   (`#else` dalı ürün yoludur, atıf taşımaz).
Y3 Altı K4 bayrağı `project.pbxproj`da ve hiçbir `.xcconfig`te YOK — yalnız
   xcodebuild satırıyla verilir; Release varsayılanı kapalı. (Beşinci:
   `SK_K4_O7_YAYINSIZ`, Y10; altıncı: `SK_K4_USTCAM_DUZ`, Y14.)
Y4 Çalışma zamanı varsayılanı KAPALI: `anahtarlar` `-sk_k4` argümanı yoksa
   `[]` döner; `taskGecik` `task_gecik` yoksa anında döner; `kartKapali`
   yalnız `anahtarlar`a bakar.
Y5 Derleme zamanı anahtarlarının `#else` dalı ürünün özgün metnini taşır:
   FC_DUZ → `FocusChamberEnvironment(phase: heaterPhase)` · DUNYA_STRUCT →
   `if let cfg { world(cfg, w: w, h: h) }` + `else { neutralChamber(w: w, h: h) }`
   · SEKME_STRUCT → `Group {` + `switch selectedOption {`; `#if` dalı ise
   sırasıyla `Color.rdlDerinlik` · `K4DunyaGovdesi(` + `K4NotrOda(` ·
   `K4ProListeSekmesi(` taşır.
Y6 Kopya yok / kopya birebir: `K4DunyaGovdesi` · `K4NotrOda` gövdesi özgün
   `world` / `neutralChamber`ı (dosya içi uzantıdan) aynen çağırır, bu iki
   fonksiyonun tek tanımı vardır; `K4ProListeSekmesi` = özgün sekme
   `Group { switch … }` + `.animation` (12 boşluk sola) birebir.
Y7 `.task` gecikme yuvası: `await SKK4Ablation.taskGecik()` tam TASK_YUVASI
   kez; her biri `.task {` satırının hemen ardında, `#if DEBUG ||
   SK_K4_ABLATION` … `#endif` içinde ve gövdenin İLK ifadesidir.
Y8 Kart yuvası: `.k4Kart("ad")` tam KART_YUVASI kez; adlar yardımcıdaki
   `kartlar` kümesinin alt kümesidir.
Y9 Ölçüm aracı: UITest `-sk_k4` argümanını yalnız runner ortamı `SK_K4`
   doluysa ekler; okuyucu `PAY_ESIK` varsayılanı 250 (263 davranışı).
Y10 Ö7-K8 yayınsız bayraklar (`SK_K4_O7_YAYINSIZ`, mimari not Ö7 §5–§7):
   `LFAViewModel`de tam 4 blok; `#if` dalı = `#else` dalının `@Published`sız
   hâli (alan adı, tipi, varsayılanı aynen); `#if` dallarındaki alanlar tam
   YAYINSIZ beşlisi; beşlinin uygulamada OKUYUCUSU 0 (LFAViewModel dışı hiçbir
   anılış yok; içeride yalnız bildirim ve `ad = …` yazımı). Biri okumaya
   başlarsa kırmızı: yayınsız kopya artık davranış değiştirir. (Blok 371 istisnası:
   yardımcıdaki `adla("ad", vm.$ad)` ölçüm aboneliği, Y13 onu `#if !SK_K4_O7_YAYINSIZ`
   içinde tutar.)
Y11 Ö7-K8 sayaç yuvaları: `LFAViewModel.init()` tek satır `SKK4Ablation.lfaGozle(self)`
   (koşul altında); `fetchEquippedItems` gövdesinin ilk ifadesi koşul altında
   `if SKK4Ablation.esyaCagrisi() { return }` (tam 1); `ActivityView`de
   `.k4ActivityIsaret()` tam 1; sayaç yalnız `sayac`/`esya_tek` anahtarıyla
   açılır, atlama yalnız `esya_tek` ile olur (varsayılan: her çağrı koşar).
Blok 371 · Ö7-e teşhis anahtarları (mimari not `IOS-O7E-TASK-CIFT-MIMARI-NOTU.md` §8):
Y12 `kimlik`: `@StateObject private var k4Ornek = SKK4Ornek("<ad>")` tam DÖRT
   görünümde birer kez (ActivityView · LFAButton · LFAEquipmentSection ·
   CryptoView; ad dosyaya bağlı); etiketli `.task` yuvası `taskGecik("<ad>")`
   aynı dört adla birer kez; adlar yardımcıdaki `gorunumler` listesine eşit.
   Kayıt yalnız `kimlik` anahtarıyla: `SKK4Kimlik.acik` = `kimlik`, `kaydet` ve
   `kokGorundu` `guard acik` ile başlar, etiketli `taskGecik` anahtar yoksa
   etiketsize devreder. Dal kayıtları: `SKUstCamYuvasi` gövdesinde `ustcam`
   tam 1 · `SKRayKoku.icerik`te `"cip"` ve `"kok"` birer · kök `onAppear`ta
   `kokGorundu()` tam 1.
Y13 `yayin_ad`: `gozle` içindeki `adla("x", vm.$x)` kümesi LFAViewModel'in
   `@Published` kümesine (dosyadan sayılır, `#if`/`#else` iki dal) EŞİT; her
   çağrıda ad = alan; yayınsız beşli `#if !SK_K4_O7_YAYINSIZ` içinde; ad
   aboneliği yalnız `yayin_ad` anahtarıyla (`guard adAcik`), `objectWillChange`
   aboneliği yalnız `acik` ile.
Y14 `SK_K4_USTCAM_DUZ` (bayrak Y3 listesinde): `SKUstCamYuvasi` gövdesinde tam
   1 blok; `#else` dalı ürünün özgün if/else metni (satır satır); `#if` dalında
   `content` TAM BİR kez ve dalın ilk kod satırı (hiçbir `if` içinde değil),
   dal yalnız `.overlay(alignment: .top) {` / `.safeAreaInset(edge: .top,
   spacing: 0) {` kapanışında (`if icerikte` · `if !icerikte`).
Y15 R3 senaryosu ve okuma: UITest `SK_K4_SENARYO == "train-truemind"` ortam
   kapısı tam 1, `trainTrueMind(app)` yalnız orada; varsayılan senaryonun Pro
   yolu yerinde. Ölçüm betiği varsayılan iz penceresini (`dunya-fun-dokun-son`
   → `pro-activity-dokun-son`) yalnız senaryo verilince değiştirir ve R1–R4
   okuma tablosunu taşır.
Y0 VAKUM: dosyalar bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir (Y6 kopya eşitliği HAM metinle).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
YARDIMCI = KAYNAK / "SK" / "Kabuk" / "SKK4Ablation.swift"
FC = KAYNAK / "Components" / "LFAGame" / "FocusChamberEnvironment.swift"
CV = KAYNAK / "View" / "Main" / "Terminal" / "CryptoView.swift"
AV = KAYNAK / "View" / "Main" / "Activity" / "ActivityView.swift"
TEST = KOK / "CryptoHighwayUITests" / "Kaydirma219Olcum.swift"
OKUYUCU = KOK / "scripts" / "kaydirma-trace-oku.py"
PBX = KOK / "CryptoHighway.xcodeproj" / "project.pbxproj"
LFA = KAYNAK / "ViewModel" / "LFAViewModel.swift"
KABUK = KAYNAK / "SK" / "Kabuk" / "SKKabuk.swift"
RAYKOKU = KAYNAK / "SK" / "Ekranlar" / "SKRayKoku.swift"
KOKKABUK = KAYNAK / "SK" / "Kabuk" / "SKKokKabuk.swift"
LFABTN = KAYNAK / "Components" / "Signal" / "LFAButton.swift"
LFAEQ = KAYNAK / "NewComponents" / "Activity" / "LFAEquipmentSection.swift"
OLCUM = KOK / "scripts" / "kaydirma-olc.sh"
# Blok 371 · `kimlik`: görünüm adı → dosya.
KIMLIK = {"activity": AV, "lfabutton": LFABTN, "lfaequip": LFAEQ, "cryptoview": CV}
USTCAM_OZGUN = [
    "if icerikte {",
    "content.overlay(alignment: .top) { SKSaatSeridi() }",
    "} else {",
    "content.safeAreaInset(edge: .top, spacing: 0) {",
    "SKUstCam(dunya: dunya, etkinCip: etkinCip)",
    "}",
    "}",
]
YAYINSIZ = ("getLfaIsLoading", "getLfaItemsError", "isEquipmentLoading", "isBadgeSlotsLoading", "isCryptoEquipLoading")
KOSUL = "#if DEBUG || SK_K4_ABLATION"
BAYRAKLAR = ("SK_K4_ABLATION", "SK_K4_FC_DUZ", "SK_K4_DUNYA_STRUCT", "SK_K4_SEKME_STRUCT", "SK_K4_O7_YAYINSIZ", "SK_K4_USTCAM_DUZ")
IZINLI_KOSUL = {KOSUL, "#if SK_K4_FC_DUZ", "#if SK_K4_DUNYA_STRUCT", "#if SK_K4_SEKME_STRUCT", "#if SK_K4_O7_YAYINSIZ", "#if SK_K4_USTCAM_DUZ"}
ATIFLAR = ("SKK4Ablation", "SKK4Sayac", "SKK4Kimlik", "SKK4Ornek", ".k4Kart(", ".k4ActivityIsaret(", "K4DunyaGovdesi", "K4NotrOda", "K4ProListeSekmesi", "k4Dunya(", "k4Notr(")
TASK_YUVASI = 23
KART_YUVASI = 9


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (uzunluk korunur)."""
    out = []
    i, n = 0, len(metin)
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif metin.startswith("/*", i):
            j = metin.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", metin[i:j])); i = j
        elif c == '"':
            j = i + 1
            while j < n and metin[j] != '"':
                j += 2 if metin[j] == "\\" else 1
            j = min(j + 1, n)
            out.append('"' + " " * max(0, j - i - 2) + ('"' if j - i >= 2 else "")); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde_araligi(metin: str, imza: str):
    m = re.search(imza, metin)
    if not m:
        return None
    i = metin.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(metin):
        if metin[j] == "{":
            derinlik += 1
        elif metin[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return (i, j + 1)
        j += 1
    return None


def kosul_disi_atiflar(metin: str):
    """İzinli K4 `#if` dalı dışında kalan atıfların satır numaraları."""
    disi = []
    yigin = []
    for no, satir in enumerate(metin.splitlines(), 1):
        s = satir.strip()
        if s.startswith("#if "):
            yigin.append(s in IZINLI_KOSUL)
        elif s.startswith("#elseif") or s.startswith("#else"):
            if yigin:
                yigin[-1] = False
        elif s.startswith("#endif"):
            if yigin:
                yigin.pop()
        elif any(a in s for a in ATIFLAR) and not any(yigin):
            disi.append(no)
    return disi


def bayrak_bloklari(satirlar, bayrak):
    """`#if <bayrak>` bloklarını (if_dali, else_dali) satır listeleri olarak verir."""
    bloklar = []
    i = 0
    while i < len(satirlar):
        if satirlar[i].strip() == f"#if {bayrak}":
            derinlik, j = 0, i
            if_d, else_d = [], []
            dal = if_d
            while j < len(satirlar):
                s = satirlar[j].strip()
                if s.startswith("#if "):
                    derinlik += 1
                    if derinlik > 1:
                        dal.append(satirlar[j])
                elif s.startswith("#else") and derinlik == 1:
                    dal = else_d
                elif s.startswith("#endif"):
                    derinlik -= 1
                    if derinlik == 0:
                        break
                    dal.append(satirlar[j])
                elif j != i:
                    dal.append(satirlar[j])
                j += 1
            bloklar.append((if_d, else_d))
            i = j
        i += 1
    return bloklar


def kirp(lines):
    while lines and not lines[-1].strip():
        lines = lines[:-1]
    while lines and not lines[0].strip():
        lines = lines[1:]
    return list(lines)


def tek_satir(satirlar, onek, ad, ihlaller):
    hits = [i for i, s in enumerate(satirlar) if s.startswith(onek)]
    if len(hits) != 1:
        ihlaller.append(f"Y6 {ad}: `{onek.strip()}` işareti {len(hits)} kez (tam 1).")
        return None
    return hits[0]


def main() -> int:
    ihlaller = []
    for p in (YARDIMCI, FC, CV, AV, TEST, OKUYUCU, PBX, LFA, KABUK, RAYKOKU, KOKKABUK, LFABTN, LFAEQ, OLCUM):
        if not p.exists():
            ihlaller.append(f"Y0 VAKUM: {p.relative_to(KOK)} yok.")
    if ihlaller:
        print("🔴 K4 ABLATION VAKUM\n" + "\n".join("  ✕ " + i for i in ihlaller)); return 1

    ham_y = YARDIMCI.read_text(encoding="utf-8")
    y = maskele(ham_y)
    kod = [s.strip() for s in y.splitlines() if s.strip()]
    if not kod or kod[0] != KOSUL or kod[-1] != "#endif":
        ihlaller.append(f"Y1 yardımcı dosya baştan sona `{KOSUL}` … `#endif` içinde değil.")

    # Y2 — dışarıdaki atıflar koşul altında.
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p == YARDIMCI:
            continue
        m = maskele(p.read_text(encoding="utf-8", errors="replace"))
        if not any(a in m for a in ATIFLAR):
            continue
        disi = kosul_disi_atiflar(m)
        if disi:
            ihlaller.append(f"Y2 {p.relative_to(KOK)} satır {disi}: K4 atıfı izinli `#if` dalı dışında.")

    # Y3 — bayraklar projede yok.
    pbx = PBX.read_text(encoding="utf-8", errors="replace")
    for b in BAYRAKLAR:
        if b in pbx:
            ihlaller.append(f"Y3 `{b}` project.pbxproj'da — ölçüm bayrağı ürün derlemesine girmiş.")
    for x in KOK.rglob("*.xcconfig"):
        t = x.read_text(encoding="utf-8", errors="replace")
        for b in BAYRAKLAR:
            if b in t:
                ihlaller.append(f"Y3 `{b}` {x.relative_to(KOK)} içinde.")

    # Y4 — varsayılan kapalı.
    an = govde_araligi(y, r"static let anahtarlar: Set<String> = ")
    if an is None:
        ihlaller.append("Y4 `anahtarlar` kapanışı yok.")
    else:
        g = ham_y[an[0]:an[1]]
        if 'a.firstIndex(of: "-sk_k4")' not in g or "else { return [] }" not in g:
            ihlaller.append("Y4 `anahtarlar` `-sk_k4` yokken `[]` dönmüyor — varsayılan açık olabilir.")
    tg = govde_araligi(y, r"static func taskGecik\(\) async")
    if tg is None:
        ihlaller.append("Y4 `taskGecik()` yok.")
    elif 'guard anahtarlar.contains("task_gecik") else { return }' not in ham_y[tg[0]:tg[1]]:
        ihlaller.append("Y4 `taskGecik` `task_gecik` anahtarına bakmıyor.")
    kk = govde_araligi(y, r"static func kartKapali\(_ ad: String\) -> Bool")
    if kk is None:
        ihlaller.append("Y4 `kartKapali` yok.")
    elif "anahtarlar.contains(ad)" not in ham_y[kk[0]:kk[1]]:
        ihlaller.append("Y4 `kartKapali` `anahtarlar`a bakmıyor.")

    # Y5 — derleme zamanı anahtarlarının iki dalı.
    cv_ham = CV.read_text(encoding="utf-8")
    fc_ham = FC.read_text(encoding="utf-8")
    cv_s, fc_s = cv_ham.split("\n"), fc_ham.split("\n")

    def dal_kontrol(satirlar, bayrak, if_parcalar, else_parcalar, dosya):
        bl = [b for b in bayrak_bloklari(satirlar, bayrak) if any(p in "\n".join(b[0]) for p in if_parcalar)]
        if len(bl) != 1:
            ihlaller.append(f"Y5 {dosya}: `#if {bayrak}` gövde bloğu {len(bl)} (tam 1).")
            return None
        if_d, else_d = bl[0]
        for p in if_parcalar:
            if p not in "\n".join(if_d):
                ihlaller.append(f"Y5 {dosya}: `#if {bayrak}` dalında `{p}` yok.")
        for p in else_parcalar:
            if p not in "\n".join(else_d):
                ihlaller.append(f"Y5 {dosya}: `#if {bayrak}` `#else` dalında özgün `{p}` yok — ürün yolu değişmiş.")
        return bl[0]

    dal_kontrol(cv_s, "SK_K4_FC_DUZ", ["Color.rdlDerinlik"], ["FocusChamberEnvironment(phase: heaterPhase)"], "CryptoView")
    dal_kontrol(fc_s, "SK_K4_DUNYA_STRUCT", ["K4DunyaGovdesi(", "K4NotrOda("],
                ["if let cfg { world(cfg, w: w, h: h) }", "else { neutralChamber(w: w, h: h) }"], "FocusChamberEnvironment")
    sekme = dal_kontrol(cv_s, "SK_K4_SEKME_STRUCT", ["K4ProListeSekmesi("], ["Group {", "switch selectedOption {"], "CryptoView")

    # Y6 — dünya/nötr oda: metin kopyası YOK, struct özgün fonksiyonu çağırır;
    # sekme: kopya özgün metinle birebir (HAM metin).
    fc_m = maskele(fc_ham)
    for parca in ("fileprivate func k4Dunya(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View { world(cfg, w: w, h: h) }",
                  "fileprivate func k4Notr(w: CGFloat, h: CGFloat) -> some View { neutralChamber(w: w, h: h) }",
                  "var body: some View { fc.k4Dunya(cfg, w: w, h: h) }",
                  "var body: some View { fc.k4Notr(w: w, h: h) }"):
        if fc_m.count(parca) != 1:
            ihlaller.append(f"Y6 FocusChamber: `{parca[:60]}…` tam 1 değil — ölçüm struct'ı özgün `world`/`neutralChamber`a aynen devretmiyor.")
    if fc_m.count("private func world(") != 1 or fc_m.count("private func neutralChamber(") != 1:
        ihlaller.append("Y6 FocusChamber: `world`/`neutralChamber` tek tanım değil (metin kopyası yasak).")
    k_sb = tek_satir(cv_s, "        // K4-KOPYA-SEKME-BAS", "CryptoView", ihlaller)
    k_ss = tek_satir(cv_s, "        // K4-KOPYA-SEKME-SON", "CryptoView", ihlaller)
    if sekme is not None and None not in (k_sb, k_ss):
        ozgun_s = kirp(sekme[1])
        kopya_s = [(" " * 12 + s) if s.strip() else "" for s in kirp(cv_s[k_sb + 1:k_ss])]
        if ozgun_s != kopya_s:
            ihlaller.append(f"Y6 `K4ProListeSekmesi` kopyası özgün sekme `Group/switch` metninden sapmış (özgün {len(ozgun_s)} / kopya {len(kopya_s)} satır).")

    # Y7 — .task gecikme yuvaları.
    yuva = 0
    etiketli = []   # Blok 371 · (dosya, etiket)
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p == YARDIMCI:
            continue
        s_ = p.read_text(encoding="utf-8", errors="replace").split("\n")
        for i, s in enumerate(s_):
            m_et = re.search(r'await SKK4Ablation\.taskGecik\((?:"(\w+)")?\)', s)
            if not m_et:
                continue
            if m_et.group(1):
                etiketli.append((p, m_et.group(1)))
            yuva += 1
            if i < 2 or not s_[i - 2].rstrip().endswith(".task {") or s_[i - 1].strip() != KOSUL \
                    or i + 1 >= len(s_) or s_[i + 1].strip() != "#endif":
                ihlaller.append(f"Y7 {p.relative_to(KOK)}:{i + 1}: `taskGecik()` `.task {{` gövdesinin ilk ifadesi + koşul sarmalı değil.")
    if yuva != TASK_YUVASI:
        ihlaller.append(f"Y7 `taskGecik()` yuvası {yuva} (tam {TASK_YUVASI}).")

    # Y12 — Blok 371 `kimlik` anahtarı.
    gorunumler = re.search(r'static let gorunumler: \[String\] = \[([^\]]*)\]', ham_y)
    gorunumler = re.findall(r'"([^"]+)"', gorunumler.group(1)) if gorunumler else []
    if sorted(gorunumler) != sorted(KIMLIK):
        ihlaller.append(f"Y12 yardımcıdaki `gorunumler` {sorted(gorunumler)} ≠ kimliği sayılan dört görünüm {sorted(KIMLIK)}.")
    ornek_toplam = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p != YARDIMCI:
            ornek_toplam += maskele(p.read_text(encoding="utf-8", errors="replace")).count("SKK4Ornek(")
    if ornek_toplam != len(KIMLIK):
        ihlaller.append(f"Y12 `SKK4Ornek(` yardımcı dışında {ornek_toplam} kez (tam {len(KIMLIK)}).")
    for ad, p in KIMLIK.items():
        t_ = p.read_text(encoding="utf-8")
        if t_.count(f'@StateObject private var k4Ornek = SKK4Ornek("{ad}")') != 1:
            ihlaller.append(f"Y12 {p.relative_to(KOK)}: `@StateObject private var k4Ornek = SKK4Ornek(\"{ad}\")` tam 1 değil.")
        if [e for (q, e) in etiketli if q == p] != [ad]:
            ihlaller.append(f"Y12 {p.relative_to(KOK)}: etiketli `.task` yuvası {[e for (q, e) in etiketli if q == p]} (tam [{ad!r}]).")
    if sorted(e for (_, e) in etiketli) != sorted(KIMLIK):
        ihlaller.append(f"Y12 etiketli `taskGecik` yuvaları {sorted(e for (_, e) in etiketli)} ≠ {sorted(KIMLIK)}.")
    if 'var acik: Bool { SKK4Ablation.anahtarlar.contains("kimlik") }' not in ham_y:
        ihlaller.append("Y12 `SKK4Kimlik.acik` yalnız `kimlik` anahtarına bağlı değil (varsayılan kapalı değil).")
    for imza, ilk in ((r"func kaydet\(_ tur: String, _ ad: String, _ deger: String = \"\"\)", "guard acik else { return }"),
                      (r"func kokGorundu\(\)", "guard acik else { return }"),
                      (r"static func taskGecik\(_ etiket: String\) async", "guard SKK4Kimlik.ortak.acik else { return await taskGecik() }")):
        ar = govde_araligi(ham_y, imza)
        g = [x.strip() for x in ham_y[ar[0] + 1:ar[1]].split("\n") if x.strip() and not x.strip().startswith("//")] if ar else []
        if not g or g[0] != ilk:
            ihlaller.append(f"Y12 `{imza[:40]}` gövdesinin ilk ifadesi `{ilk}` değil — kayıt anahtarsız koşabilir.")
    kab_ham = KABUK.read_text(encoding="utf-8")
    ust = govde_araligi(kab_ham, r"private struct SKUstCamYuvasi: ViewModifier")
    ust_g = kab_ham[ust[0]:ust[1]] if ust else ""
    if maskele(kab_ham).count("SKK4Kimlik.ortak.ustcam(") != 1 or "let _ = SKK4Kimlik.ortak.ustcam(dunya, icerikte)" not in ust_g:
        ihlaller.append("Y12 `SKUstCamYuvasi` gövdesinde tek `ustcam(dunya, icerikte)` kaydı yok.")
    rk = RAYKOKU.read_text(encoding="utf-8")
    ic = govde_araligi(rk, r"static func icerik\(dunya: SKDunya, pilDegeri: String, cip: String\?\) -> some View")
    ic_g = rk[ic[0]:ic[1]] if ic else ""
    for dal in ("cip", "kok"):
        if rk.count(f'SKK4Kimlik.ortak.icerik(dunya, "{dal}")') != 1 or f'SKK4Kimlik.ortak.icerik(dunya, "{dal}")' not in ic_g:
            ihlaller.append(f"Y12 `SKRayKoku.icerik` `{dal}` dal kaydı tam 1 değil.")
    if KOKKABUK.read_text(encoding="utf-8").count("SKK4Kimlik.ortak.kokGorundu()") != 1:
        ihlaller.append("Y12 `SKKokKabuk` kök `onAppear` kaydı tam 1 değil.")

    # Y13 — Blok 371 `yayin_ad`: ad kümesi = @Published kümesi.
    yayinlar = re.findall(r"@Published(?:\s+private\(set\))?\s+var\s+(\w+)", LFA.read_text(encoding="utf-8"))
    yayinlar += [ad for ad in YAYINSIZ if ad not in yayinlar]
    gz = govde_araligi(ham_y, r"func gozle\(_ vm: LFAViewModel\)")
    gz_g = ham_y[gz[0]:gz[1]] if gz else ""
    adla = re.findall(r'adla\("(\w+)", vm\.\$(\w+)\)', gz_g)
    if sorted(a for a, _ in adla) != sorted(set(yayinlar)) or len(adla) != len(set(a for a, _ in adla)):
        ihlaller.append(f"Y13 `yayin_ad` ad kümesi ({len(adla)}) LFAViewModel `@Published` kümesine ({len(set(yayinlar))}) eşit değil: "
                        f"eksik {sorted(set(yayinlar) - set(a for a, _ in adla))} · fazla {sorted(set(a for a, _ in adla) - set(yayinlar))}.")
    for a, b in adla:
        if a != b:
            ihlaller.append(f"Y13 `adla(\"{a}\", vm.${b})` etiketi alan adından farklı.")
    yb = bayrak_bloklari(gz_g.split("\n"), "!SK_K4_O7_YAYINSIZ")
    yb_adlar = sorted(re.findall(r'adla\("(\w+)"', "\n".join(yb[0][0]))) if len(yb) == 1 else []
    if yb_adlar != sorted(YAYINSIZ):
        ihlaller.append(f"Y13 yayınsız beşli `#if !SK_K4_O7_YAYINSIZ` içinde değil ({yb_adlar}).")
    ilk_adla = gz_g.find("adla(")
    if 'var adAcik: Bool { SKK4Ablation.anahtarlar.contains("yayin_ad") }' not in ham_y \
            or gz_g.find("guard adAcik else { return }") < 0 or not (0 <= gz_g.find("guard adAcik else { return }") < ilk_adla):
        ihlaller.append("Y13 ad aboneliği `yayin_ad` anahtarına (`guard adAcik`) bağlı değil — varsayılan açık olabilir.")
    owc = gz_g.find("vm.objectWillChange.sink")
    if owc < 0 or gz_g.rfind("if acik {", 0, owc) < 0:
        ihlaller.append("Y13 `objectWillChange` aboneliği `if acik {` altında değil.")

    # Y14 — Blok 371 `SK_K4_USTCAM_DUZ` dalsız ikiz.
    ust_s = ust_g.split("\n")
    duz = bayrak_bloklari(ust_s, "SK_K4_USTCAM_DUZ")
    if maskele(kab_ham).count("#if SK_K4_USTCAM_DUZ") != 1 or len(duz) != 1:
        ihlaller.append(f"Y14 `#if SK_K4_USTCAM_DUZ` `SKUstCamYuvasi` gövdesinde tam 1 blok değil ({len(duz)}).")
    else:
        if_d, else_d = duz[0]
        kod_else = [x.strip() for x in else_d if x.strip() and not x.strip().startswith("//")]
        if kod_else != USTCAM_OZGUN:
            ihlaller.append("Y14 `SK_K4_USTCAM_DUZ` `#else` dalı ürünün özgün if/else metni değil — ürün yolu değişmiş.")
        kod_if = [x.strip() for x in if_d if x.strip() and not x.strip().startswith("//")]
        tek = sum(len(re.findall(r"\bcontent\b", x)) for x in kod_if)
        if tek != 1 or not kod_if or kod_if[0] != "content":
            ihlaller.append(f"Y14 dalsız ikizde `content` {tek} kez / ilk satır {kod_if[:1]} — tam 1 ve dalın ilk satırı olmalı (hiçbir if içinde değil).")
        if_m = "\n".join(kod_if)
        for p_ in (".overlay(alignment: .top) {", "if icerikte { SKSaatSeridi() }",
                   ".safeAreaInset(edge: .top, spacing: 0) {", "if !icerikte { SKUstCam(dunya: dunya, etkinCip: etkinCip) }"):
            if p_ not in if_m:
                ihlaller.append(f"Y14 dalsız ikizde `{p_}` yok — O1 biçimi değil.")
        if if_m.count("if ") != 2:
            ihlaller.append(f"Y14 dalsız ikizde `if` {if_m.count('if ')} kez (tam 2, yalnız kapanış içinde).")

    # Y15 — Blok 371 R3 senaryosu + okuma tablosu.
    t15 = TEST.read_text(encoding="utf-8")
    if t15.count('environment["SK_K4_SENARYO"] == "train-truemind"') != 1 or t15.count("trainTrueMind(app)") != 1 \
            or not re.search(r'environment\["SK_K4_SENARYO"\] == "train-truemind" \{\s*trainTrueMind\(app\)\s*return\s*\}', t15):
        ihlaller.append("Y15 UITest R3 senaryosu yalnız `SK_K4_SENARYO == \"train-truemind\"` ortam kapısıyla seçilmiyor.")
    if 'guard dokun(app, "dunya-pro", ["Pro"]) else { app.terminate(); return }' not in t15:
        ihlaller.append("Y15 UITest varsayılan senaryonun Pro yolu yerinde değil.")
    olc = OLCUM.read_text(encoding="utf-8")
    if 'IZ_TETIK="${SK_IZ_TETIK:-dunya-fun-dokun-son}"' not in olc or 'IZ_DUR="${SK_IZ_DUR:-pro-activity-dokun-son}"' not in olc \
            or '[ "${TEST_RUNNER_SK_K4_SENARYO:-}" = train-truemind ]' not in olc:
        ihlaller.append("Y15 ölçüm betiği varsayılan iz penceresini senaryosuz değiştiriyor ya da senaryoya bağlamıyor.")
    for r in ("R1", "R2", "R3", "R4"):
        if not re.search(r"^#\s+\| " + r + r" ", olc, re.M):
            ihlaller.append(f"Y15 ölçüm betiğinde `{r}` okuma satırı yok.")

    # Y8 — kart yuvaları.
    km = re.search(r"static let kartlar: Set<String> = \[([^\]]*)\]", ham_y)
    kartlar = set(re.findall(r'"([^"]+)"', km.group(1))) if km else set()
    if not kartlar:
        ihlaller.append("Y8 yardımcıda `kartlar` kümesi yok.")
    adlar = re.findall(r'\.k4Kart\("([^"]+)"\)', AV.read_text(encoding="utf-8"))
    if len(adlar) != KART_YUVASI:
        ihlaller.append(f"Y8 `.k4Kart(` yuvası {len(adlar)} (tam {KART_YUVASI}).")
    for a in adlar:
        if a not in kartlar:
            ihlaller.append(f"Y8 `.k4Kart(\"{a}\")` adı `kartlar` kümesinde değil.")

    # Y9 — ölçüm aracı.
    t = TEST.read_text(encoding="utf-8")
    if 'environment["SK_K4"]' not in t or '"-sk_k4"' not in t:
        ihlaller.append("Y9 UITest `-sk_k4` argümanını `SK_K4` ortamından almıyor.")
    if re.search(r'launchArguments\s*(\+=|=)\s*\[[^\]]*"-sk_k4",\s*"', t):
        ihlaller.append("Y9 UITest `-sk_k4` değerini sabit yazıyor (ürün yolu kapalı değil).")
    if 'os.environ.get("SK_PAY_ESIK", "250")' not in OKUYUCU.read_text(encoding="utf-8"):
        ihlaller.append("Y9 okuyucu `PAY_ESIK` varsayılanı 250 değil.")

    # Y10 — Ö7 yayınsız bayraklar.
    lfa_ham = LFA.read_text(encoding="utf-8")
    lfa_s = lfa_ham.split("\n")
    o7 = bayrak_bloklari(lfa_s, "SK_K4_O7_YAYINSIZ")
    if len(o7) != 4:
        ihlaller.append(f"Y10 LFAViewModel: `#if SK_K4_O7_YAYINSIZ` blok {len(o7)} (tam 4).")
    o7_adlar = []
    for if_d, else_d in o7:
        kod_if = [x.strip() for x in if_d if x.strip() and not x.strip().startswith("//")]
        kod_else = [x.strip() for x in else_d if x.strip() and not x.strip().startswith("//")]
        if kod_if != [x.replace("@Published ", "", 1) for x in kod_else] or not all(x.startswith("@Published var ") for x in kod_else):
            ihlaller.append(f"Y10 LFAViewModel: yayınsız dal özgün `@Published` satırlarının birebir yayınsız hâli değil ({kod_if} ↔ {kod_else}).")
        for x in kod_if:
            m = re.match(r"var (\w+)\s*:", x)
            if m:
                o7_adlar.append(m.group(1))
    if sorted(o7_adlar) != sorted(YAYINSIZ):
        ihlaller.append(f"Y10 LFAViewModel: yayınsız alanlar {sorted(o7_adlar)} ≠ okuyucusuz beşli {sorted(YAYINSIZ)}.")
    for p in sorted(list(KAYNAK.rglob("*.swift")) + list((KOK / "CryptoHighwayUITests").rglob("*.swift"))):
        m = maskele(p.read_text(encoding="utf-8", errors="replace"))
        for ad in YAYINSIZ:
            for no, satir in enumerate(m.split("\n"), 1):
                if not re.search(r"\b" + ad + r"\b", satir):
                    continue
                if p == LFA and (re.search(r"\bvar " + ad + r"\b", satir) or re.search(r"\b" + ad + r"\s*=[^=]", satir)):
                    continue
                # Blok 371: `yayin_ad` ölçüm aboneliği — yalnız `#if !SK_K4_O7_YAYINSIZ`
                # içinde (Y13); yayınsız build'de derlenmez, okuyucu sayılmaz.
                # (Satır maskeli: etiket dizesi boşluk; etiket = alan eşitliği Y13'te.)
                if p == YARDIMCI and re.fullmatch(r'\s*adla\(" *", vm\.\$' + ad + r'\)\s*', satir):
                    continue
                ihlaller.append(f"Y10 {p.relative_to(KOK)}:{no}: okuyucusuz `{ad}` okunuyor — yayınsız ablation davranış değiştirir.")

    # Y11 — sayaç yuvaları.
    lfa_m = maskele(lfa_ham)
    ini = govde_araligi(lfa_m, r"\n    init\(\)")
    if lfa_m.count("SKK4Ablation.lfaGozle(self)") != 1 or ini is None or "SKK4Ablation.lfaGozle(self)" not in lfa_m[ini[0]:ini[1]]:
        ihlaller.append("Y11 `LFAViewModel.init()` içinde tek `SKK4Ablation.lfaGozle(self)` yok.")
    fe = govde_araligi(lfa_ham, r"func fetchEquippedItems\(\)")
    if lfa_ham.count("if SKK4Ablation.esyaCagrisi() { return }") != 1 or fe is None:
        ihlaller.append("Y11 `esyaCagrisi()` yuvası tam 1 değil.")
    else:
        g = [x.strip() for x in lfa_ham[fe[0] + 1:fe[1]].split("\n") if x.strip() and not x.strip().startswith("//")]
        if g[:3] != [KOSUL, "if SKK4Ablation.esyaCagrisi() { return }", "#endif"]:
            ihlaller.append("Y11 `fetchEquippedItems` gövdesinin ilk ifadesi koşullu `esyaCagrisi()` değil.")
    if AV.read_text(encoding="utf-8").count(".k4ActivityIsaret()") != 1:
        ihlaller.append("Y11 `ActivityView`de `.k4ActivityIsaret()` tam 1 değil.")
    if 'var acik: Bool { SKK4Ablation.anahtarlar.contains("sayac") || SKK4Ablation.anahtarlar.contains("esya_tek") }' not in ham_y:
        ihlaller.append("Y11 sayaç `sayac`/`esya_tek` anahtarı olmadan açılabilir (varsayılan kapalı değil).")
    es = govde_araligi(y, r"func esya\(\) -> Bool")
    if es is None or 'if SKK4Ablation.anahtarlar.contains("esya_tek") && esyaCagrilari.count > 1' not in ham_y[es[0]:es[1]] \
            or "guard acik else { return false }" not in ham_y[es[0]:es[1]]:
        ihlaller.append("Y11 `esya()` atlamayı yalnız `esya_tek` + ikinci çağrıya bağlamıyor.")

    if ihlaller:
        print(f"🔴 K4 ABLATION İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: mimari not §6 K4 — ölçüm bayrağı ürüne girmez; kopya özgünden sapmaz; DURUM.md › Blok 365 · Blok 371 (Ö7-e §8).")
        return 1
    print("✅ K4 ABLATION TEMİZ: yardımcı tümüyle DEBUG||SK_K4_ABLATION altında · dış atıflar izinli dalda · "
          "6 bayrak pbxproj/xcconfig'de yok · çalışma zamanı varsayılan kapalı · 3 derleme anahtarının #else dalı özgün · "
          f"dünya/nötr devreder · sekme kopyası birebir · `.task` yuvası {yuva}/{TASK_YUVASI} · kart yuvası {len(adlar)}/{KART_YUVASI} ⊂ kartlar · "
          "ölçüm aracı ortam kapılı · Ö7 yayınsız 4 blok/5 alan, okuyucu 0 · sayaç yuvaları 3/3 varsayılan kapalı · "
          f"Blok 371: kimlik 4 görünüm + {len(etiketli)} etiketli görev + 4 dal kaydı · yayin_ad {len(adla)}/{len(set(yayinlar))} @Published · "
          "USTCAM_DUZ #else özgün, ikizde content 1 · R3 senaryosu ortam kapılı, R1–R4 okuma · 15 yasa")
    return 0


sys.exit(main())
