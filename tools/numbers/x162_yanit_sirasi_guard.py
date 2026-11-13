#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X162: uçuştaki ESKİ yanıt son hâl olmaz (yenileme sırası)

X157 rol taraması: Arcade · Event yenilemesi `yenilemeSurada` kapısıyla uçuşta gelen `sk:*` karesini ATIYORDU (değişiklikten
önce çıkmış yanıt son hâl oluyordu); `gir()`/`al()` kapıyı atlayıp ikinci okumayı çıkarıyor, geç dönen eski yanıt yenisini
eziyordu. Signal pozisyonları + LeaderBoard ilk sayfası `guard !isLoading…` ile `forceRefresh`i (game action · canlı sıralama
sinyali · tahta değişimi) atıyordu; Signal yanıtı istekten SONRA gelen WS PnL'sini eziyordu.
Kural: her istek numara alır, yalnız o alanda EN SON çıkan isteğin yanıtı (başarı da düşüş de) yazar; uçuşta gelen sinyal
biriktirilir (uçuş bitince bir tur daha); istek çıktıktan sonra gelen canlı değer yanıtla ezilmez.

  D  ÇEKİRDEK (swiftc) — `SKYanitSirasi` + `SKYenilemeKapisi` sınavı (`x162_yanit_sirasi_probe.swift`), hepsi tutar.
  E  GERÇEK KOD (swiftc) — `SKEventServisi.swift` sahte ağla (`x162_event_probe*.swift`): kare · al · dusus senaryoları,
     geciktirilmiş eski yanıt son hâl olmaz (entries 2, baglanti hazir). Taban kodda 1 · 1 · offline.
     Aynı yolla (`x162_probe_ag.swift` + `x162_probe/*`, kaynak her koşuda depodan okunur): Royale (bitis DONE · ayril
     masa yok) · StoreItems okuma yarısı (filtre B) · Order (force X,Y · iptal Y · sekme F1) · Clash + gerçek modeller
     (eslesme kuyrukta değil · tur 4) · DM kutusu + dünya + DM sohbeti (okunmamış 1 · m1,m2 · m1,m2).
     İniş 2 (X162b): Tally (çekim sonrası defter d2) · MyOrders (force X,Y · geri çekilen emir gelmez: Y) · Friends
     (kabul sonrası arkadaşlar f1,r1 · istekler boş).
  A  ARCADE — kare kapısı `kapi.iste()` + biriken tur döngüsü; her alan yazımı (liste ×2 · girisler · tahta · sonuc ·
     acik ×2) kendi numarasıyla; `sec` uçuştaki giriş okumasını geçersiz kılar; `kapat` kapıyı sıfırlar.
  V  EVENT — aynı kapı + liste ×2 · pozisyonlar · sonuclar numaralı; `kapat` kapıyı sıfırlar.
  S  SIGNAL — `forceRefresh` uçuşta atılmaz; iki sink kolu yalnız son numarayla yazar; WS PnL damgası + `canliKalir`.
  L  LEADERBOARD — `forceRefresh` uçuşta atılmaz; ilk sayfa iki kolu son numarayla; `loadMore` nesil kapısı (iki kol).
  R  ROL — `yenilemeSurada` kapısı uygulamada yok (sinyali atan eski desen geri gelmez).
  K  KAPSAM — X162 rol taramasının onardığı her okuma (Royale · Arena · LSA · LFK · Coin · Launch · Manipulation ·
     ÖRS · İlerleme · Ders oynatıcı · Clash · DM · Store · Friends · Order · MyOrders · Trade · Caravan · Tally ·
     PnlStats · Quest · HighwayPass · DailyChallenge · DailyReturn · Reforge · FightArena · Orders · VIP · LiveEvents ·
     Identity · UserItems/GOLD · Signal ilerleme): fonksiyon başına `basla` / `sonNo` / `yazar` sayısı TABLODA yazılı
     olana eşit (numarasız yeni yazım yolu ya da düşen kapı = 🔴).
  G  UÇUŞTA ATILMAZ — `forceRefresh`/`force`/`zorla` kapıları (`guard !yukleniyor || force …`) ve Order'ın sekme
     sorgusu; iptal edilen emir (Order · MyOrders) eski yanıtla geri gelmez; WS canlı dürtüleri (Clash `matched`,
     LiveEvents canlı sıralama, DM canlı mesaj/okundu) uçuştaki REST'i geçersiz kılar; Arena kuyruk yanıtı düello
     sürerken yazmaz.
  H  SOHBET — dünya ve DM geçmişi `gecmisBirlestir`den geçer (geçmiş uçarken gelen canlı mesaj silinmez).
  V1 VAKUM — kaynaklar okunur, probe'lar derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/x162_yanit_sirasi_guard.py
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

