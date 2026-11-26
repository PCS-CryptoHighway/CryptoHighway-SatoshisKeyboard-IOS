#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
OKUNAMAYAN SAYI 0 BASILMAZ — "cevap gelmedi" ile "sunucu 0 dedi" ayrı (sk-streak-okunamaz, 2026-10-08)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
RN `sk-rn-okunamaz` dilimi Streak Hub'ı ölçtü: ilerleme (`GET /intel/progress`)
henüz okunmamışken kahraman "DAY ONE", karolar "NOT YET / UNMARKED" basıyor,
okununca "12"ye sıçrıyordu. iOS'ta aynı kök: `signalVM.signalProgress` yalnız
başarılı cevapta yazılır (`SignalViewModel`), yani `nil` = OKUNMADI. Yine de
`signalProgress?.currentStreak ?? 0` yokluğu sıfıra çeviriyor ve ZeroLaw'ın sıfır
sözleri ("DAY ONE", "NOT YET") okunmamış oyuncuya basılıyordu. Emsal nöbet
`yokluk_sifir_degil_guard` yalnız `Text("…\\(x ?? 0)…")` tek satırını görür;
Streak Hub'ın `let x = … ?? 0` biçimini ölçmüyordu (ölçüldü: tabanda 🟢).

KURAL (iOS `gold_bakiye_bicimi_guard` · ZeroLaw para yüzeyi sınırı):
  "sunucu cevap verdi, satır yok"  = gerçek 0 (sıfır sözü / "0" basılır)
  "cevap gelmedi / okunamadı"      = bilinmiyor → `ZeroLaw.unknownTight` "—";
                                     kahramanın sesi `sk.m3.durum.soruluyor`.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  O1 İLERLEME: `signalProgress?.<alan> ?? 0` gösterimde yok. İzin yalnız KAPI/
     HESAP satırlarına, dosya+alan+ADET ile (aşağıda gerekçeli); `.onChange(of:`
     tetikleri gösterim değildir (sayılmaz).
  O2 CÜZDAN: `wallet?.p1xBalance|usdBalance|marketAvailableBalance ?? 0|"0"`
     gösterimde yok (`P1XSymbol.dolar(String?)` okunmayanı zaten "—" basar).
     İzin yalnız kapı/hesap (MAX, yeterlilik). `BuyItemSheet` av mesafesi
     cüzdan okunmadan hesaplanmaz.
  O3 ENVANTER: `availableQuantity ?? 0` gösterimde yok — eşya adedi
     `UserViewModel.esyaAdedi(_:)` (envanter okunmadıysa nil; GOLD tek kaynak).
     İzin: cevap gelmiş (gerçek 0) ya da kapı/hesap; BORÇ satırları ayrı
     sayılır ve yalnız azalır.
  O4 BAŞARIM: `Achievement.progress` `Int?`; VM her `progress:` değerini
     `okunduysa(` ile verir; ızgara ve özet kartı bilinmeyeni "—" basar.
  O5 STREAK HUB: seri tek okuma noktasından (`okunanSeri`), kahraman
     bilinmeyende "—" + ses `sk.m3.durum.soruluyor`.
  O6 HIGH WATER: okunmayan ölçü `bilinen: false` → okuma `.bilinmiyor`.
  O7 YARDIMCI: `esyaAdedi` envanter okunmadan nil döner.
  O8 TERMİNAL ADEDİ (2026-10-08, borç 2 → 0): tek eşya ucu "okunamadı" ile
     "satır yok" ayrımını taşır (`fetchSingleItemOkuma` · hata → `okundu:
     false`); `NewTerminalViewModel` çift başına `baseOkundu/quoteOkundu`
     tutar, çift değişince sıfırlar, `adet(_:okundu:)` okunmayanda nil döner;
     iki Terminal kartı `adet` okur ve nil'de `ZeroLaw.unknownTight` basar.
  VAKUM: ağaç/dosya yoksa çıkış 2; desenler bilinen örnekle sınanır.

Kullanım:  python3 tools/numbers/okunamaz_sifir_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"

