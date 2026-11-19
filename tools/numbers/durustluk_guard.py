"""
DÜRÜSTLÜK NÖBETİ — Android dilimlerinin iOS'ta bulduğu 11 kusur
(dal `sk-durustluk`, 2026-10-01; kaynak RN `DURUM.md` › A-17 · A-18 · A-20 · A-22 · A-25)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Android dilimleri iOS'u kaynak alıp SUNUCUYA karşı ölçünce, iOS'un sunucunun
yollamadığı bir şekli beklediği ya da bildiği bir şeyi söylemediği on bir yer
çıktı. Hepsinin ortak şekli: "boş" ile "okuyamadım" ya da "bilmiyorum" ile
"sıfır" AYNI ŞEKLE sahipti — ekran bir iddiada bulunuyor, oyuncu yalanı
göremiyordu. Bu nöbet her düzeltmeyi SUNUCU KAYNAĞINDAN türetilmiş fikstürle
koşar: Server bir gün alanı değiştirirse fikstür de değişir ve nöbet söyler.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  D1  Manip durumu: Server `SkTokenLaunchDurumu` (BÜYÜK) → `SKEnstrumanDTO.durum`
      küçük rozet sözlüğüne iner; bilet kapısı ve piyasa kartı `durum` okur,
      `enstruman.status ==` karşılaştırması YOK.
  D2  İstatistik: Server `res.json(result)` zarfsız; `StatisticsResponse` iki
      biçimi de çözer.
  D3  Tally: Server `TallyOlayi` alanlarıyla (`at`sız) defter çözülür.
  D4  Rewards: hata + liste yok → hata hâli (boş durum çizilmez); `emptyState`
      yalnız `.bos` dalında.
  D5  Başarım tabanı: ilerleme VE tam envanter VE cüzdan; `UserViewModel`
      `envanterTam`ı bütün sayfalar okununca kurar; izleyici hazırlık kenarında koşar.
  D6  Sefer kırılımı: seri/sıralama `SeferCarpanMetni.carpan`; `/ 10_000` YOK;
      kırılım `SeferKirilimDogrulama.sunum` ile.
  D7  Clash listesi: `ClashOzet` alanları = Server `listClashes` `select`i;
      "SIRA SENDE" `ClashSiraSende.goster(vm.macGorunumleri[…])`.
  D8  Clash maç satırı: güç `ZeroLaw.reported(…)`, `?? 0` YOK.
  D9  Clash kuyruk yedeği: `kuyrukDurumu` sonucu `yedegiEsitle(inQueue:)`.
  D10 Clash hatası kendi kaynağıyla: `iste` başarıda `hataDefteri.basardi(kaynak)`,
      çıplak `hata = nil` YOK.
  D11 Order Hub aciliyet kartı: `settlementAt` gelince ≤48 sa'te açılır, yoksa
      karanlık (kart SÖKÜLMEZ — orkestra kararı; alanı Server ekler). Server'ın
      bugün alanı yollayıp yollamadığı BİLGİ satırıdır, kırmızı değil.
  D12 Rift hatası kendi kaynağıyla (H18, D10 emsali): `iste` başarıda yalnız
      `!sessiz` iken `hataDefteri.basardi(kaynak)`, çıplak `hata = nil` YOK;
      `hata` defterin `didSet`i dışında yazılmaz; tuşlu okumalar kaynağını taşır.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya yoksa, Server okunamazsa ya da swiftc çalışmazsa 2.
Mutasyon: `durustluk_mutasyon.py` (`SK_DURUSTLUK_KOK` ile kopya ağaca bakar).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = Path(os.environ.get("SK_DURUSTLUK_KOK", KOK / "CryptoHighway"))
PROBE = Path(__file__).resolve().parent / "durustluk_probe.swift"
# K6 · I-K6-5: `SeferCarpanMetni` tek biçimleyiciye (`SKSayi`) devreder; o ve
# bağımlıları kurum dosyasıdır, DAİMA gerçek ağaçtan okunur (mutasyon kopyası değil).
SAYI = [KOK / "CryptoHighway" / y for y in ("SK/Cekirdek/SKSayi.swift", "SK/Cekirdek/SKSanalDolar.swift",
                                            "Extensions&Enums/SymbolFormatting.swift", "Utils/BuyukHarf.swift",
                                            "Extensions&Enums/SureBirimi.swift")]   # iOS 4. dalga: süre birimi (KARAR 58 d)
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

DOSYALAR = {
    "piyasa": "SK/Servis/SKPiyasaServisi.swift",
    "parcalar": "SK/Bilesen/SKPiyasaParcalari.swift",
    "manipDizini": "SK/Ekranlar/Manipulation",
    "bilet": "SK/Ekranlar/Manipulation/SKManipBileti.swift",
    "piyasaKarti": "SK/Ekranlar/Manipulation/SKManipPiyasaKarti.swift",
    "istatistik": "Service/BackendService/StatisticsService.swift",
    "tally": "Components/Tally/TallyCekirdegi.swift",
    "tallyServis": "Service/BackendService/TallyService.swift",
    "odulVM": "ViewModel/RewardViewModel.swift",
    "odulEkran": "View/Main/Profile/ProfileSubViews/RewardsView.swift",
    "basarimVM": "ViewModel/AchievementsViewModel.swift",
    "kullaniciVM": "ViewModel/UserViewModel.swift",
    "izleyici": "Components/Animations/AchievementWatcher.swift",
    "seferCekirdek": "Components/LFAGame/Sefer/SeferCekirdegi.swift",
    "seferEkran": "Components/Sefer/SeferView.swift",
    "clashServis": "Service/BackendService/ClashService.swift",
    "clashVM": "ViewModel/ClashViewModel.swift",
    "riftVM": "ViewModel/RiftViewModel.swift",
    "clashLobi": "View/Main/Clash/ClashLobbyView.swift",
    "clashMac": "View/Main/Clash/ClashMatchView.swift",
    "emirServis": "Service/BackendService/OrdersService.swift",
    "zaman": "Components/Common/TimeWindowLabel.swift",
    "emirHub": "View/Main/OrderHubView.swift",
}

SUNUCU_DOSYALARI = {
    "sema": "prisma/schema.prisma",
    "manip": "src/features/sk-piyasa/manip.service.ts",
    "launchpad": "src/features/sk-piyasa/launchpad.rules.ts",
    "istKontrol": "src/features/statistics/statistics.controller.ts",
    "istServis": "src/features/statistics/statistics.service.ts",
    "tallyServis": "src/features/tally/tally.service.ts",
    "tallyKontrol": "src/features/tally/tally.controller.ts",
    "clashServis": "src/features/clash/clash.service.ts",
    "clashKontrol": "src/features/clash/clash.controller.ts",
    "emir": "src/features/orders/orders.service.ts",
    "sefer": "src/features/sefer/sefer.hesap.ts",
}


# Sunucu kökü tek kapıdan (`tools/ortak/sunucu_kok.py`, iOS-KOPRU-18): SK_SUNUCU_WORKTREE
# ya da CHW_SERVER verilmişse o kök (ikisi çelişirse çıkış 2), yoksa ev varsayılanı.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402


def _sunucu() -> Path:
    return ortak_kok("ev")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def blok(t: str, imza: str) -> str:
    """`imza`dan başlayan bloğun tamamı (süslü parantez dengesiyle)."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    derin = 0
    for k in range(j, len(t)):
        derin += {"{": 1, "}": -1}.get(t[k], 0)
        if derin == 0:
            return t[i:k + 1]
    return ""


