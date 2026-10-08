#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KÖKEN MÜHRÜ NÖBETİ — envanter satırının kazanım izinin sekiz yasası (2026-09-10)

═══ NEYİ KORUR ══════════════════════════════════════════════════════════════
`CryptoHighway/Components/Inventory/KokenMuhru.swift` envanter LİSTESİNDE
hangi satırın kazanılmış olduğunu söyler. Kardeş nöbet (`koken_kapisi_guard`)
sicil bandının DETAY hücresini korur; bu nöbet ondan farklı bir yüzeyi ve
farklı bir iddiayı korur:

  · Kardeş hücre bir KAPIDIR (dokunulur, rota açar) → orada kapının açık bir
    yere gitmesi ölçülür.
  · Bu mühür bir KIYAS ARACIDIR (bakılır, DOKUNULMAZ) → burada ölçülen şey
    mührün düğmeye dönüşmemesi, satın alınanı etiketlememesi ve "aynı adın
    iki satırı" iddiasının SUNUCUDA hâlâ mümkün olmasıdır.

═══ 🔴 İDDİA SUNUCUYA ÇAPALIDIR ══════════════════════════════════════════════
Bu içeriğin varlık sebebi tek cümle: *"aynı kodlu iki eşya yan yana durduğunda
hangisinin kazanıldığı gizlenemez."* O cümle bir TASARIM TERCİHİ değil, bir
ŞEMA GERÇEĞİDİR ve iki mekanizmaya dayanır:
  1. `@@unique([userId, itemId, level])` — aynı kod + aynı seviye TEK satırda
     çöker (kopyalar yan yana DURMAZ), farklı seviyeler AYRI satırdır.
  2. `refinement.service.ts` yükseltmede `acquisition`ı TAŞIR — yani +11'lik
     satır kazanım izini ocaktan sağ çıkarır.
İkisinden biri değişirse mühür yalan söylemeye başlar: ya kıyas edilecek iki
satır kalmaz, ya da dövülen parçanın izi silinir. YASA-7 tam bunu ölçer —
Swift dosyasının başındaki `AILE-CAPA:` satırları bir AÇIKLAMA değil bir
İDDİADIR; nöbet o yolları diskte açar ve sembolü içinde arar.

═══ SEKİZ YASA ══════════════════════════════════════════════════════════════
  YASA-1  KANALSIZ MÜHÜR YOK — mührün basabileceği her glif, `SicilHatti`
          üzerinden bir kanala bağlıdır; her kanalın izi `EARNED_` ile başlar
          ve her kanal kendi CANLI sunucu yazarını beyan eder (dosya diskte
          VAR + ham değeri yorumsuz gövdesinde geçiyor + yazma işareti var).
  YASA-2  KAFES TEK YERDE — mühür kendi "kazanıldı mı" testini KURMAZ
          (`rozetBasar` çağırır, `hasPrefix("EARNED_")` yazmaz) ve kendi
          glif/kanal-adı tablosunu KURMAZ (`SicilHatti.glif` · `KokenKanali.ad`).
  YASA-3  SATIN ALINAN AŞAĞILANMAZ — mühür gövdesinde satın alma ham değeri,
          üstü-çizili/gri "mühürsüz" rozeti ya da etiketleyici sözcük YOK.
          Nötr satır SESSİZDİR: hiçbir şey çizilmez, hiçbir cümle basılmaz.
  YASA-4  ÖLÜ MÜHÜR YOK — `KokenMuhru(` gerçekten `InventoryPageItem`den
          çağrılıyor VE `Inventory.swift` `acquisition:` argümanını gerçekten
          geçiriyor (yorum içindeki çağrı SAYILMAZ).
  YASA-5  İÇ İÇE DÜĞME YOK — mühür dosyasında `Button` · `onTapGesture` ·
          `.isButton` YOK. Satır zaten bir düğmedir; mühre ikinci hedef
          koymak satırın 44pt hedefini böler ve VoiceOver'a iki hedef duyurur.
  YASA-6  SESSİZ DELİK YOK — satır mührü YERLEŞTİRMEDEN önce ortak
          görünürlük kapısını (`KokenMuhru.gorunur`) soruyor. Sormazsa
          `HStack` spacing'i boş sarmalayıcıya da boşluk ayırır ve
          kazanılmamış her satırda sessiz bir delik kalır.
  YASA-7  AİLE ÇAPASI CANLI — `AILE-CAPA:` iddialarının HEPSİ sunucuda
          doğrulanır (yol diskte var + sembol içinde). Çapa yoksa/çürükse
          "yan yana kıyas" iddiası dayanaksızdır.
  YASA-8  HAREKET BORCU YOK — mühür dosyasında `repeatForever` ·
          `TimelineView` · `Canvas` · doğrudan `withAnimation(.easeInOut` YOK.
          Efekt PARK edildi (LazyVStack satırında taban ölçümü yok);
          park edilen efektin borcu da olmaz.

