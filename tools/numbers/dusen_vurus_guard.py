#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""DÜŞEN VURUŞ SÖYLENİR — sessiz kayıp yasağı (indeks:20.40).

🔴 KUSUR: bağlantı kopukken atılan vuruşlar kuyrukta birikir; 25 s'yi aşanlar
sunucunun bayatlık kapısını geçemeyeceği için ELENİR. Düşüşün KENDİSİ meşru
olabilir — ama Release'de tek iz `qd` sayacıydı ve o sayaç yalnız
`FunnelTelemetry.lfaSessionEnd`e gidiyordu. Yani TELEMETRİ biliyordu, OYUNCU
bilmiyordu. Kaybın kendisi değil, kaybın GİZLİ olması kusurdur — F20'nin
(sessiz kayıp avı) tanımı budur.

Beş yasa:
  Y1  Eleme noktası bir YAYIN üretir (`lfaOutboxDrops`) — sayaç tek başına
      yetmez; sayaç telemetriye gider, yayın oyuncuya.
  Y2  Yayın YALNIZ kayıp varken çıkar (`dropped > 0`) — sıfır düşüşte
      konuşmak gürültüdür ve gürültü uyarıyı öldürür.
  Y3  Bir YÜZEY onu dinler ve kanonik `.realizePop` ile çizer.
  Y4  TON: `.loss` + `.silent`. Kayıp anına ses eklemek onu OLAY yapar;
      kutlama tonu (`gain`) ise yalan söyler.
  Y5  CÜMLE İKİ DİLDE ve SAYIYI taşır (`%d`) — "bir şeyler kayboldu" değil
      "N vuruş sayılmadı". Ve suçlama/aciliyet dili YASAK.

⚠ VAKUM: dosyalar ya da tablo okunamazsa KIRMIZI.
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
RT = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
VIEW = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
ANAHTAR = "lfa.outbox.dropped"
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
BASKI = re.compile(
    r"\b(hurry|try again now|last chance|acele|hemen tekrar|son şans|"
    r"senin hatan|your fault)\b", re.I)


def _yorum_soy(kaynak: str) -> str:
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


def _tablo(p: Path) -> dict:
    out = {}
    if not p.exists():
        return out
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    for k, v in cogul_metinleri(p).items():
        out.setdefault(k, v)
    return out


def main() -> int:
    for p in (RT, VIEW):
        if not p.exists():
            print(f"🔴 VAKUM: dosya yok — {p.relative_to(KOK)}")
            return 2
    rt = _yorum_soy(RT.read_text(encoding="utf-8"))
    view = _yorum_soy(VIEW.read_text(encoding="utf-8"))
    tablolar = {a: _tablo(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · YAYIN VAR ══════════════════════════════════════════════════
    if "lfaOutboxDrops" not in rt:
        ihlal.append(
            "`lfaOutboxDrops` yayını YOK — düşen vuruş yalnız sayaçta kalır ve "
            "sayaç TELEMETRİYE gider. Oyuncu kaybını öğrenemez.")
    if not re.search(r"lfaOutboxDrops\s*\.\s*send\(", rt):
        ihlal.append("`lfaOutboxDrops` hiç `send(` edilmiyor — yayın ölü.")

    # ═══ Y2 · YALNIZ KAYIP VARKEN ════════════════════════════════════════
    m = re.search(r"if\s+dropped\s*>\s*0\s*\{", rt)
    if not m:
        ihlal.append(
            "Yayın `dropped > 0` kapısı TAŞIMIYOR — sıfır düşüşte de konuşmak "
            "gürültüdür ve gürültü uyarıyı öldürür.")
    else:
        gonder = rt.find("lfaOutboxDrops")
        gonder = rt.find("lfaOutboxDrops.send", m.start())
        if gonder == -1:
            ihlal.append(
                "`dropped > 0` kapısı var ama `send` onun İÇİNDE değil.")

    # ═══ Y3 · YÜZEY DİNLİYOR ═════════════════════════════════════════════
    if "lfaOutboxDrops" not in view:
        ihlal.append(
            "Hiçbir yüzey `lfaOutboxDrops`u dinlemiyor — yayın var, dinleyen "
            "yok. Var olmak anlamlı olmak değildir.")
    if ANAHTAR not in view:
        ihlal.append(f"Yüzey `{ANAHTAR}` dizesini çizmiyor.")

    # ═══ Y4 · TON ════════════════════════════════════════════════════════
    m2 = re.search(r"lfaOutboxDrops\)\s*\{(.{0,900}?)\n\s{8}\}", view, re.S)
    blok = m2.group(1) if m2 else view
    if "tone: .loss" not in blok:
        ihlal.append(
            "Düşen vuruş bildirimi `.loss` tonunda DEĞİL — kayıp anını "
            "kutlama diliyle söylemek yalandır.")
    if "sound: .silent" not in blok:
        ihlal.append(
            "Düşen vuruş bildirimi SES taşıyor — kayıp anına ses eklemek onu "
            "bir OLAY yapar; beyan sessiz kalır.")

    # ═══ Y5 · CÜMLE ══════════════════════════════════════════════════════
    for dil, t in tablolar.items():
        deger = t.get(ANAHTAR)
        if not deger:
            ihlal.append(f"`{ANAHTAR}` {dil.upper()} tablosunda YOK.")
            continue
        if "%d" not in deger:
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} cümlesi SAYI taşımıyor: '{deger}'. "
                "'Bir şeyler kayboldu' bir beyan değil bir belirsizliktir.")
        if BASKI.search(deger):
            ihlal.append(
                f"`{ANAHTAR}` {dil.upper()} cümlesinde suçlama/aciliyet dili "
                f"var: '{deger}'.")

    if ihlal:
        print("🔴 DÜŞEN VURUŞ SESSİZ — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ DÜŞEN VURUŞ SÖYLENİYOR — yayın `dropped > 0` kapılı · yüzey "
          "dinliyor · ton `.loss` + `.silent` · cümle 2 dilde SAYI taşıyor")
    return 0


sys.exit(main())
