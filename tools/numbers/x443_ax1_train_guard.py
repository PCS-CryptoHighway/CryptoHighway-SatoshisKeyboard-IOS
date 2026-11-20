#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #443: TF 2017 son tarama 7 (aday 409c11ef5) AX1 Train metinleri «…» ile kesiliyor, aynı listede iki boy (2026-11-20)

Kanıt `TF-2017-kanit/son-tarama-7-409c11ef/` (tr/t5-AX1-p03-kurallar-kesik · tr/t5-AX1-ders-listesi-baslik-kesik ·
en/t2-AX1-train-todays-lesson-truncated-taze · en/t2-AX1-p03-sol-card-round-label · en/t4-AX1-classic-lfa-burn-truncated).
Kök: CÜMLELER tek satır sözleşmesinden (`skTekSatir` = `lineLimit(1)` + `minimumScaleFactor(0.76)`) geçiyordu; AX1'de
uzun cümle 0,76'ya küçülüp kesiliyor, kısa cümle tam boyda kalıyordu (aynı rol, iki görünür punto).

  C0 CÜMLE SÖZLEŞMESİ — `skSatirSarar()` = sola yaslı + `fixedSize(horizontal: false, vertical: true)`; satır sınırı
     ve ölçek tabanı YOK.
  C1 KURAL LİSTESİ (P01–P18 tek bileşen, `SKDersOynatici.dersKarti`) — «› » satırları ve vaat `skSatirSarar`; listede
     TEK yazı rolü (`.satirMetni`), elle `.font(` yok; kart başlığı `baslikSarar: true`.
  C2 DERS LİSTESİ KARTI (`SKDersKarti`) — başlık `baslikSarar: true`, vaat `skSatirSarar`.
  C3 TRAIN › BUGÜNÜN DERSİ (`SKTrainKoku`) — başlık `skSatirSarar`, vaat `SKYuzeyDurumu(…, sarar: true)`.
  C4 `SKYuzeyKarti` — `baslikSarar` dalı başlığı `skSatirSarar` ile çizer (varsayılan dal tek satır, öteki kartlar aynı).
  R1 P03 İZLEME IZGARASI — `Grid`; etiket sütunu doğal eninde (`.lineLimit(1)` + `.fixedSize()`), en az 36 pt; SABİT
     `frame(width: normalizeWidth(36)` yok; söz `skSatirSarar`; değer doğal eninde; ızgarada `skTekSatir` /
     `minimumScaleFactor` yok (hiçbir yazı küçülmez → tek punto).
  R2 P03 ALMADIĞIN SEÇENEKLER — satır `etiketSarar: true`; `SKKotasyonSatiri` sarma dalı etiketi `skSatirSarar`, değeri
     doğal eninde tek satır çizer, sarma dalında küçültme yok.
     #445 / #446 ek: sarma dalı `ViewThatFits` — yan yana (etiketin ideal eni `etiketAsgari` 64) sığmazsa ÜST ÜSTE (etiket
     üstte, değer altta sağda, ikisi sarar): uzun değer etiketi harf harf ezmez (AX1 EN P17 «ALL ROUNDS»).
  R3 TRAIN KOTASYON SATIRLARI (rol kuralı, alfa kararı 2026-11-20) — Train yığınındaki HER `SKKotasyonSatiri` (P01–P18
     canlı kart gövdeleri, karneler, defter) sarar: ortam anahtarı `skKotasyonEtiketiSarar` (varsayılan `false`) bileşenin
     sarma dalını açar; `SKDunyaSekmesi` onu `dunya == .train` kurar; P16/P17/P18 vitrin kökleri `true`. Train'de hiçbir
     çağrı `etiketSarar: false` ile ortamı ezemez; en az `ASGARI_KOTASYON` çağrı (vakum). Terminal / LSA / LFK kapsam dışı.
  R4 P18 PİYASA TABLOSU BAŞLIĞI — «Market readings» doğal eninde (`.skTekSatir()` + `.fixedSize()`), sayaç rozetiyle
     `ViewThatFits`: yan yana sığmazsa rozet alta iner (AX1 «MARKET R…»).
  R5 OKUMA BİRİMİ (#445/#446, TF 2017 son tarama 8 cbad2db5) — `SKOkumaBirimi.bir` boşlukları U+00A0 yapar: «PENCERE
     18:00 · ETH», «BTC · 15DK», «TUR 1 / 5» sözcük arasından bölünmez.
  R6 P18 SON PENCERELER — defter `SKBirimListesi` ile (satır başına `SKKotasyonSatiri` değil); liste `ViewThatFits`:
     hepsi yan yana (doğal en) ya da HEPSİ etiket üstte / değer altta; etiket `SKOkumaBirimi.bir`; kesme/küçültme yok.
  R7 TUR BAŞLIĞI (P01–P18 tek bileşen `SKTurDurumu`) — sayaç + etiket TEK `Text` (`baslikMetni`), tek rol `.satirMetni`,
     iki birim `SKOkumaBirimi.bir`, `skSatirSarar`; blokta `skTekSatir` / `.etiket` rolü yok; geri sayım + rozet `fixedSize`.
  R8 BÜYÜK DEĞER ÜÇLÜSÜ (pilot `.uc`) — TEK bileşen `SKBuyukUclu` (`SK-BUYUK-UCLU`): `ViewThatFits`: üç sütun doğal
     eninde (aralık 24 = sözcük arasının ≥ 2 katı) ya da üçü birden satıra iner; etiket sarar, değer doğal eninde; `minimumScaleFactor` yok (AX1
     «ARALIK TEP…»). #451: P03 aralık · fiyat + tur sonu, P10 sayaç + karne, P15 + P16 karne aynı bileşende (AX1 TR
     «TEMBEL İS…» kesik, EN «YOUR HITS LAZY HITS» bitişik). TARAMA: Train'de elle üçlü sütunu (etiket `skTekSatir` +
     `.buyukDeger` + `frame(maxWidth: .infinity, alignment: .leading)`) yok.
  R9 DERS META SATIRI (`SKDersKarti.sureMetni`) — ders listesi, oynatıcı ve Train kökü ÜÇ çizimde de `skSatirSarar`,
     tek rol `.etiket` + `monospacedDigit` (AX1 «…KAPATINCA Bİ…»).
  R10 DEFTER IZGARASI (#446 ek, AX1 EN P18 «N SHARE» bitişik) — P15 / P16 karne ve P18 piyasa tablosu TEK bileşen
     `SKDefterIzgarasi`: tek `Grid`, sütun arası 12, sayı sütunları doğal eninde (`skTekSatir` + `fixedSize`) sağa dayalı,
     ilk sütun sarar; P16 son itkiler de (`satirRolu: .satir`, «hh:mm BTC ↑» birim); SABİT sütun eni (`frame(width: i == 0 ? nil`) yok.
     Hizalama `hiza(i)`: esnek ilk sütun solda, `solaDayali` dışındaki sütunlar sağa dayalı; esnek sütun (`esnek`, varsayılan
     `[0]`) kalan eni alıp sarar, ideal eni `esnekAsgari` (64). Doğal sütunlar + asgari sığmazsa (AX1 EN P17: BÖLGE 0 ene
     ezildi) `ViewThatFits` YIĞIN dizilişine geçer: satır başı + «BAŞLIK … değer» satırları, sarar, satır tek VoiceOver öğesi.
  R11 KARNE TABLOSU = `SKDefterIzgarasi` (#445 / #446 denetci-3 RET, rol kuralı) — P04 bölge · P10 korelasyon · P11 / P12
     defter · P17 okumalar tablosu da ortak ızgarada; eski satır yapıları (`SKP11DefterSatiri` · `SKP12DefterSatiri` ·
     P10 `satir(_ cift:` · `SKP10DefterSatiri` · P17 / P04 elle `GridRow`) yok; P10 tahmin defteri (pilot `.olay`) başlıksız ızgara; P10 `veri` hücresi yarı kalın. TARAMA: Train yığınında
     (`SK/Train/**`) `skTekSatir` ile SABİT `frame(width:` yan yana gelen hücre yok (karne sütunu geri gelirse kırmızı);
     istisna yalnız başka rol: P05 ölçer satırı (çubuklu gösterge, denetci-3).
  L1 LFA RAY ALT YAZISI (`LFAPlayView.actionSubLabelBody`) — `lineLimit` / `minimumScaleFactor` yok, sarar
     (`fixedSize(horizontal: false, vertical: true)`, ortalı); üç hap `minHeight: rayHapYuksekligi` (56, L aynı), sabit
     `height: normalizeWidth(56)` yok; ray `HStack`i dikeyde `fixedSize` (üç hap aynı boy).
  V1 VAKUM — dosyalar okunur, çıpalar bulunur.

Koşum: python3 tools/numbers/x443_ax1_train_guard.py · Mutasyon: `x443_ax1_train_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
IKI = U / "SK/Bilgi/SKIkiKatman.swift"
OYN = U / "SK/Train/SKDersOynatici.swift"
KART = U / "SK/Train/SKDersKarti.swift"
KOKU = U / "SK/Train/SKTrainKoku.swift"
YUZEY = U / "SK/Bilesen/SKYuzeyKarti.swift"
P03 = U / "SK/Train/SKP03Parcalari.swift"
KOT = U / "SK/Bilesen/SKKotasyonSatiri.swift"
CAGRI = U / "SK/Train/Kalip/SKKalipCagri.swift"
LFA = U / "View/Main/Game/LFAPlayView.swift"
KABUK = U / "SK/Kabuk/SKKokKabuk.swift"
P18T = U / "SK/Train/SKP18PiyasaTablosu.swift"
KOORD = U / "Coordinators/AppCoordinator.swift"
AKIS = U / "SK/Train/Kalip/SKKalipAkis.swift"
TURD = U / "SK/Train/SKTurDurumu.swift"
P15K = U / "SK/Train/SKP15Karnesi.swift"
P16K = U / "SK/Train/SKP16Karnesi.swift"
P16P = U / "SK/Train/SKP16Parcalari.swift"
P10K = U / "SK/Train/SKP10Karnesi.swift"
P10P = U / "SK/Train/SKP10Parcalari.swift"
P11K = U / "SK/Train/SKP11Karnesi.swift"
P12K = U / "SK/Train/SKP12Karnesi.swift"
P17K = U / "SK/Train/SKP17Karnesi.swift"
BOLGE = U / "SK/Train/Kalip/SKKalipBolge.swift"
DOSYALAR = [P10K, P10P, P11K, P12K, P17K, BOLGE, P16P, IKI, OYN, KART, KOKU, YUZEY, P03, KOT, CAGRI, LFA, KABUK, KOORD, P18T, AKIS, TURD, P15K, P16K]

TRAIN = U / "SK/Train"
ASGARI_KOTASYON = 150

KUCULTME = (".skTekSatir()", ".lineLimit(", ".minimumScaleFactor(")


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def zincir(t: str, bas: str, son_isaret: str = "\n                ") -> str | None:
    """`bas`tan başlayan Text zincirini (sonraki aynı/üst girintili satıra dek) döndürür."""
    i = t.find(bas)
    if i < 0:
        return None
    satirlar = t[i:].split("\n")
    girinti = len(t[:i].split("\n")[-1]) - len(t[:i].split("\n")[-1].lstrip())
    out = [satirlar[0]]
    for s in satirlar[1:]:
        if s.strip() == "" or (len(s) - len(s.lstrip())) <= girinti:
            break
        out.append(s)
    return "\n".join(out)


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def kotasyon_cagrilari(t: str) -> list[tuple[int, str]]:
    """`SKKotasyonSatiri(` çağrılarının (satır, argüman metni) listesi; parantez dengeli, dizge içi parantez sayılmaz."""
    out = []
    i = 0
    while True:
        j = t.find("SKKotasyonSatiri(", i)
        if j < 0:
            return out
        k, d, q = j + len("SKKotasyonSatiri("), 1, False
        while d > 0 and k < len(t):
            c = t[k]
            if c == '"' and t[k - 1] != "\\":
                q = not q
            elif not q:
                d += c == "("
                d -= c == ")"
            k += 1
        out.append((t.count("\n", 0, j) + 1, t[j:k]))
        i = k


def sarar_mi(yasa, iz: str, ad: str, z: str | None) -> None:
    if z is None:
        yasa["V1"].append(f"{ad}: zincir bulunamadı")
        return
    if ".skSatirSarar()" not in z:
        yasa[iz].append(f"{ad}: cümle sarmıyor (`skSatirSarar` yok)")
    for k in KUCULTME:
        if k in z:
            yasa[iz].append(f"{ad}: `{k}` — cümle küçülüp kesilir (AX1)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("C0", "C1", "C2", "C3", "C4", "R1", "R2", "R3", "R4", "R5", "R6", "R7", "R8", "R9", "R10", "R11", "L1", "V1")}
    try:
        ham = {p: p.read_text(encoding="utf-8") for p in DOSYALAR}
    except OSError as e:
        print(f"🔴 x443_ax1_train: V1 · dosya okunamadı: {e}")
        return 1
    t = {p: yorumsuz(v) for p, v in ham.items()}

    # C0
    c0 = blok(ham[IKI], "// SK-SATIR-SARAR:BAS", "// SK-SATIR-SARAR:SON")
    if c0 is None:
        yasa["V1"].append("SKIkiKatman: SK-SATIR-SARAR bloğu yok")
    else:
        g = yorumsuz(c0)
        if "func skSatirSarar() -> some View" not in g or ".fixedSize(horizontal: false, vertical: true)" not in g \
                or ".multilineTextAlignment(.leading)" not in g:
            yasa["C0"].append("`skSatirSarar` sola yaslı + dikey `fixedSize` olmalı")
        for k in (".lineLimit(", ".minimumScaleFactor(", ".skTekSatir()"):
            if k in g:
                yasa["C0"].append(f"`skSatirSarar` `{k}` taşıyor — cümle sözleşmesi küçültmez, kesmez")

    # C1 — kural listesi
    o = t[OYN]
    dk = blok(o, "private func dersKarti(_ ders: SKTrainDersDetayDTO)", "static func bilgiKimligi")
    if dk is None:
        yasa["V1"].append("SKDersOynatici: dersKarti bulunamadı")
    else:
        if "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true)" not in dk:
            yasa["C1"].append("oynatıcı kartının başlığı sarmıyor (`baslikSarar: true` yok)")
        sarar_mi(yasa, "C1", "oynatıcı vaat", zincir(dk, "Text(verbatim: ders.kart.vaat)"))
        kural = zincir(dk, 'Text(verbatim: "› " + satir)')
        sarar_mi(yasa, "C1", "kural satırı", kural)
        if kural is not None:
            roller = re.findall(r"\.rdlYazi\(\.(\w+)\)", kural)
            if roller != ["satirMetni"] or ".font(" in kural:
                yasa["C1"].append(f"kural satırı tek rol değil (`.satirMetni` bekleniyor, bulunan {roller}"
                                  f"{' + elle .font(' if '.font(' in kural else ''})")
        if o.count('"› " + satir') != 1:
            yasa["C1"].append("kural satırı birden çok yerde çiziliyor (tek bileşen olmalı)")

    # C2 — ders listesi kartı
    k = t[KART]
    if "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true)" not in k:
        yasa["C2"].append("ders listesi kart başlığı sarmıyor (`baslikSarar: true` yok)")
    sarar_mi(yasa, "C2", "ders listesi vaat", zincir(k, "Text(verbatim: kart.vaat)"))

    # C3 — Bugünün dersi
    kk = t[KOKU]
    sarar_mi(yasa, "C3", "bugünün dersi başlığı", zincir(kk, "Text(verbatim: d.baslik)"))
    if "SKYuzeyDurumu(metin: d.vaat, sarar: true)" not in kk:
        yasa["C3"].append("bugünün dersi vaadi sarmıyor (`SKYuzeyDurumu(metin: d.vaat, sarar: true)` yok)")

    # C4 — SKYuzeyKarti dalı
    y = t[YUZEY]
    if "var baslikSarar: Bool = false" not in y or not re.search(
            r"if baslikSarar \{\s*Text\([^\n]*\)\s*\.rdlYazi\(\.kartBasligi\)\s*\.foregroundStyle\(Color\.rdlMetin\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*\}", y):
        yasa["C4"].append("`SKYuzeyKarti.baslikSarar` dalı başlığı `skSatirSarar` ile çizmiyor")

    # R1 — P03 ızgarası
    p = t[P03]
    iz = blok(p, "struct SKP03IzlemeIzgarasi: View", "private static func metin(_ i: SKP03Sunum.Izleme)")
    sat = blok(ham[P03], "// P03-IZGARA-SATIRI:BAS", "// P03-IZGARA-SATIRI:SON")
    if iz is None or sat is None:
        yasa["V1"].append("SKP03Parcalari: izleme ızgarası / P03-IZGARA-SATIRI bloğu yok")
    else:
        s = yorumsuz(sat)
        if "Grid(alignment: .leadingFirstTextBaseline" not in iz or iz.count("Self.satir(") != 2:
            yasa["R1"].append("izleme ızgarası tek `Grid` değil (coin satırları + tur satırı aynı sütunlarda)")
        if "normalizeWidth(36)" in iz.replace(".frame(minWidth: normalizeWidth(36), alignment: .leading)", ""):
            yasa["R1"].append("etiket sütunu SABİT 36 pt (AX1'de «RO…» kesilir) — en az 36, doğal en")
        if not re.search(r"etiket\s*\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)\s*"
                         r"\.frame\(minWidth: normalizeWidth\(36\), alignment: \.leading\)", s):
            yasa["R1"].append("etiket doğal eninde tek satır değil (`.skTekSatir()` + `.fixedSize()` + minWidth 36)")
        if not re.search(r"soz\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(sozRengi\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*"
                         r"Spacer\(minLength: normalizeWidth\(6\)\)", s):
            yasa["R1"].append("söz sarmıyor ya da değerle aynı hücrede değil (`skSatirSarar` + öncelik 1 + Spacer, değer sağda)")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*\.foregroundStyle\(degerRengi\)\s*"
                         r"\.lineLimit\(1\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("değer doğal eninde tek satır değil")
        if ".minimumScaleFactor(" in iz + s or iz.count(".skTekSatir()") != 1 or s.count(".skTekSatir()") != 1 \
                or not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("ızgarada küçülen yazı var (tek `skTekSatir` yalnız etikette ve `.fixedSize()` ile) — aynı ızgarada iki punto")

    # R2 — almadığın seçenekler
    c = t[CAGRI]
    al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "// MARK: - Parçalar")
    if al is None:
        al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "private func rozet(")
    if al is None:
        yasa["V1"].append("SKKalipCagri: almadiginSatiri bulunamadı")
    elif "etiketSarar: true" not in al:
        yasa["R2"].append("almadığın satırı etiketi sarmıyor (`etiketSarar: true` yok; AX1 «SOLUSDT · NO CHOICE · NO…»)")
    kt = t[KOT]
    dal = blok(kt, "if etiketSarar || ortamSarar {", "} else {")
    sd = blok(kt, "private var yanYana: some View {", "private var tekSatir: some View {")
    uu = blok(kt, "private var ustUste: some View {", "private var yanYana: some View {")
    if dal is None or sd is None or uu is None:
        yasa["V1"].append("SKKotasyonSatiri: sarma dalı / yanYana / ustUste yok")
    else:
        # #445 / #446 ek (AX1 EN P17 «ALL ROUNDS» harf harf): uzun değer etiketi ezmez → sığmazsa üst üste.
        if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*yanYana\s*ustUste\s*\}", dal):
            yasa["R2"].append("sarma dalında üst üste dizilişe geçiş yok (uzun değer etiketi harf harf ezer)")
        if not re.search(r"Text\(verbatim: etiket\)\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skSatirSarar\(\)\s*"
                         r"\.frame\(minWidth: 0, idealWidth: normalize\(Self\.etiketAsgari\), maxWidth: \.infinity, alignment: \.leading\)\s*\.layoutPriority\(1\)", sd):
            yasa["R2"].append("sarma dalında etiket `skSatirSarar` + asgari ideal en değil")
        if "Text(verbatim: etiket)" not in uu or ".skSatirSarar()" not in uu or ".fixedSize(horizontal: false, vertical: true)" not in uu \
                or ".skTekSatir()" in uu or ".lineLimit(" in uu or ".minimumScaleFactor(" in uu:
            yasa["R2"].append("üst üste dizilişte etiket / değer sarmıyor")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*"
                         r"\.foregroundStyle\(Self\.gorunenRenk\(deger: deger, renk: degerRengi\)\)\s*\.lineLimit\(1\)\s*\.fixedSize\(\)", sd):
            yasa["R2"].append("sarma dalında değer doğal eninde tek satır değil")
        for x in (".skTekSatir()", ".minimumScaleFactor("):
            if x in sd:
                yasa["R2"].append(f"sarma dalında `{x}` — küçülme")

    # R3 — Train'deki her kotasyon satırı sarar (ortam)
    if not re.search(r"private struct SKKotasyonEtiketiSararAnahtari: EnvironmentKey \{\s*static let defaultValue = false\s*\}", kt):
        yasa["R3"].append("ortam anahtarı yok ya da varsayılanı `false` değil (Terminal satırları da sarardı)")
    if "@Environment(\\.skKotasyonEtiketiSarar) private var ortamSarar" not in kt or kt.count("if etiketSarar || ortamSarar {") != 1:
        yasa["R3"].append("bileşen sarma dalı ortamı okumuyor (`if etiketSarar || ortamSarar`)")
    kb = t[KABUK]
    ds = blok(kb, "private struct SKDunyaSekmesi: View", "\n}\n")
    if ds is None or ds.count(".environment(\\.skKotasyonEtiketiSarar, dunya == .train)") != 1 \
            or kb.count("skKotasyonEtiketiSarar") != 1:
        yasa["R3"].append("Train yığını ortamı kurmuyor (`SKDunyaSekmesi`: `.environment(\\.skKotasyonEtiketiSarar, dunya == .train)`, tek yer)")
    for v in ("SKP18Vitrini()", "SKP16Vitrini()", "SKP17Vitrini()"):
        if t[KOORD].count(f"UIHostingController(rootView: {v}.environment(\\.skKotasyonEtiketiSarar, true))") != 1:
            yasa["R3"].append(f"vitrin kökü `{v}` ortamı kurmuyor (Train yığınıyla aynı görünmeli)")
    kot_say = 0
    for tp in sorted(TRAIN.rglob("*.swift")):
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        if "skKotasyonEtiketiSarar, false" in kod:
            yasa["R3"].append(f"{tp.relative_to(KOK)}: Train içinde ortam `false`a çekiliyor")
        for satir, arg in kotasyon_cagrilari(kod):
            kot_say += 1
            if "etiketSarar: false" in arg:
                yasa["R3"].append(f"{tp.relative_to(KOK)}:{satir} `SKKotasyonSatiri` ortamı `etiketSarar: false` ile eziyor")
    if kot_say < ASGARI_KOTASYON:
        yasa["V1"].append(f"Train'de {kot_say} kotasyon satırı bulundu (< {ASGARI_KOTASYON}) — tarama daraldı")

    # R4 — P18 piyasa tablosu başlığı
    pt = t[P18T]
    if not re.search(r'private static var baslik: some View \{\s*Text\(AppLocale\.t\("sk\.train\.p18\.defter\.piyasa", value: "Market readings"\)\)\s*'
                     r'\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)\s*\}', pt):
        yasa["R4"].append("P18 tablo başlığı doğal eninde değil (AX1'de «MARKET R…»)")
    if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*Self\.baslik\s*Spacer\(minLength: 0\)\s*rozet\.fixedSize\(\)\s*\}\s*"
                     r"VStack\(alignment: \.leading, spacing: normalizeHeight\(4\)\) \{\s*Self\.baslik\s*rozet\s*\}", pt):
        yasa["R4"].append("P18 tablo başlığı + rozet sığmazsa alt alta inmiyor (`ViewThatFits`)")

    # R5 — okuma birimi
    ob = blok(ham[IKI], "// SK-OKUMA-BIRIMI:BAS", "// SK-OKUMA-BIRIMI:SON")
    if ob is None:
        yasa["V1"].append("SKIkiKatman: SK-OKUMA-BIRIMI bloğu yok")
    elif 'static let bolunmez: Character = "\\u{00A0}"' not in ob \
            or 's.replacingOccurrences(of: " ", with: String(bolunmez))' not in ob:
        yasa["R5"].append("`SKOkumaBirimi.bir` boşlukları bölünmez boşluğa (U+00A0) çevirmiyor — «· ETH» alt satıra düşer")

    # R6 — P18 son pencereler
    ak = t[AKIS]
    df = blok(ak, "private var defter: some View", "\n}")
    kl = blok(ham[KOT], "// SK-BIRIM-LISTESI:BAS", "// SK-BIRIM-LISTESI:SON")
    if df is None or kl is None:
        yasa["V1"].append("P18 defter / SK-BIRIM-LISTESI bloğu yok")
    else:
        if "SKBirimListesi(satirlar:" not in df or "SKKotasyonSatiri(" in df:
            yasa["R6"].append("P18 son pencereler satır başına `SKKotasyonSatiri` (iki diziliş) — `SKBirimListesi` olmalı")
        if "etiket: SKP18Sunum.pencereSozu(W: k.W, sym: k.sym)" not in df:
            yasa["R6"].append("P18 son pencereler etiketi `pencereSozu` değil")
        g = yorumsuz(kl)
        if "ViewThatFits(in: .horizontal) {" not in g or g.count("ForEach(satirlar)") != 2:
            yasa["R6"].append("`SKBirimListesi` liste başına tek diziliş seçmiyor (`ViewThatFits`, iki dal)")
        if "Text(verbatim: SKOkumaBirimi.bir(s.etiket))" not in g:
            yasa["R6"].append("`SKBirimListesi` etiketi okuma birimi değil — «PENCERE 18:00 / · ETH» bölünür")
        if not re.search(r"etiket\(s\)\.lineLimit\(1\)\.fixedSize\(\)\s*Spacer\(minLength: normalize\(8\)\)\s*deger\(s\)\.lineLimit\(1\)\.fixedSize\(\)", g):
            yasa["R6"].append("yan yana dal doğal eninde değil (etiket + değer `fixedSize`)")
        if "etiket(s).skSatirSarar()" not in g or ".frame(maxWidth: .infinity, alignment: .trailing)" not in g:
            yasa["R6"].append("iki satır dalı etiket üstte (sarar) / değer altta sağda değil")
        for x in (".skTekSatir()", ".minimumScaleFactor(", ".rdlYazi(.etiket)"):
            if x in g:
                yasa["R6"].append(f"`SKBirimListesi` `{x}` taşıyor (küçülme / ikinci rol)")

    # R7 — tur başlığı
    td = blok(ham[TURD], "// TUR-BASLIGI:BAS", "// TUR-BASLIGI:SON")
    bm = blok(t[TURD], "private var baslikMetni: Text {", "\n    }\n")
    if td is None or bm is None:
        yasa["V1"].append("SKTurDurumu: TUR-BASLIGI bloğu / baslikMetni yok")
    else:
        g = yorumsuz(td)
        if not re.search(r"baslikMetni\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)", g):
            yasa["R7"].append("tur başlığı tek metin + `.satirMetni` + `skSatirSarar` değil")
        for x in (".skTekSatir()", ".minimumScaleFactor(", ".rdlYazi(.etiket)", "Text(verbatim: sayac)", "Text(verbatim: etiket)"):
            if x in g:
                yasa["R7"].append(f"tur başlığı bloğunda `{x}` — iki boy / kesik («BTC · 15…»)")
        if not re.search(r"SKTurGeriSayimi\(bitis: bitis, doldu: sureDoldu\)\s*\.fixedSize\(\)", g) \
                or not re.search(r"SKRozet\(metin: rozetMetni, renk: rozetRengi, bicim: \.cerceve\)\s*\.fixedSize\(\)", g):
            yasa["R7"].append("geri sayım / rozet doğal eninde değil")
        if "Text(verbatim: SKOkumaBirimi.bir(sayac))" not in bm or 'Text(verbatim: "  " + SKOkumaBirimi.bir(etiket))' not in bm \
                or bm.count("Text(") != 2 or "rdlYazi" in bm:
            yasa["R7"].append("`baslikMetni` iki okuma birimi tek `Text` değil")

    # R8 — büyük değer üçlüsü (tek bileşen + kullanım + tarama)
    uc = blok(ham[KOT], "// SK-BUYUK-UCLU:BAS", "// SK-BUYUK-UCLU:SON")
    if uc is None:
        yasa["V1"].append("SKKotasyonSatiri: SK-BUYUK-UCLU bloğu yok")
    else:
        g = yorumsuz(uc)
        if "ViewThatFits(in: .horizontal) {" not in g or "HStack(alignment: .top, spacing: normalizeWidth(24))" not in g:
            yasa["R8"].append("üçlü sığmazsa satırlara inmiyor (`ViewThatFits`) ya da sütun arası 24 değil (AX1 EN «YOUR HITS LAZY HITS»)")
        if "Self.etiket(k.etiket).fixedSize()" not in g or "Self.etiket(k.etiket).layoutPriority(1)" not in g \
                or not re.search(r"\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skSatirSarar\(\)", g):
            yasa["R8"].append("üçlü etiketi doğal eninde / sararak çizilmiyor")
        if not re.search(r"\.rdlYazi\(\.buyukDeger\)\s*\.monospacedDigit\(\)\s*\.foregroundStyle\([^\n]*\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)", g):
            yasa["R8"].append("üçlü değeri doğal eninde değil")
        if ".minimumScaleFactor(" in g or g.count(".skTekSatir()") != 1 or not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)", g):
            yasa["R8"].append("üçlüde küçülen yazı (tek `skTekSatir` yalnız değerde, `.fixedSize()` ile) — AX1 «ARALIK TEP…»")
        if g.count(".accessibilityElement(children: .combine)") < 2:
            yasa["R8"].append("üçlü sütun / satır tek VoiceOver öğesi değil")
    p3 = blok(ham[P03], "// P03-UCLU:BAS", "// P03-UCLU:SON")
    tu = blok(t[P03], "struct SKP03Uclusu: View", "\n}")
    if p3 is None or tu is None:
        yasa["V1"].append("SKP03Parcalari: P03-UCLU bloğu / SKP03Uclusu yok")
    else:
        if "SKBuyukUclu(kolonlar:" not in yorumsuz(p3):
            yasa["R8"].append("P03 aralık · fiyat üçlüsü ortak `SKBuyukUclu` değil")
        if "SKBuyukUclu(kolonlar:" not in tu:
            yasa["R8"].append("P03 tur sonu üçlüsü ortak `SKBuyukUclu` değil")
    for p, ad, cipa in ((P10K, "P10 karne", 'SKBuyukUclu(kolonlar: [\n                Self.buyuk('), (P10P, "P10 sayaç", "SKBuyukUclu(kolonlar: [\n            hucre("),
                        (P15K, "P15 karne", "SKBuyukUclu(kolonlar: k.uclu.map"), (P16K, "P16 karne", "SKBuyukUclu(kolonlar: k5.uclu.map")):
        if cipa not in t[p]:
            yasa["R8"].append(f"{ad} büyük değer üçlüsü ortak `SKBuyukUclu` değil (#451: AX1 «TEMBEL İS…»)")
    elle = re.compile(r"VStack\(alignment: \.leading[^\n]*\{\s*\n\s*Text\(verbatim: [^\n]*\.rdlYazi\(\.etiket\)[^\n]*\.skTekSatir\(\)\s*\n"
                      r"\s*Text\(verbatim: [^\n]*\.rdlYazi\(\.buyukDeger\)[^}]*?\}\s*\n\s*\.frame\(maxWidth: \.infinity, alignment: \.leading\)")
    for tp in sorted(TRAIN.rglob("*.swift")):
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        for m in elle.finditer(kod):
            yasa["R8"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: elle büyük değer üçlüsü sütunu "
                              "(etiket `skTekSatir` → AX1 «TEMBEL İS…»; `SKBuyukUclu`)")

    # R9 — ders meta satırı
    for p, bas, ad in ((KART, "Text(verbatim: sure)", "ders listesi"), (OYN, "Text(verbatim: sure)", "oynatıcı"),
                       (KOKU, "Text(verbatim: s)\n                    .rdlYazi(.etiket)", "Train kökü")):
        z = zincir(t[p], bas)
        if z is None:
            yasa["V1"].append(f"{ad}: meta satırı bulunamadı")
            continue
        if ".skSatirSarar()" not in z or ".rdlYazi(.etiket)" not in z or ".monospacedDigit()" not in z:
            yasa["R9"].append(f"{ad}: meta satırı sarmıyor ya da tek görünüm değil (`.etiket` + `monospacedDigit` + `skSatirSarar`)")
        for x in KUCULTME:
            if x in z:
                yasa["R9"].append(f"{ad}: meta satırı `{x}` — «…KAPATINCA Bİ…»")

    # R10 — defter ızgarası
    dz = blok(ham[KOT], "// SK-DEFTER-IZGARASI:BAS", "// SK-DEFTER-IZGARASI:SON")
    if dz is None:
        yasa["V1"].append("SKKotasyonSatiri: SK-DEFTER-IZGARASI bloğu yok")
    else:
        g = yorumsuz(dz)
        if "Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: normalizeWidth(12)" not in g:
            yasa["R10"].append("defter ızgarası tek `Grid` + sütun arası 12 değil («N SHARE» bitişir)")
        if not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)\s*\.gridColumnAlignment\(hiza\(i\)\)", g):
            yasa["R10"].append("sayı sütunu doğal eninde değil")
        if "(i == 0 && esnek.contains(0)) || solaDayali.contains(i) ? .leading : .trailing" not in g \
                or "var esnek: Set<Int> = [0]" not in g:
            yasa["R10"].append("sayı sütunu sağa dayalı / ilk sütun esnek varsayılanı değil")
        if not re.search(r"if esnek\.contains\(i\) \{\s*Text\(verbatim: m\)[^}]*?\.skSatirSarar\(\)\s*"
                         r"\.frame\(minWidth: 0, idealWidth: normalizeWidth\(Self\.esnekAsgari\), maxWidth: \.infinity, alignment:", g):
            yasa["R10"].append("esnek sütun kalan eni alıp sarmıyor / ideal eni asgari değil (sığmayan ızgara yığına geçemez)")
        # AX1 EN P17 (denetci-3 RET ek): doğal sütunlar ekrana sığmazsa esnek sütun 0 ene ezilmez → yığın dizilişi.
        if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*izgara\s*yigin\s*\}", g) \
                or "static let esnekAsgari: CGFloat = 64" not in g:
            yasa["R10"].append("sığmayan ızgaranın yığın dizilişi yok (AX1'de esnek sütun ezilir)")
        yg = g[g.find("private var yigin: some View"):g.find("private var izgara: some View")]
        if "basliklar[i]" not in yg or ".skSatirSarar()" not in yg or ".skTekSatir()" in yg or ".accessibilityElement(children: .combine)" not in yg:
            yasa["R10"].append("yığın dizilişi «BAŞLIK … değer» satırı sarmıyor / satır tek VoiceOver öğesi değil")
        if "frame(width:" in g or ".minimumScaleFactor(" in g:
            yasa["R10"].append("defter ızgarasında sabit sütun eni / küçültme")
    si = blok(t[P16P], "struct SKP16SonItkiler: View", "\n}")
    if si is None:
        yasa["V1"].append("SKP16Parcalari: SKP16SonItkiler yok")
    else:
        if "SKDefterIzgarasi(basliklar:" not in si or "satirRolu: .satir)" not in si or "normalizeWidth(56)" in si:
            yasa["R10"].append("P16 son itkiler `SKDefterIzgarasi` değil ya da sabit 56 pt sütun duruyor (AX1 «CAND…»)")
        if "SKOkumaBirimi.bir(SKP09Sunum.saat(i.mumMs)" not in si:
            yasa["R10"].append("P16 son itkiler «hh:mm BTC ↑» okuma birimi değil")
    for p, ad in ((P18T, "P18 piyasa"), (P15K, "P15 karne"), (P16K, "P16 karne")):
        kod = t[p]
        if "SKDefterIzgarasi(basliklar:" not in kod:
            yasa["R10"].append(f"{ad} tablosu `SKDefterIzgarasi` değil (tek rol)")
        if "frame(width: i == 0 ? nil" in kod:
            yasa["R10"].append(f"{ad}: sabit sütun eni duruyor (AX1 «N SHARE» bitişik)")

    # R11 — karne tablosu = SKDefterIzgarasi (rol kuralı) + Train taraması
    for p, ad, eski in ((P10K, "P10 korelasyon", "func satir(_ cift:"), (P10K, "P10 tahmin defteri", "SKP10DefterSatiri"), (P11K, "P11 defter", "SKP11DefterSatiri"),
                        (P12K, "P12 defter", "SKP12DefterSatiri"), (P17K, "P17 okumalar", "GridRow"),
                        (BOLGE, "P04 bölge karnesi", None)):
        kod = t[p]
        cipa = {"P10 korelasyon": 'SKDefterIzgarasi(basliklar: [AppLocale.t("sk.train.p10.tablo.cift"',
                "P10 tahmin defteri": "SKDefterIzgarasi(basliklar: [],"}.get(ad, "SKDefterIzgarasi(basliklar:")
        if cipa not in kod:
            yasa["R11"].append(f"{ad} tablosu `SKDefterIzgarasi` değil (karne tablosu tek rol)")
        if eski and eski in kod:
            yasa["R11"].append(f"{ad}: eski tablo yapısı `{eski}` duruyor")
    bk = blok(t[BOLGE], "struct SKBolgeKarnesi: View", "private struct Satir")
    if bk is None:
        yasa["V1"].append("SKKalipBolge: SKBolgeKarnesi yok")
    elif "GridRow" in bk or "Grid(" in bk:
        yasa["R11"].append("P04 bölge karnesi elle `Grid` / `GridRow` (ızgara dışı ikinci kalıp)")
    if ".fontWeight(kalin ? .semibold : nil)" not in t[KOT] or "kalin: $0.rol == .veri" not in t[P10K]:
        yasa["R11"].append("P10 `veri` hücresi yarı kalın değil (pilot `.tablo b`)")
    sabit_istisna = {TRAIN / "SKP05Parcalari.swift"}   # ölçer satırı: çubuklu gösterge, karne tablosu değil
    sabit = (re.compile(r"\.skTekSatir\(\)\s*\.frame\(width:"), re.compile(r"\.frame\(width:[^\n]*\)\s*\.skTekSatir\(\)"))
    sabit_say = 0
    for tp in sorted(TRAIN.rglob("*.swift")):
        if tp in sabit_istisna:
            continue
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        sabit_say += 1
        for rx in sabit:
            for m in rx.finditer(kod):
                yasa["R11"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: sabit sütun eni + `skTekSatir` "
                                   "(karne sütunu AX1'de küçülüp kesilir → `SKDefterIzgarasi`)")
    if sabit_say < 60:
        yasa["V1"].append(f"R11 taraması {sabit_say} Train dosyası gördü (< 60) — tarama daraldı")

    # L1 — LFA ray alt yazısı
    lf = t[LFA]
    ab = blok(lf, "private func actionSubLabelBody(", "static let rayHapGenislik")
    if ab is None:
        yasa["V1"].append("LFAPlayView: actionSubLabelBody bulunamadı")
    else:
        for x in (".lineLimit(", ".minimumScaleFactor("):
            if x in ab:
                yasa["L1"].append(f"ray alt yazısı `{x}` taşıyor (AX1 «BURN C…»)")
        if ".fixedSize(horizontal: false, vertical: true)" not in ab or ".multilineTextAlignment(.center)" not in ab:
            yasa["L1"].append("ray alt yazısı sarmıyor (ortalı + dikey `fixedSize`)")
    if "static let rayHapYuksekligi: CGFloat = 56" not in lf:
        yasa["L1"].append("`rayHapYuksekligi` 56 değil (L'de hap boyu değişir)")
    if lf.count(".frame(minHeight: normalizeWidth(Self.rayHapYuksekligi), maxHeight: .infinity)") != 3:
        yasa["L1"].append("üç hap `minHeight: rayHapYuksekligi` almıyor")
    if "height: normalizeWidth(56)" in lf:
        yasa["L1"].append("sabit `height: normalizeWidth(56)` duruyor (AX1'de hap içeriği taşar)")
    rb = blok(lf, "private var actionButtons: some View", ".padding(.horizontal, normalizeWidth(Self.rayPlakaKenari))")
    if rb is None or ".fixedSize(horizontal: false, vertical: true)" not in rb:
        yasa["L1"].append("ray `HStack`i dikeyde `fixedSize` değil (üç hap aynı boyu almaz)")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x443_ax1_train")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x443_ax1_train: {len(DOSYALAR)} dosya · {len(yasa)} yasa · R3 Train'de {kot_say} kotasyon satırı sarar · C0 cümle sözleşmesi sarar, küçültmez · C1 P01–P18 kural listesi + vaat + başlık sarar, tek rol · "
          "C2 ders listesi başlık + vaat · C3 bugünün dersi · C4 SKYuzeyKarti dalı · R1 P03 ızgarası Grid, etiket doğal en · "
          "R2 almadığın satırı sarar · R5 okuma birimi · R6 P18 son pencereler tek diziliş · R7 tur başlığı tek metin · R8 büyük değer üçlüsü tek bileşen · R9 meta satırı · R10 defter ızgarası · R11 karne tablosu = ızgara, Train'de sabit sütun yok · L1 LFA ray alt yazısı sarar, hap ≥ 56")
    return 0


if __name__ == "__main__":
    sys.exit(main())