# `SK_X162_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_X162_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SIRA = UYG / "SK" / "Cekirdek" / "SKYanitSirasi.swift"
ARCADE = UYG / "SK" / "Servis" / "SKArcadeSalonServisi.swift"
EVENT = UYG / "SK" / "Servis" / "SKEventServisi.swift"
SIGNAL = UYG / "ViewModel" / "SignalViewModel.swift"
LIDER = UYG / "ViewModel" / "LeaderBoardViewModel.swift"
ARAC = Path(__file__).resolve().parent
SIRA_PROBE = ARAC / "x162_yanit_sirasi_probe.swift"
EVENT_PROBE = ARAC / "x162_event_probe.swift"
EVENT_STUB = ARAC / "x162_event_probe_stub.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
PROBE_AG = ARAC / "x162_probe_ag.swift"
PROBE_DIR = ARAC / "x162_probe"

# (ad, [(kaynak, {son: …} | {kes_bas, kes_son})], [probe dosyaları], {senaryo: beklenen alt küme})
GERCEK = [
    ("royale", [("SK/Arena/SKArenaRoyaleViewModel.swift", {}),
                ("SK/Arena/SKArenaService.swift", {"son": "enum SKArenaHatasi: Error, Equatable {"})],
     ["royale_stub.swift", "royale_probe.swift"], {"bitis": {"durum": "DONE"}, "ayril": {"masa": "-"}}),
    ("store", [("ViewModel/StoreItemsViewModel.swift", {"kes_bas": "    // MARK: - Mutations\n",
                                                         "kes_son": "    private static func dedup<"})],
     ["store_stub.swift", "store_probe.swift"], {"": {"son": "b1", "filtre": "B", "yukleniyor": False}}),
    ("order", [("ViewModel/OrderViewModel.swift", {})], ["order_stub.swift", "order_probe.swift"],
     {"force": {"son": "X,Y", "yukleniyor": False}, "iptal": {"son": "Y"}, "sekme": {"son": "F1", "yukleniyor": False}}),
    ("clash", [("ViewModel/ClashViewModel.swift", {}),
               ("Service/BackendService/ClashService.swift", {"son": "final class ClashService {"})],
     ["clash_stub.swift", "clash_probe.swift"], {"eslesme": {"kuyrukta": False, "eslesen": "c1"}, "tur": {"tur": 4}}),
    ("sohbet", [("ViewModel/DmInboxViewModel.swift", {}), ("ViewModel/ChatViewModel.swift", {}),
                ("ViewModel/DirectMessageViewModel.swift", {}),
                ("Service/BackendService/DmThreadsService.swift", {"son": "final class DmThreadsService {"})],
     ["sohbet_stub.swift", "sohbet_probe.swift"],
     {"kutu": {"okunmamis": 1}, "dunya": {"mesajlar": "m1,m2"}, "dm": {"mesajlar": "m1,m2"}}),
    # İniş 2 (X162b): çekim/kabul/geri çekme sonrası zorla okuma uçuştaki eski okumayla atılmaz ve eski yanıt son hâl olmaz.
    ("tally", [("Components/Tally/TallyViewModel.swift", {})], ["tally_stub.swift", "tally_probe.swift"],
     {"cekim": {"defter": "d2", "okunuyor": False}}),
    ("myorders", [("ViewModel/MyOrdersViewModel.swift", {})], ["myorders_stub.swift", "myorders_probe.swift"],
     {"force": {"son": "X,Y", "yukleniyor": False}, "iptal": {"son": "Y"}}),
    ("friends", [("ViewModel/FriendsViewModel.swift", {})], ["friends_stub.swift", "friends_probe.swift"],
     {"kabul": {"arkadaslar": "f1,r1", "istekler": ""}}),
]

SIRA_VAKA = 22

