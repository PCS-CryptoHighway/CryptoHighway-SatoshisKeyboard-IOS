#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TAM KAYDIRMA — özel API korumasız okunamaz (indeks:20.32).

`FullSwipeBack` tam-ekran geri kaydırmayı UIKit'in KENDİ etkileşimli pop
makinesine bağlar: `_targets` KVC anahtarı + `handleNavigationTransition:`
selector'ı. İkisi de PRIVATE API'dir.

🔴 Kusur bir YARIŞ DEĞİLDİ (defterin tahmini oydu) — korumasız VARSAYIMDI:

  K1  `value(forKey: "_targets")` — anahtar yoksa KVC `nil` DÖNMEZ,
      `NSUnknownKeyException` FIRLATIR. Objective-C istisnası Swift'te
      yakalanamaz; uygulama düşer. `guard let … else { return }` bu
      istisnayı GÖRMEZ bile — çünkü istisna `let`e ulaşmadan atılır.
  K2  `value(forKey: "target")` — aynı kapı, ikinci anahtar.
  K3  `NSSelectorFromString(...)` selector'ı HER ZAMAN üretir; uygulandığını
      göstermez. Hedef yanıt vermiyorsa çöküş kurulumda değil, jest
      ÇEKİLDİĞİ AN gelir — yani oyuncunun elinde.
  K4  Jest delegesini ZAYIF tutar; jest `nav.view` ömrünü, delege SwiftUI
      ömrünü paylaşır. Delege önce ölürse `gestureRecognizerShouldBegin`
      artık sorulmaz ve HER yöne sürükleme pop sürer.

Beş yasa:
  Y1  Dosyada ÇIPLAK `value(forKey:` YOK — tüm özel KVC `ozelKvc`den geçer.
  Y2  `ozelKvc` okumadan ÖNCE sondaj yapar (`responds(to:` +
      `class_getInstanceVariable`) ve sondaj düşerse `nil` döner.
  Y3  Selector, jest KURULMADAN ÖNCE `responds(to: action)` ile sınanır.
  Y4  Delege jest ömrü boyunca TUTULUR (`objc_setAssociatedObject`).
  Y5  VAKUM: dosya/gövde okunamazsa KIRMIZI — "ölçemedim" ile "temiz" aynı
      şekle sahip olamaz ([[feedback_vakum_basari]]).