═══ VAKUM KAPILARI ══════════════════════════════════════════════════════════
  · Çapa dosyalarından biri yoksa → 🔴 ÖLÇÜLEMEDİ ("ihlal yok" bir CEVAP DEĞİL).
  · Sunucu deposu bulunamazsa → 🔴 (ana kopya bayatsa `.claude/worktrees/*`).
  · Ayrıştırıcı 0 hat / 0 çapa bulursa → 🔴 (0 "temiz" değil KÖRDÜR).
  · Dedektör bilinen-kötü örnekleri yakalamıyorsa → 🔴.

═══ SINIR (dürüstçe) ════════════════════════════════════════════════════════
Bu nöbet METNİ ve ŞEMAYI ölçer, çalışan uygulamayı değil. "Mühür gerçekten
komşu iki satırda ayrışıyor mu" sorusunun son sınavı cihazdır; buradaki sınav
"iddianın dayanağı sunucuda hâlâ duruyor mu, mühür ikinci bir kafes kurmuş mu,
satın alınan etiketlenmiş mi"dir.

MUTASYON KANITI (yedeği: reports/koken-muhru-mutasyon-*.txt)
  MB1 mühür kendi `hasPrefix("EARNED_")` testini kurar  → 🔴 YASA-2
  MB2 mühür `Button`a sarılır                           → 🔴 YASA-5
  MB3 `InventoryPageItem` çağrısı yoruma alınır         → 🔴 YASA-4
  MB4 satırdaki `KokenMuhru.gorunur(` kapısı düşürülür  → 🔴 YASA-6
  MB5 `AILE-CAPA` sembolü çürütülür                     → 🔴 YASA-7
  MB6 nötr satıra `strikethrough` rozeti eklenir        → 🔴 YASA-3
  KONTROL mantra metni değişir                          → ✅ (yasa kırılmadı)
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

MUHUR = IOS_KOK / "CryptoHighway/Components/Inventory/KokenMuhru.swift"
SATIR = IOS_KOK / "CryptoHighway/Components/Inventory/InventoryPageItem.swift"
LISTE = IOS_KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"
AYNA = IOS_KOK / "CryptoHighway/Model/KazanimIzi.swift"
KAPI = IOS_KOK / "CryptoHighway/Components/Inventory/KokenKapisi.swift"

KAFES_IZI = "src/features/user/item/kazanim.ts"
YAZMA_ISARETLERI = ("acquisition:", "kazanimIziniYukselt(", "addUserItemByCode(")

# YASA-3 — satın alanı ETİKETLEYEN her şey. Nötr SESSİZDİR.
ASAGILAMA_IZLERI = ("strikethrough", "UNSEALED", "NO RECORD", "SAHTE", "FAKE", "UNEARNED")
SATIN_ALMA_HAMLARI = ("PURCHASED_CASH", "PURCHASED_GOLD", "GRANT_SUB")

# YASA-5 — mühür bir düğme DEĞİLDİR.
DUGME_IZLERI = ("Button {", "Button(", "onTapGesture", ".isButton")

# YASA-8 — park edilen efektin borcu olmaz.
HAREKET_IZLERI = ("repeatForever", "TimelineView", "Canvas {", "withAnimation(.easeInOut")

CAPA_DESENI = re.compile(r"AILE-CAPA:\s*([^\s:]+)\s*::\s*(.+?)\s*$", re.MULTILINE)
CASE_DESENI = re.compile(r"case\s+(\w+)\s*=\s*\"([^\"]+)\"")


def onizlemesiz(kaynak: str) -> str:
    """`#Preview` bloğunu KESER.

    Önizleme kasten satın alma değerleri taşır (mühürün SESSİZ kaldığını
    gösteren örnekler). O örnekleri gövde sanmak, YASA-3'ü kendi kanıtıyla
    kırmızıya çevirirdi — nöbet sadakati: gerçek oyuncunun gördüğü gövde
    ölçülür ([[feedback_nobet_sadakati]]).
    """
    im = kaynak.find("#Preview")
    return kaynak if im < 0 else kaynak[:im]


