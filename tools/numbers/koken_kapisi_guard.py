#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KÖKEN KAPISI NÖBETİ — sicil bandının köken hücresinin sekiz yasası (2026-09-10)

═══ NEYİ KORUR ══════════════════════════════════════════════════════════════
`CryptoHighway/Components/Inventory/KokenKapisi.swift` bir parçanın kökenini
sicil bandına yazar ve o kökeni bir KAPIYA çevirir. Sistem üç şeye aynı anda
dayanır ve üçü de sessizce çürüyebilir:
  1. Kanalın CANLI bir sunucu yazarı olmasına (yoksa: kanalsız = ölü içerik),
  2. Rozetin YALNIZ kazanılmış satırda basılmasına (yoksa: satılan kanıt),
  3. Kapının gerçekten AÇIK bir yere gitmesine (yoksa: sahte vaat).

Bu nöbet üçünü de MEKANİK olarak ölçer. "Dosyada geçiyor mu" biçiminde tek bir
soru sormaz — o soru bu depoda beş kez ısırmadı ([[feedback_varlik_sorgusu_kordur]]):
her yasa bir SEMBOLE çapalanır, gövde YORUMSUZ okunur
([[feedback_yorum_kodu_taklit_eder]]) ve her yasanın kendi mutasyonu vardır.

═══ SEKİZ YASA ══════════════════════════════════════════════════════════════
  YASA-1  KANALSIZ İÇERİK YOK — her kanalın ham değeri, kendi beyan ettiği
          CANLI sunucu yazarının içinde (yorumsuz) geçmeli ve o dosya bir
          YAZMA işareti taşımalı (`acquisition:` · `kazanimIziniYukselt(` ·
          `addUserItemByCode(`). Beyan edilen yol diskte YOKSA kırmızı.
  YASA-2  KAFES TEK YERDE — istemci ikinci bir "kazanıldı mı" testi KURMAZ;
          `KazanimIzi...rozetBasar` çağırır. Sunucu `kazanilmisMi` hâlâ
          `startsWith('EARNED_')`, iOS aynası hâlâ `hasPrefix("EARNED_")`.
  YASA-3  SATIN ALINAN SESSİZDİR — `KokenKanali` ham değerlerinin HEPSİ
          `EARNED_` ile başlar; dosyada hiçbir mağaza/satın alma rotası yok.
  YASA-4  KAPALI KAPIYA ROTA YOK — `.olay` (EARNED_EVENT) kapısı `.yok`.
  YASA-5  ÖLÜ HÜCRE YOK — `KokenHucresi(` gerçekten `ItemStageView`den
          çağrılıyor (yorum içindeki çağrı SAYILMAZ).
  YASA-6  SERBEST METİN KAPI AÇMAZ — `ayrinti` fail-closed: ön ek eşleşmezse
          `nil`, kuyruk `jeton` süzgecinden geçer (alfabe + tavan).
  YASA-7  DECODE OLMADAN İÇERİK YOK — `UserItem` iki alanı da `var ... = nil`
          taşır. `let ... = nil` yazılırsa Swift alanı HİÇ decode etmez ve
          özellik build yeşilken sessizce ölür ([[feedback_vakum_basari]]).
  YASA-8  44 NORMALIZE EDİLMEZ — hedef alanı `.frame(minHeight: 44` mutlak.
          `normalize(44)` küçük cihazda eşiği sessizce deler.

═══ VAKUM KAPILARI ══════════════════════════════════════════════════════════
  · Çapa dosyalarından biri yoksa → 🔴 ÖLÇÜLEMEDİ ("ayrışma yok" iyi haber DEĞİL).
  · Sunucu deposu bulunamazsa → 🔴 (ana kopya bayatsa `.claude/worktrees/*`
    de aranır; bugün kafes YALNIZ orada duruyor — 2026-09-10 ölçümü).
  · Ayrıştırıcı hiç kanal bulamazsa → 🔴 (0 kanal "temiz" değil KÖRDÜR).
  · Dedektör bilinen-kötü örnekleri yakalamıyorsa → 🔴.

═══ SINIR (dürüstçe) ════════════════════════════════════════════════════════
Bu nöbet METNİ ölçer, çalışan uygulamayı değil. "Kapı doğru ekrana gidiyor mu"
sorusunun son sınavı cihazdır; buradaki sınav "rota haritası tek yerde mi,
kapalı kapı gerçekten kapalı mı"dır.