# dosya | fonksiyon | basla sonNo yazar — X162 rol taramasının onardığı her okuma (yorumsuz gövdede sayılır;
# aynı adlı fonksiyonlar toplanır). Sayı değişirse tablo AYNI commit'te gerekçesiyle güncellenir.
KAPSAM = """
    Components/Tally/TallyViewModel.swift | oku | 1 0 2
    SK/Arena/SKArenaRoyaleViewModel.swift | ayril | 2 0 1
    SK/Arena/SKArenaRoyaleViewModel.swift | durumuOku | 1 0 2
    SK/Arena/SKArenaRoyaleViewModel.swift | eylem | 2 0 2
    SK/Arena/SKArenaRoyaleViewModel.swift | katil | 1 0 1
    SK/Arena/SKArenaRoyaleViewModel.swift | lobiyeDon | 1 0 0
    SK/Arena/SKArenaRoyaleViewModel.swift | royaleyiOku | 1 0 1
    SK/Arena/SKArenaRoyaleViewModel.swift | tikOku | 1 0 1
    SK/Arena/SKArenaRoyaleViewModel.swift | yenile | 1 0 2
    SK/Arena/SKArenaViewModel.swift | bitir | 1 0 0
    SK/Arena/SKArenaViewModel.swift | duelloyuOku | 1 0 2
    SK/Arena/SKArenaViewModel.swift | eylem | 2 0 2
    SK/Arena/SKArenaViewModel.swift | kuyrugaGir | 1 0 1
    SK/Arena/SKArenaViewModel.swift | kuyruguOku | 1 0 2
    SK/Arena/SKArenaViewModel.swift | kuyruktanCik | 1 0 0
    SK/Arena/SKArenaViewModel.swift | tikOku | 1 0 1
    SK/Arena/SKArenaViewModel.swift | yenile | 4 0 5
    SK/Coin/SKCoinServisi.swift | defterleriTazele | 1 0 1
    SK/Coin/SKCoinServisi.swift | eldeleriTazele | 1 0 1
    SK/Coin/SKCoinServisi.swift | kasaTakasi | 1 0 0
    SK/Coin/SKCoinServisi.swift | tarihceDevami | 0 1 1
    SK/Coin/SKCoinServisi.swift | tarihceyiTazele | 1 0 2
    SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift | detayOku | 1 0 1
    SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift | lansmanAc | 2 0 1
    SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift | yenile | 1 0 1
    SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift | yenileHemen | 1 0 1
    SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift | yukle | 1 0 2
    SK/Ekranlar/Manipulation/SKManipulationEkrani.swift | boardOku | 1 0 2
    SK/Ekranlar/Manipulation/SKManipulationEkrani.swift | seciliyiOku | 1 0 5
    SK/Ekranlar/Manipulation/SKManipulationEkrani.swift | yenile | 1 0 1
    SK/Ekranlar/Manipulation/SKManipulationEkrani.swift | yukle | 2 0 3
    SK/Ekranlar/Manipulation/SKManipulationEkrani.swift | yukleSonrasi | 2 0 2
    SK/Lfk/SKLfkViewModel.swift | demirci | 1 0 0
    SK/Lfk/SKLfkViewModel.swift | tak | 1 0 0
    SK/Lfk/SKLfkViewModel.swift | yenile | 2 0 3
    SK/Lsa/SKLsaViewModel.swift | baslat | 1 0 0
    SK/Lsa/SKLsaViewModel.swift | bitir | 1 0 0
    SK/Lsa/SKLsaViewModel.swift | eylem | 2 0 2
    SK/Lsa/SKLsaViewModel.swift | gucKullan | 1 0 0
    SK/Lsa/SKLsaViewModel.swift | sonucuOku | 1 0 1
    SK/Lsa/SKLsaViewModel.swift | wsKapanis | 1 0 1
    SK/Lsa/SKLsaViewModel.swift | yenile | 3 0 4
    SK/Ors/SKOrsServisi.swift | vur | 1 0 0
    SK/Ors/SKOrsServisi.swift | yukle | 3 0 4
    SK/Servis/SKArcadeSalonServisi.swift | acikGirisiOku | 1 0 1
    SK/Servis/SKArcadeSalonServisi.swift | gir | 1 0 1
    SK/Servis/SKArcadeSalonServisi.swift | girisleriOku | 1 0 1
    SK/Servis/SKArcadeSalonServisi.swift | sec | 1 0 0
    SK/Servis/SKArcadeSalonServisi.swift | sonuclariOku | 1 0 1
    SK/Servis/SKArcadeSalonServisi.swift | tahtayiOku | 1 0 1
    SK/Servis/SKArcadeSalonServisi.swift | yenile | 1 0 2
    SK/Servis/SKEventServisi.swift | pozisyonlariOku | 1 0 1
    SK/Servis/SKEventServisi.swift | sonuclariOku | 1 0 1
    SK/Servis/SKEventServisi.swift | yenile | 1 0 2
    SK/Servis/SKIlerlemeServisi.swift | yenile | 1 0 1
    SK/Train/SKDersOynatici.swift | tazele | 1 0 2
    ViewModel/CaravanViewModel.swift | getCurrentCaravanRotation | 1 0 2
    ViewModel/CaravanViewModel.swift | loadMoreCaravanRotation | 0 1 2
    ViewModel/ClashViewModel.swift | durtuGeldi | 1 0 0
    ViewModel/ClashViewModel.swift | fetchAktifMaclar | 2 0 2
    ViewModel/ClashViewModel.swift | fetchLadder | 1 0 1
    ViewModel/ClashViewModel.swift | fetchView | 1 0 1
    ViewModel/ClashViewModel.swift | kuyrukDurumu | 1 0 1
    ViewModel/ClashViewModel.swift | kuyruktanCik | 1 0 0
    ViewModel/DailyChallengeViewModel.swift | fetchStatus | 1 0 1
    ViewModel/DailyChallengeViewModel.swift | fetchToday | 1 0 2
    ViewModel/DailyReturnViewModel.swift | apply | 1 0 0
    ViewModel/DailyReturnViewModel.swift | fetch | 1 0 1
    ViewModel/DmInboxViewModel.swift | canliMesaj | 0 1 0
    ViewModel/DmInboxViewModel.swift | fetch | 1 0 2
    ViewModel/DmInboxViewModel.swift | markRead | 0 1 0
    ViewModel/FightArenaViewModel.swift | fetch | 1 0 2
    ViewModel/FriendsViewModel.swift | loadFirstPage | 1 0 2
    ViewModel/FriendsViewModel.swift | loadMore | 0 1 2
    ViewModel/FriendsViewModel.swift | loadRequestFirstPage | 1 0 2
    ViewModel/FriendsViewModel.swift | loadRequestsMore | 0 1 2
    ViewModel/HighwayPassViewModel.swift | fetch | 1 0 2
    ViewModel/IdentityClaimViewModel.swift | fetchIfStale | 1 0 2
    ViewModel/LeaderBoardViewModel.swift | loadFirstPage | 1 0 2
    ViewModel/LeaderBoardViewModel.swift | loadMore | 0 1 2
    ViewModel/LiveEventsViewModel.swift | fetch | 1 0 2
    ViewModel/LiveEventsViewModel.swift | loadDetail | 1 0 2
    ViewModel/LiveEventsViewModel.swift | loadLeaderboard | 1 0 1
    ViewModel/LiveEventsViewModel.swift | subscribeLive | 1 0 0
    ViewModel/MyOrdersViewModel.swift | cancel | 0 1 0
    ViewModel/MyOrdersViewModel.swift | load | 1 0 2
    ViewModel/OrderViewModel.swift | cancelOrder | 0 1 0
    ViewModel/OrderViewModel.swift | loadMoreOrders | 0 1 2
    ViewModel/OrderViewModel.swift | refreshOrders | 1 0 2
    ViewModel/OrdersViewModel.swift | fetch | 1 0 2
    ViewModel/PnlStatsViewModel.swift | getPnlAnalysis | 1 0 2
    ViewModel/PnlStatsViewModel.swift | getPnlStats | 1 0 2
    ViewModel/QuestHomeViewModel.swift | fetch | 1 0 1
    ViewModel/ReforgeTrialViewModel.swift | fetch | 1 0 1
    ViewModel/SignalViewModel.swift | applyPnL | 0 1 0
    ViewModel/SignalViewModel.swift | checkCanExecute | 1 0 2
    ViewModel/SignalViewModel.swift | fetchSignalPositions | 1 0 2
    ViewModel/SignalViewModel.swift | fetchSignalProgress | 1 0 2
    ViewModel/StoreItemsViewModel.swift | loadFirstPage | 1 0 2
    ViewModel/StoreItemsViewModel.swift | loadMore | 0 1 2
    ViewModel/StoreItemsViewModel.swift | loadMoreUserBids | 0 1 2
    ViewModel/StoreItemsViewModel.swift | loadMoreUserStoreBids | 0 1 2
    ViewModel/StoreItemsViewModel.swift | loadMoreUserStoreItems | 0 1 2
    ViewModel/StoreItemsViewModel.swift | loadMoreUserStoreItemsBids | 0 1 2
    ViewModel/StoreItemsViewModel.swift | loadUserBidsFirstPage | 1 0 2
    ViewModel/StoreItemsViewModel.swift | loadUserStoreBidsFirstPage | 1 0 2
    ViewModel/StoreItemsViewModel.swift | loadUserStoreItemsBidsFirstPage | 1 0 2
    ViewModel/StoreItemsViewModel.swift | loadUserStoreItemsFirstPage | 1 0 2
    ViewModel/TradeViewModel.swift | fetchTrades | 1 1 2
    ViewModel/UserViewModel.swift | fetchGoldItem | 1 0 1
    ViewModel/UserViewModel.swift | getUserItems | 2 0 3
    ViewModel/VIPViewModel.swift | fetch | 1 0 2
"""

