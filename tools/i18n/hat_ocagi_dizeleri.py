#!/usr/bin/env python3
"""
HAT DERİNLİĞİ DİZELERİNİ TABLOYA İNDİR — idempotent (2026-09-10 · indeks:21.6 · hat-ocagi)

═══ NİYE BİR BETİK, NİYE ELLE DEĞİL ══════════════════════════════════════════
Aynı turda iki komşu hat (`set_merdiveni_dizeleri.py` ve görünüm slotu) aynı
kaybı ÖLÇTÜ: `Localizable.strings` başka bir hat tarafından TAM DOSYA olarak
yeniden yazılıyor ve eşzamanlı eklemeler siliniyor. Kayıp SESSİZ: `AppLocale.t`
bulamadığı anahtarı aynen döndürür — oyuncu ekranda ham anahtar adı görür,
hiçbir kapı kırmızıya dönmez.

Yarış KAZANILMAZ — TEKRARLANABİLİR kılınır. Bu betik:
  · kanonik bloğu `ContentPacks/hat-ocagi-strings.<dil>.strings`ten okur
    (o dosya bu hattın, yarışa girmiyor),
  · hedef tabloda anahtarlar GEÇERLİ KAYIT olarak varsa hiçbir şey yapmaz,
  · yoksa bloğu SONA EKLER (üzerine yazmaz — komşu hattın işini silmez),
  · ÇOĞUL anahtarlarını (`identity.depth.nodes|days|held`) iki dilin
    `Localizable.stringsdict` dosyasına METİN olarak ekler — `plistlib.dump`
    KULLANILMAZ: o dosyanın başındaki doktrin yorumu (PK-dil-22) plist
    yazıcıda kaybolurdu. Ekleme `</dict>\n</plist>` kuyruğunun ÖNÜNE yapılır,
    varlık kontrolü ise `plistlib.load` ile AYRIŞTIRILARAK yapılır.

⚠ ALT DİZE ARAMASI KULLANILMAZ ([[feedback_dolu_alan_dogru_deger_degil]]):
  anahtar bozuk bir satırın içinde de geçebilir ve alt-dize araması onu "var"
  sanar. Kayıt AYRIŞTIRILARAK okunur (`tools/ortak/kaynak.py:strings_kayitlari`).

Kullanım: python3 tools/i18n/hat_ocagi_dizeleri.py          # salt-okur doğrulama (süit böyle koşar)
          python3 tools/i18n/hat_ocagi_dizeleri.py --yaz    # eksik bloğu indirir
Çıkış   : 0 (zaten vardı ya da --yaz ile indi) · 1 (eksik — salt-okur; ya da ekleme sonrası hâlâ eksik)
          · 2 (kaynak/hedef yok)
"""

from __future__ import annotations

import pathlib
import plistlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
CAPA = "identity.depth.title"
# Süitte salt-okur (2026-11-01, KUYRUK): `nobetler.sh` bu betiği `sys.exit(main())` kuyruğu yüzünden nöbet
# sayıp koşar; bayraksız yazım bir anahtar bilerek taşındığında bütün bloğu ikinci kez ekledi. Yazım yalnız `--yaz`.
YAZ = "--yaz" in sys.argv

HATLAR = (
    ("EN", KOK / "ContentPacks/hat-ocagi-strings.en.strings",
     KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
     KOK / "CryptoHighway/Localization/en.lproj/Localizable.stringsdict"),
    ("TR", KOK / "ContentPacks/hat-ocagi-strings.tr.strings",
     KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     KOK / "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict"),
)

# ── ÇOĞUL — CLDR kuralı VERİDE (PK-dil-22), elle dallanma YOK ────────────────
# TR tablosu bugünkü emsallerle aynı biçimde yalnız `other` taşır
# (`caravan.expiry`, `subs.tenure` böyle). EN `one` + `other`.
COGUL = {
    "EN": {
        "identity.depth.nodes": ("n", {"one": "%d NODE", "other": "%d NODES"}),
        "identity.depth.days": ("n", {"one": "%d DAY", "other": "%d DAYS"}),
        "identity.depth.held": ("n", {"one": "%d NODE HELD BY THE CEILING",
                                      "other": "%d NODES HELD BY THE CEILING"}),
        # E8 triyajı (2026-11-01, EN Onay 199): zincir 1 olabilir (HatDerinligiCekirdegi toplamı) → «1 CHAIN».
        "identity.depth.chains": ("n", {"one": "%1$d CHAIN · NEXT NODE AT %2$d", "other": "%1$d CHAINS · NEXT NODE AT %2$d"}),
    },
    "TR": {
        "identity.depth.nodes": ("n", {"other": "%d DÜĞÜM"}),
        "identity.depth.days": ("n", {"other": "%d GÜN"}),
        "identity.depth.held": ("n", {"other": "%d DÜĞÜM TAVANDA TUTULUYOR"}),
        "identity.depth.chains": ("n", {"other": "%1$d ZİNCİR · SONRAKİ DÜĞÜM %2$d"}),
    },
}


