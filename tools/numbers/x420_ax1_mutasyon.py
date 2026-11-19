#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x420_ax1_guard.py` (X420, 2026-11-19)

  M1  ipucu yeniden tek satır (`.lineLimit(1)`)                 → Y1
  M2  ipucu sarmaz (`fixedSize` yok)                             → Y1
  M3  ipucu küçülür (`.minimumScaleFactor(0.85)`)                → Y1
  M4  ipucu sarınca ortalanır                                    → Y1
  M5  TR sözü değişir · M6 EN sözü değişir                        → Y1
  M7  temsilî en çerçevesi katmandan SONRA (katman yine canlı ende) → Y2a
  M8  temsilî en çerçevesi yok                                   → Y2a
  M9  çerçeve animasyondan önce                                  → Y2a
  M10 ölçü kopyası canlı metni ölçer (tick'te ölçüm)             → Y2b
  M11 ölçü kopyasında eş genişlikli rakam yok                    → Y2b
  M12 ölçü kopyası kısıtlı (`fixedSize` yok)                     → Y2b
  M13 ölçü kopyası görünür (`hidden` yok)                        → Y2b
  M14 ölçü kopyasının yazısı başka                               → Y2b
  M15 çizim yazısı tek siteden değil                             → Y2b
  M16 `olcuDizgesi` rakamı aynen bırakır (tick'te ölçüm)         → Y2c
  M17 `olcuDizgesi` ayracı da siler (biçim farkı görünmez)       → Y2c

  P-M1…M5 toplanma kuralı → P1 · P-M6…M9 bağ → P2 · P-M10…M15 uygulayıcı → P3

Dosyalar GERÇEKTEN değiştirilir ve her koşudan sonra bayt bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x420_ax1_guard.py"
PRO = U / "View/Main/Terminal/CryptoView.swift"
KART = U / "NewComponents/Crypto/CoinValue.swift"
TR = U / "Localization/tr.lproj/Localizable.strings"
EN = U / "Localization/en.lproj/Localizable.strings"
PIYASA = U / "View/Main/Market/Market.swift"
KORUNAN = [PRO, KART, TR, EN, PIYASA]

SAR = "                    .multilineTextAlignment(.leading)\n                    .fixedSize(horizontal: false, vertical: true)\n                Spacer()\n"
CERCEVE = "                        .frame(minWidth: tutarDogal > 0 ? tutarDogal : nil, alignment: .leading)\n"
KATMAN = "                        .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)\n"
ANIM = "                        .animation(.easeInOut(duration: 0.3), value: change)\n"
KOPYA_FONT = "                                .font(Self.tutarYazisi)\n                                .monospacedDigit()\n"
DIZGE = 'static func olcuDizgesi(_ s: String) -> String { String(s.map { $0.isNumber ? "0" : $0 }) }'

MUT = [
    ("M1 ipucu tek satır", PRO, SAR, SAR.replace("                Spacer()", "                    .lineLimit(1)\n                Spacer()"), "Y1"),
    ("M2 ipucu sarmaz", PRO, SAR, SAR.replace("                    .fixedSize(horizontal: false, vertical: true)\n", ""), "Y1"),
    ("M3 ipucu küçülür", PRO, SAR, SAR.replace("                Spacer()", "                    .minimumScaleFactor(0.85)\n                Spacer()"), "Y1"),
    ("M4 ipucu ortalı", PRO, SAR, SAR.replace(".multilineTextAlignment(.leading)", ".multilineTextAlignment(.center)"), "Y1"),
    ("M5 TR sözü", TR, "İpucu: Pro sekmesine tekrar dokun — BTC · ETH · SOL döner", "İpucu: Pro'ya tekrar dokun — BTC · ETH · SOL", "Y1"),
    ("M6 EN sözü", EN, "Tip: tap Pro tab again to cycle BTC · ETH · SOL", "Tip: tap Pro again to cycle coins", "Y1"),
    ("M8 çerçeve yok", KART, CERCEVE, "", "Y2a"),
    ("M10 canlı metin ölçülür", KART, "Text(Self.olcuDizgesi(tutarMetni))", "Text(tutarMetni)", "Y2b"),
    ("M11 eş genişlik yok", KART, KOPYA_FONT, "                                .font(Self.tutarYazisi)\n", "Y2b"),
    ("M14 kopya yazısı başka", KART, KOPYA_FONT, "                                .font(.inter(normalize(13), weight: .medium))\n                                .monospacedDigit()\n", "Y2b"),
    ("M15 çizim yazısı ayrı", KART, "Text(tutarMetni)\n                        .font(Self.tutarYazisi)", "Text(tutarMetni)\n                        .font(.inter(normalize(13), weight: .regular))", "Y2b"),
    ("M16 dizge rakamı bırakır", KART, DIZGE, "static func olcuDizgesi(_ s: String) -> String { s }", "Y2c"),
    ("M17 dizge ayracı siler", KART, DIZGE, 'static func olcuDizgesi(_ s: String) -> String { String(s.map { $0.isNumber ? "0" : "0" }) }', "Y2c"),
]
KURAL = "return pencere - grafikTepesi - bosluk - sekme < asgariGrafik"
KORUMA = "guard pencere > 0, grafikTepesi > 0, sekme > 0, bas > 0, asgariGrafik > 0 else { return false }"
BAG = "guard basUzanir, keyboard.height == 0, kademe >= Self.sonKademe else { return false }"
MUT += [
    ("P-M1 sınırda da toplanır (<=)", PIYASA, KURAL, KURAL.replace("< asgariGrafik", "<= asgariGrafik"), "P1"),
    ("P-M2 kural ters", PIYASA, KURAL, KURAL.replace("< asgariGrafik", "> asgariGrafik"), "P1"),
    ("P-M3 sekme sayılmaz", PIYASA, KURAL, KURAL.replace(" - sekme", ""), "P1"),
    ("P-M4 ölçüsüz toplanır", PIYASA, KORUMA, "guard asgariGrafik > 0 else { return false }", "P1"),
    ("P-M5 baş ölçüsüz toplanır", PIYASA, KORUMA, KORUMA.replace(", bas > 0", ""), "P1"),
    ("P-M6 Classic / iOS 17'de de", PIYASA, BAG, BAG.replace("basUzanir, ", ""), "P2"),
    ("P-M7 klavye açıkken de", PIYASA, BAG, BAG.replace("keyboard.height == 0, ", ""), "P2"),
    ("P-M8 kuruluş bitmeden", PIYASA, BAG, BAG.replace(", kademe >= Self.sonKademe", ""), "P2"),
    ("P-M9 asgari başka sayı", PIYASA, "bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(180))", "bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(250))", "P2"),
    ("P-M10 uygulayıcı takılı değil", PIYASA, "        .modifier(PiyasaBasToplayici(toplanir: acilistaBasToplanir, boy: piyasaBasBoyu, ustPay: $piyasaToplanmaUstPayi, dolgu: $piyasaToplanmaDolgusu))\n", "", "P3"),
    ("P-M11 dokunuştan sonra da kaydırır", PIYASA, "guard h.hazir, !dokunuldu else { return }", "guard h.hazir else { return }", "P3"),
    ("P-M12 içerik boyuna bakmaz", PIYASA, "kayabilir = boy > 0 && yeni.icerik - yeni.pencere >= boy + ustPay - 1", "kayabilir = boy > 0", "P3"),
    ("P-M12b pencereyi düşmez", PIYASA, "kayabilir = boy > 0 && yeni.icerik - yeni.pencere >= boy + ustPay - 1", "kayabilir = boy > 0 && yeni.icerik >= boy + ustPay - 1", "P3"),
    ("P-M13 animasyonlu", PIYASA, "                    konum.scrollTo(y: h.boy + h.ustPay)\n", "                    withAnimation { konum.scrollTo(y: h.boy + h.ustPay) }\n", "P3"),
    ("P-M14 yarım kaydırır", PIYASA, "konum.scrollTo(y: h.boy + h.ustPay)", "konum.scrollTo(y: (h.boy + h.ustPay) / 2)", "P3"),
    ("P-M15 kurala bakmaz", PIYASA, "Hedef(hazir: toplanir && kayabilir, boy: boy, ustPay: ustPay, dolgu: dolgu)", "Hedef(hazir: kayabilir, boy: boy, ustPay: ustPay, dolgu: dolgu)", "P3"),
    ("P-M16 dokunuş kaydedilmez", PIYASA, "if yeni == .interacting { dokunuldu = true }", "if yeni == .interacting { }", "P3"),
]
# Blok içi (satır sırası) mutasyonları: metin tek değil, bağlamıyla verilir.
BLOK = [
    ("M7 çerçeve katmandan sonra", "Y2a", lambda t: t.replace(CERCEVE + KATMAN, KATMAN + CERCEVE, 1) if (CERCEVE + KATMAN) in t else None),
    ("M9 çerçeve animasyondan önce", "Y2a", lambda t: _tasi(t)),
    ("M12 kopya kısıtlı", "Y2b", lambda t: _blokta(t, "                                .fixedSize()\n", "")),
    ("M13 kopya görünür", "Y2b", lambda t: _blokta(t, "                                .hidden()\n", "")),
]


def _tutar_blogu(t: str):
    a = t.find("Text(tutarMetni)")
    b = t.find("Text(yuzdeMetni)", a)
    return (a, b) if 0 <= a < b else None


def _blokta(t: str, eski: str, yeni: str):
    """Yalnız tutar bloğunda (fiyatın ölçü kopyası aynı satırları taşır) tek değişiklik."""
    ab = _tutar_blogu(t)
    if not ab:
        return None
    a, b = ab
    blok = t[a:b]
    if blok.count(eski) != 1:
        return None
    return t[:a] + blok.replace(eski, yeni, 1) + t[b:]


def _tasi(t: str):
    """Çerçeveyi tutar bloğunda animasyon satırının önüne taşır."""
    ab = _tutar_blogu(t)
    if not ab:
        return None
    a, b = ab
    blok = t[a:b]
    if blok.count(CERCEVE) != 1 or blok.count(ANIM) != 1:
        return None
    blok = blok.replace(CERCEVE, "", 1).replace(ANIM, CERCEVE + ANIM, 1)
    return t[:a] + blok + t[b:]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=900)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []

    def olc(ad, iz):
        rc, cikti = kos()
        geri()
        yakaladi = rc != 0 and f"  {iz} ·" in cikti
        print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
        sonuc.append(yakaladi)

    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
                sonuc.append(False)
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            olc(ad, iz)
        for ad, iz, fn in BLOK:
            t = KART.read_text(encoding="utf-8")
            y = fn(t)
            if not y or y == t:
                print(f"✕ {ad}: çıpa bulunamadı — sınav bayat")
                sonuc.append(False)
                continue
            KART.write_text(y, encoding="utf-8")
            olc(ad, iz)
    finally:
        geri()
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} X420 AX1 MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