# dosya → gövdede bulunması zorunlu desenler (G yasası)
UCUS = {
    "ViewModel/StoreItemsViewModel.swift": [r"guard !isLoadingUserStoreBidsFirstPage \|\| forceRefresh else",
                                            r"guard !isLoadingUserItemsBidsFirstPage \|\| forceRefresh else",
                                            r"guard !isLoadingUserItemsFirstPage \|\| forceRefresh else",
                                            r"guard !isLoadingFirstPage \|\| forceRefresh else",
                                            r"guard !isLoadingBidsFirstPage \|\| forceRefresh else"],
    "ViewModel/OrderViewModel.swift": [r"guard !isRefreshing \|\| forceRefresh \|\| sorgu != ucustakiSorgu else",
                                       r"if SKYanitSirasi\.canliKalir\(canliDamga: self\.iptalDamgasi\[order\.id\], yanitNo: n\) \{ continue \}",
                                       r"iptalDamgasi\[id\] = sira\.sonNo\(\"orders\"\)",
                                       r"self\.iptalDamgasi\[id\] = nil"],
    "ViewModel/ClashViewModel.swift": [r"kuyrukDurdur\(\)\s*sira\.basla\(\"kuyruk\"\)\s*queue = ClashQueueState"],
    "ViewModel/DmInboxViewModel.swift": [r"SKYanitSirasi\.canliKalir\(canliDamga: self\.canliDamga\[\$0\.channel\], yanitNo: n\)",
                                         r"self\.threads = canli \+ r\.data\.filter",
                                         r"threads = kopya\s*canliDamga\[m\.channel\] = sira\.sonNo\(\)",
                                         r"threads = kopya\s*canliDamga\[t\.channel\] = sira\.sonNo\(\)"],
    "ViewModel/FriendsViewModel.swift": [r"guard !isLoadingFirstPage \|\| forceRefresh else",
                                         r"guard !isLoadingRequestFirstPage \|\| forceRefresh else"],
    "ViewModel/CaravanViewModel.swift": [r"guard !isLoading \|\| forceRefresh else"],
    "ViewModel/MyOrdersViewModel.swift": [r"guard !isLoading \|\| force else",
                                          r"!SKYanitSirasi\.canliKalir\(canliDamga: self\.iptalDamgasi\[\$0\.id\], yanitNo: n\)",
                                          r"self\.iptalDamgasi\[id\] = self\.sira\.sonNo\(\)"],
    "ViewModel/IdentityClaimViewModel.swift": [r"guard !fetchInFlight \|\| force else"],
    "Components/Tally/TallyViewModel.swift": [r"guard !okunuyor \|\| zorla else", r"self\?\.oku\(zorla: true\)"],
    "ViewModel/LiveEventsViewModel.swift": [r"update\.code == self\.currentCode else \{ return \}\s*self\.sira\.basla\(\"board\"\)",
                                            r"self\.sira\.yazar\(\"board\", n\), code == self\.currentCode",
                                            r"self\.sira\.yazar\(\"detay\", n\), code == self\.currentCode"],
    "SK/Arena/SKArenaViewModel.swift": [r"guard sira\.yazar\(\"kuyruk\", n\), duello == nil else \{ return \}"],
}
SOHBET = ["ViewModel/ChatViewModel.swift", "ViewModel/DirectMessageViewModel.swift"]
EVENT_BEKLENEN = {"kare": (2, "hazir"), "al": (2, "hazir"), "dusus": (2, "hazir")}


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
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


