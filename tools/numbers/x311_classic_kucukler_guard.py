#!/usr/bin/env python3
"""X311 CLASSIC KÜÇÜKLER — TF 2017 gezdirme turu 2 (2026-11-15) · mutasyon: x311_classic_kucukler_mutasyon.py

Kaynak: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR-TUR2.md` (Ajan G; kareler `tur2/`), brif
`BRIF-ONARIM-TUR3-2017-2026-11-15.md` › Ajan C2.

  G19 YAPIŞKAN KART ZEMİNİ — `LFAYapiskanIcerik` (Streak · LFA Teçhizatı · LFA Laser · Tutorials; X265 sarmalayıcısı):
      `LFAModeStickyHeader`in 12 pt üst payı ve 16 pt yan payları saydamdı; kart saat şeridinin altına yapışınca kayan
      içerik kartın ÜSTÜNDEN görünüyordu (`tur2/39`, `56`). Yapışıkken başlık Pro kökünün sabitlenen şeridinin zeminini
      alır (`CryptoView` `.background { DoctrineBarTint() }`); dinlenmede zemin yok. Yapışıklık ölçümle:
      `static func yapisik(kartAlt:icerikUst:)` = `icerikUst < kartAlt - 1`; başlık `maxY` → `kartAlt`, bölümün İLK
      çocuğu 0 pt işaret `minY` → `icerikUst`. Orkestra düzeltmesi: ölçüler referans kutuda (`LFAYapiskanOlcu`, gözlenmeyen
      sınıf; yazımı gövdeyi kurmaz), `@State` yalnız `olcu` + `yapisikMi`; `durumuTazele` durumu yalnız DEĞİŞİNCE yazar
      (kaydırma boyunca en çok iki yazım); zemin `if yapisikMi`. Yığın aralığı 0: işaret dinlenmede yer kaplamaz.
  G16 EŞYA AÇIKLAMASI KESİLMEZ — envanter satırı (`InventoryPageItem`, Envanter + Pazara Koy listesi) ve eşya özeti
      (`OpenMerchant.itemSummary`): `Text(description)` / `Text(item.description)` `lineLimit` almaz, dikeyde
      `fixedSize(horizontal: false, vertical: true)` — Klavye açıklaması «Parago…» ile kesiliyordu (`tur2/48`); satırın
      açıklamayı okutan başka yeri yok. (Pazar listesi `ItemView` tek satır özet: tam metin `BuyItemSheet`te — ayrı rol.)
  G22 KİLİTLİ MODÜL KARTI TEK ROL — Oyun Modülleri'nde «DÖVÜLÜYOR» kartı iki yerde çizilir: `GamesHubView.forgingCard`
      (MINERIFT) ve `SKBtcFallHubKarti.dovuluyor` (MERGEFALL). İkisi de yazıyı ROLDEN alır: glif `.callout.weight(.medium)`,
      ad `.rdlYazi(.satir)` + `.skTekSatir()`, alt satır `.rdlYazi(.bilgi)`; gövdede `.font(.system(size:` / `.font(.inter(`
      yok (`tur2/66`: «MINERIFT» 13 pt mono, «MERGEFALL» rol — aynı rol iki boy).
  G26 KALİTE ÖN AYARI ADLARI TEK KASA — `settings.graphics.preset.<ad>` (alt satır `sub.` ve madde `d.` hariç) EN + TR
      değerlerinin HEPSİ kardeş kasasında (küçük harf taşır; ALL-CAPS yok). Kasa rolde yaşar, dizede değil (`RDLYazi`
      «KASA NEDEN ROLE BAĞLI»): «PERFORMANS» dizede büyük yazılmıştı, kardeşleri «Düşük Güç · Dengeli · Orta» (`tur2/82`).
      Ön ayar sayısı `EffectsSettings` `case .<ad>:  return AppLocale.t("settings.graphics.preset.<ad>")` ile aynı.
  G28 BAŞARIM SAYACI OKUNMADAN SAYI YOK, OKUNUNCA HER GİRDİYLE — EN Achievements «NOT YET / 22 unlocked», TR aynı hesapta
      «4 / 22 açıldı» (`tur2/en-05`). EN dizesi doğru (`%@ / %@ unlocked`); kök: tetikler tüketilen girdilerin yalnız
      üçünü izliyordu, sayaç okunmamış veride «sıfır» (ZeroLaw.notYet) diyordu.
      (a) `AchievementsViewModel.veriHazir` = envanter + cüzdan okundu (`veriHazir = envanterOkundu && cuzdanOkundu`);
          ilerleme şart değil — `fetchSignalProgress` hatada sessiz, ölçüldü: ilerleme gelmeyince sayaç hep «—» kalıyordu.
      (b) `girdiImzasi(userVM:signalVM:)` ilerleme (longestStreak · longestChainCount · bestPeakAps) · envanterTam ·
          cüzdan p1xBalance · eşya sayısı + adet + seviye toplamını taşır; Achievements ekranı ve Profil özet kartı
          `.onChange(of: AchievementsViewModel.girdiImzasi(` ile `recompute` eder.
      (d) İki ekran da okunmamış kaynağı İSTER (`if !userVM.envanterTam { userVM.getUserItems() }` ·
          `if userVM.wallet == nil { userVM.getUserWallet() }`, ilerlemenin var olan kuralıyla aynı) — ölçüldü: SK çipinden
          açılışta ikisi okunmamış kalıyor, sayaç dakikalarca «—».
      (c) Okunmadan sayı yerine `ZeroLaw.unknownTight` («—»): ekran `!vm.veriHazir ? ZeroLaw.unknownTight`, özet kartı
          `!vm.veriHazir ? "\(ZeroLaw.unknownTight) / \(vm.totalCount)"`; ilerleme çubukları `veriHazir`a bağlı.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X311_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X311_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KART = UYG / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
ESYA = UYG / "Components" / "Inventory" / "InventoryPageItem.swift"
TACIR = UYG / "Components" / "Silkroad" / "OpenMerchant.swift"
OYUNLAR = UYG / "View" / "Main" / "Games" / "GamesHubView.swift"
BTCFALL = UYG / "SK" / "BtcFall" / "SKBtcFallHubKarti.swift"
EFEKT = UYG / "Utils" / "EffectsSettings.swift"
DILLER = {d: UYG / "Localization" / f"{d}.lproj" / "Localizable.strings" for d in ("en", "tr")}
BVM = UYG / "ViewModel" / "AchievementsViewModel.swift"
BEKRAN = UYG / "View" / "Main" / "Achievements" / "AchievementsView.swift"
BOZET = UYG / "Components" / "Profile" / "AchievementsTeaserCard.swift"
YASALAR = ("G19", "G16", "G22", "G26", "G28", "V1")


def yorumsuz(s: str) -> str:
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(t: str, imza: str, bas: int = 0) -> str | None:
    i = t.find(imza, bas)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def g19(yasa: dict) -> None:
    kart, pro = oku(KART, yasa), oku(PRO, yasa)
    if not kart:
        return
    g = govde(kart, "struct LFAYapiskanIcerik<")
    k = govde(kart, "final class LFAYapiskanOlcu")
    if g is None or k is None:
        yasa["V1"].append("`LFAYapiskanIcerik` / `LFAYapiskanOlcu` bulunamadı")
        return
    if not re.search(r"static func yapisik\(kartAlt: CGFloat, icerikUst: CGFloat\) -> Bool \{\s*icerikUst < kartAlt - 1\s*\}", g):
        yasa["G19"].append("yapışıklık ölçüsü `icerikUst < kartAlt - 1` değil")
    # Kaydırma başına yazım: ölçüler kutuda (görünümü geçersiz kılmaz), `@State` yalnız durum.
    if re.search(r"final class LFAYapiskanOlcu\s*:", kart) or "@Published" in k:
        yasa["G19"].append("ölçü kutusu gözlenen tip (ObservableObject / @Published) — her kare gövdeyi kurar")
    if not re.search(r"var kartAlt: CGFloat = 0\s*var icerikUst: CGFloat = \.infinity", k):
        yasa["G19"].append("ölçü kutusu `kartAlt = 0` · `icerikUst = .infinity` (ölçülmeden yapışık değil) taşımıyor")
    durumlar = re.findall(r"@State private var (\w+)", g)
    if sorted(durumlar) != ["olcu", "yapisikMi"]:
        yasa["G19"].append(f"`@State` yalnız `olcu` (kutu) + `yapisikMi` olmalı, bulunan: {durumlar}")
    t = govde(g, "private func durumuTazele()")
    if t is None or not re.search(r"let y = Self\.yapisik\(kartAlt: olcu\.kartAlt, icerikUst: olcu\.icerikUst\)\s*"
                                  r"if y != yapisikMi \{ yapisikMi = y \}\s*\}$", t):
        yasa["G19"].append("`durumuTazele` durumu yalnız DEĞİŞİNCE yazmıyor (`if y != yapisikMi { yapisikMi = y }`)")
    if len(re.findall(r"(?<!var )\byapisikMi = ", g)) != 1:
        yasa["G19"].append("`yapisikMi`e `durumuTazele` dışında yazım var (kaydırma başına yazım)")
    s_ = govde(g, "Section {")
    if s_ is None:
        yasa["V1"].append("`Section {` bulunamadı")
        return
    if not re.search(r"\{\s*Color\.clear\.frame\(height: 0\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.minY \} "
                     r"action: \{ olcu\.icerikUst = \$0; durumuTazele\(\) \}\s*icerik\(\)\s*\}", s_):
        yasa["G19"].append("bölümün ilk çocuğu içeriğin üst işareti (0 pt, `minY` → kutu + `durumuTazele`) değil")
    if "LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])" not in g:
        yasa["G19"].append("yığın aralığı 0 değil — 0 pt işaret dinlenmede içerik başlangıcını kaydırır")
    h = re.search(r"header:\s*\{(.*)\}\s*\}\s*\}\s*\}\s*$", g, re.S)
    if not h:
        yasa["V1"].append("bölüm başlığı bulunamadı")
        return
    if not re.search(r"^\s*LFAModeStickyHeader\(currentMode: mod\)\s*"
                     r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.maxY \} action: \{ olcu\.kartAlt = \$0; durumuTazele\(\) \}\s*"
                     r"\.background(?:\(alignment: \.bottom\))? \{\s*if yapisikMi \{\s*DoctrineBarTint\(\)(?:\s*\.frame\(height: max\(0, olcu\.kartAlt\)\))?\s*\}\s*\}\s*$", h.group(1)):  # X321 G19: zemin tepeye uzar (x321 nöbeti)
        yasa["G19"].append("yapışık kart başlığı `kartAlt`ı kutuya ölçüp yalnız yapışıkken `DoctrineBarTint` zemini almıyor")
    if pro and ".background { DoctrineBarTint() }" not in pro:
        yasa["V1"].append("emsal (Pro sabitlenen şeridi `DoctrineBarTint`) bulunamadı")


def g16(yasa: dict) -> None:
    for p, ac in ((ESYA, "Text(description)"), (TACIR, "Text(item.description)")):
        t = oku(p, yasa)
        if not t:
            continue
        ad = p.relative_to(KOK)
        # Zincir: çağrıdan sonra `.` ile başlayan ardışık satırlar.
        m = list(re.finditer(re.escape(ac) + r"[ \t]*\n((?:[ \t]*\..*\n)*)", t))
        if len(m) != 1:
            yasa["V1"].append(f"{ad}: `{ac}` {len(m)} kez (1 beklenir)")
            continue
        zincir = m[0].group(1)
        if "lineLimit(" in zincir:
            yasa["G16"].append(f"{ad}: eşya açıklaması `lineLimit` ile kesiliyor")
        if "fixedSize(horizontal: false, vertical: true)" not in zincir:
            yasa["G16"].append(f"{ad}: eşya açıklaması dikeyde serbest değil (`fixedSize(horizontal: false, vertical: true)`)")


def g22(yasa: dict) -> None:
    for p, imza in ((OYUNLAR, "private func forgingCard("), (BTCFALL, "private var dovuluyor: some View {")):
        t = oku(p, yasa)
        if not t:
            continue
        ad = p.relative_to(KOK)
        g = govde(t, imza)
        if g is None:
            yasa["V1"].append(f"{ad}: `{imza}` bulunamadı")
            continue
        if re.search(r"\.font\(\.(?:system\(size:|inter\()", g):
            yasa["G22"].append(f"{ad}: kilitli modül kartında rolsüz punto (`.font(.system(size:` sabit / `.font(.inter(` gövdeyle büyür, rolün stiliyle değil)")
        if not re.search(r"Image\(systemName: icon\)\s*\.font\(\.callout\.weight\(\.medium\)\)", g):
            yasa["G22"].append(f"{ad}: glif `.callout.weight(.medium)` değil")
        if not re.search(r"Text\(verbatim: title\)\s*\.rdlYazi\(\.satir\)\s*\.foregroundStyle\(Color\.rdlSolukIkincil\)\s*\.skTekSatir\(\)", g):
            yasa["G22"].append(f"{ad}: modül adı `.satir` rolünde tek satır değil")
        if not re.search(r"Text\(verbatim: subtitle\)\s*\.rdlYazi\(\.bilgi\)", g):
            yasa["G22"].append(f"{ad}: alt satır `.bilgi` rolünde değil")


def g26(yasa: dict) -> None:
    ef = oku(EFEKT, yasa)
    adlar = re.findall(r'case \.(\w+):\s+return AppLocale\.t\("settings\.graphics\.preset\.(\w+)"\)', ef)
    adlar = [b for a, b in adlar if a == b]
    if len(adlar) < 6:
        yasa["V1"].append(f"EffectsSettings ön ayar adları {len(adlar)} (≥ 6 beklenir)")
        return
    for dil, p in DILLER.items():
        try:
            t = p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
            continue
        for ad in adlar:
            m = re.findall(r'^"settings\.graphics\.preset\.' + ad + r'" = "(.*)";$', t, re.M)
            if len(m) != 1:
                yasa["V1"].append(f"{dil}: `settings.graphics.preset.{ad}` {len(m)} kez")
                continue
            if not any(c.islower() for c in m[0]):
                yasa["G26"].append(f"{dil}: ön ayar adı «{m[0]}» ALL-CAPS — kardeşleri cümle kasasında")


def g28(yasa: dict) -> None:
    vm, ek, oz = oku(BVM, yasa), oku(BEKRAN, yasa), oku(BOZET, yasa)
    if not (vm and ek and oz):
        return
    if "@Published private(set) var veriHazir = false" not in vm or not re.search(
            r"let envanterOkundu = userVM\.envanterTam\s*let cuzdanOkundu = userVM\.wallet != nil", vm) \
            or not re.search(r"^\s*veriHazir = envanterOkundu && cuzdanOkundu\s*$", vm, re.M):
        yasa["G28"].append("`veriHazir` okunmuş envanter + cüzdandan yazılmıyor")
    g = govde(vm, "static func girdiImzasi(userVM: UserViewModel, signalVM: SignalViewModel) -> String {")
    if g is None:
        yasa["V1"].append("`girdiImzasi` bulunamadı")
    else:
        for parca in ("longestStreak", "longestChainCount", "bestPeakAps", "envanterTam", "p1xBalance",
                      "userItems.count", "availableQuantity", "level"):
            if parca not in g:
                yasa["G28"].append(f"girdi imzası `{parca}` taşımıyor (recompute onu tüketiyor)")
    tetik = r"\.onChange\(of: AchievementsViewModel\.girdiImzasi\(userVM: userVM, signalVM: signalVM\)\) \{ _, _ in\s*vm\.recompute\(userVM: userVM, signalVM: signalVM\)"
    for ad, t in (("AchievementsView", ek), ("AchievementsTeaserCard", oz)):
        if not re.search(tetik, t):
            yasa["G28"].append(f"{ad}: girdi imzası değişince `recompute` yok")
    for ad, t in (("AchievementsView", ek), ("AchievementsTeaserCard", oz)):
        if "if !userVM.envanterTam { userVM.getUserItems() }" not in t or "if userVM.wallet == nil { userVM.getUserWallet() }" not in t:
            yasa["G28"].append(f"{ad}: okunmamış envanter / cüzdan istenmiyor (sayaç «—»da kalır)")
    if not re.search(r"!vm\.veriHazir \? ZeroLaw\.unknownTight\s*: vm\.totalUnlocked > 0 \? \"\\\(vm\.totalUnlocked\)\" : ZeroLaw\.notYet", ek):
        yasa["G28"].append("AchievementsView: okunmadan «—» değil (sıfır iddiası «NOT YET»)")
    if "ProgressView(value: vm.veriHazir && vm.totalCount > 0" not in ek:
        yasa["G28"].append("AchievementsView: ilerleme çubuğu okunmamış veride dolu olabilir")
    if not re.search(r"Text\(!vm\.veriHazir\s*\? \"\\\(ZeroLaw\.unknownTight\) / \\\(vm\.totalCount\)\"", oz):
        yasa["G28"].append("AchievementsTeaserCard: okunmadan «— / N» değil")
    if "guard vm.veriHazir, vm.totalCount > 0 else { return 0 }" not in oz:
        yasa["G28"].append("AchievementsTeaserCard: ilerleme okunmamış veride dolu olabilir")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    g19(yasa)
    g16(yasa)
    g22(yasa)
    g26(yasa)
    g28(yasa)
    print("X311 CLASSIC KÜÇÜKLER (TF 2017 gezdirme turu 2)")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · yapışık LFA kartı zeminli · eşya açıklaması kesilmez · kilitli modül kartı tek rol · ön ayar adları tek kasa · başarım sayacı okunmadan «—»")
    return 0


if __name__ == "__main__":
    sys.exit(main())
