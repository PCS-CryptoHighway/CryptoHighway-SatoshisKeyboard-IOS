#!/usr/bin/env python3
"""
26.6 MUTASYON KOŞUSU — `odul_seridi_tahtaya_ait_guard` gerçekten ısırıyor mu

Emsal: `tools/numbers/anteroom_mutasyon.py`. Nöbet YEŞİL olabilir çünkü
kusur yoktur — ya da çünkü NÖBET KÖRDÜR. İkisini ayıran tek sınav budur.

Beş mutasyon (her biri KENDİ yasasını kırar) + bir KONTROL (yasayı değil
yalnız yerel değişkenin ADINI değiştirir; nöbet bir ADA değil bir ROLE
çapalıysa yeşil kalmalı):

  M1  · `setFilters` şeridi düşürmesin          → Y1
  M2  · `applyFilters` şeridi tazelemesin       → Y2
  M2b · iki çağrı da dursun ama SIRA ters       → Y2 (sıra yarısı)
  M3  · geç-cevap kapısı sökülsün               → Y3
  M4  · hata dalı anahtarı düşürmesin           → Y4
  KONTROL · `anahtar` → `kimlik`                → YEŞİL kalmalı

🔴 BU KOŞU BİR KEZ NÖBETİ ÇÜRÜTTÜ (MS3, 2026-09-10). Y3 ilk yazımında
kapıyı `loadRewardPreview`in TÜM gövdesinde arıyordu; hata dalındaki
`rewardKey == anahtar` metinde daha önce geçtiği için "atamadan önce kapı
var" testi YEŞİL geçiyor ve M3 nöbeti kıramıyordu — koruyan kapı ile
koruma iddiası AYRI bloklardaydı ([[feedback_mutasyon_yesil_kalirsa]]).
Kural `receiveValue` kapanışına daraltıldı; M3 o an kırmızıya döndü.

⚠ YEDEK DİSKTE: `finally` ÖLDÜRÜLEN süreçte koşmaz. Her adım mutasyondan
hemen SONRA yedekten geri yazar; süreç ortada ölse bile `YEDEK` altındaki
dosyalar el ile geri kopyalanabilir ve koşunun sonunda SHA karşılaştırması
basılır.
"""
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
YEDEK = IOS / 'tools' / 'numbers' / '.mutasyon-26.6'
VM = IOS / 'CryptoHighway/ViewModel/LeaderBoardViewModel.swift'
EKRAN = IOS / 'CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift'
NOBET = IOS / 'tools/numbers/odul_seridi_tahtaya_ait_guard.py'

YEDEK.mkdir(parents=True, exist_ok=True)

HEDEF = {VM: YEDEK / 'LeaderBoardViewModel.swift', EKRAN: YEDEK / 'LeaderBoard.swift'}


def yedekle():
    for canli, yedek in HEDEF.items():
        shutil.copyfile(canli, yedek)


def geri_yaz():
    for canli, yedek in HEDEF.items():
        shutil.copyfile(yedek, canli)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


