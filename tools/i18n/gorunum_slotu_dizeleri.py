#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU DİZELERİNİ TABLOYA İNDİR — idempotent UYGULAYICI (2026-09-10 · 21.6)

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Ölçüldü (2026-09-10, 00:19-00:20 — komşu hattın kaydı, `set-merdiveni`
paketi §6a): `Localizable.strings` aynı turda başka bir hat tarafından TAM
DOSYA olarak yeniden yazılıyor ve eşzamanlı eklemeler siliniyor; `dojo.worn.*`
bloğu da bir kez böyle kayboldu. Kayıp SESSİZDİ: `AppLocale.t` bulamadığı
anahtarı aynen döndürür — oyuncu ekranda ham anahtar adı görür, hiçbir kapı
kırmızıya dönmez.

Yarış KAZANILMAZ, TEKRARLANABİLİR kılınır:
  · kanonik blok `ContentPacks/gorunum-slotu/GorunumSlotu.<dil>.strings`
    (yarışa girmiyor — bu hattın kendi dosyası),
  · hedef tabloda anahtarlar GEÇERLİ KAYIT olarak varsa hiçbir şey yapılmaz,
  · eksikse blok SONA EKLENİR (üzerine yazılmaz — komşu hattın işi silinmez).

⚠ BU BİR NÖBET DEĞİLDİR, UYGULAYICIDIR — keşif desenini BİLEREK taşımaz
  (`nobetler.sh` kuralı: kaynağı değiştiren betik nöbet değildir). Ayrışmayı
  ÖLÇEN yer `tools/numbers/gorunum_slotu_guard.py` Y8 AYNA'dır: kanonik ≠
  tablo ise nöbet kırmızı yanar ve bu komutu basar. Onarım GÖRÜNÜR olsun diye
  ikisi ayrı tutuldu — sessizce onaran bir kapı kaybı da sessizleştirir.

⚠ ALT DİZE ARAMASI KULLANILMAZ. Anahtar bozuk bir satırın içinde de geçebilir
  ve alt-dize araması onu "var" sanar ([[feedback_dolu_alan_dogru_deger_degil]]).
  Kayıt AYRIŞTIRILARAK okunur (`tools/ortak/kaynak.strings_kayitlari`).

⚠ DEĞER FARKI EKLEME DEĞİLDİR: anahtar tabloda var ama değeri kanonikten
  farklıysa bu betik DOKUNMAZ ve çıkış 3 verir — kimin haklı olduğuna bir
  uygulayıcı karar veremez; nöbet raporlar, insan bakar.

Kullanım: python3 tools/i18n/gorunum_slotu_dizeleri.py
Çıkış   : 0 (indi ya da zaten vardı) · 1 (ekleme sonrası hâlâ eksik) ·
          2 (kaynak/hedef yok) · 3 (değer farkı — dokunulmadı)
"""

from __future__ import annotations

import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CAPA = "dojo.worn.channel"

HATLAR = (
    ("EN", KOK / "ContentPacks/gorunum-slotu/GorunumSlotu.en.strings",
     KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"),
    ("TR", KOK / "ContentPacks/gorunum-slotu/GorunumSlotu.tr.strings",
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
        if CAPA not in beklenen:
            print(f"🔴 VAKUM: kanonik {ad} bloğunda çapa anahtar yok ({CAPA}) — blok okunamadı")
            return 2
        mevcut = strings_kayitlari(hedef_p.read_text(encoding="utf-8"))

        farkli = [k for k in beklenen if k in mevcut and mevcut[k] != beklenen[k]]
        if farkli:
            print(f"🔴 {ad}: {len(farkli)} anahtarın DEĞERİ kanonikten farklı — DOKUNULMADI: {farkli}")
            print("   Kim haklı? Nöbet raporlar (gorunum_slotu_guard.py Y8), insan karar verir.")
            return 3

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


if __name__ == "__main__":
    raise SystemExit(main())