MUTASYON KANITI (yedeği: reports/koken-kapisi-mutasyon-*.txt)
  MB1 `case sezon = "EARNED_SEASON"` eklenir        → 🔴 YASA-1
  MB2 `.olay` kapısı `.lfa` yapılır                 → 🔴 YASA-4
  MB3 `UserItem.acquisition` `let ... = nil` olur   → 🔴 YASA-7
  MB4 `ItemStageView` çağrısı yoruma alınır         → 🔴 YASA-5
  MB5 `ayrinti` ham kuyruğu döndürür (`jeton` yok)  → 🔴 YASA-6
  MB6 `minHeight: 44` → `minHeight: normalize(44)`  → 🔴 YASA-8
  KONTROL sicil satırı metni değişir                → ✅ (yasa kırılmadı)
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

HUCRE = IOS_KOK / "CryptoHighway/Components/Inventory/KokenKapisi.swift"
SAHNE = IOS_KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift"
AYNA = IOS_KOK / "CryptoHighway/Model/KazanimIzi.swift"
MODEL = IOS_KOK / "CryptoHighway/Model/UserItem.swift"

# Sunucu kökü — ÇAPA `kazanim.ts`tir, yalnız `src/` klasörünün varlığı DEĞİL.
# 2026-09-10 ölçümü: ana kopyada (`Documents/CryptoH1/CryptoHighwayServer`)
# `kazanim.ts` YOK, kafes `.claude/worktrees/kusak-0` dalında duruyor. Çapayı
# `src/`e bağlasaydık nöbet bayat bir ağacı ölçer ve "kanal kanıtsız" derdi.
KAFES_IZI = "src/features/user/item/kazanim.ts"


def sunucu_koku() -> Path | None:
    adaylar = [
        *ortak_adaylar("kardes", "kok"),
    ]
    for kok in list(adaylar):
        adaylar.extend(sorted((kok / ".claude" / "worktrees").glob("*")))
    for kok in adaylar:
        if (kok / KAFES_IZI).is_file():
            return kok
    return None


# Sunucuda bir dosyayı YAZAR yapan işaretler (yorumsuz gövdede aranır).
YAZMA_ISARETLERI = ("acquisition:", "kazanimIziniYukselt(", "addUserItemByCode(")

# Dosyada bulunması YASAK olan mağaza/satın alma rotaları (YASA-3).
SATIS_ROTALARI = ("pushPurchase", "pushTerminalCaravan", "pushStore", "PurchaseTab")

CASE_DESENI = re.compile(r"case\s+\w+\s*=\s*\"([^\"]+)\"")


def enum_govdesi(kaynak: str, ad: str) -> str | None:
    """`enum <ad> ... {` gövdesini süslü parantez sayarak çıkarır.

    Regex ile "enum'dan sonraki 20 satır" almak, gövde büyüyünce sessizce
    yarım okur; sayaç okuması gövdenin GERÇEK sınırını bulur.
    """
    im = re.search(r"enum\s+" + re.escape(ad) + r"\b[^{]*\{", kaynak)
    if not im:
        return None
    i = im.end() - 1
    derinlik = 0
    for j in range(i, len(kaynak)):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i + 1 : j]
    return None


def uye_govdesi(kaynak: str, imza: str) -> str | None:
    """`var kapi: KokenKapisi {` / `static func ayrinti(` gövdesi — aynı sayaç."""
    im = re.search(re.escape(imza) + r"[^{]*\{", kaynak)
    if not im:
        return None
    i = im.end() - 1
    derinlik = 0
    for j in range(i, len(kaynak)):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i + 1 : j]
    return None


def dedektor_sinavi() -> str | None:
    """VAKUM — ayrıştırıcı bilinen-kötü örnekleri görüyor mu?"""
    kotu = 'enum KokenKanali: String {\n case a = "EARNED_DROP"\n case b = "PURCHASED_GOLD"\n}'
    govde = enum_govdesi(kotu, "KokenKanali")
    if govde is None:
        return "enum gövdesi çıkarılamadı — ayrıştırıcı kırık"
    hamlar = CASE_DESENI.findall(govde)
    if sorted(hamlar) != ["EARNED_DROP", "PURCHASED_GOLD"]:
        return f"case ayrıştırıcı kör: {hamlar}"
    if all(h.startswith("EARNED_") for h in hamlar):
        return "YASA-3 dedektörü satın alma değerini KAZANILMIŞ saydı"
    # Yorum sökücü gerçekten çalışıyor mu (yorumdaki çağrı KOD sanılmasın).
    if "KokenHucresi(" in yorumsuz("// KokenHucresi( burada YALNIZ yorumda\n"):
        return "yorum sökücü çalışmıyor — yorumdaki çağrı kod sayılıyor"
    return None


