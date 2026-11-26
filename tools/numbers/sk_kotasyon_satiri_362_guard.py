#!/usr/bin/env python3
"""SK KOTASYON SATIRI 362 — ortak bileşen davranış nöbeti (sk-orkestra #362 · 534-d8 KUYRUK Y7/Y8)

534-d8 denetçisinin 23 mutantından ikisi canlı kalmıştı: Y8 (`SKKotasyonSatiri` ortak bileşeni etiketi ya
da değeri küçük harfe çevirir) ve Y7 (`SKTurDurumu` şerit rozeti tek rol tablosunu atlar). Bu bileşen
SKEmirPaneli · SKPozisyonPaneli · SKLfkDemirciBlogu · SKLsaEkrani · Train Kalıp dosyalarının HER kotasyon
satırını çizer: harf değişimi tek yerde değil bütün satırlarda olur (rol kuralı).

  H · Harf: `SKKotasyonSatiri.swift` (bütün dosya, yorum dışı; dize ve `\\(…)` araya sokma dahil) harfi
      değiştiren hiçbir dönüşüm taşımaz — `lowercased` · `uppercased` · `capitalized` · `localized*case` ·
      `localizedCapitalized` · `textCase` · `smallCaps` ailesi · `folding` · `applyingTransform` / `StringTransform` ·
      `*caseMapping` (Unicode skaler) · `CFString*case` / `CFStringCapitalize` · `k*UpperCase*` / `k*LowerCase*` font özellikleri.
  A · Argüman KANON'u: `struct SKKotasyonSatiri` içinde her `Text(` çağrısı tam `Text(verbatim: etiket)` ya da
      `Text(verbatim: deger)`; üç diziliş (üst üste · yan yana · tek satır) → her biri tam 3 kez. Ara değişken,
      araya sokma (`"\\(etiket)"`), yardımcı fonksiyon ya da uzantı özelliği kırmızı. Aynı dosyadaki
      `SKKotasyonCiftleri` (aynı rol): hücre `Text(verbatim: h.etiket)` / `Text(verbatim: h.deger)` 1+1 ve alt alta dizilişte
      `SKKotasyonSatiri(etiket: h.etiket, deger: h.deger, …)` aynen. Boşluk esnek (`Text(verbatim:etiket)` aynı KANON).
  B · Bağlama: `etiket` / `deger` yalnız iki saklı özellikte (`let etiket: String` · `let deger: String`) bağlanır,
      init birebir aktarır (`self.etiket = etiket` · `self.deger = deger`), `EmptyView` init'i aynen geçirir;
      gölgeleme (`let etiket = …`, `{ etiket in`, `{ (etiket: String) in`) ve yeniden atama yok; `etiket ham:` gibi ayrı iç
      ad yok. `EmptyView` uzantısı (çağrıların çoğu bu yoldan, denetci-3 #362): tek init, gövdesi TEK `self.init(...)` ifadesi,
      etiket/deger dönüşümsüz geçer. Aşırı yükleme kapısı (ikinci RET, swiftc kanıtlı: ikinci init çağıranları dokunulmadan
      kendine çeker): struct'ta tam 1 init · dosyada tam 1 `extension SKKotasyonSatiri` · CryptoHighway/** başka dosyada
      `extension SKKotasyonSatiri|SKKotasyonCiftleri` ya da aynı adlı `func` 0 · `SKKotasyonCiftleri`/`Hucre` elle init 0 ·
      dosyadaki her `self.init(` / `.init(` / `SKKotasyonSatiri(` / `Hucre(` çağrısında `etiket:` / `deger:` çıplak
      (`etiket`/`deger`; çiftte `h.etiket`/`h.deger`).
  R · Y7 şerit rozeti: `SKTurDurumu.rozetRengi` gövdesi tam iki ifade (açık olmayan sefer kendi rengi · açık
      sefer `SKDefterSunum.durumRolu(…).renk` tablosu); erken dönüş / ölü kod / tabloyu atlayan dal yok. Rozet
      çağıranı `SKRozet(metin: rozetMetni, renk: rozetRengi, bicim: .cerceve)`: `rozetRengi`ni atlayıp
      `…durum.renk` veren çağıran yok. (549 `rol_kapisi` tablo satırını dosyada arar; nerede durduğuna bakmaz.)
  V · Vakum: dosyalar, `struct SKKotasyonSatiri`, `var body: some View {` ve `rozetRengi` bloğu bulunur.

Swift sözcük çözümleyicisi tek yerde: `sk_defter_sunum_534_guard` (`swift_parcala` · `maske` · `blok`).
`SK_K362_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
import sk_defter_sunum_534_guard as d534  # noqa: E402

KOK = Path(os.environ.get("SK_K362_KOK") or BURASI.parents[1])
CH = KOK / "CryptoHighway"
SATIR = CH / "SK/Bilesen/SKKotasyonSatiri.swift"
TUR = CH / "SK/Train/SKTurDurumu.swift"

DONUSUM = re.compile(r"\b(lowercased|uppercased|capitalized|localizedLowercase|localizedUppercase|localizedCapitalized"
                     r"|textCase|smallCaps|lowercaseSmallCaps|uppercaseSmallCaps|folding|applyingTransform|StringTransform"
                     r"|\w*caseMapping|CFString\w*(?:Upper|Lower)case\w*|CFStringCapitalize\w*|k\w*(?:Upper|Lower)Case\w*)\b")
KANON_TEXT = {"verbatim:etiket": 3, "verbatim:deger": 3}
KANON_CIFT = {"verbatim:h.etiket": 1, "verbatim:h.deger": 1}
EXT_INIT = "self.init(etiket:etiket,deger:deger,bilgi:bilgi,degerRengi:degerRengi,etiketSarar:etiketSarar){EmptyView()}"
CIFT_SATIR = "SKKotasyonSatiri(etiket:h.etiket,deger:h.deger,bilgi:h.bilgi,degerRengi:h.renk,etiketSarar:true)"
ROZET_GOVDE = [
    "if sefer.durum != .acik { return sefer.durum.renk }",
    "return tur.map { SKDefterSunum.durumRolu($0.durum, secimYazili: SKDefterSunum.secimYazili($0.gorunurDurum)).renk } ?? sefer.durum.renk",
]
ROZET_CAGRI = "SKRozet(metin: rozetMetni, renk: rozetRengi, bicim: .cerceve)"


def yorum_bos(t: str) -> str:
    """Aynı boy: yalnız yorumlar boşluk; dize ve araya sokma KOD gibi okunur (`"\\(x.lowercased())"` yakalanır)."""
    return "".join(re.sub(r"[^\n]", " ", m) if tur == "yorum" else m for tur, m in d534.swift_parcala(t))


def satir_no(t: str, i: int) -> int:
    return t.count("\n", 0, i) + 1


def parantez(mk: str, j: int) -> int:
    """`mk[j] == "("` → eşleşen `)`ın indeksi (maskeli metinde; dize içi parantez sayılmaz)."""
    d = 0
    for k in range(j, len(mk)):
        if mk[k] == "(":
            d += 1
        elif mk[k] == ")":
            d -= 1
            if d == 0:
                return k
    return -1


INIT = re.compile(r"(?<![.\w])init\s*[?!]?\s*[(<]")
CAGRI_DESENI = re.compile(r"(?:\bself\.init|(?<![\w)\]])\.init|\bSKKotasyonSatiri(?:<[^<>()]*>)?|\bHucre)\s*\(")
CIPLAK = {"etiket": {"etiket", "h.etiket"}, "deger": {"deger", "h.deger"}}
YABANCI = re.compile(r"\bextension\s+(?:SKKotasyonSatiri|SKKotasyonCiftleri)\b|\bfunc\s+SKKotasyon(?:Satiri|Ciftleri)\b")


def argumanlar(ic: str) -> list[tuple[str, str]]:
    """Maskeli argüman metni → [(etiket, değer)] üst düzey virgülden bölünmüş (iç parantez/köşeli/süslü sayılır)."""
    out, d, bas = [], 0, 0
    for i, ch in enumerate(ic + ","):
        if ch in "([{":
            d += 1
        elif ch in ")]}":
            d -= 1
        elif ch == "," and d == 0:
            parca = ic[bas:i]
            bas = i + 1
            m = re.match(r"\s*(\w+)\s*:(.*)$", parca, re.S)
            out.append((m.group(1), m.group(2)) if m else ("", parca))
    return out


def bitisik(x: str) -> str:
    return "".join(x.split())


def text_kanon(blok: str, kanon: dict[str, int], ad: str, hata: list[str]) -> int:
    """Bloktaki her `Text(` argümanı (maskeli, boşluk esnek) KANON'da; sayılar birebir. Dönüş: KANON Text sayısı."""
    mk = d534.maske(blok)
    sayi = dict.fromkeys(kanon, 0)
    for m in re.finditer(r"\bText\s*\(", mk):
        j = m.end() - 1
        k = parantez(mk, j)
        arg = bitisik(mk[j + 1:k]) if k > 0 else "?"
        if arg in sayi:
            sayi[arg] += 1
        else:
            hata.append(f"A {ad}:{satir_no(blok, m.start())} `Text({' '.join(blok[j + 1:k].split())[:80]})` — yalnız {' / '.join('Text(' + a + ')' for a in kanon)}")
    for arg, n in kanon.items():
        if sayi[arg] != n:
            hata.append(f"A {ad}: `Text({arg})` {sayi[arg]} kez (KANON {n})")
    return sum(sayi.values())