def ts_arayuz(t: str, ad: str) -> list[tuple[str, str]]:
    """`export interface ad { … }` üst düzey alanları: (alan, tip)."""
    m = re.search(r"export interface " + re.escape(ad) + r"\s*\{(.*?)\n\}", t, flags=re.S)
    if not m:
        return []
    alanlar = []
    for satir in yorumsuz(m.group(1)).splitlines():
        a = re.match(r"^  (\w+)\??:\s*(.+?);?\s*$", satir)
        if a:
            alanlar.append((a.group(1), a.group(2)))
    return alanlar


def ts_deger(tip: str, ozel: dict[str, object]):
    tip = tip.strip()
    if tip in ozel:
        return ozel[tip]
    if re.search(r"\|\s*null\s*$", tip):
        return None
    if tip.endswith("[]"):
        ic = tip[:-2]
        return [ozel[ic]] if ic in ozel else ([1] if ic == "number" else [])
    if tip == "string":
        return "x"
    if tip == "number":
        return 1
    if tip == "boolean":
        return True
    lit = re.match(r"^'([^']*)'", tip)
    return lit.group(1) if lit else "x"


def fikstur(s: dict[str, str], kirmizi: list[str]) -> dict:
    f: dict = {}
    # D1 — Prisma enum'u + enstrüman kartı arayüzü.
    enum = re.search(r"enum SkTokenLaunchDurumu\s*\{([^}]*)\}", s["sema"])
    degerler = re.findall(r"\b([A-Z_]+)\b", enum.group(1)) if enum else []
    kart = ts_arayuz(s["manip"], "EnstrumanKarti")
    if not degerler or not kart:
        kirmizi.append("D1 ÖLÇÜLEMEDİ: Server `SkTokenLaunchDurumu` ya da `EnstrumanKarti` okunamadı")
    f["enstrumanlar"] = {
        v: {a: ts_deger(tip, {"SkTokenLaunchDurumu": v}) for a, tip in kart} for v in degerler
    }
    # D2 — servis dönüşünün anahtarları; değerler `statistics.types` şeklinde.
    ret = re.search(r"return \{ (daily, weekly, monthly, allTime, sealed) \};", s["istServis"])
    if not ret:
        kirmizi.append("D2 ÖLÇÜLEMEDİ: `statistics.service` dönüş anahtarları değişti — fikstür yeniden kurulmalı")
    donem = lambda p: {"periodType": p, "bestRanks": [{"periodStart": "2026-09-01T00:00:00.000Z", "rank": 3, "score": "1200"}]}
    f["istatistikCiplak"] = {
        "daily": donem("DAILY"), "weekly": donem("WEEKLY"), "monthly": donem("MONTHLY"),
        "allTime": {"periodType": "ALL_TIME", "rank": None, "score": None},
        "sealed": [{"periodType": "WEEKLY", "periodStart": "2026-09-21T00:00:00.000Z", "rank": 2,
                    "score": "900", "sealedAt": "2026-09-28T00:05:00.000Z"}],
    }
    # D3 — Tally arayüzleri; denetleyici `{ data: durum }` yollar.
    olay = {a: ts_deger(t, {"TallyFamily": "CHAIN"}) for a, t in ts_arayuz(s["tallyServis"], "TallyOlayi")}
    nisan = {a: ts_deger(t, {}) for a, t in ts_arayuz(s["tallyServis"], "TallyNisani")}
    okuma = {a: ts_deger(t, {"TallyOlayi": olay, "TallyNisani": nisan})
             for a, t in ts_arayuz(s["tallyServis"], "TallyOkuma")}
    if not olay or not okuma or "{ data: durum }" not in s["tallyKontrol"]:
        kirmizi.append("D3 ÖLÇÜLEMEDİ: Server `TallyOlayi`/`TallyOkuma` ya da `{ data: durum }` okunamadı")
    f["tallyZarfli"] = {"data": okuma}
    # D7 — `listClashes` select'i + Prisma `Clash` tipleri; denetleyici `{ data: … }`.
    sec = re.search(r"export async function listClashes[\s\S]*?select:\s*\{([^}]*)\}", s["clashServis"])
    alanlar = re.findall(r"(\w+):\s*true", sec.group(1)) if sec else []
    model = re.search(r"model Clash \{([^}]*)\}", s["sema"])
    tipler = dict(re.findall(r"^\s*(\w+)\s+(\w+\??)", model.group(1), flags=re.M)) if model else {}
    if not alanlar or not tipler or "data: await listClashes(" not in s["clashKontrol"]:
        kirmizi.append("D7 ÖLÇÜLEMEDİ: Server `listClashes` select'i / `Clash` modeli / zarf okunamadı")
    ornek = {"id": "c1", "status": "ACTIVE"}
    satir = {a: ornek.get(a, 2 if tipler.get(a, "").startswith("Int") else "u-" + a) for a in alanlar}
    f["clashListe"] = {"data": [satir]}
    f["_clashAlanlari"] = alanlar
    # D6 — Server çarpan aralığı.
    def sabit(ad: str) -> int:
        m = re.search(r"export const " + ad + r"\s*=\s*([\d_]+);", s["sefer"])
        return int(m.group(1).replace("_", "")) if m else 0
    f["seriTavan"] = sabit("SERI_YUZ_TAVAN")
    f["yuzBolen"] = sabit("YUZ_BOLEN")
    sir = blok(s["sefer"], "export function siralamaYuzu(")
    f["siralamaDegerleri"] = sorted({int(x) for x in re.findall(r"return (\d+);", sir)} | {sabit("SIRALAMA_YUZ_TAVAN")})
    # D11 — `OrderStandings` üst düzey alanları (settlementAt'i probe ekler/çıkarır).
    f["emirStandings"] = {a: ts_deger(t, {}) for a, t in ts_arayuz(s["emir"], "OrderStandings")}
    if "available" not in f["emirStandings"]:
        kirmizi.append("D11 ÖLÇÜLEMEDİ: Server `OrderStandings` arayüzü okunamadı")
    # Rozet sözlüğü (iOS) — D1 eşlemesinin hedefi.
    return f