def uye_govdesi(kaynak: str, imza: str) -> str | None:
    """`var glif: String {` / `static func gorunur(` gövdesi — süslü sayarak.

    Regex ile "imzadan sonraki N satır" almak gövde büyüyünce sessizce yarım
    okur; sayaç okuması gövdenin GERÇEK sınırını bulur.
    """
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


def enum_govdesi(kaynak: str, ad: str) -> str | None:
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


def dedektor_sinavi() -> str | None:
    """VAKUM 0 — ayrıştırıcı bilinen-kötü örnekleri GÖRÜYOR mu?

    Bir nöbetin en pahalı hâli, başarısızlığının başarısıyla aynı şekle sahip
    olmasıdır ([[feedback_vakum_basari]]). Bu yüzden dedektör önce KENDİ
    sınavını verir.
    """
    # Yorum sökücü gerçekten çalışıyor mu.
    if "KokenMuhru(" in yorumsuz("// KokenMuhru( burada YALNIZ yorumda\n"):
        return "yorum sökücü çalışmıyor — yorumdaki çağrı kod sayılıyor"

    # Önizleme kesici gerçekten kesiyor mu.
    if "PURCHASED_GOLD" in onizlemesiz('let a = 1\n#Preview {\n "PURCHASED_GOLD"\n}\n'):
        return "önizleme kesici çalışmıyor — #Preview gövde sanılıyor"
    if "let a = 1" not in onizlemesiz("let a = 1\n#Preview {}\n"):
        return "önizleme kesici GÖVDEYİ de yedi"

    # Çapa ayrıştırıcısı.
    capalar = CAPA_DESENI.findall("//  AILE-CAPA: prisma/schema.prisma :: @@unique([a, b]\n")
    if capalar != [("prisma/schema.prisma", "@@unique([a, b]")]:
        return f"AILE-CAPA ayrıştırıcı kör: {capalar}"

    # Süslü-sayan gövde okuyucu iç blokta yarım kalmıyor mu.
    govde = uye_govdesi("var x: Int {\n if a { b() }\n return 1\n}\n", "var x: Int")
    if govde is None or "return 1" not in govde:
        return "gövde okuyucu iç blokta yarım kaldı"

    # case ayrıştırıcı.
    hamlar = CASE_DESENI.findall('case zincir = "EARNED_DROP"\ncase x = "PURCHASED_GOLD"')
    if sorted(h for _, h in hamlar) != ["EARNED_DROP", "PURCHASED_GOLD"]:
        return f"case ayrıştırıcı kör: {hamlar}"
    return None