def main() -> int:
    # ═══ VAKUM 0 — dedektörün kendi sınavı ═══════════════════════════════
    kor = dedektor_sinavi()
    if kor:
        print(f"🔴 VAKUM: {kor}")
        return 1

    # ═══ VAKUM 1 — çapalar ═══════════════════════════════════════════════
    for yol in (HUCRE, SAHNE, AYNA, MODEL):
        if not yol.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.relative_to(IOS_KOK) if yol.is_relative_to(IOS_KOK) else yol} yok.")
            print("   Çapa taşınmışsa nöbet güncellenmeli; 'ihlal yok' burada bir CEVAP DEĞİL.")
            return 1

    sunucu = sunucu_koku()
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı (çapa: %s)." % KAFES_IZI)
        print("   Kanal kanıtı denetlenemez — 'ayrışma yok' iyi haber DEĞİLDİR.")
        return 1

    hucre = yorumsuz(HUCRE.read_text(encoding="utf-8"))
    sahne = yorumsuz(SAHNE.read_text(encoding="utf-8"))
    ayna = yorumsuz(AYNA.read_text(encoding="utf-8"))
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    kafes = yorumsuz((sunucu / KAFES_IZI).read_text(encoding="utf-8"))

    bulgular: list[str] = []

    # ═══ YASA-1 — KANALSIZ İÇERİK YOK ════════════════════════════════════
    kanal_govde = enum_govdesi(hucre, "KokenKanali")
    if kanal_govde is None:
        print("🔴 VAKUM: `enum KokenKanali` bulunamadı — kanal sözlüğü okunamadı.")
        return 1
    hamlar = CASE_DESENI.findall(kanal_govde)
    if len(hamlar) < 3:
        print(f"🔴 VAKUM: yalnız {len(hamlar)} kanal ayrıştırıldı — desen bozulmuş.")
        return 1

    yazar_govde = uye_govdesi(hucre, "var sunucuYazari: String")
    if yazar_govde is None:
        print("🔴 VAKUM: `sunucuYazari` haritası yok — kanal kanıtı beyan edilmemiş.")
        return 1
    beyan_yollar = re.findall(r"\"(src/[^\"]+)\"", yazar_govde)
    if len(beyan_yollar) != len(hamlar):
        bulgular.append(
            f"YASA-1 · {len(hamlar)} kanal ama {len(beyan_yollar)} kanal kanıtı — "
            "her kanal kendi CANLI yazarını beyan etmeli"
        )

    yazar_isabet = 0
    for ham in hamlar:
        kanit = None
        for rel in beyan_yollar:
            yol = sunucu / rel
            if not yol.is_file():
                bulgular.append(f"YASA-1 · beyan edilen yazar diskte YOK: {rel}")
                continue
            govde = yorumsuz(yol.read_text(encoding="utf-8"))
            if f"'{ham}'" in govde or f'"{ham}"' in govde:
                if any(im in govde for im in YAZMA_ISARETLERI):
                    kanit = rel
                    break
        if kanit is None:
            bulgular.append(
                f"YASA-1 · `{ham}` kanalını YAZAN canlı sunucu dosyası yok — "
                "kanalsız içerik ölü içeriktir"
            )
        else:
            yazar_isabet += 1

    # ═══ YASA-2 — KAFES TEK YERDE ════════════════════════════════════════
    if "startsWith('EARNED_')" not in kafes:
        bulgular.append("YASA-2 · sunucu `kazanilmisMi` artık `startsWith('EARNED_')` DEĞİL — ayna kırıldı")
    if 'hasPrefix("EARNED_")' not in ayna:
        bulgular.append("YASA-2 · iOS aynası (`KazanimIzi`) `hasPrefix(\"EARNED_\")` taşımıyor")
    if "rozetBasar" not in hucre:
        bulgular.append("YASA-2 · hücre kafesi ÇAĞIRMIYOR — ikinci bir kazanım testi kurulmuş olabilir")
    if 'hasPrefix("EARNED_")' in hucre:
        bulgular.append("YASA-2 · hücre KENDİ kazanım testini kurmuş — kural iki yerde durursa mutasyon yeşil kalır")

    # ═══ YASA-3 — SATIN ALINAN SESSİZDİR ═════════════════════════════════
    for ham in hamlar:
        if not ham.startswith("EARNED_"):
            bulgular.append(f"YASA-3 · `{ham}` bir KAZANIM kanalı değil — rozet basan sözlüğe giremez")
    for rota in SATIS_ROTALARI:
        if rota in hucre:
            bulgular.append(f"YASA-3 · köken hücresinde satın alma rotası: `{rota}`")

    # ═══ YASA-4 — KAPALI KAPIYA ROTA YOK ═════════════════════════════════
    kapi_govde = uye_govdesi(hucre, "var kapi: KokenKapisi")
    if kapi_govde is None:
        print("🔴 VAKUM: `var kapi` haritası bulunamadı — kapı denetlenemedi.")
        return 1
    olay = re.search(r"case\s+\.olay\s*:\s*return\s+(\.\w+)", kapi_govde)
    if olay is None:
        bulgular.append("YASA-4 · `.olay` kapısı haritada YOK — kapalı kapı beyan edilmemiş")
    elif olay.group(1) != ".yok":
        bulgular.append(
            f"YASA-4 · `.olay` kapısı `{olay.group(1)}` — kapanmış etkinliğe rota açmak sahte vaattir"
        )

    # ═══ YASA-5 — ÖLÜ HÜCRE YOK ══════════════════════════════════════════
    if "KokenHucresi(" not in sahne:
        bulgular.append("YASA-5 · `KokenHucresi` sicil bandından ÇAĞRILMIYOR — çağrısız hücre ölü içeriktir")
    if "KokenHucresi.gorunur(" not in sahne:
        bulgular.append(
            "YASA-5 · band ortak görünürlük kapısını (`KokenHucresi.gorunur`) sormuyor — "
            "gövdesi boş sarmalayıcı, kazanılmamış parçanın bandında sessiz bir delik bırakır"
        )
    for ikinci in ("rozetBasar", 'hasPrefix("EARNED_")'):
        if ikinci in sahne:
            bulgular.append(f"YASA-2 · band KENDİ kazanım testini kurmuş (`{ikinci}`) — kapı TEK fonksiyondur")

    # ═══ YASA-6 — SERBEST METİN KAPI AÇMAZ ═══════════════════════════════
    ayrinti = uye_govdesi(hucre, "static func ayrinti(")
    if ayrinti is None:
        bulgular.append("YASA-6 · `ayrinti` yok — serbest metin süzgeci sökülmüş")
    else:
        if "hasPrefix(bas)" not in ayrinti:
            bulgular.append("YASA-6 · `ayrinti` ön ek eşlemesini yapmıyor — tanınmayan cümle ekrana sızabilir")
        if "jeton(" not in ayrinti:
            bulgular.append("YASA-6 · `ayrinti` kuyruğu `jeton` süzgecinden GEÇİRMİYOR — ham sunucu metni ekrana basılır")
    jeton = uye_govdesi(hucre, "static func jeton(")
    if jeton is None:
        bulgular.append("YASA-6 · `jeton` süzgeci yok")
    else:
        if "IZINLI" not in jeton or "allSatisfy" not in jeton:
            bulgular.append("YASA-6 · `jeton` alfabe süzgecini uygulamıyor")
        if "KUYRUK_TAVANI" not in jeton:
            bulgular.append("YASA-6 · `jeton` uzunluk tavanını uygulamıyor")

    # ═══ YASA-7 — DECODE OLMADAN İÇERİK YOK ══════════════════════════════
    for alan in ("acquisition", "sourceLabel"):
        if not re.search(r"\bvar\s+" + alan + r"\s*:\s*String\?\s*=\s*nil", model):
            neden = "alan yok"
            if re.search(r"\blet\s+" + alan + r"\s*:\s*String\?\s*=\s*nil", model):
                neden = "`let ... = nil` — Swift bu alanı HİÇ decode etmez, özellik sessizce ölür"
            bulgular.append(f"YASA-7 · `UserItem.{alan}` decode edilmiyor: {neden}")

    # ═══ YASA-8 — 44 NORMALIZE EDİLMEZ ═══════════════════════════════════
    if not re.search(r"\.frame\(minHeight:\s*44\b", hucre):
        bulgular.append("YASA-8 · hedef alanı 44pt mutlak eşiği yok (normalize edilmiş 44 küçük cihazda eşiği deler)")

    # ═══ BİLGİ SATIRI (kapı DEĞİL) ═══════════════════════════════════════
    sunucu_kanallari = set()
    for ts in (sunucu / "src").rglob("*.ts"):
        if "node_modules" in ts.parts:
            continue
        try:
            g = yorumsuz(ts.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, OSError):
            continue
        if any(im in g for im in YAZMA_ISARETLERI):
            sunucu_kanallari.update(re.findall(r"['\"](EARNED_[A-Z_]+)['\"]", g))
    gosterilmeyen = sorted(sunucu_kanallari - set(hamlar))

    if bulgular:
        print(f"🔴 KÖKEN KAPISI — {len(bulgular)} BULGU")
        for b in bulgular:
            print(f"   · {b}")
        print("\n   Doktrin: kanalsız içerik ölü içeriktir; kazanılan ile satın alınan")
        print("   aynı görsel dili paylaşmaz; kapalı kapıya götüren etiket sahte vaattir.")
        return 1

    print(
        f"✅ köken kapısı temiz — {len(hamlar)} kanal / {yazar_isabet} canlı yazar, "
        f"8 yasa, sunucu: {sunucu.name}"
    )
    if gosterilmeyen:
        print(f"   ℹ sunucuda yazılan ama bantta adı olmayan kanal: {', '.join(gosterilmeyen)}")
        print("     (kapı DEĞİL — yeni kanal doğduğunda hücreye adı yazılır)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