# ── O1 izinleri — KAPI/HESAP, gösterim değil (dosya → {alan: adet}) ─────────
IZIN_O1 = {
    # Başarım hesabı: gösterim `progress` nil (O4) ile "—"; kutlama/taban
    # `AchievementVeriKapisi.hazir` kapısında (ilerleme okunmadan ateşlenmez).
    "ViewModel/AchievementsViewModel.swift": {
        "longestStreak": 2, "longestChainCount": 1, "bestPeakAps": 1, "totalExecutions": 1},
    # Hat derinliği TAVANI (`HatDerinligi.tavan`) — üst sınır, sayı basmaz;
    # bilinmeyende düşük tavan güvenli taraftır (kazanılmamış düğüm açılmaz).
    "Components/Identity/LineDepthRail.swift": {"currentStreak": 1},
    # Desen KAPISI (`readPattern`) — sayı basmaz; bilinmeyende kapı kapalı.
    "Components/RecordHall/RecordHallView.swift": {"longestStreak": 1},
    # Zincir kapsülü yalnız > 0'da çizilir (0'da SUSAR); önce WS sonucu okunur.
    "Components/LFAGame/LFAOmegatsuResultHost.swift": {"currentChainCount": 1},
    # Dolap KİLİT kapısı — kazanılmış görünüm yalnız kanıtla; bilinmeyende
    # karolar kilitli (sıfır sözü basmaz, anahtarını yazar). RN merdiven emsali.
    "Components/Locker/KazanimDolabiView.swift": {"longestStreak": 1},
}

# ── O2 izinleri — kapı/hesap ────────────────────────────────────────────────
IZIN_O2 = {
    "ViewModel/AchievementsViewModel.swift": 1,          # hesap; progress okunduysa(cuzdan)
    "Components/Silkroad/BuyItemSheet.swift": 1,         # purseAmount → yeterlilik kapısı
    # X401: LeverageLimitMarket kaydırıcı MAX izni KALKTI — tavan artık `SKEmirTusuGorunumu.kaydiriciTavani` (bilinmeyen 0).
    "View/Main/Terminal/NewTerminalViewModel.swift": 1,  # alınabilir MAX
    "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift": 1,  # numpad MAX
}

# ── O3 izinleri — cevap gelmiş (gerçek 0) ya da kapı/hesap ─────────────────
IZIN_O3 = {
    "ViewModel/UserViewModel.swift": 1,                  # esyaAdedi: envanter OKUNDU, satır yok = 0
    "SK/Uyanis/SKUyanisGold.swift": 1,                   # GOLD ucu CEVAP verdi, satır yok = 0
    "ViewModel/RefinementViewModel.swift": 2,            # liste CEVABI içinde arama (gerçek 0)
    "ViewModel/AchievementsViewModel.swift": 1,          # hesap; progress okunduysa(envanter)
    "Components/Silkroad/BuyItemSheet.swift": 1,         # purseAmount → yeterlilik kapısı
    "View/Main/Terminal/NewTerminalViewModel.swift": 2,  # alınabilir MAX
    "Service/Ads/RewardedAdsRail.swift": 1,              # tören kapısı (Gold ARTARSA)
}
# BORÇ — liste YALNIZ AZALIR. 2026-10-08: Terminal iki kartı ödendi (O8:
# çift başına "yanıtlandı" bayrağı `baseOkundu/quoteOkundu`). Boş.
BORC_O3 = {}

O1_DESEN = re.compile(r"signalProgress\?\.(\w+)\s*\?\?\s*0(?:\.0+)?(?![\w.])")
O2_DESEN = re.compile(
    r"wallet\?\s*\.\s*(p1xBalance|usdBalance|marketAvailableBalance)\s*\?\?\s*(?:0(?:\.0+)?(?![\w.])|\"0\")")
O3_DESEN = re.compile(r"availableQuantity\s*\?\?\s*0(?![\w.])")


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def satir_no(metin, konum):
    return metin.count("\n", 0, konum) + 1


# O4 · `progress` nil dalı «—»: `….progress.map { … } ?? ZeroLaw.unknownTight` ya da `guard let p = a.progress else { return ZeroLaw.unknownTight }`
O4_YOKLUK = re.compile(r"\.progress\.map \{[^\n]*\}\s*\?\? ZeroLaw\.unknownTight\b"
                       r"|guard let \w+ = \w+\.progress else \{ return ZeroLaw\.unknownTight \}")