def _xml_kacis(s: str) -> str:
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def _cogul_girisi(anahtar: str, degisken: str, biçimler: dict) -> str:
    satirlar = [
        f"\t<key>{anahtar}</key>",
        "\t<dict>",
        "\t\t<key>NSStringLocalizedFormatKey</key>",
        f"\t\t<string>%#@{degisken}@</string>",
        f"\t\t<key>{degisken}</key>",
        "\t\t<dict>",
        "\t\t\t<key>NSStringFormatSpecTypeKey</key>",
        "\t\t\t<string>NSStringPluralRuleType</string>",
        "\t\t\t<key>NSStringFormatValueTypeKey</key>",
        "\t\t\t<string>d</string>",
    ]
    for kategori in ("one", "other"):
        if kategori in biçimler:
            satirlar.append(f"\t\t\t<key>{kategori}</key>")
            satirlar.append(f"\t\t\t<string>{_xml_kacis(biçimler[kategori])}</string>")
    satirlar += ["\t\t</dict>", "\t</dict>"]
    return "\n".join(satirlar) + "\n"


def _stringsdict_indir(ad: str, yol: pathlib.Path) -> int:
    with yol.open("rb") as f:
        mevcut = plistlib.load(f)
    eksik = {k: v for k, v in COGUL[ad].items() if k not in mevcut}
    if not eksik:
        print(f"✅ {ad} stringsdict: {len(COGUL[ad])} çoğul anahtarı zaten var — dokunulmadı.")
        return 0
    if not YAZ:
        print(f"🔴 {ad} stringsdict: {len(eksik)} çoğul anahtarı EKSİK → {sorted(eksik)} — salt-okur koşu; "
              f"`python3 tools/i18n/hat_ocagi_dizeleri.py --yaz` ile indir, commit et.")
        return 1
    metin = yol.read_text(encoding="utf-8")
    kuyruk = "</dict>\n</plist>"
    if kuyruk not in metin:
        print(f"🔴 {ad} stringsdict kuyruğu tanınmadı (`</dict>\\n</plist>` yok) — elle bak.")
        return 1
    ek = "".join(_cogul_girisi(k, d, b) for k, (d, b) in eksik.items())
    metin = metin.replace(kuyruk, ek + kuyruk, 1)
    yol.write_text(metin, encoding="utf-8")
    with yol.open("rb") as f:
        sonra = plistlib.load(f)
    kalan = [k for k in COGUL[ad] if k not in sonra]
    if kalan:
        print(f"🔴 {ad} stringsdict: ekleme sonrası HÂLÂ eksik → {kalan}")
        return 1
    print(f"✅ {ad} stringsdict: {len(eksik)} çoğul anahtarı eklendi (plist yeniden ayrıştırıldı).")
    return 0


def main() -> int:
    for ad, kaynak_p, hedef_p, sd_p in HATLAR:
        for p, ne in ((kaynak_p, "kanonik blok"), (hedef_p, f"{ad} tablosu"),
                      (sd_p, f"{ad} stringsdict")):
            if not p.exists():
                print(f"🔴 VAKUM: {ne} yok — {p}")
                return 2

    kod = 0
    for ad, kaynak_p, hedef_p, sd_p in HATLAR:
        blok = kaynak_p.read_text(encoding="utf-8")
        beklenen = strings_kayitlari(blok)
        if not beklenen or CAPA not in beklenen:
            print(f"🔴 VAKUM: {ad} kanonik bloğu boş ya da çapasız ({CAPA}).")
            return 2
        mevcut = strings_kayitlari(hedef_p.read_text(encoding="utf-8"))

        eksik = [k for k in beklenen if k not in mevcut]
        if not eksik:
            print(f"✅ {ad}: {len(beklenen)} anahtar zaten tabloda — dokunulmadı.")
        elif not YAZ:
            print(f"🔴 {ad}: {len(eksik)} anahtar EKSİK → {eksik[:5]} — salt-okur koşu (yazmaz); "
                  f"`python3 tools/i18n/hat_ocagi_dizeleri.py --yaz` ile indir, commit et.")
            kod = 1
        else:
            with hedef_p.open("a", encoding="utf-8") as f:
                f.write("\n" + blok)
            sonra = strings_kayitlari(hedef_p.read_text(encoding="utf-8"))
            kalan = [k for k in beklenen if k not in sonra]
            if kalan:
                print(f"🔴 {ad}: ekleme sonrası HÂLÂ eksik → {kalan}")
                print("   Tablo eş zamanlı yazılıyor olabilir; hatlar oturunca tekrar koş.")
                return 1
            print(f"✅ {ad}: {len(eksik)} anahtar eklendi ({CAPA} çapası doğrulandı).")

        kod = max(kod, _stringsdict_indir(ad, sd_p))

    return kod


sys.exit(main())