def main() -> int:
    kor = dedektor_sinavi()
    if kor:
        print(f"🔴 VAKUM: {kor}")
        return 1

    for yol in (MUHUR, SATIR, LISTE, AYNA, KAPI):
        if not yol.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.relative_to(IOS_KOK)} yok.")
            print("   Çapa taşınmışsa nöbet güncellenmeli; 'ihlal yok' burada bir CEVAP DEĞİL.")
            return 1

    sunucu = sunucu_koku()
    if sunucu is None:
        print(f"🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı (çapa: {KAFES_IZI}).")
        print("   Aile çapası denetlenemez — 'ayrışma yok' iyi haber DEĞİLDİR.")
        return 1

    muhur_ham = MUHUR.read_text(encoding="utf-8")
    muhur = yorumsuz(onizlemesiz(muhur_ham))
    satir = yorumsuz(SATIR.read_text(encoding="utf-8"))
    liste = yorumsuz(LISTE.read_text(encoding="utf-8"))
    ayna = yorumsuz(AYNA.read_text(encoding="utf-8"))

    bulgular: list[str] = []

    # ═══ YASA-1 — KANALSIZ MÜHÜR YOK ═════════════════════════════════════
    hat_govde = enum_govdesi(ayna, "SicilHatti")
    if hat_govde is None:
        print("🔴 VAKUM: `enum SicilHatti` bulunamadı — glif/kanal sözlüğü okunamadı.")
        return 1

    iz_govde = uye_govdesi(ayna, "var iz: KazanimIzi")
    kaynak_govde = uye_govdesi(ayna, "var kanalKaynagi: String")
    glif_govde = uye_govdesi(ayna, "var glif: String")
    if iz_govde is None or kaynak_govde is None or glif_govde is None:
        print("🔴 VAKUM: `SicilHatti` haritaları (iz/kanalKaynagi/glif) eksik — kanal kanıtı okunamadı.")
        return 1

    izler = re.findall(r"return\s+\.(\w+)", iz_govde)
    yollar = re.findall(r"\"(src/[^\"]+)\"", kaynak_govde)
    glifler = re.findall(r"\"([^\"]+)\"", glif_govde)
    if not izler or not yollar or not glifler:
        print(f"🔴 VAKUM: hat ayrıştırılamadı (iz={len(izler)} yol={len(yollar)} glif={len(glifler)}).")
        return 1
    if not (len(izler) == len(yollar) == len(glifler)):
        bulgular.append(
            f"YASA-1 · hat sayıları tutmuyor (iz={len(izler)} · kanal kanıtı={len(yollar)} · "
            f"glif={len(glifler)}) — her glif bir kanala, her kanal bir CANLI yazara bağlı olmalı"
        )

    # İz adları (.earnedDrop) → ham değer, TEK kaynak `KazanimIzi` case'leri.
    ham_harita = dict(CASE_DESENI.findall(enum_govdesi(ayna, "KazanimIzi") or ""))
    if not ham_harita:
        print("🔴 VAKUM: `enum KazanimIzi` case'leri okunamadı.")
        return 1

    canli_yazar = 0
    for iz_adi in izler:
        ham = ham_harita.get(iz_adi)
        if ham is None:
            bulgular.append(f"YASA-1 · `.{iz_adi}` `KazanimIzi` sözlüğünde YOK — glif kanalsız kalır")
            continue
        if not ham.startswith("EARNED_"):
            bulgular.append(
                f"YASA-1 · `{ham}` bir KAZANIM izi değil — mühür basan sözlüğe giremez "
                "(satın alınan sessizdir)"
            )
            continue
        kanit = None
        for rel in yollar:
            yol = sunucu / rel
            if not yol.is_file():
                bulgular.append(f"YASA-1 · beyan edilen yazar diskte YOK: {rel}")
                continue
            govde = yorumsuz(yol.read_text(encoding="utf-8"))
            if (f"'{ham}'" in govde or f'"{ham}"' in govde) and any(i in govde for i in YAZMA_ISARETLERI):
                kanit = rel
                break
        if kanit is None:
            bulgular.append(
                f"YASA-1 · `{ham}` kanalını YAZAN canlı sunucu dosyası yok — "
                "kanalsız içerik ölü içeriktir"
            )
        else:
            canli_yazar += 1

    # ═══ YASA-2 — KAFES TEK YERDE ════════════════════════════════════════
    if "rozetBasar" not in muhur:
        bulgular.append("YASA-2 · mühür kafesi ÇAĞIRMIYOR (`rozetBasar` yok) — ikinci bir kazanım testi kurulmuş olabilir")
    if 'hasPrefix("EARNED_")' in muhur or "startsWith('EARNED_')" in muhur:
        bulgular.append("YASA-2 · mühür KENDİ kazanım testini kurmuş — kural iki yerde durursa mutasyon yeşil kalır")
    if "SicilHatti" not in muhur:
        bulgular.append("YASA-2 · mühür glif tablosunu tek kaynaktan (`SicilHatti`) almıyor")
    if "KokenKanali" not in muhur:
        bulgular.append("YASA-2 · mühür kanal adını tek kaynaktan (`KokenKanali`) almıyor")
    # Mühür kendi glif tablosunu KURMUŞ mu — sistem glifi literal'i yalnız
    # TEK tane olabilir (tanınmayan kanalın nötr glifi).
    muhur_glifleri = set(re.findall(r"\"((?:seal|link|chart|figure|arrow)[\w.]*)\"", muhur))
    if len(muhur_glifleri) > 1:
        bulgular.append(
            f"YASA-2 · mühür KENDİ glif tablosunu kurmuş ({sorted(muhur_glifleri)}) — "
            "glif sözlüğü `SicilHatti.glif`tedir"
        )

    # ═══ YASA-3 — SATIN ALINAN AŞAĞILANMAZ ═══════════════════════════════
    for iz in ASAGILAMA_IZLERI:
        if iz in muhur:
            bulgular.append(f"YASA-3 · mühür satın alanı ETİKETLİYOR: `{iz}` — nötr satır SESSİZDİR")
    for ham in SATIN_ALMA_HAMLARI:
        if ham in muhur:
            bulgular.append(f"YASA-3 · mühür gövdesinde satın alma ham değeri: `{ham}` — mühür onu TANIMAZ")

    # ═══ YASA-4 — ÖLÜ MÜHÜR YOK ══════════════════════════════════════════
    if "KokenMuhru(" not in satir:
        bulgular.append("YASA-4 · `KokenMuhru` envanter satırından ÇAĞRILMIYOR — çağrısız mühür ölü içeriktir")
    if not re.search(r"acquisition:\s*item\.acquisition", liste):
        bulgular.append(
            "YASA-4 · `Inventory.swift` `acquisition` argümanını GEÇMİYOR — "
            "mühür çizilir ama daima boş gelir (build yeşil, özellik yok)"
        )

    # ═══ YASA-5 — İÇ İÇE DÜĞME YOK ═══════════════════════════════════════
    for iz in DUGME_IZLERI:
        if iz in muhur:
            bulgular.append(
                f"YASA-5 · mühürde dokunuş hedefi: `{iz}` — satır zaten düğmedir; "
                "iç içe hedef 44pt'yi böler ve VoiceOver'a iki hedef duyurur"
            )

    # ═══ YASA-6 — SESSİZ DELİK YOK ═══════════════════════════════════════
    if "KokenMuhru.gorunur(" not in satir:
        bulgular.append(
            "YASA-6 · satır ortak görünürlük kapısını (`KokenMuhru.gorunur`) sormuyor — "
            "HStack spacing'i boş sarmalayıcıya da boşluk ayırır, kazanılmamış satırda sessiz delik kalır"
        )
    for ikinci in ("rozetBasar", 'hasPrefix("EARNED_")'):
        if ikinci in satir:
            bulgular.append(f"YASA-2 · satır KENDİ kazanım testini kurmuş (`{ikinci}`) — kapı TEK fonksiyondur")

    # ═══ YASA-7 — AİLE ÇAPASI CANLI ══════════════════════════════════════
    capalar = CAPA_DESENI.findall(muhur_ham)
    if not capalar:
        bulgular.append(
            "YASA-7 · hiç `AILE-CAPA:` iddiası YOK — 'aynı adın iki satırı' iddiası "
            "dayanaksız kaldı (0 çapa 'temiz' değil KÖRDÜR)"
        )
    for rel, sembol in capalar:
        yol = sunucu / rel
        if not yol.is_file():
            bulgular.append(f"YASA-7 · aile çapası diskte YOK: {rel}")
            continue
        # ⚠ `.prisma` YORUMSUZ OKUNMAZ: şemadaki `///` satırları belge
        # yorumudur ama aranan sembol (`@@unique(...)`) koddadır; TS tarafında
        # ise yorum kodu taklit edebilir, orada sökücü ZORUNLU.
        ham_govde = yol.read_text(encoding="utf-8")
        govde = yorumsuz(ham_govde) if rel.endswith(".ts") else ham_govde
        if sembol not in govde:
            bulgular.append(
                f"YASA-7 · aile çapası ÇÜRÜK: `{sembol}` artık `{rel}` içinde yok — "
                "seviye ekseni değiştiyse 'yan yana kıyas' iddiası yeniden yazılmalı"
            )

    # ═══ YASA-8 — HAREKET BORCU YOK ══════════════════════════════════════
    for iz in HAREKET_IZLERI:
        if iz in muhur:
            bulgular.append(
                f"YASA-8 · mühürde ölçülmemiş hareket: `{iz}` — efekt PARK edildi "
                "(LazyVStack satırında taban ölçümü yok); park edilenin borcu olmaz"
            )

    if bulgular:
        print(f"🔴 KÖKEN MÜHRÜ — {len(bulgular)} BULGU")
        for b in bulgular:
            print(f"   · {b}")
        print("\n   Doktrin: kanalsız içerik ölü içeriktir; kazanılan ile satın alınan aynı")
        print("   görsel dili paylaşmaz; satın alınan aşağılanmaz, SESSİZDİR; ölçülmemiş")
        print("   maliyet eklenmez.")
        return 1

    print(
        f"✅ köken mührü temiz — {len(izler)} hat / {canli_yazar} canlı yazar, "
        f"{len(capalar)} aile çapası, 8 yasa, sunucu: {sunucu.name}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