def statik(k: dict[str, str], ham: dict[str, str], f: dict, kirmizi: list[str]) -> None:
    # D1
    bilet = blok(k["bilet"], "private var kapaliSebebi")
    if 'enstruman.durum == "expired"' not in bilet:
        kirmizi.append("D1 BİLET KAPISI: `kapaliSebebi` `enstruman.durum == \"expired\"` okumuyor")
    if "SKTokenDurumRozeti(durum: enstruman.durum)" not in k["piyasaKarti"]:
        kirmizi.append("D1 ROZET: piyasa kartı `enstruman.durum` çizmiyor")
    for p in sorted((KAYNAK / DOSYALAR["manipDizini"]).glob("*.swift")):
        if re.search(r"enstruman\.status\s*[!=]=", yorumsuz(p.read_text(encoding="utf-8"))):
            kirmizi.append(f"D1 HAM DURUM: {p.name} `enstruman.status` ile karşılaştırıyor (Server harfi BÜYÜK)")
    # D4
    ekran = k["odulEkran"]
    if "RewardsHali.sec(" not in ekran:
        kirmizi.append("D4 HÂL SEÇİMİ YOK: RewardsView `RewardsHali.sec(` çağırmıyor")
    bos_dal = re.search(r"case \.bos:\s*emptyState\b", ekran)
    if not bos_dal or len(re.findall(r"\bemptyState\b(?!\s*:)", ekran)) != 1:
        kirmizi.append("D4 BOŞ İDDİA: `emptyState` yalnız `case .bos:` dalında çizilmeli")
    if not re.search(r"case \.hata\(let \w+\):\s*okunamadi\(", ekran):
        kirmizi.append("D4 HATA HÂLİ: `case .hata` `okunamadi(…)` çizmiyor")
    # D5
    rc = blok(k["basarimVM"], "func recompute(")
    kapi = re.search(r"let hasData = AchievementVeriKapisi\.hazir\(([^)]*)\)", rc)
    beklenen = ["ilerleme: signalVM.signalProgress != nil", "envanter: userVM.envanterTam", "cuzdan: userVM.wallet != nil"]
    if not kapi or any(b not in " ".join(kapi.group(1).split()) for b in beklenen):
        kirmizi.append("D5 TABAN KAPISI: `hasData` üç kaynağı (`signalProgress` · `envanterTam` · `wallet`) birlikte okumuyor")
    gu = blok(k["kullaniciVM"], "func getUserItems(")
    if not re.search(r"receiveValue:.*?if itemId == nil \{ self\?\.envanterTam = true \}", gu, flags=re.S):
        kirmizi.append("D5 ENVANTER BAYRAĞI: `getUserItems` başarıda `envanterTam = true` kurmuyor")
    if not re.search(r"\.onChange\(of: veriHazir\)", k["izleyici"]) or "AchievementVeriKapisi.hazir(" not in k["izleyici"]:
        kirmizi.append("D5 KENAR: AchievementWatcher hazırlık kenarında (`veriHazir`) koşmuyor")
    # D6
    kb = blok(k["seferEkran"], "private func kirilimBlogu(")
    if "SeferKirilimDogrulama.sunum(" not in kb:
        kirmizi.append("D6 TUTARLILIK: kırılım `SeferKirilimDogrulama.sunum` ile seçilmiyor")
    for alan in ("seriYuz", "siralamaYuz"):
        # K6 · KARAR 52 b: çarpan dili taşır (dilsiz `carpan(_:)` deprecated).
        if f"SeferCarpanMetni.carpan(k.{alan}, dil: AppLocale.paraDili)" not in kb:
            kirmizi.append(f"D6 ÇARPAN: `{alan}` `SeferCarpanMetni.carpan` ile yazılmıyor")
    if re.search(r"/\s*10_?000\b", k["seferEkran"]):
        kirmizi.append("D6 %0: SeferView'da `/ 10_000` bölmesi var (yüz tabanlı çarpanı sıfırlar)")
    # D7
    if "private struct ClashListResponse: Decodable { let data: [ClashOzet] }" not in k["clashServis"]:
        kirmizi.append("D7 LİSTE ŞEKLİ: `GET /clashes` `[ClashOzet]` diye çözülmüyor")
    ozet = blok(k["clashServis"], "struct ClashOzet")
    ios_alan = re.findall(r"let (\w+):", ozet)
    if sorted(ios_alan) != sorted(f.get("_clashAlanlari", [])):
        kirmizi.append(f"D7 ALAN AYNASI: ClashOzet {sorted(ios_alan)} ≠ Server select {sorted(f.get('_clashAlanlari', []))}")
    if "ClashSiraSende.goster(vm.macGorunumleri[m.id])" not in k["clashLobi"] or re.search(r"\bm\.youSubmitted\b", k["clashLobi"]):
        kirmizi.append("D7 SIRA SENDE: lobi `ClashSiraSende.goster(vm.macGorunumleri[m.id])` okumuyor")
    fam = blok(k["clashVM"], "func fetchAktifMaclar(")
    if "ClashService.shared.view(id: m.id" not in fam or "macGorunumleri[m.id] = v" not in fam:
        kirmizi.append("D7 GÖRÜNÜM: `fetchAktifMaclar` listedeki maçların görünümünü okumuyor")
    # D8
    if re.search(r"\?\?\s*0\b", k["clashMac"]):
        kirmizi.append("D8 ZEROLAW: ClashMatchView'da `?? 0` var (yokluk sıfır gibi görünür)")
    if "ZeroLaw.reported(vm.kart($0.cardKey)?.power)" not in blok(k["clashMac"], "private func satir("):
        kirmizi.append("D8 ZEROLAW: maç satırı gücü `ZeroLaw.reported(…)` ile yazmıyor")
    # D9
    kd = blok(k["clashVM"], "func kuyrukDurumu(")
    if "self?.yedegiEsitle(inQueue: q.inQueue)" not in kd:
        kirmizi.append("D9 YEDEK: `kuyrukDurumu` sonucu yedeği sunucunun `inQueue`suna eşitlemiyor")
    ye = blok(k["clashVM"], "private func yedegiEsitle(")
    if "ClashKuyrukYedegi.karar(inQueue: inQueue, kurulu: yedekTimer != nil)" not in ye or ".kur: kuyrukBasla()" not in ye:
        kirmizi.append("D9 YEDEK: `yedegiEsitle` `ClashKuyrukYedegi.karar` ile kurmuyor")
    # D10
    ist = blok(k["clashVM"], "private func iste<T>(")
    if "self?.hataDefteri.basardi(kaynak)" not in ist or re.search(r"\bhata\s*=\s*nil\b", ist):
        kirmizi.append("D10 HATA KAYNAĞI: `iste` başarıda hatayı kaynağına bakmadan siliyor")
    if re.search(r"(?<![\w.])(self\??\.)?hata\s*=(?!=)", re.sub(r"didSet \{ hata = hataDefteri\.metin \}", "", k["clashVM"])):
        kirmizi.append("D10 HATA KAYNAĞI: `hata` defter dışından yazılıyor")
    # D12 — Rift (H18): D10'un aynı sınıfı.
    rist = blok(k["riftVM"], "private func iste<T>(")
    if not re.search(r"if !sessiz, let kaynak \{ self\?\.hataDefteri\.basardi\(kaynak\) \}", rist) \
            or re.search(r"\bhata\s*=\s*nil\b", rist):
        kirmizi.append("D12 HATA KAYNAĞI: Rift `iste` başarıda hatayı kaynağına bakmadan (ya da sessiz başarıda) siliyor")
    if re.search(r"(?<![\w.])(self\??\.)?hata(Kaynagi)?\s*=(?!=)", re.sub(r"didSet \{ hata = hataDefteri\.metin \}", "", k["riftVM"])):
        kirmizi.append("D12 HATA KAYNAĞI: Rift `hata` defter dışından yazılıyor")
    for imza, kay in (("func durumOku(", ".durum"), ("func ayril(", ".ayril"), ("func basla(", ".basla"), ("func kaz(", ".kaz")):
        if f"kaynak: {kay})" not in blok(k["riftVM"], imza):
            kirmizi.append(f"D12 HATA KAYNAĞI: Rift `{imza[5:-1]}` isteği `kaynak: {kay}` taşımıyor (hatası defterde sahipsiz)")
    for imza in ("func odaKur(",):
        ok = blok(k["riftVM"], imza)
        if ok.count("hataDefteri.basardi(.giris)") != 2:
            kirmizi.append("D12 GİRİŞ: `odaKur` başarı ve 409 kurtarma yolu yalnız `.giris`i kaldırmıyor")
    # D11
    hub = k["emirHub"]
    if not re.search(r"let settlementAt = s\.settlementAt,\s*let closesIn = convergenceClosingWindow\(settlementAt\),[\s\S]{0,200}?OrderConvergenceUrgencyCard\(", hub):
        kirmizi.append("D11 KART KAPISI: aciliyet kartı `settlementAt` → `convergenceClosingWindow` zincirine bağlı değil (kart SÖKÜLMEZ)")