def oku(rel):
    return yorumsuz((UYG / rel).read_text(encoding="utf-8"))


def main():
    # ── VAKUM — desen sınavı (bilinen örnek yakalanır, masum susar) ────────
    if not O1_DESEN.search("sayac: signalVM.signalProgress?.currentStreak ?? 0,"):
        return vakum("O1 deseni bilinen kusuru yakalamıyor")
    if not O1_DESEN.search("let b = signalVM.signalProgress?.bestPeakAps ?? 0.0"):
        return vakum("O1 deseni Double sıfırı yakalamıyor")
    if O1_DESEN.search(".onChange(of: signalVM.signalProgress?.currentStreak ?? -1)"):
        return vakum("O1 deseni -1 tetik nöbetçisini de yakalıyor (fazla geniş)")
    if not O2_DESEN.search('P1XSymbol.dolar(userVM.wallet?.p1xBalance ?? "0", dil: d)'):
        return vakum("O2 deseni bilinen kusuru yakalamıyor")
    if not O2_DESEN.search("(Double(userVM.wallet?\n    .usdBalance ?? \"0\") ?? 0)"):
        return vakum("O2 deseni satır bölünmüş kusuru yakalamıyor")
    if O2_DESEN.search("P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: d)"):
        return vakum("O2 deseni düzeltilmiş biçimi de yakalıyor")
    if not O3_DESEN.search('"\\(x.first { $0.itemCode == c }?.availableQuantity ?? 0) \\(c)"'):
        return vakum("O3 deseni bilinen kusuru yakalamıyor")

    if not UYG.is_dir():
        return vakum("CryptoHighway ağacı yok — %s" % UYG)
    dosyalar = sorted(UYG.rglob("*.swift"))
    if len(dosyalar) < 400:
        return vakum("yalnız %d Swift dosyası görüldü — kök yanlış olabilir" % len(dosyalar))
    for rel in list(IZIN_O1) + list(IZIN_O2) + list(IZIN_O3) + list(BORC_O3):
        if not (UYG / rel).exists():
            return vakum("izinli dosya yok — %s (izin bayat; gerekçesiyle düşür)" % rel)

    ihlal = []
    o1_say = {}
    o2_say = {}
    o3_say = {}
    o1_n = o2_n = o3_n = 0
    for p in dosyalar:
        rel = str(p.relative_to(UYG))
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        satirlar = kod.split("\n")
        for m in O1_DESEN.finditer(kod):
            sn = satir_no(kod, m.start())
            if ".onChange(of:" in satirlar[sn - 1]:
                continue  # tetik, gösterim değil
            o1_n += 1
            alan = m.group(1)
            o1_say.setdefault(rel, {}).setdefault(alan, []).append(sn)
        for m in O2_DESEN.finditer(kod):
            o2_n += 1
            o2_say.setdefault(rel, []).append(satir_no(kod, m.start()))
        for m in O3_DESEN.finditer(kod):
            sn = satir_no(kod, m.start())
            if ".onChange(of:" in satirlar[sn - 1]:
                continue
            o3_n += 1
            o3_say.setdefault(rel, []).append(sn)

    # O1
    for rel, alanlar in sorted(o1_say.items()):
        for alan, sns in sorted(alanlar.items()):
            izin = IZIN_O1.get(rel, {}).get(alan, 0)
            if len(sns) != izin:
                ihlal.append("O1 %s:%s — `signalProgress?.%s ?? 0` %d yerde (izin %d): okunmamış ilerleme 0 basılmaz → `—`"
                             % (rel, ",".join(map(str, sns)), alan, len(sns), izin))
    for rel, alanlar in IZIN_O1.items():
        for alan, izin in alanlar.items():
            if not o1_say.get(rel, {}).get(alan):
                ihlal.append("O1 %s — izin bayat: `%s` artık yok (izni gerekçesiyle sil)" % (rel, alan))
    # O2
    for rel, sns in sorted(o2_say.items()):
        if len(sns) != IZIN_O2.get(rel, 0):
            ihlal.append("O2 %s:%s — cüzdan `?? 0` %d yerde (izin %d): okunmamış bakiye `P1XSymbol.dolar(String?)` → `—`"
                         % (rel, ",".join(map(str, sns)), len(sns), IZIN_O2.get(rel, 0)))
    for rel in IZIN_O2:
        if rel not in o2_say:
            ihlal.append("O2 %s — izin bayat (izni gerekçesiyle sil)" % rel)
    buy = oku("Components/Silkroad/BuyItemSheet.swift")
    if "guard userVM.wallet != nil else { return nil }" not in buy:
        ihlal.append("O2 BuyItemSheet — av mesafesi cüzdan okunmadan hesaplanıyor (tam fiyatı mesafe diye basar)")
    # O3
    beklenen_o3 = dict(IZIN_O3)
    for rel, n in BORC_O3.items():
        beklenen_o3[rel] = beklenen_o3.get(rel, 0) + n
    for rel, sns in sorted(o3_say.items()):
        if len(sns) > beklenen_o3.get(rel, 0):
            ihlal.append("O3 %s:%s — `availableQuantity ?? 0` %d yerde (izin %d): okunmamış envanter → `esyaAdedi` / `—`"
                         % (rel, ",".join(map(str, sns)), len(sns), beklenen_o3.get(rel, 0)))
        elif len(sns) < beklenen_o3.get(rel, 0):
            ihlal.append("O3 %s — izin/borç bayat: %d yerde, liste %d (listeyi aşağı çek)"
                         % (rel, len(sns), beklenen_o3.get(rel, 0)))
    for rel in beklenen_o3:
        if rel not in o3_say:
            ihlal.append("O3 %s — izin/borç bayat (listeden sil)" % rel)
    uvm = oku("ViewModel/UserViewModel.swift")
    m = re.search(r"func esyaAdedi\(_ kod: String\) -> Int\? \{(.*?)\n    \}", uvm, re.S)
    if not m:
        ihlal.append("O7 UserViewModel — `func esyaAdedi(_ kod: String) -> Int?` yok")
    else:
        g = m.group(1)
        if "return goldBakiyesi" not in g:
            ihlal.append("O7 esyaAdedi — GOLD tek kaynaktan (`goldBakiyesi`) okunmuyor")
        if "guard envanterTam else { return nil }" not in g:
            ihlal.append("O7 esyaAdedi — envanter okunmadan nil dönmüyor")
    # O8
    m = re.search(r"func fetchSingleItemOkuma\(itemId: String\)(.*?)\n    \}", uvm, re.S)
    if not m:
        ihlal.append("O8 UserViewModel — `fetchSingleItemOkuma` yok (okunamadı ile yok ayrılmıyor)")
    else:
        g = m.group(1)
        if "promise(.success((esya: nil, okundu: false)))" not in g:
            ihlal.append("O8 fetchSingleItemOkuma — hata `okundu: false` dönmüyor (okunamayan 0 sayılır)")
        if "promise(.success((esya: items.first, okundu: true)))" not in g:
            ihlal.append("O8 fetchSingleItemOkuma — cevap `okundu: true` dönmüyor")
    tvm = oku("View/Main/Terminal/NewTerminalViewModel.swift")
    for parca, ne in (("@Published var baseOkundu = false", "baseOkundu bayrağı yok"),
                      ("@Published var quoteOkundu = false", "quoteOkundu bayrağı yok"),
                      ("guard okundu else { return nil }", "adet okunmadan nil dönmüyor"),
                      ("baseOkundu = false\n        quoteOkundu = false", "çift değişince bayraklar sıfırlanmıyor")):
        if parca not in tvm:
            ihlal.append("O8 NewTerminalViewModel — " + ne)
    tv = oku("View/Main/Terminal/NewTerminalView.swift")
    for yan in ("base", "quote"):
        n = tv.count(".sink { vm.%sUserItem = $0.esya; vm.%sOkundu = $0.okundu }" % (yan, yan))
        if n != 2:
            ihlal.append("O8 NewTerminalView — `%sUserItem` iki yükleme yolunun %d/2'sinde okundu bayrağını yazıyor" % (yan, n))
    for rel in ("NewComponents/Terminal/TerminalCashCard.swift", "NewComponents/Terminal/TerminalMerchantsCard.swift"):
        if "adet.map { formattedQuantity($0, dil: AppLocale.paraDili) } ?? ZeroLaw.unknownTight" not in oku(rel):
            ihlal.append("O8 %s — okunmayan eşya adedi `—` basılmıyor" % rel)
    # O4
    model = oku("Model/Achievement.swift")
    if not re.search(r"let progress: Int\?", model):
        ihlal.append("O4 Achievement.progress `Int?` değil (bilinmeyen ilerleme 0 sayılıyor)")
    avm = oku("ViewModel/AchievementsViewModel.swift")
    prog = re.findall(r"^\s*progress:(.*)$", avm, re.M)
    okunduysa_yok = [p.strip() for p in prog if "okunduysa(" not in p]
    if not prog:
        ihlal.append("O4 AchievementsViewModel — `progress:` bulunamadı (VAKUM)")
    for p in okunduysa_yok:
        ihlal.append("O4 AchievementsViewModel — `progress: %s` okunduysa( kapısından geçmiyor" % p[:60])
    # #518: X311 (6a71fa757) iki dosyaya sayaç için ikinci bir `ZeroLaw.unknownTight` girdi → dosya çapında «var mı»
    # bakışı ilerleme dalının `—`yu kaybını örtüyordu (M35/M36 yaşıyordu). Bakış artık `progress` nil dalının kendisi.
    for rel in ("View/Main/Achievements/AchievementsView.swift", "Components/Profile/AchievementsTeaserCard.swift"):
        if not O4_YOKLUK.search(oku(rel)):
            ihlal.append("O4 %s — bilinmeyen ilerleme `—` basılmıyor" % rel)
    # O5
    hub = oku("View/Main/Streak/StreakHubView.swift")
    if hub.count("DurustSeri.gosterilecek(") != 1 or "private var okunanSeri: Int?" not in hub:
        ihlal.append("O5 StreakHubView — seri tek okuma noktasından (`okunanSeri: Int?`) okunmuyor (DurustSeri çağrısı %d)"
                     % hub.count("DurustSeri.gosterilecek("))
    if 'AppLocale.t("sk.m3.durum.soruluyor")' not in hub:
        ihlal.append("O5 StreakHubView — kahraman bilinmeyende `sk.m3.durum.soruluyor` sesi yok")
    if "Text(okunan != nil ? ZeroLaw.dayOne : ZeroLaw.unknownTight)" not in hub:
        ihlal.append("O5 StreakHubView — kahraman bilinmeyende `—` basmıyor")
    # O6
    pl = oku("Components/ParallelLanes/ParallelLanesReading.swift")
    if "guard m.bilinen else { return .bilinmiyor }" not in pl:
        ihlal.append("O6 ParallelLanesReading.rung — okunmayan ölçü `.bilinmiyor` okunmuyor")
    hk = oku("Components/ParallelLanes/HighWaterKaynak.swift")
    if not re.search(r"zincir: Int\?", hk):
        ihlal.append("O6 HighWaterKaynak.olculer — sunucu ölçüleri `Int?` değil")

    print("── taranan Swift dosyası: %d · O1 isabet %d (izin %d) · O2 isabet %d (izin %d) · O3 isabet %d (izin %d · borç %d)"
          % (len(dosyalar), o1_n, sum(sum(a.values()) for a in IZIN_O1.values()),
             o2_n, sum(IZIN_O2.values()), o3_n, sum(IZIN_O3.values()), sum(BORC_O3.values())))
    if ihlal:
        for i in ihlal:
            print("❌ " + i)
        print("🔴 OKUNAMAYAN SAYI 0 BASILIYOR — %d ihlal" % len(ihlal))
        return 1
    izin_n = sum(sum(a.values()) for a in IZIN_O1.values()) + sum(IZIN_O2.values()) + sum(IZIN_O3.values())
    print(f"✅ okunamayan sayı `—`, gerçek 0 ayrı ({len(dosyalar)} dosya · kapı izni {izin_n} · borç {sum(BORC_O3.values())})")
    return 0


sys.exit(main())
