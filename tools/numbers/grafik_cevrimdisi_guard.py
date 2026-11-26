"""
GRAFİK ÇEVRİMDIŞI NÖBETİ (2026-10-15, Blok 258 · KARAR 97)

240 karesi: OFFLINE iken SK Terminal grafiğinde 31,6 saat önceki gerçek eğri
ve parlak son değer etiketi (83.160,00) duruyordu, başlıkta yalnız iz kodu
«FK6JTC1W» tek başına kalıyordu; Classic `MarketViewModel` grafiğin son
noktasını `PriceStore.manualUpdate` ile canlı fiyat diye yazıyordu. Kural:
grafik yalnız tazeliğini söyleyebildiği veriyi gösterir; "son görülen" her
yerde yaşıyla birlikte yazılır (DENETIM-GRAFIK-CEVRIMDISI §D).

  G1 · `SKGrafikBasligi` OFFLINE dalında her `SKIzKodu("FK6JTC1W")`nin hemen
       önünde bir `SKYuzeyDurumu(` cümlesi durur (iz kodu tek başına 0) ve WS
       tiki yokken grafiğin son noktası okunur (`SKGrafikSonNokta.ortak.oku`).
  G2 · katman satırı OFFLINE + mum varken fiyat VE yaş taşır
       (`SKGrafikSonNokta.cevrimdisiSatiri` → `sk.terminal.grafik.sonGorulen`
       + `SKGecenSure.kisa`); başlık satırı da (`sk.terminal.sonGorulenOnce`).
  G3 · son gerçek nokta grafiğin kendi verisinden yazılır: `yukle()` sunucu
       mumu (iki yol: Terminal `.mum` X150 `sonGorulen` · Arena `.alan` son
       mum), `sonMumuGuncelle` canlı tik (uydurma yok).
  G4 · seri + alan + son değer etiketi OFFLINE'da solar: `tintHex:
       cevrimdisi ? …solukRenk`; renk zeminle opak karışır (LWC etiket
       renginde alfayı yok sayar — 10-15 karesi); `TradingChart` saniyelik
       `SKTerminalBeslemeOkuyucu` içine girmez (kök yaprak kuralı).
  G5 · Classic `MarketViewModel` grafik yanıtı (`response.data.map { point`
       → `loadTickerStats(for: cleanSymbol)`) arasında `manualUpdate(` 0.
  G6 · Arcade Tur Masası kıvılcım izi canlı değilken soluk + Uyanış sözüyle
       işaretli (`havuz.live ?` · `uyanis.rozet.cevrimdisi`).
  G7 · yeni iki anahtar EN + TR'de var (TR "önce", EN "ago"; iki `%@`) ve
       onaylı: `tools/i18n/grafik258_onaysiz_tr.txt` defterinde YOK (onay 21 ·
       DENETIM-TR-ONAY-21-2026-10-15.md §B; ters kural — onaylı satır deftere
       dönerse 🔴). Önceki hâl (49c70b48'e dek): defterde olması şarttı
       (KARAR 81: yazan onaylamaz). Onaylı iki TR metni bayt bayt sabittir
       (`ONAYLI_TR`); değişirse 🔴 — yeni metin yeni onay okuması ister.
⚠ KAPSAM: metin yolunu okur; ekranı ÇİZMEZ (kare: karne/grafik-258).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_GRAFIK258_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

K = KOK / "CryptoHighway"
DEFTER = KOK / "tools" / "i18n" / "grafik258_onaysiz_tr.txt"
ANAHTARLAR = ("sk.terminal.grafik.sonGorulen", "sk.terminal.sonGorulenOnce")
# Onay 21 (DENETIM-TR-ONAY-21-2026-10-15.md §B) ile onaylanan TR metinleri, bayt bayt.
ONAYLI_TR = {
    "sk.terminal.grafik.sonGorulen": "ÇEVRİMDIŞI · son görülen %@ · %@ önce",
    "sk.terminal.sonGorulenOnce": "son görülen %@ · %@ önce",
}


def oku(rel: str) -> str | None:
    p = K / rel
    return yorumsuz(p.read_text(encoding="utf-8")) if p.exists() else None


def dize(dil: str, anahtar: str) -> str | None:
    p = K / "Localization" / f"{dil}.lproj" / "Localizable.strings"
    m = re.search(r'^"' + re.escape(anahtar) + r'"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else None


def main() -> int:
    h: list[str] = []
    iz = 0
    koku = oku("SK/Terminal/SKTerminalKoku.swift") or ""
    # #518: X135 (376410d16) `.sonIslem` dalı `.cevrimdisi` ile `.baglaniyor` arasına girdi ve kendi
    # `SKGrafikSonNokta.ortak.oku` satırını taşıyor → eski blok OFFLINE dalının okumayı kaybını örtüyordu (M2 yaşıyordu).
    # Blok artık OFFLINE dalının kendisi: bir sonraki `case .`te biter.
    m = re.search(r"case \.cevrimdisi:(.*?)\n\s*case \.", koku, re.S)
    if not m:
        h.append("G1 SKGrafikBasligi OFFLINE dalı bulunamadı (ölçülemedi)")
    else:
        satirlar = [s for s in m.group(1).splitlines() if s.strip()]
        for i, s in enumerate(satirlar):
            if 'SKIzKodu("FK6JTC1W")' in s:
                iz += 1
                # Önceki ifade (çok satırlı olabilir; blok sınırında durur) bir cümle mi.
                once = []
                for s2 in reversed(satirlar[max(0, i - 3):i]):
                    if s2.strip().endswith(("{", "}")):
                        break
                    once.append(s2)
                if not any("SKYuzeyDurumu(" in s2 for s2 in once):
                    h.append(f"G1 iz kodu cümlesiz (tek başına) kalıyor: {s.strip()[:60]}")
        if iz == 0:
            h.append("G1 OFFLINE dalında iz kodu yok (KARAR 13 kodu yerinde durmalı)")
        if "SKGrafikSonNokta.ortak.oku(sembol)" not in m.group(1):
            h.append("G1 WS tiki yokken grafiğin son noktası okunmuyor")
        if "SKGrafikSonNokta.baslikSatiri(" not in m.group(1):
            h.append("G2 başlık son görülen satırı yaş taşımıyor")
    g = oku("SK/Terminal/SKFiyatGrafigi.swift") or ""
    if not re.search(r"if durum == \.cevrimdisi \{[^}]*SKGrafikSonNokta\.cevrimdisiSatiri\(", g, re.S):
        h.append("G2 katman OFFLINE satırı son noktanın fiyat + yaşını söylemiyor")
    for fn, an in (("cevrimdisiSatiri", "sk.terminal.grafik.sonGorulen"), ("baslikSatiri", "sk.terminal.sonGorulenOnce")):
        govde = re.search(r"func " + fn + r"\([^{]*\{([^}]*)\}", g)
        if not govde or f'AppLocale.t("{an}"' not in govde.group(1) or "SKGecenSure.kisa(" not in govde.group(1):
            h.append(f"G2 `{fn}` `{an}` + `SKGecenSure.kisa` (yaş) taşımıyor")
    # #518: X231 (bb5be7753) SK Terminal `kaynak: .mum` yolunda son nokta X150 `sonGorulen`den yazılır; eski desen
    # yalnız `.alan` (Arena) yolunun `son.close`unu görüyordu → Terminal yolunun yazımı düşse yeşil kalıyordu.
    yukle = re.search(r"func yukle\(\)(.*?)\n    \S", g, re.S)
    yg = yukle.group(1) if yukle else ""
    if not re.search(r"SKGrafikSonNokta\.ortak\.yaz\(sembol, fiyat: son\.close", yg):
        h.append("G3 sunucu mumu son gerçek nokta olarak yazılmıyor (alan yolu)")
    if not re.search(r"if kaynak == \.mum \{.*?SKTrainGrafikSunum\.sonGorulen\(.*?SKGrafikSonNokta\.ortak\.yaz\(sembol, fiyat: g\.fiyat, an: g\.an\)", yg, re.S):
        h.append("G3 sunucu mumu son gerçek nokta olarak yazılmıyor (Terminal mum yolu)")
    if not re.search(r"func sonMumuGuncelle\(.*?SKGrafikSonNokta\.ortak\.yaz\(sembol, fiyat: fiyat", g, re.S):
        h.append("G3 canlı tik son gerçek nokta olarak yazılmıyor")
    if not re.search(r"tintHex: cevrimdisi \? SKGrafikCanlilikKatmani\.solukRenk : SKTemaHex\.veri", g):
        h.append("G4 grafik OFFLINE'da solmuyor (seri rengi değişmiyor)")
    if not re.search(r"static var solukRenk: String \{[^}]*TemaYonetici\.karisim\(TemaYonetici\.palet\.zemin,", g):
        h.append("G4 soluk renk zeminle karışmıyor (son değer etiketi parlak kalır — LWC alfayı yok sayar)")
    if re.search(r"SKTerminalBeslemeOkuyucu\([^)]*\)\s*\{[^}]*TradingChart\(", g, re.S):
        h.append("G4 TradingChart saniyelik besleme okuyucusunun içinde (kök yaprak kuralı)")
    mvm = oku("ViewModel/MarketViewModel.swift") or ""
    blok = re.search(r"response\.data\.map \{ point in(.*?)loadTickerStats\(for: cleanSymbol\)", mvm, re.S)
    if not blok:
        h.append("G5 Classic grafik yanıtı bloğu bulunamadı (ölçülemedi)")
    elif "manualUpdate(" in blok.group(1):
        h.append("G5 Classic grafiğin son noktasını canlı fiyat diye PriceStore'a yazıyor")
    tm = oku("SK/Ekranlar/Arcade/SKTurMasasi.swift") or ""
    if not re.search(r"SKKivilcimCizgisi\(noktalar: servis\.iz.*?\.opacity\(havuz\.live \? 1 :.*?uyanis\.rozet\.cevrimdisi", tm, re.S):
        h.append("G6 Arcade Tur Masası donuk izi canlı değilken işaretsiz")
    defter = DEFTER.read_text(encoding="utf-8") if DEFTER.exists() else ""
    for a in ANAHTARLAR:
        en, tr = dize("en", a), dize("tr", a)
        if en is None or tr is None:
            h.append(f"G7 `{a}` EN/TR'de yok")
            continue
        if en.count("%@") != 2 or tr.count("%@") != 2 or "ago" not in en or "önce" not in tr:
            h.append(f"G7 `{a}` fiyat + yaş biçimi değil (EN «{en}» · TR «{tr}»)")
        if tr != ONAYLI_TR[a]:
            h.append(f"G7 `{a}` TR onaylı metinden ayrıldı («{tr}» ≠ «{ONAYLI_TR[a]}»; yeni metin yeni onay ister)")
        if re.search(r"^" + re.escape(a) + r"(\s|$)", defter, re.M):
            h.append(f"G7 `{a}` onaylı satır deftere döndü (onay 21 · DENETIM-TR-ONAY-21-2026-10-15.md §B)")
    if h:
        print(f"🔴 GRAFİK ÇEVRİMDIŞI — {len(h)} ihlal:")
        for x in h:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ GRAFİK ÇEVRİMDIŞI: {iz} iz kodu dalı cümleli (tek başına 0) · son görülen fiyat + yaş 2 satırda · "
          f"OFFLINE soluk (etiket dahil) · Classic grafik noktası canlı yazımı 0 · Arcade donuk iz işaretli · "
          f"{len(ANAHTARLAR)} TR onaylı metinle bayt bayt (onay 21; defterde 0)")
    return 0


sys.exit(main())
