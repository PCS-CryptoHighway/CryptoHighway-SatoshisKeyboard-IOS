#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GÜN DEFTERİ — SUNUCU BİLDİRİMİ OKUYUCU (yardımcı modül, nöbet DEĞİL).

Bu dosya keşif desenini TAŞIMAZ; `tools/nobetler.sh` onu bilerek "yardımcı"
olarak sayar ve koşmaz.

🔴 BU DOSYA O DESENİ BİR KEZ *ADIYLA ANARAK* TAŞIDI (2026-09-11, beşinci
   ısırış). Docstring'de deseni alıntılamak yetti: keşif `#` yorumlarını
   ayıklıyor ama docstring'i ayıklamıyor, dolayısıyla bu YARDIMCI modül
   "nöbet" sanılıp koşturuldu ve **boş çıktıyla yeşil yandı** — koşan 281
   nöbetin biri hiçbir şey ölçmüyordu. Aracın başarısızlığı başarısıyla aynı
   şekle sahipti ([[feedback_vakum_basari]] · [[feedback_yorum_kodu_taklit_eder]]).
   Çözüm bir yorum değil bir KURAL: desen bu dosyada hiçbir biçimde yazılmaz.

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Gün defterinin TEK GERÇEK KAYNAĞI sunucu deposundaki
`src/content/gun-defteri/gun-defteri.icerik.ts` bildirimidir. iOS aynası
(`ContentPacks/gun-defteri/gun-defteri-icerik.json`) onun kopyasıdır ve
kopya olduğu ÖLÇÜLEBİLİR olmak zorundadır: iki dosya ayrışırsa hangisinin
yalan söylediği görünmez olur — bu depo aynı kusuru `xpPerTier` DÖRT yerde
yaşadığında ödedi.

Bu modül TS bildirimini AYRIŞTIRIR (yorumları söker, dize birleştirmelerini
`+` üzerinden birleştirir, `as const` / `as readonly string[]` eklerini atar)
ve saf Python nesnesi döndürür. Nöbet (`gun_defteri_icerik_guard.py`) bu
çıktıyı iOS JSON'uyla KARŞILAŞTIRIR.