⚠ Yorumlar SOYULUR: bu dosyanın kendi açıklamaları kusurun metnini
alıntılıyor ([[feedback_yorum_kodu_taklit_eder]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SWIFT = KOK / "CryptoHighway/Components/Common/FullSwipeBack.swift"
SELECTOR = "handleNavigationTransition:"


def _yorum_soy(kaynak: str) -> str:
    """Swift yorumlarını siler, dizeleri KORUR."""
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


def _govde(kod: str, imza: str):
    """`func <imza>(` … eşleşen `}` — girintiden bağımsız."""
    m = re.search(r"func\s+" + re.escape(imza) + r"\s*\(", kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main() -> int:
    if not SWIFT.exists():
        print("🔴 VAKUM: dosya yok — %s" % SWIFT.relative_to(KOK))
        return 2
    kod = _yorum_soy(SWIFT.read_text(encoding="utf-8"))

    kurulum = _govde(kod, "installIfNeeded")
    if kurulum is None:
        print("🔴 VAKUM: `installIfNeeded` gövdesi ayrıştırılamadı — kapı "
              "ölçemez.")
        return 2
    sondaj = _govde(kod, "ozelKvc")
    ihlal = []

    # ═══ Y1 · ÇIPLAK KVC YOK ═════════════════════════════════════════════
    # Sondaj fonksiyonunun KENDİ okuması meşrudur; dışarıdaki her okuma
    # korumasızdır. Bu yüzden sayım sondaj gövdesi ÇIKARILARAK yapılır.
    disari = kod.replace(sondaj, "", 1) if sondaj else kod
    ciplak = re.findall(r"\.value\s*\(\s*forKey\s*:", disari)
    if ciplak:
        ihlal.append(
            "%d ÇIPLAK `value(forKey:)` var — özel bir anahtar yoksa KVC nil "
            "DÖNMEZ, NSUnknownKeyException FIRLATIR ve Swift onu yakalayamaz. "
            "`guard let` bu istisnayı görmez." % len(ciplak))

    # ═══ Y2 · SONDAJ OKUMADAN ÖNCE ═══════════════════════════════════════
    if sondaj is None:
        ihlal.append(
            "`ozelKvc` sondaj yardımcısı YOK — özel KVC anahtarları "
            "varlıkları kanıtlanmadan okunuyor.")
    else:
        for ad, desen in (("responds(to:", r"responds\s*\(\s*to\s*:"),
                          ("class_getInstanceVariable",
                           r"class_getInstanceVariable\s*\(")):
            if not re.search(desen, sondaj):
                ihlal.append(
                    "`ozelKvc` `%s` sondajını yapmıyor — KVC hem erişimci "
                    "metoda hem ivar'a bakar; tek sondaj yarım kanıttır." % ad)
        m_oku = re.search(r"\.value\s*\(\s*forKey\s*:", sondaj)
        m_kapi = re.search(r"guard\s+[^\n]*\belse\s*\{\s*return\s+nil",
                           sondaj)
        if m_oku is None:
            ihlal.append("`ozelKvc` hiç okuma yapmıyor — sondaj sonuçsuz.")
        elif m_kapi is None or m_kapi.start() > m_oku.start():
            ihlal.append(
                "`ozelKvc` sondajı OKUMADAN SONRA kapıya bağlıyor (ya da hiç "
                "bağlamıyor) — sondaj okumadan ÖNCE durdurmuyorsa süstür.")

    # ═══ Y3 · SELECTOR SINANIR (jest kurulmadan ÖNCE) ════════════════════
    m_jest = re.search(r"FullSwipePanGesture\s*\(\s*target\s*:", kurulum)
    m_sina = re.search(r"guard\s+[\w.]+\.responds\s*\(\s*to\s*:\s*action\b"
                       r"[^\n]*\belse\s*\{\s*return", kurulum)
    if m_jest is None:
        ihlal.append(
            "`installIfNeeded` içinde jest kurulumu bulunamadı — kapı yanlış "
            "gövdeyi ölçüyor olabilir.")
    elif m_sina is None:
        ihlal.append(
            "Özel selector `%s` SINANMADAN jeste bağlanıyor — "
            "`NSSelectorFromString` selector'ı her zaman üretir, uygulandığını "
            "göstermez. Çöküş kurulumda değil, oyuncu jesti ÇEKTİĞİNDE gelir."
            % SELECTOR)
    elif m_sina.start() > m_jest.start():
        ihlal.append(
            "Selector sınaması jest KURULDUKTAN SONRA geliyor — jest zaten "
            "bağlanmışken sınamanın koruduğu bir şey yoktur.")

    # ═══ Y4 · DELEGE JEST ÖMRÜ BOYUNCA TUTULUR ═══════════════════════════
    if not re.search(r"objc_setAssociatedObject\s*\(\s*pan\b", kurulum):
        ihlal.append(
            "Jest delegesini TUTMUYOR — `delegate` ZAYIFTIR; jest `nav.view` "
            "ömrünü, koordinatör SwiftUI ömrünü paylaşır. Delege önce ölürse "
            "`gestureRecognizerShouldBegin` sorulmaz ve HER yöne sürükleme "
            "pop sürer.")
    elif not re.search(r"pan\s*\.\s*delegate\s*=", kurulum):
        ihlal.append("Jeste delege ATANMIYOR — tutamak boşluğu tutuyor.")

    if ihlal:
        print("🔴 TAM KAYDIRMA KORUMASIZ — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ TAM KAYDIRMA KORUMALI — özel KVC sondajlı (`responds` + ivar) · "
          "selector jest kurulmadan ÖNCE sınanıyor · delege jest ömrü boyunca "
          "tutuluyor · çıplak `value(forKey:)` yok")
    return 0


sys.exit(main())
