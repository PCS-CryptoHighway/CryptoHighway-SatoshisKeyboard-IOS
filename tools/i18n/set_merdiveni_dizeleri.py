#!/usr/bin/env python3
"""
KİMLİK MERDİVENİ DİZELERİNİ TABLOYA İNDİR — idempotent (2026-09-10 · 21.6)

═══ NİYE BİR BETİK, NİYE ELLE DEĞİL ══════════════════════════════════════════
Ölçüldü (2026-09-10, 00:19 ve 00:20): `Localizable.strings` bu turda başka bir
hat tarafından TAM DOSYA olarak yeniden yazılıyor. Benim 11 anahtarım İKİ KEZ,
komşu hattın `dojo.worn.*` anahtarları da bir kez, eklendikten saniyeler sonra
silindi. Yani ekleme kaybolduğunda kimse kırmızıya dönmüyordu; yalnız oyuncu
ekranında ham anahtar adı görünecekti (`AppLocale.t` bulamadığı anahtarı
AYNEN döndürür).

Yarış KAZANILMAZ — TEKRARLANABİLİR kılınır. Bu betik:
  · kanonik bloğu `ContentPacks/set-merdiveni-strings.<dil>.strings`ten okur
    (o dosya BENİM, yarışa girmiyor),
  · hedef tabloda anahtarlar GEÇERLİ KAYIT olarak varsa hiçbir şey yapmaz,
  · yoksa bloğu SONA EKLER (üzerine yazmaz — komşu hattın işini silmez).

⚠ ALT DİZE ARAMASI KULLANILMAZ. Anahtar, bozuk bir satırın içinde de
  geçebilir ve alt-dize araması onu "var" sanar
  ([[feedback_dolu_alan_dogru_deger_degil]]). Kayıt AYRIŞTIRILARAK okunur.

Kullanım: python3 tools/i18n/set_merdiveni_dizeleri.py
Çıkış   : 0 (indi ya da zaten vardı) · 2 (kaynak/hedef yok)
"""

from __future__ import annotations

import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CAPA = "identity.ladder.header"

HATLAR = (
    ("EN", KOK / "ContentPacks/set-merdiveni-strings.en.strings",
     KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"),
    ("TR", KOK / "ContentPacks/set-merdiveni-strings.tr.strings",
     KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"),
)


def main() -> int:
    for ad, kaynak_p, hedef_p in HATLAR:
        if not kaynak_p.exists():
            print(f"🔴 VAKUM: kanonik blok yok — {kaynak_p}")
            return 2
        if not hedef_p.exists():
            print(f"🔴 VAKUM: {ad} tablosu yok — {hedef_p}")
            return 2

    for ad, kaynak_p, hedef_p in HATLAR:
        blok = kaynak_p.read_text(encoding="utf-8")
        beklenen = strings_kayitlari(blok)
        mevcut = strings_kayitlari(hedef_p.read_text(encoding="utf-8"))

        eksik = [k for k in beklenen if k not in mevcut]
        if not eksik:
            print(f"✅ {ad}: {len(beklenen)} anahtar zaten tabloda — dokunulmadı.")
            continue

        with hedef_p.open("a", encoding="utf-8") as f:
            f.write("\n" + blok)

        sonra = strings_kayitlari(hedef_p.read_text(encoding="utf-8"))
        kalan = [k for k in beklenen if k not in sonra]
        if kalan:
            print(f"🔴 {ad}: ekleme sonrası HÂLÂ eksik → {kalan}")
            print("   Tablo eş zamanlı yazılıyor olabilir; hatlar oturunca tekrar koş.")
            return 1
        print(f"✅ {ad}: {len(eksik)} anahtar eklendi ({CAPA} çapası doğrulandı).")

    return 0


sys.exit(main())