def main() -> int:
    hata: list[str] = []
    olcu = {"satir": 0, "text": 0, "rozet": 0, "init": 0, "tarama": 0}

    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata.append(f"{harf} {ileti}")

    s = SATIR.read_text(encoding="utf-8") if SATIR.is_file() else ""
    t = TUR.read_text(encoding="utf-8") if TUR.is_file() else ""
    yasa("V", bool(s), f"dosya okunamadı: {SATIR}")
    yasa("V", bool(t), f"dosya okunamadı: {TUR}")
    yapi = d534.blok(s, "struct SKKotasyonSatiri<Ek: View>: View") if s else None
    yasa("V", bool(yapi) and d534.bulunus(s, "struct SKKotasyonSatiri<Ek: View>: View") == 1,
         "`struct SKKotasyonSatiri<Ek: View>: View` dosyada tam bir kez bulunamadı")
    rozet = d534.blok(t, "    private var rozetRengi: Color") if t else None
    yasa("V", bool(rozet), "`private var rozetRengi: Color` bloğu bulunamadı (SKTurDurumu)")
    if yapi:
        yasa("V", d534.bulunus(yapi, "    var body: some View {") == 1, "SKKotasyonSatiri: `var body: some View {` tam bir kez yok")

    # ── H · harf dönüşümü (bütün dosya, yorum dışı) ─────────────────────────
    if s:
        yb = yorum_bos(s)
        olcu["satir"] = s.count("\n")
        for m in DONUSUM.finditer(yb):
            hata.append(f"H SKKotasyonSatiri.swift:{satir_no(s, m.start())} harf dönüşümü `{m.group(1)}` (Y8: kotasyon satırı metni harf harf aynen)")

    # ── A · Text argüman KANON'u · B · bağlama ─────────────────────────────
    if yapi:
        mk = d534.maske(yapi)
        olcu["text"] = text_kanon(yapi, KANON_TEXT, "SKKotasyonSatiri", hata)
        baglar = re.findall(r"\b(?:let|var)\s+(?:etiket|deger)\b[^\n]*", mk)
        yasa("B", sorted(" ".join(b.split()) for b in baglar) == ["let deger: String", "let etiket: String"],
             f"etiket/deger bağlaması yalnız iki saklı özellik olmalı, bulunan: {baglar}")
        atamalar = [" ".join(a.split()) for a in re.findall(r"[\w.]*\b(?:etiket|deger)\s*=(?!=)[^\n]*", mk)]
        yasa("B", sorted(atamalar) == ["self.deger = deger", "self.etiket = etiket"],
             f"etiket/deger ataması yalnız init'in birebir aktarımı olmalı, bulunan: {atamalar}")
        yasa("B", not re.search(r"\b(?:etiket|deger)\s+in\b|\{[^{}\n]*\b(?:etiket|deger)\b[^{}\n]*\bin\b", mk),
             "kapanış parametresi etiket/deger'i gölgeliyor")
        yasa("B", not re.search(r"\b(?:etiket|deger)\s+\w+\s*:", mk), "init etiket/deger için ayrı iç ad taşıyor (`etiket ham:`)")
    # ── B · EmptyView uzantısı (çağrıların çoğu bu yoldan) ─────────────────
    if s:
        bos = d534.blok(s, "extension SKKotasyonSatiri where Ek == EmptyView")
        yasa("V", bool(bos) and d534.bulunus(s, "extension SKKotasyonSatiri where Ek == EmptyView") == 1,
             "`extension SKKotasyonSatiri where Ek == EmptyView` tam bir kez bulunamadı")
        if bos:
            mb = d534.maske(bos)
            inits = re.findall(r"(?<!\.)\binit\s*\(", mb)
            yasa("B", len(inits) == 1, f"EmptyView uzantısında {len(inits)} init (tek init beklenir)")
            yasa("B", not re.search(r"\b(?:etiket|deger)\s+\w+\s*:", mb), "EmptyView init etiket/deger için ayrı iç ad taşıyor (`etiket ham:`)")
            ib = d534.blok(bos, "    init(")
            if ib:
                ic = d534.yorumsuz(ib)
                govde = bitisik(ic[ic.index("{") + 1:ic.rindex("}")])
                yasa("B", govde == EXT_INIT, f"EmptyView init gövdesi tek `self.init(...)` aktarımı değil: {govde[:120]}")
            else:
                yasa("V", False, "EmptyView uzantısında `init(` bloğu bulunamadı")
    # ── B · aşırı yükleme kapısı (denetci-3 #362 ikinci RET: ikinci init çağıranları dokunulmadan kendine çeker) ──
    if s:
        ms = d534.maske(s)
        olcu["init"] = len(INIT.findall(d534.maske(yapi))) if yapi else 0
        yasa("B", olcu["init"] == 1, f"struct SKKotasyonSatiri içinde {olcu['init']} init (tam 1; ikinci init aşırı yükleme yolu açar)")
        ext = re.findall(r"(?m)^[ \t]*(?:\w+[ \t]+)*extension\s+SKKotasyonSatiri\b", ms)
        yasa("B", len(ext) == 1, f"SKKotasyonSatiri.swift içinde {len(ext)} `extension SKKotasyonSatiri` (tam 1)")
        yasa("B", not re.search(r"\bextension\s+SKKotasyonCiftleri\b", ms), "`extension SKKotasyonCiftleri` (hücre/çift için ikinci yol)")
        cb = d534.blok(s, "struct SKKotasyonCiftleri: View")
        if cb:
            n = len(INIT.findall(d534.maske(cb)))
            yasa("B", n == 0, f"SKKotasyonCiftleri / Hucre içinde {n} elle init (memberwise kalmalı)")
        for m in CAGRI_DESENI.finditer(ms):
            j = m.end() - 1
            k = parantez(ms, j)
            if k < 0:
                continue
            for ad, deger in argumanlar(ms[j + 1:k]):
                if ad in CIPLAK and bitisik(deger) not in CIPLAK[ad]:
                    hata.append(f"B SKKotasyonSatiri.swift:{satir_no(s, m.start())} `{ad}:` argümanı çıplak değil: `{' '.join(s[j + 1:k].split())[:90]}`")
        yabanci = []
        for f in sorted(CH.rglob("*.swift")):
            if f == SATIR:
                continue
            try:
                ham = f.read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError):
                continue
            if "SKKotasyon" in ham and YABANCI.search(d534.maske(ham)):
                yabanci.append(str(f.relative_to(CH)))
            olcu["tarama"] += 1
        yasa("B", not yabanci, f"başka dosyada SKKotasyonSatiri/Ciftleri uzantısı ya da aynı adlı func: {yabanci}")
        yasa("V", olcu["tarama"] > 100, f"CryptoHighway/** Swift taraması {olcu['tarama']} dosya (vakum)")
    # ── A · SKKotasyonCiftleri hücreleri (aynı dosya, aynı rol) ────────────
    if s:
        cift = d534.blok(s, "struct SKKotasyonCiftleri: View")
        yasa("V", bool(cift), "`struct SKKotasyonCiftleri: View` bulunamadı")
        if cift:
            olcu["text"] += text_kanon(cift, KANON_CIFT, "SKKotasyonCiftleri", hata)
            yasa("A", bitisik(d534.maske(cift)).count(CIFT_SATIR) == 1, "SKKotasyonCiftleri alt alta dizilişi hücreyi aynen geçirmiyor")

    # ── R · Y7 şerit rozeti tablodan ───────────────────────────────────────
    if rozet:
        ic = d534.yorumsuz(rozet)
        ic = ic[ic.index("{") + 1:ic.rindex("}")]
        ifadeler = [" ".join(l.split()) for l in ic.splitlines() if l.strip()]
        olcu["rozet"] = len(ifadeler)
        yasa("R", ifadeler == ROZET_GOVDE, f"rozetRengi gövdesi tablo KANON'u değil (Y7): {ifadeler}")
    if t:
        kod = " ".join(d534.yorumsuz(t).split()).replace("renk: self.rozetRengi", "renk: rozetRengi")
        yasa("R", kod.count(ROZET_CAGRI) == 1, f"şerit rozeti `{ROZET_CAGRI}` tam bir kez yok (çağıran tabloyu atlıyor)")
        yasa("R", len(re.findall(r"\bSKRozet\s*\(", d534.maske(t))) == 1, "SKTurDurumu'nda ikinci `SKRozet(` (rozet tabloyu atlayarak çiziliyor)")
        yasa("R", len(re.findall(r"\brozetRengi\b", d534.maske(t))) == 2, "`rozetRengi` bildirim + tek kullanım dışında anılıyor/anılmıyor")
        disari = d534.maske(t).replace(d534.maske(rozet), "") if rozet else d534.maske(t)
        yasa("R", not re.search(r"\bdurum\s*\)?\s*\??\s*\.\s*renk\b", disari), "rozetRengi bloğu dışında `…durum.renk` (tabloyu atlayan renk)")

    if hata:
        print("\n".join(hata))
        print(f"🔴 sk_kotasyon_satiri_362: {len(hata)} ihlal")
        return 1
    print(f"✅ sk_kotasyon_satiri_362: H {olcu['satir']} satırda harf dönüşümü 0 · A {olcu['text']} Text KANON (3+3 · çift 1+1) · B bağlama 2+2 + uzantı tek aktarım · init {olcu['init']}+1 · {olcu['tarama']} Swift dosyasında yabancı uzantı 0 · "
          f"R rozetRengi {olcu['rozet']} ifade tablo + tek çağıran · V")
    return 0


if __name__ == "__main__":
    sys.exit(main())
