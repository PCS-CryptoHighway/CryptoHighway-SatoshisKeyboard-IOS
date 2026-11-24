#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TF İMZA OTOMASYONU NÖBETİ — TestFlight arşivi keychain'e bağlı imzaya geri
dönmesin (#497, Reader 2026-11-24 «imza atmak istemiyorum otomasyona al bu isi»)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
`scripts/testflight.sh` arşivi Apple Development kimliğiyle (login keychain'deki
özel anahtar) imzalıyordu. Konsol başka kullanıcıdayken securityd izin
penceresini gösteremedi → codesign CPU %0 süresiz asılı (11-14, 11-24; ORKESTRA.md
Tuzaklar). Çare: Xcode Cloud'un arşiv ayarları — ad-hoc imza (`-`), özel anahtar
yok, pencere yok; dağıtım imzası export'ta ASC API anahtarıyla.
Kusur sessiz geri dönebilir: biri `SIGN_ARGS`ı silse arşiv yine YEŞİL geçer
(konsol bizdeyken) ve ilk başka-kullanıcı gecesinde asılır. Bu nöbet onu yakalar.

═══ YASALAR (yalnız KOD satırları; `#` yorumları sayılmaz) ═══════════════════
  K1 İMZASIZ  — `SIGN_ARGS` `CODE_SIGNING_ALLOWED=NO` + `DEVELOPMENT_TEAM=CB27R6K37R`
                taşır; arşiv çağrısı (`… archive`) `"${SIGN_ARGS[@]}"`ı geçer ve
                `-allowProvisioningUpdates` TAŞIMAZ (arşiv hesaba/profile gitmez).
                (Xcode'un kendi ad-hoc yolu entitlements'lı iOS uygulamasını
                imzalamıyor — ölçüm testflight.sh 1/3 notunda.)
  K2 KİMLİK YOK — kod satırlarında keychain'e bağlı imza yok: `Apple Development`/
                `Apple Distribution` kimlik ataması, `codesign … -s <kimlik>`
                (TEK istisna: `perl -e 'alarm 25; …'` ile sınırlı İ0 sondası),
                `security unlock-keychain`, `set-key-partition-list`.
  K3 KAPI İ1  — `adhoc_imzala` yalnız `--sign -` kullanır, uygulamayı `--entitlements
                "$ENT"` ile imzalar ve arşivden sonra `"$ARSIV_APP"`a uygulanır;
                ardından `^Signature=adhoc$` + `ent_kapisi … "arşiv"` ölçülür.
  K4 KAPI İ2  — .ipa'da `Authority=Apple Distribution: ` + `TeamIdentifier=CB27R6K37R`
                + `codesign --verify --deep --strict` + `ent_kapisi … ".ipa"`.
  K5 EXPORT   — `-exportArchive` çağrısı `-allowProvisioningUpdates` ve
                `"${AUTH_ARGS[@]}"` taşır; AUTH_ARGS `-authenticationKeyPath`.
  K6 KURU     — `--kuru`: `CHW_UPLOAD=0` · `BUILD=$CUR` atama satırı build-numarası
                `sed`inden ÖNCE · pbxproj'u geri yükleyen `trap … EXIT` · teslim-log
                `$WORK` altına.
  K7 İ0       — build numarasından ÖNCE export imza yolu ölçülür (`security
                find-identity`): yerel Distribution varken 25 sn'lik sonda
                bitmezse `exit 1` (asılmak yerine dur); ASC anahtarı `~/.appstoreconnect/asc.env`
                dahil bilinen yerlerden `. "$ASC_ENV_DOSYA"` ile okunur.
⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: betik okunamazsa 2 döner.
Mutasyon: `python3 tools/numbers/tf_imza_otomasyon_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TF = KOK / "scripts/testflight.sh"


def kod_satirlari(t: str) -> list[str]:
    return [l for l in t.splitlines() if l.strip() and not l.lstrip().startswith("#")]


def komut_bloklari(satirlar: list[str]) -> list[str]:
    """Ters bölü ile süren satırları tek komutta birleştirir."""
    out, buf = [], ""
    for l in satirlar:
        s = l.rstrip()
        if s.endswith("\\"):
            buf += s[:-1] + " "
        else:
            out.append(buf + s)
            buf = ""
    if buf:
        out.append(buf)
    return out


def main() -> int:
    try:
        metin = TF.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: {TF.relative_to(KOK)} okunamadı ({e})")
        return 2
    kod = kod_satirlari(metin)
    bloklar = komut_bloklari(kod)
    kodmetin = "\n".join(kod)
    ihlal: list[str] = []
    olcum = 0

    # K1
    sign = [b for b in bloklar if re.match(r"^\s*SIGN_ARGS=\(", b)]
    olcum += 1
    if len(sign) != 1:
        ihlal.append(f"K1 SIGN_ARGS tanımı {len(sign)} kez (1 bekleniyordu)")
    else:
        for parca in ("CODE_SIGNING_ALLOWED=NO", "DEVELOPMENT_TEAM=CB27R6K37R"):
            if not re.search(r"(?<![\w-])" + re.escape(parca) + r"(?![\w-])", sign[0]):
                ihlal.append(f"K1 SIGN_ARGS `{parca}` taşımıyor")
    arsiv = [b for b in bloklar if re.match(r"^\s*xcodebuild\b", b) and re.search(r"\barchive\b", b)
             and "-exportArchive" not in b and "-archivePath" in b]
    olcum += 1
    if len(arsiv) != 1:
        ihlal.append(f"K1 arşiv çağrısı {len(arsiv)} kez bulundu (1 bekleniyordu)")
    else:
        if '"${SIGN_ARGS[@]}"' not in arsiv[0]:
            ihlal.append('K1 arşiv çağrısı "${SIGN_ARGS[@]}" geçmiyor — keychain imzası geri döndü')
        if "-allowProvisioningUpdates" in arsiv[0]:
            ihlal.append("K1 arşiv çağrısı -allowProvisioningUpdates taşıyor (arşiv hesaba/profile gitmemeli)")

    # K2
    olcum += 1
    for desen, ad in (
        (r"CODE_SIGN_IDENTITY\s*=\s*[\"']?Apple (Development|Distribution)", "Apple kimlik ataması"),
        (r"\bcodesign\b[^\n]*\s(-s|--sign)\s+(?!-(\s|$))\S", "codesign kimlikle imza"),
        (r"\bsecurity\s+unlock-keychain\b", "security unlock-keychain"),
        (r"set-key-partition-list", "set-key-partition-list"),
    ):
        for b in bloklar:
            if ad == "codesign kimlikle imza" and re.search(r"perl -e 'alarm 25; exec @ARGV' codesign -f -s \"\$DIST_SHA\" \"\$SONDA\"", b):
                continue  # İ0 sondası: 25 sn ile sınırlı, boş dosya
            if re.search(desen, b):
                ihlal.append(f"K2 {ad}: {b.strip()[:90]}")

    # K3
    olcum += 1
    fn = re.search(r"adhoc_imzala\(\) \{(.*?)\n\}", kodmetin, re.S)
    if not fn:
        ihlal.append("K3 adhoc_imzala işlevi yok")
    else:
        g = fn.group(1)
        imzalar = re.findall(r"codesign\b[^\n]*", g)
        if len(imzalar) < 2 or any("--sign - " not in s for s in imzalar):
            ihlal.append("K3 adhoc_imzala yalnız `--sign -` (ad-hoc) kullanmıyor")
        if not any('--entitlements "$ENT" "$APP"' in s for s in imzalar):
            ihlal.append("K3 adhoc_imzala uygulamayı $ENT entitlements'ıyla imzalamıyor")
    if not re.search(r'^adhoc_imzala "\$ARSIV_APP" \|\|', kodmetin, re.M):
        ihlal.append("K3 arşiv ad-hoc imzalanmıyor (adhoc_imzala \"$ARSIV_APP\")")
    if not re.search(r"grep -q '\^Signature=adhoc\$'", kodmetin):
        ihlal.append("K3 arşiv imzası ad-hoc doğrulaması yok (^Signature=adhoc$)")
    if not re.search(r'ent_kapisi "\$ARSIV_APP" "\$ENT_GOLD" "arşiv"', kodmetin):
        ihlal.append("K3 arşiv entitlements kapısı yok")

    # K4
    olcum += 1
    for parca, ad in (("'^Authority=Apple Distribution: '", "Apple Distribution yetkisi"),
                      ("'^TeamIdentifier=CB27R6K37R$'", "takım kimliği"),
                      ("codesign --verify --deep --strict", "derin doğrulama"),
                      ('ent_kapisi "$IPA_APP" "$IPA_GOLD" ".ipa"', ".ipa entitlements")):
        if parca not in kodmetin:
            ihlal.append(f"K4 .ipa kapısı eksik: {ad}")

    # K5
    olcum += 1
    exp = [b for b in bloklar if "-exportArchive" in b]
    if len(exp) != 1:
        ihlal.append(f"K5 -exportArchive çağrısı {len(exp)} kez (1 bekleniyordu)")
    else:
        if "-allowProvisioningUpdates" not in exp[0] or '"${AUTH_ARGS[@]}"' not in exp[0]:
            ihlal.append("K5 export -allowProvisioningUpdates / AUTH_ARGS taşımıyor")
    if not re.search(r"AUTH_ARGS=\(-authenticationKeyPath", kodmetin):
        ihlal.append("K5 AUTH_ARGS -authenticationKeyPath ile kurulmuyor")

    # K6
    olcum += 1
    i_bump = next((i for i, l in enumerate(kod) if "s/CURRENT_PROJECT_VERSION" in l), None)
    i_kuru_build = next((i for i, l in enumerate(kod) if re.search(r'\[ "\$KURU" = 1 \] && BUILD=\$CUR\b', l)), None)
    if i_bump is None:
        ihlal.append("K6 build numarası sed'i bulunamadı (sürüklenme)")
    elif i_kuru_build is None or i_kuru_build > i_bump:
        ihlal.append("K6 kuru koşu build numarasını sabitlemiyor (BUILD=$CUR, sed'den önce)")
    kuru_blok = re.search(r'if \[ "\$KURU" = 1 \]; then\n(.*?)\nfi', kodmetin, re.S)
    if not kuru_blok:
        ihlal.append("K6 KURU bloğu yok")
    else:
        g = kuru_blok.group(1)
        if not re.search(r"^\s*CHW_UPLOAD=0\s*$", g, re.M):
            ihlal.append("K6 kuru koşu CHW_UPLOAD=0 yapmıyor (yükleme olabilir)")
        if not re.search(r"trap '.*cp \"\$PBX_YEDEK\" \"\$PBX\".*' EXIT", g):
            ihlal.append("K6 pbxproj geri yükleme trap'i yok")
    if not re.search(r'\[ "\$KURU" = 1 \] && LOGDIR="\$WORK/', kodmetin):
        ihlal.append("K6 kuru koşu teslim-log defterine yazıyor")

    # K7
    olcum += 1
    i_i0 = next((i for i, l in enumerate(kod) if "security find-identity -v -p codesigning" in l), None)
    if i_i0 is None or (i_bump is not None and i_i0 > i_bump):
        ihlal.append("K7 İ0 export imza yolu kapısı yok ya da build numarası sed'inden SONRA")
    else:
        i0 = re.search(r'if \[ "\$SONDA_RC" != 0 \]; then\n(.*?)\n\s*fi', kodmetin, re.S)
        if "perl -e 'alarm 25; exec @ARGV' codesign" not in kodmetin or not i0 \
                or not re.search(r'^\s*\[ "\$KURU" = 1 \] \|\| \{[^\n]*exit 1; \}\s*$', i0.group(1), re.M):
            ihlal.append("K7 yerel Distribution sondası yok ya da bitmeyince İ0 durmuyor (export asılır)")
    if not re.search(r'if \[ "\$EXPORT_ENGEL" = 1 \]; then\n[^\n]*\n\s*exit 3', kodmetin):
        ihlal.append("K7 kuru koşu export engelinde durmuyor (exit 3 yok) — asılı export'a girer")
    if '"$HOME/.appstoreconnect/asc.env"' not in kodmetin or not re.search(r'\.\s+"\$ASC_ENV_DOSYA"', kodmetin):
        ihlal.append("K7 ASC API anahtarı tek kaynaktan (~/.appstoreconnect/asc.env) okunmuyor — export hesap oturumuna düşer")

    if ihlal:
        print(f"🔴 TF İMZA OTOMASYONU — {len(ihlal)} ihlal:")
        for h in ihlal:
            print(f"   ✕ {h}")
        return 1
    if olcum < 7:
        print(f"🔴 VAKUM — yalnız {olcum} ölçüm")
        return 1
    print(f"✅ TF İMZA OTOMASYONU: arşiv ad-hoc (keychain'siz) · .ipa dağıtım kapısı · kuru koşu · {olcum} yasa")
    return 0


sys.exit(main())