MUTASYONLAR = [
    # (ad, dosya, eski, yeni, beklenen_yasa)
    ("M1 · setFilters şeridi DÜŞÜRMESİN", VM,
     "        rewardPreview = nil\n        rewardKey = nil\n        refresh()",
     "        refresh()",
     "Y1"),
    ("M2 · applyFilters şeridi TAZELEMESİN", EKRAN,
     """        leaderBoardVM.loadRewardPreview(
            leaderboardId: module.rewardBoardId,
            periodType: period.rewardPeriodType
        )
    }""",
     """    }""",
     "Y2"),
    # Y2'nin SIRA yarısı: çağrılar duruyor ama ters sırada — `setFilters`
    # anahtarı düşürdüğü için cevap yutulur ve şerit HİÇ çizilmez.
    # Y2'nin SIRA yarısı: iki çağrı da DURUYOR, yalnız yerleri değişti.
    # `setFilters` anahtarı düşürdüğü için ters sırada gelen cevap YUTULUR ve
    # şerit hiç çizilmez — yani kod "var" ama koruma YOK.
    ("M2b · SIRA ters (iki çağrı da duruyor)", EKRAN,
     """        leaderBoardVM.setFilters(title: result.title, queries: result.queries)
        // \u26a0 SIRA \u00d6NEML\u0130: `setFilters` \u015feridi ve anahtar\u0131n\u0131 D\u00dc\u015e\u00dcR\u00dcR, bu \u00e7a\u011fr\u0131
        // yenisini sorar. Ters s\u0131rada anahtar hemen silinir ve gelen cevap
        // yutulurdu.
        leaderBoardVM.loadRewardPreview(
            leaderboardId: module.rewardBoardId,
            periodType: period.rewardPeriodType
        )""",
     """        leaderBoardVM.loadRewardPreview(
            leaderboardId: module.rewardBoardId,
            periodType: period.rewardPeriodType
        )
        leaderBoardVM.setFilters(title: result.title, queries: result.queries)""",
     "Y2"),
    ("M3 · geç cevap kapısı SÖKÜLSÜN", VM,
     "                guard self.rewardKey == anahtar else { return }\n                self.rewardPreview = response.data",
     "                self.rewardPreview = response.data",
     "Y3"),
    ("M4 · hata dalı anahtarı DÜŞÜRMESİN", VM,
     "                if case .failure = completion, self?.rewardKey == anahtar {\n                    self?.rewardKey = nil\n                }",
     "                if case .failure = completion, self?.rewardKey == anahtar {\n                    _ = anahtar\n                }",
     "Y4"),
    # 🔴 MX1 — ÇÜRÜTME TURUNUN BULDUĞU ÖLÜ DAL (2026-09-10). Kurulum satırı
    # silinince `guard rewardKey == anahtar` nil'le karşılaştırıp HER ZAMAN
    # düşüyor, ödül şeridi HİÇBİR tahtada çizilmiyor — ve eski Y3 yeşil
    # kalıyordu, çünkü Y4'ün `rewardKey = nil`i onun desenini tatmin ediyordu.
    # Bu mutasyon listede OLMADIĞI için o vakum bir tur boyunca görünmedi.
    ("MX1 · anahtar KURULMASIN (rewardKey = anahtar silinsin)", VM,
     "        rewardKey = anahtar\n",
     "",
     "Y3"),
    # KONTROL: yasayı DEĞİL yalnız yerel değişkenin ADINI değiştirir.
    # Nöbet bir ADA değil bir ROLE çapalıysa YEŞİL kalmalı.
    ("KONTROL · yerel değişken adı `anahtar` → `kimlik`", VM,
     "anahtar", "kimlik", "YEŞİL"),
]


def main():
    yedekle()
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti}")
    if kod != 0:
        print("🔴 M0 yeşil değil — mutasyon koşusu anlamsız")
        return 1

    sonuc = []
    for ad, dosya, eski, yeni, yasa in MUTASYONLAR:
        geri_yaz()
        s = dosya.read_text(encoding='utf-8')
        n = s.count(eski)
        if n < 1:
            print(f"🔴 {ad}: çıpa BULUNAMADI ({n} isabet) — mutasyon UYGULANMADI, kanıt değil")
            geri_yaz()
            return 1
        dosya.write_text(s.replace(eski, yeni), encoding='utf-8')
        kod, cikti = nobet()
        geri_yaz()
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = "✅" if kod == bekle else "🔴"
        ilk = cikti.splitlines()[0] if cikti else "(çıktı yok)"
        ayrinti = [l for l in cikti.splitlines() if yasa in l] if yasa != "YEŞİL" else []
        print(f"{ok} {ad:<45} exit={kod} (beklenen {bekle})")
        print(f"     {ilk}")
        for a in ayrinti:
            print(f"    {a}")
        sonuc.append(kod == bekle)

    geri_yaz()
    kod, cikti = nobet()
    print(f"\nGERİ YAZILDI → M0 exit={kod}  {cikti}")
    for canli, yedek in HEDEF.items():
        ayni = canli.read_bytes() == yedek.read_bytes()
        print(f"   {'✅' if ayni else '🔴'} {canli.name}: yedekle bire bir {ayni}")
        if not ayni:
            return 1
    return 0 if all(sonuc) and kod == 0 else 1


# ⚠ KEŞİF DESENİ BİLEREK YAZILMADI (`sys` `.exit(` `main())` tek parça hâli).
# `tools/nobetler.sh` nöbetleri TAM O DESENDEN keşfeder;
# ⚠ VE BU YORUM DA DESENİ TAŞIYAMAZ: keşif `grep` iledir ve YORUMA da
#   bakar — yorum kodu taklit ederse betik nöbet sanılır
#   ([[feedback_yorum_kodu_taklit_eder]]). Bir kez tam bu şekilde ısırdı. bu betik ise KAYNAK DOSYALARI DEĞİŞTİRİR — nöbet suitinde
# (üstelik PARALEL) koşarsa öteki nöbetlerin altındaki ağacı oyar. Deseni
# taşımadığı için "nöbet DEĞİL, koşulmadı" satırında SAYILIR; atlanan hiçbir
# şey sessiz kalmaz. Emsal: `tools/numbers/anteroom_mutasyon.py`.
#
# Elle koşum:  python3 tools/numbers/odul_seridi_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