def probe_kos(k: dict[str, str], f: dict) -> tuple[bool, str]:
    parcalar = []
    istenen = [
        ("piyasa", "struct SKEnstrumanDTO"), ("piyasa", "enum SKEnstrumanDurumu"),
        ("istatistik", "struct UserLeaderboardStatistics"), ("istatistik", "struct SealedRankEntry"),
        ("istatistik", "struct PeriodBestRanks"), ("istatistik", "struct UserPastRankEntry"),
        ("istatistik", "struct AllTimeRankInfo"), ("istatistik", "struct StatisticsResponse"),
        ("tally", "struct TallyOlayi"), ("tally", "struct TallySigilKaydi"), ("tally", "struct TallyDefteri"),
        ("tallyServis", "struct TallyDefteriResponse"),
        ("odulVM", "enum RewardsHali"), ("basarimVM", "enum AchievementVeriKapisi"),
        ("seferCekirdek", "struct SeferKirilimi"), ("seferCekirdek", "enum SeferKirilimDogrulama"),
        ("seferCekirdek", "enum SeferCarpanMetni"),
        ("clashServis", "struct ClashPlay"), ("clashServis", "struct ClashField"), ("clashServis", "struct ClashView"),
        ("clashServis", "struct ClashOzet"), ("clashServis", "enum ClashSiraSende"),
        ("clashVM", "enum ClashKuyrukYedegi"), ("clashVM", "struct ClashHataDefteri"),
        ("riftVM", "struct RiftHataDefteri"),
        ("emirServis", "struct OrderStandingDTO"), ("emirServis", "struct OrderMeDTO"),
        ("emirServis", "struct OrderFeedItemDTO"), ("emirServis", "struct OrderVanguardItemDTO"),
        ("emirServis", "struct OrderLastWinDTO"), ("emirServis", "struct OrderStandingsData"),
        ("emirServis", "struct OrderStandingsResponse"),
        ("zaman", "enum TimeWindow"),
    ]
    for dosya, imza in istenen:
        b = blok(k[dosya], imza)
        if not b:
            return False, f"blok yok: {DOSYALAR[dosya]} › `{imza}`"
        parcalar.append(b)
    pencere = blok(k["emirHub"], "private func convergenceClosingWindow(")
    if not pencere:
        return False, "blok yok: OrderHubView › `convergenceClosingWindow`"
    parcalar.append(pencere.replace("private func", "func", 1))
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-durustluk-") as d:
        kaynak = Path(d) / "Sokulen.swift"
        kaynak.write_text("import Foundation\n\n" + "\n\n".join(parcalar) + "\n", encoding="utf-8")
        fj = Path(d) / "fikstur.json"
        fj.write_text(json.dumps(f), encoding="utf-8")
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kaynak), *map(str, SAYI), str(PROBE),
                                "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=300)
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ("; ".join(hatalar[:3]) or derle.stderr.strip()[-300:])
        kos = subprocess.run([str(cikti), str(fj)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 40:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-300:])
    return True, f"{m.group(1)} iddia"