⚠ Ayrıştırıcı SESSİZCE BOŞ DÖNMEZ. Bir export bulunamazsa `AynaYok`
fırlatır — "0 kalem" burada iyi haber değil, körlüktür
([[feedback_vakum_basari]]).
"""
from __future__ import annotations

import re
from pathlib import Path
from typing import Any
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

SUNUCU_ADAYLARI = ortak_adaylar("ev")

BILDIRIM_YOLU = "src/content/gun-defteri/gun-defteri.icerik.ts"


class AynaYok(Exception):
    """Sunucu bildirimi ya da içindeki bir export bulunamadı."""


def sunucu_koku() -> Path:
    for aday in SUNUCU_ADAYLARI:
        if (aday / BILDIRIM_YOLU).is_file():
            return aday
    raise AynaYok(
        "sunucu bildirimi bulunamadı: " + " · ".join(str(a / BILDIRIM_YOLU) for a in SUNUCU_ADAYLARI)
    )


# ═══════════════════════════════════════════════════════════════════════════
# Yorum sökücü — dize İÇİNDEKİ `//` bir yorum değildir.
# ═══════════════════════════════════════════════════════════════════════════
def yorumlari_sok(kaynak: str) -> str:
    cikti: list[str] = []
    i = 0
    n = len(kaynak)
    while i < n:
        c = kaynak[i]
        if c in ("'", '"', "`"):
            tirnak = c
            cikti.append(c)
            i += 1
            while i < n:
                if kaynak[i] == "\\":
                    cikti.append(kaynak[i : i + 2])
                    i += 2
                    continue
                cikti.append(kaynak[i])
                if kaynak[i] == tirnak:
                    i += 1
                    break
                i += 1
            continue
        if c == "/" and i + 1 < n and kaynak[i + 1] == "/":
            while i < n and kaynak[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and kaynak[i + 1] == "*":
            i += 2
            while i + 1 < n and not (kaynak[i] == "*" and kaynak[i + 1] == "/"):
                i += 1
            i += 2
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


# ═══════════════════════════════════════════════════════════════════════════
# Küçük TS-değeri ayrıştırıcısı (nesne/dizi/dize/sayı/bool/null)
# ═══════════════════════════════════════════════════════════════════════════
_AS_EKI = re.compile(r"\s*as\s+[A-Za-z0-9_$.|\s\[\]<>]+")
_ANAHTAR = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*")
_SAYI = re.compile(r"-?\d+(?:\.\d+)?")


class _Ayristirici:
    def __init__(self, metin: str, konum: int = 0) -> None:
        self.m = metin
        self.i = konum

    def bosluk(self) -> None:
        while self.i < len(self.m) and self.m[self.i] in " \t\r\n":
            self.i += 1

    def as_ekini_atla(self) -> None:
        self.bosluk()
        e = _AS_EKI.match(self.m, self.i)
        if e and re.match(r"\s*as\s", self.m[self.i :]):
            self.i = e.end()

    def dize(self) -> str:
        tirnak = self.m[self.i]
        self.i += 1
        parca: list[str] = []
        while self.i < len(self.m):
            c = self.m[self.i]
            if c == "\\":
                gelen = self.m[self.i + 1]
                parca.append({"n": "\n", "t": "\t", "'": "'", '"': '"', "\\": "\\", "`": "`"}.get(gelen, gelen))
                self.i += 2
                continue
            if c == tirnak:
                self.i += 1
                break
            parca.append(c)
            self.i += 1
        # Dize BİRLEŞTİRME: 'a' + 'b' (satır sonlarına yayılmış olabilir)
        kayit = self.i
        self.bosluk()
        if self.i < len(self.m) and self.m[self.i] == "+":
            self.i += 1
            self.bosluk()
            if self.i < len(self.m) and self.m[self.i] in ("'", '"', "`"):
                return "".join(parca) + self.dize()
        self.i = kayit
        return "".join(parca)

    def deger(self) -> Any:
        self.bosluk()
        c = self.m[self.i]
        if c in ("'", '"', "`"):
            d = self.dize()
            self.as_ekini_atla()
            return d
        if c == "[":
            self.i += 1
            liste: list[Any] = []
            while True:
                self.bosluk()
                if self.m[self.i] == "]":
                    self.i += 1
                    break
                liste.append(self.deger())
                self.bosluk()
                if self.m[self.i] == ",":
                    self.i += 1
            self.as_ekini_atla()
            return liste
        if c == "{":
            self.i += 1
            nesne: dict[str, Any] = {}
            while True:
                self.bosluk()
                if self.m[self.i] == "}":
                    self.i += 1
                    break
                if self.m[self.i] in ("'", '"'):
                    anahtar = self.dize()
                else:
                    e = _ANAHTAR.match(self.m, self.i)
                    if not e:
                        raise AynaYok(f"anahtar okunamadı: …{self.m[self.i : self.i + 40]!r}")
                    anahtar = e.group(0)
                    self.i = e.end()
                self.bosluk()
                if self.m[self.i] != ":":
                    raise AynaYok(f"':' beklendi: …{self.m[self.i : self.i + 40]!r}")
                self.i += 1
                nesne[anahtar] = self.deger()
                self.bosluk()
                if self.m[self.i] == ",":
                    self.i += 1
            self.as_ekini_atla()
            return nesne
        if self.m.startswith("true", self.i):
            self.i += 4
            self.as_ekini_atla()
            return True
        if self.m.startswith("false", self.i):
            self.i += 5
            self.as_ekini_atla()
            return False
        if self.m.startswith("null", self.i):
            self.i += 4
            self.as_ekini_atla()
            return None
        e = _SAYI.match(self.m, self.i)
        if e:
            self.i = e.end()
            ham = e.group(0)
            self.as_ekini_atla()
            return float(ham) if "." in ham else int(ham)
        raise AynaYok(f"değer okunamadı: …{self.m[self.i : self.i + 60]!r}")


def export_oku(temiz_kaynak: str, ad: str) -> Any:
    """`export const <ad> ... = <değer>;` — değeri döndürür."""
    kalip = re.compile(r"export\s+const\s+" + re.escape(ad) + r"\b[^=]*=")
    e = kalip.search(temiz_kaynak)
    if not e:
        raise AynaYok(f"export bulunamadı: {ad}")
    return _Ayristirici(temiz_kaynak, e.end()).deger()


# Sunucu bildiriminden AYNAYA geçen exportlar. Bu liste KAPALI: yeni bir
# export eklendiğinde ayna eksik kalır ve nöbet bunu sayıyla söyler.
AYNA_EXPORTLARI = {
    "ritimler": "RITIM_TANIMLARI",
    "kanal_kanitlari": "KANAL_KANITLARI",
    "satirlar": "DEFTER_SATIRLARI",
    "kalici_kanitlari": "KALICI_KANITLARI",
    "sessiz_kayip": "SESSIZ_KAYIP",
    "tavan_neyi_sayar": "TAVAN_NEYI_SAYAR",
    "erteleme": "ERTELEME",
    "satis": "SATIS",
    "kacirilan_gun": "KACIRILAN_GUN",
    "hareket": "HAREKET",
    "ux": "UX",
    "metinler": "METINLER",
    "almadigimiz": "ALMADIGIMIZ",
    "kanallar": "KANALLAR",
    "kazanim_tokenlari": "KAZANIM_TOKENLARI",
    "satin_alim_tokenlari": "SATIN_ALIM_TOKENLARI",
    "ritim_adlari": "RITIMLER",
}

YASAK_EXPORTLARI = {
    "aciliyet": "YASAK_ACILIYET",
    "sakinlestirme": "YASAK_SAKINLESTIRME",
    "erteleme": "YASAK_ERTELEME",
    "suclama": "YASAK_SUCLAMA",
}


def bildirimi_oku(kok: Path | None = None) -> dict[str, Any]:
    """Sunucu bildirimini okur ve ayna sözlüğü döndürür."""
    k = kok or sunucu_koku()
    ham = (k / BILDIRIM_YOLU).read_text(encoding="utf-8")
    temiz = yorumlari_sok(ham)
    ayna: dict[str, Any] = {ad: export_oku(temiz, ex) for ad, ex in AYNA_EXPORTLARI.items()}
    ayna["yasak_sozlukler"] = {ad: export_oku(temiz, ex) for ad, ex in YASAK_EXPORTLARI.items()}
    # VAKUM: boş ayna bir ayna değildir.
    for ad in ("ritimler", "satirlar", "metinler", "hareket", "almadigimiz", "kanal_kanitlari"):
        if not ayna[ad]:
            raise AynaYok(f"ayna boş döndü: {ad} (0 kalem) — ayrıştırıcı kör")
    return ayna