def derle(yasa: dict[str, list[str]], ad: str, kaynaklar: list[Path], yasa_adi: str) -> Path | None:
    """swiftc ile derler; içerik özetine göre önbellekler. Derlenmeyen = 🔴 (mutant ölü sayılmaz değil — kırmızıdır)."""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    h = hashlib.sha256()
    for p in kaynaklar:
        h.update(p.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-x162-{ad}-{h.hexdigest()[:16]}"
    if onbellek.is_file():
        return onbellek
    with tempfile.TemporaryDirectory(prefix="sk-x162-") as d:
        cikti = Path(d) / ad
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı ({ad}): {e}")
            return None
        if r.returncode != 0:
            hl = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
            yasa[yasa_adi].append(f"{ad} derlenmedi: {hl[0][-220:]}")
            return None
        cikti.replace(onbellek)
    return onbellek


def cekirdek(yasa: dict[str, list[str]], sira: str) -> None:
    if re.search(r"^\s*import (?!Foundation\b)", yorumsuz(sira), re.M):
        yasa["D"].append("SKYanitSirasi Foundation dışı içe aktarma taşıyor")
    b = derle(yasa, "sira", [SIRA, SIRA_PROBE], "D")
    if b is None:
        return
    k = subprocess.run([str(b)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"çekirdek sınavı çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    v = json.loads(k.stdout)
    if len(v) != SIRA_VAKA:
        yasa["D"].append(f"çekirdek sınavı {len(v)} vaka · beklenen {SIRA_VAKA}")
    for x in v:
        if not x.get("tuttu"):
            yasa["D"].append(f"tutmadı: {x.get('ad')}")


def gercek_event(yasa: dict[str, list[str]]) -> None:
    b = derle(yasa, "event", [EVENT, SIRA, EVENT_STUB, EVENT_PROBE], "E")
    if b is None:
        return
    for senaryo, (e, bag) in EVENT_BEKLENEN.items():
        try:
            k = subprocess.run([str(b), senaryo], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired:
            yasa["E"].append(f"{senaryo}: probe asılı kaldı (120 sn)")
            continue
        try:
            c = json.loads(k.stdout.strip().splitlines()[-1])
        except (ValueError, IndexError):
            yasa["E"].append(f"{senaryo}: çıktı okunamadı ({k.returncode}): {k.stdout[-120:]} {k.stderr[-120:]}")
            continue
        if "hata" in c:
            yasa["E"].append(f"{senaryo}: {c['hata']}")
        elif (c.get("entries"), c.get("baglanti")) != (e, bag):
            yasa["E"].append(f"{senaryo}: son hâl entries {c.get('entries')} · {c.get('baglanti')} — beklenen {e} · {bag} "
                             "(geciktirilmiş eski yanıt son hâl oldu)")


def gercek_hepsi(yasa: dict[str, list[str]]) -> int:
    say = 0
    with tempfile.TemporaryDirectory(prefix="sk-x162-kaynak-") as d:
        for ad, kaynaklar, problar, senaryolar in GERCEK:
            yollar = [SIRA, PROBE_AG]
            for i, (rel, kes) in enumerate(kaynaklar):
                try:
                    m = (UYG / rel).read_text(encoding="utf-8")
                except OSError as e:
                    yasa["V1"].append(f"{rel} okunamadı: {e}")
                    break
                try:
                    if "son" in kes:
                        m = m[:m.index(kes["son"])]
                    if "kes_bas" in kes:
                        m = m[:m.index(kes["kes_bas"])] + m[m.index(kes["kes_son"]):]
                except ValueError:
                    yasa["V1"].append(f"{rel}: kesme çapası yok ({kes})")
                    break
                h = Path(d) / f"{ad}-{i}-{Path(rel).name}"
                h.write_text(m, encoding="utf-8")
                yollar.append(h)
            else:
                yollar += [PROBE_DIR / x for x in problar]
                b = derle(yasa, f"gercek-{ad}", yollar, "E")
                if b is None:
                    continue
                for sen, bek in senaryolar.items():
                    try:
                        k = subprocess.run([str(b), sen], capture_output=True, text=True, timeout=120)
                    except subprocess.TimeoutExpired:
                        yasa["E"].append(f"{ad}/{sen}: probe asılı kaldı (120 sn)")
                        continue
                    try:
                        c = json.loads(k.stdout.strip().splitlines()[-1])
                    except (ValueError, IndexError):
                        yasa["E"].append(f"{ad}/{sen}: çıktı okunamadı ({k.returncode}) {k.stderr[-160:]}")
                        continue
                    yanlis = {x: c.get(x) for x, v in bek.items() if c.get(x) != v}
                    if "hata" in c or yanlis:
                        yasa["E"].append(f"{ad}/{sen}: {c.get('hata') or yanlis} — beklenen {bek} "
                                         "(geciktirilmiş eski yanıt son hâl oldu)")
                    say += 1
    return say


def kare_kapisi(yasa: list[str], t: str, ad: str) -> None:
    k = govde(t, "private func kareGeldi(")
    if k is None or not re.search(
            r"guard\s+acik,\s*kapi\.iste\(\)\s+else\s*\{\s*return\s*\}\s*Task\s*\{\s*await\s+yenile\(\)\s*"
            r"while\s+kapi\.bitti\(\)\s*\{\s*guard\s+acik\s+else\s*\{\s*kapi\.sifirla\(\);\s*return\s*\}\s*await\s+yenile\(\)\s*\}",
            k):
        yasa.append(f"{ad} `kareGeldi`: uçuşta gelen kare biriktirilip bir tur daha okunmuyor (ya da kapı kilitli kalabiliyor)")
    kp = govde(t, "func kapat(")
    if kp is None or "kapi.sifirla()" not in kp:
        yasa.append(f"{ad} `kapat`: kapı sıfırlanmıyor")


def numarali(yasa: list[str], t: str, ad: str, imza: str, anahtar: str, yazim: int, basla: int = 1) -> None:
    g = govde(t, imza)
    if g is None:
        yasa.append(f"{ad} `{imza}` bulunamadı")
        return
    a = re.escape(anahtar)
    nb = len(re.findall(rf"let\s+n\s*=\s*sira\.basla\({a}\)", g))
    ny = len(re.findall(rf"sira\.yazar\({a},\s*n\)", g))
    if nb != basla or ny != yazim:
        yasa.append(f"{ad} `{imza}`: numara {nb}/{basla} · yazma kapısı {ny}/{yazim} ({anahtar})")


def arcade(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["A"]
    kare_kapisi(l, t, "Arcade")
    numarali(l, t, "Arcade", "func yenile()", '"liste"', 2)
    numarali(l, t, "Arcade", "private func girisleriOku()", '"girisler"', 1)
    numarali(l, t, "Arcade", "private func tahtayiOku()", '"tahta"', 1)
    numarali(l, t, "Arcade", "private func sonuclariOku(", '"sonuc:" + poolId', 1)
    numarali(l, t, "Arcade", "private func acikGirisiOku()", '"acik"', 1)
    numarali(l, t, "Arcade", "func gir(", '"acik"', 1)
    a = govde(t, "private func acikGirisiOku()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"acik\"\)", a):
        l.append("Arcade `acikGirisiOku`: numara ilk satırda değil (erken dönen dal eski okumayı geçersiz kılmaz)")
    s = govde(t, "func sec(") or ""
    if not re.search(r"acikGirisId\s*=\s*nil\s*sira\.basla\(\"acik\"\)", s):
        l.append("Arcade `sec`: önceki havuzun uçuştaki giriş okuması geçersiz kılınmıyor")
    y = govde(t, "func yenile()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"liste\"\)", y):
        l.append("Arcade `yenile`: numara ilk satırda değil")
    for alan in ("havuzlar", "girisler", "tahta", "acikGiris", "baglanti"):
        sayi = len(re.findall(rf"(?<![\w.]){alan}\s*=(?!=)", t))
        beklenen = {"havuzlar": 1, "girisler": 1, "tahta": 1, "acikGiris": 6, "baglanti": 4}[alan]
        if sayi != beklenen:
            l.append(f"Arcade `{alan}` atama sayısı {sayi} · beklenen {beklenen} (numarasız yeni yazım yolu?)")


def event(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["V"]
    kare_kapisi(l, t, "Event")
    numarali(l, t, "Event", "func yenile()", '"liste"', 2)
    numarali(l, t, "Event", "private func pozisyonlariOku()", '"pozisyonlar"', 1)
    numarali(l, t, "Event", "private func sonuclariOku()", '"sonuclar"', 1)
    y = govde(t, "func yenile()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"liste\"\)", y):
        l.append("Event `yenile`: numara ilk satırda değil")
    for alan, beklenen in (("piyasalar", 1), ("pozisyonlar", 1), ("sonuclar", 1), ("baglanti", 4)):
        sayi = len(re.findall(rf"(?<![\w.]){alan}\s*=(?!=)", t))
        if sayi != beklenen:
            l.append(f"Event `{alan}` atama sayısı {sayi} · beklenen {beklenen} (numarasız yeni yazım yolu?)")


def signal(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["S"]
    f = govde(t, "func fetchSignalPositions(") or ""
    if not re.search(r"guard\s+!isPositionsLoading\s*\|\|\s*forceRefresh\s+else\s*\{\s*return\s*\}\s*let\s+n\s*=\s*pozSira\.basla\(\)", f):
        l.append("`fetchSignalPositions`: uçuşta `forceRefresh` atılıyor ya da numara alınmıyor")
    if len(re.findall(r"guard\s+let\s+self,\s*self\.pozSira\.yazar\(\"\",\s*n\)\s+else\s*\{\s*return\s*\}", f)) != 2:
        l.append("`fetchSignalPositions`: iki sink kolu (bitiş + değer) yalnız son numarayla yazmıyor")
    if not re.search(r"SKYanitSirasi\.canliKalir\(canliDamga:\s*\$0\.damga,\s*yanitNo:\s*n\)", f) or \
            not re.search(r"self\.signalPositions\s*=\s*liste\s*for\s+c\s+in\s+canli\s*\{\s*self\.applyPnL\(update:\s*c\.guncelleme\)\s*\}", f):
        l.append("`fetchSignalPositions`: istekten sonra gelen WS PnL'si yanıtla eziliyor (adlı ev `applyPnL`den yeniden geçmiyor)")
    if not re.search(r"self\.signalPositions\s*=\s*liste\b", f) or re.search(r"signalPositions\s*=\s*response", f):
        l.append("`fetchSignalPositions`: yanıt canlı PnL korunmadan yazılıyor")
    a = govde(t, "func applyPnL(") or ""
    if not re.search(r"canliPnl\[update\.positionId\]\s*=\s*\(update,\s*pozSira\.sonNo\(\)\)", a):
        l.append("`applyPnL`: WS PnL'si istek damgasıyla saklanmıyor")
    if len(re.findall(r"(?:(?<=self\.)|(?<![\w.]))signalPositions\s*=(?!=)", t)) != 1:
        l.append("`signalPositions` numarasız başka bir yoldan yazılıyor")


def lider(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["L"]
    f = govde(t, "func loadFirstPage(") or ""
    if not re.search(r"guard\s+!isLoadingFirstPage\s*\|\|\s*forceRefresh\s+else\s*\{\s*return\s*\}\s*let\s+n\s*=\s*ilkSira\.basla\(\)", f):
        l.append("`loadFirstPage`: uçuşta `forceRefresh` atılıyor ya da numara alınmıyor")
    if len(re.findall(r"guard\s+let\s+self,\s*self\.ilkSira\.yazar\(\"\",\s*n\)\s+else\s*\{\s*return\s*\}", f)) != 2:
        l.append("`loadFirstPage`: iki sink kolu yalnız son numarayla yazmıyor")
    m = govde(t, "func loadMore(") or ""
    if not re.search(r"let\s+nesil\s*=\s*ilkSira\.sonNo\(\)", m):
        l.append("`loadMore`: hangi ilk sayfanın devamı olduğu tutulmuyor")
    if not re.search(r"self\.isLoadingMore\s*=\s*false\s*guard\s+self\.ilkSira\.yazar\(\"\",\s*nesil\)\s+else\s*\{\s*return\s*\}", m):
        l.append("`loadMore` bitiş kolu: kapı açılmadan dönüyor ya da eski sayfanın hatası yazılıyor")
    if not re.search(r"guard\s+let\s+self,\s*self\.ilkSira\.yazar\(\"\",\s*nesil\)\s+else\s*\{\s*return\s*\}", m):
        l.append("`loadMore` değer kolu: arada yeni ilk sayfa çıktıysa da eski sayfa ekleniyor")
    if len(re.findall(r"(?:(?<=self\.)|(?<![\w.]))items\s*=(?!=)", t)) != 2:
        l.append("`items` numarasız başka bir yoldan yazılıyor")


def fonksiyonlar(t: str, ad: str) -> list[str]:
    out = []
    for m in re.finditer(rf"\n\s*(?:@\w+\s+)*(?:private |fileprivate |public )?(?:static )?func {re.escape(ad)}\(", t):
        j = t.find("{", m.end())
        d = 0
        for k in range(j, len(t)):
            if t[k] == "{":
                d += 1
            elif t[k] == "}":
                d -= 1
                if d == 0:
                    out.append(t[j:k + 1])
                    break
    return out


def kapsam(yasa: dict[str, list[str]]) -> int:
    say = 0
    onbellek: dict[str, str] = {}
    for satir in KAPSAM.strip().splitlines():
        dosya, ad, sayilar = (x.strip() for x in satir.split("|"))
        b, s, y = (int(x) for x in sayilar.split())
        if dosya not in onbellek:
            onbellek[dosya] = yorumsuz(oku(UYG / dosya, yasa))
        govdeler = fonksiyonlar(onbellek[dosya], ad)
        if not govdeler:
            yasa["K"].append(f"{dosya} `{ad}` bulunamadı")
            continue
        g = "".join(govdeler)
        c = (len(re.findall(r"\b\w*[sS]ira\.basla\(", g)), len(re.findall(r"\b\w*[sS]ira\.sonNo\(", g)),
             len(re.findall(r"\b\w*[sS]ira\.yazar\(", g)))
        if c != (b, s, y):
            yasa["K"].append(f"{dosya} `{ad}`: basla/sonNo/yazar {c[0]}/{c[1]}/{c[2]} · tablo {b}/{s}/{y}")
        say += 1
    return say


def ucus(yasa: dict[str, list[str]]) -> None:
    for dosya, desenler in UCUS.items():
        t = yorumsuz(oku(UYG / dosya, yasa))
        for d in desenler:
            if not re.search(d, t):
                yasa["G"].append(f"{dosya}: yok → {d[:90]}")
    for dosya in SOHBET:
        t = yorumsuz(oku(UYG / dosya, yasa))
        if "SKYanitSirasi.gecmisBirlestir(" not in t or re.search(r"self\.messages\s*=\s*liste\.reversed\(\)", t):
            yasa["H"].append(f"{dosya}: geçmiş yanıtı canlı mesajları siliyor (`gecmisBirlestir` yok)")


def rol(yasa: dict[str, list[str]]) -> None:
    for p in sorted(UYG.rglob("*.swift")):
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{p.name} okunamadı: {e}")
            continue
        if re.search(r"\byenilemeSurada\b", t):
            yasa["R"].append(f"{p.relative_to(KOK)}: `yenilemeSurada` kapısı (uçuşta gelen sinyali atar)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "E", "A", "V", "S", "L", "R", "K", "G", "H", "V1")}
    sira = oku(SIRA, yasa)
    a, e, s, l = oku(ARCADE, yasa), oku(EVENT, yasa), oku(SIGNAL, yasa), oku(LIDER, yasa)
    for p in (SIRA_PROBE, EVENT_PROBE, EVENT_STUB, PROBE_AG, *[PROBE_DIR / x for g in GERCEK for x in g[2]]):
        if not p.is_file():
            yasa["V1"].append(f"{p.name} yok")
    if sira and not yasa["V1"]:
        cekirdek(yasa, sira)
        if e:
            gercek_event(yasa)
    gs = gercek_hepsi(yasa) if sira and not yasa["V1"] else 0
    if a:
        arcade(yasa, a)
    if e:
        event(yasa, e)
    if s:
        signal(yasa, s)
    if l:
        lider(yasa, l)
    rol(yasa)
    ks = kapsam(yasa)
    ucus(yasa)
    if any(yasa.values()):
        print("🔴 X162 YANIT SIRASI")
        for k, ll in yasa.items():
            for h in ll:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ x162_yanit_sirasi: D çekirdek {SIRA_VAKA} vaka · E gerçek SKEventServisi 3 + Royale/Store/Order/Clash/sohbet/Tally/MyOrders/Friends "
          f"{gs} senaryo (geciktirilmiş eski yanıt) · "
          "A Arcade · V Event · S Signal (WS PnL korunur) · L LeaderBoard: yalnız EN SON çıkan istek yazar · "
          f"R `yenilemeSurada` yok · K {ks} okuma tabloda · G uçuşta atılmaz/iptal geri gelmez/canlı dürtü · H sohbet")
    return 0


if __name__ == "__main__":
    sys.exit(main())