def main() -> int:
    k: dict[str, str] = {}
    ham: dict[str, str] = {}
    for ad, rel in DOSYALAR.items():
        p = KAYNAK / rel
        if ad == "manipDizini":
            if not p.is_dir():
                print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
                return 2
            continue
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
        ham[ad] = p.read_text(encoding="utf-8")
        k[ad] = yorumsuz(ham[ad])
    if not PROBE.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: {PROBE} yok")
        return 2
    sunucu = _sunucu()
    s: dict[str, str] = {}
    for ad, rel in SUNUCU_DOSYALARI.items():
        p = sunucu / rel
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası yok: {p}")
            return 2
        s[ad] = p.read_text(encoding="utf-8")

    kirmizi: list[str] = []
    f = fikstur(s, kirmizi)
    rozet = blok(k["parcalar"], "static func rozet(")
    # `ON THE CURVE` (`bonding`) rozetin `default:` dalıdır; anahtarından okunur.
    varsayilan = re.search(r'default:.*?"sk\.m3\.piyasa\.durum\.(\w+)"', rozet)
    f["rozetSozlugu"] = re.findall(r'case "(\w+)":', rozet) + ([varsayilan.group(1)] if varsayilan else [])
    launch = re.search(r"export type TokenStatus = ([^\n]+)", s["launchpad"])
    for d in re.findall(r"'(\w+)'", launch.group(1) if launch else ""):
        if d not in f["rozetSozlugu"]:
            kirmizi.append(f"D1 ROZET SÖZLÜĞÜ: Server lansman durumu '{d}' iOS rozetinde yok")
    statik(k, ham, f, kirmizi)
    ok, olcum = probe_kos(k, f)
    if not ok:
        kirmizi.append(f"PROBE: {olcum}")
    yollanan = "settlementAt" in yorumsuz(s["emir"])
    bilgi = ("Server `settlementAt` YOLLUYOR" if yollanan
             else "Server `OrderStandings` `settlementAt` YOLLAMIYOR → kart karanlık (ayrı Server işi)")
    if kirmizi:
        print(f"🔴 DÜRÜSTLÜK: {len(kirmizi)} ihlal")
        for x in kirmizi:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ DÜRÜSTLÜK: D1–D12 · {olcum} · Server {sunucu.name} · D11 bilgi: {bilgi}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
