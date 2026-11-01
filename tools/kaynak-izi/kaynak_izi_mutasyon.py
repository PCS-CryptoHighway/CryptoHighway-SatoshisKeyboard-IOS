#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tools/numbers/kaynak_izi_guard.py (KAYNAK İZİ, 2026-09-25)

Her mutasyon nöbeti KIRMIZIYA düşürmek ZORUNDA; düşürmeyen mutasyon nöbetin
kör noktasıdır ve sınavı kırmızı yapar. Kapanışta mutasyonsuz havuz YEŞİL
olmalı (yoksa sınav "her şey kırmızı" diye geçerdi).

═══ NİYE KUM HAVUZU ════════════════════════════════════════════════════════
Kayıt BAŞKA BİR DEPODADIR (Server). O depoya yazmak bu betiğin işi değil.
Sınav depo düzeninin kopyasını geçici bir klasörde kurar:
    <tmp>/IOS/tools/numbers/kaynak_izi_guard.py      (bayt bayt aynı)
    <tmp>/IOS/tools/kaynak-izi/{izler.py,baglar.tsv}
    <tmp>/IOS/tools/ortak/{kaynak.py,sunucu_koprusu.sh}
    <tmp>/IOS/CryptoHighway/**/*.swift + SK/Bilgi/icerik/*.json
    <tmp>/Server/.git/ + src/content/sk/kaynak-izi/kayit.json
Kayıt, köprünün gösterdiği gerçek sunucudan alınır (`SK_SUNUCU_WORKTREE`
geçerli). Gerçek ağacın dokunulmadığı `git status` önce = sonra ile ölçülür.

⚠ Bu dosya nöbet DEĞİLDİR: dosya YAZAR; koşucunun keşif deseni bilerek tek
  parça yazılmaz. Elle koşum:
      SK_SUNUCU_WORKTREE=Server-kaynak python3 tools/kaynak-izi/kaynak_izi_mutasyon.py
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import izler  # noqa: E402

NOBET = Path("tools/numbers/kaynak_izi_guard.py")
KOPYA = [NOBET, Path("tools/kaynak-izi/izler.py"), Path("tools/kaynak-izi/baglar.tsv"),
         Path("tools/kaynak-izi/bagsiz.tsv"), Path("tools/kaynak-izi/ulasilmaz.tsv"),
         Path("CryptoHighway/Localization/en.lproj/Localizable.strings"),
         Path("CryptoHighway/Localization/tr.lproj/Localizable.strings"),
         Path("tools/ortak/kaynak.py"), Path("tools/ortak/sunucu_koprusu.sh")]
TIME = "CryptoHighway/NewComponents/Crypto/TimeSelect.swift"
COIN = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
BILGI = "CryptoHighway/SK/Bilgi/SKBilgiSayfasi.swift"
KOKK = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
TABLO = "CryptoHighway/SK/KaynakIzi/SKKaynakIziSayfalari.swift"
DEPO = "CryptoHighway/SK/KaynakIzi/SKKaynakIziDeposu.swift"
KODV = "CryptoHighway/SK/KaynakIzi/SKIzKodu.swift"
POZ = "CryptoHighway/Components/CryptoMarket/Positions/PositionsCard.swift"
ULAS = "tools/kaynak-izi/ulasilmaz.tsv"
TRS = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENS = "CryptoHighway/Localization/en.lproj/Localizable.strings"
KAYIT = Path("Server") / izler.KAYIT_REL


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


def havuz_kur(td: Path, kayit_yolu: Path) -> Path:
    ios = td / "IOS"
    for rel in KOPYA:
        (ios / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, ios / rel)
    for p in (KOK / "CryptoHighway").rglob("*"):
        if p.is_file() and (p.suffix == ".swift" or (p.suffix == ".json" and "SK/Bilgi" in str(p))):
            hedef = ios / p.relative_to(KOK)
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, hedef)
    (td / "Server" / ".git").mkdir(parents=True)
    (td / KAYIT).parent.mkdir(parents=True)
    shutil.copy2(kayit_yolu, td / KAYIT)
    return ios


def kos(ios: Path, env_ek: dict | None = None) -> tuple[int, str]:
    env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
    env.update(env_ek or {})
    r = subprocess.run([sys.executable, str(ios / NOBET)], capture_output=True, text=True,
                       cwd=ios, env=env)
    return r.returncode, r.stdout + r.stderr


def degistir(p: Path, eski: str, yeni: str) -> None:
    t = p.read_text(encoding="utf-8")
    if eski not in t:
        raise RuntimeError(f"mutasyon çapası yok: {p.name}: {eski[:50]}")
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


def mutasyonlar(td: Path, ios: Path):
    """(ad, beklenen alt dizge, uygula, ek ortam)"""
    def m_yok_kod(): degistir(ios / COIN, 'SKIzKodu("FKEZ4MKK")', 'SKIzKodu("ZZZZ9999")')
    def m_kayit_yok(): (td / KAYIT).unlink()
    def m_tablo_bayat():
        p = ios / TABLO
        t = p.read_text(encoding="utf-8").splitlines(keepends=True)
        p.write_text("".join(s for s in t if '"terminal.costs"' not in s), encoding="utf-8")
    def m_tablo_elle(): degistir(ios / TABLO, '"mf.page": ["ATQH5X13"]', '"mf.page": ["UCT88WB1"]')
    def m_defter_yalan(): degistir(ios / "tools/kaynak-izi/baglar.tsv",
                                   f"26\t{TIME}", f"26\t{COIN}")
    def m_bag_sokuldu(): degistir(ios / TIME, 'SKIzKodu("MAG4JXT2")', "EmptyView()")
    def m_bag_ve_defter():
        m_bag_sokuldu()
        p = ios / "tools/kaynak-izi/baglar.tsv"
        p.write_text("".join(s for s in p.read_text(encoding="utf-8").splitlines(keepends=True)
                             if not s.startswith("MAG4JXT2\t")), encoding="utf-8")
    def m_defterde_yok(): degistir(ios / TIME, 'SKIzKodu("MAG4JXT2")',
                                   'SKIzKodu("MAG4JXT2")\n            SKIzKodu("UCT88WB1")')
    def m_ibolum(): degistir(ios / BILGI, "SKIzAkisi(", "EmptyView(); _ = (")
    def m_kok(): degistir(ios / KOKK, "SKIzBalonKatmani(sahne: SKIzBalonu.kokSahnesi)", "EmptyView()")
    def m_kayittan_sil():
        p = td / KAYIT
        d = json.loads(p.read_text(encoding="utf-8"))
        d["kayitlar"] = [r for r in d["kayitlar"] if r["kod"] != "KLMKM9Z6"]
        p.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    def m_kodsuz(): degistir(ios / COIN, 'SKIzKodu("FKEZ4MKK")',
                             'SKIzKodu("FKEZ4MKK")\n                    SKIzKodu(String(price))')
    def m_vakum():
        for p in (ios / "CryptoHighway").rglob("*.swift"):
            p.unlink()
    def m_yorum(): degistir(ios / TIME, 'SKIzKodu("MAG4JXT2")', '// SKIzKodu("MAG4JXT2")')
    def m_bicim(): degistir(ios / TIME, 'SKIzKodu("MAG4JXT2")', 'SKIzKodu("mag4jxt2")')
    def m_gerekce_sil():
        p = ios / "tools/kaynak-izi/bagsiz.tsv"
        p.write_text("".join(s for s in p.read_text(encoding="utf-8").splitlines(keepends=True)
                             if not s.startswith("UC9FJB6Z\t")), encoding="utf-8")
    def m_gerekce_bayat():
        p = ios / "tools/kaynak-izi/bagsiz.tsv"
        p.write_text(p.read_text(encoding="utf-8") + "MAG4JXT2\tIOS/CryptoHighway/NewComponents/"
                     "Crypto/TimeSelect.swift\t26\tbağlı satıra yazılmış gerekçe\n", encoding="utf-8")
    def m_taban_asildi():
        m_bag_ve_defter()
        p = ios / "tools/kaynak-izi/bagsiz.tsv"
        p.write_text(p.read_text(encoding="utf-8")
                     + "MAG4JXT2\tIOS/CryptoHighway/NewComponents/Crypto/TimeSelect.swift\t26\tx\n"
                     + "MAG4JXT2\tIOS/CryptoHighway/ViewModel/MarketViewModel.swift\t139\tx\n",
                     encoding="utf-8")
    def m_tek_dil(): degistir(ios / DEPO, "    let saat_utc: String\n    let sonuc: SKIzIkiDil\n}",
                                  "    let saat_utc: String\n    let sonuc: String\n}")
    def m_ham_basim(): degistir(ios / KODV, "\\(o.sonuc.yerel)\")", "\\(o.sonuc)\")")
    def m_yerel_sabit(): degistir(ios / DEPO, "AppLocale.code.lowercased().hasPrefix(\"tr\") ? tr : en", "tr")
    # ── Y8 · söz tutulur ──
    def m_ipucu_kosulsuz(): degistir(ios / KODV, "if depo.durum == .hazir, kayit != nil {", "if true {")
    def m_offline_eski(): degistir(ios / KODV, 'AppLocale.t("sk.iz.offlineIpucu",', 'AppLocale.t("sk.iz.offline",')
    def m_yeniden_istemez(): degistir(ios / KODV, "hiçbir şey yapmaz.\n                SKKaynakIziDeposu.ortak.yukle()",
                                      "hiçbir şey yapmaz.")
    def m_tr_vaat(): degistir(ios / TRS, '"sk.iz.offlineIpucu" = "', '"sk.iz.offlineIpucu" = "BİR DAHA DOKUN · ')
    def m_en_yok():
        p = ios / ENS
        p.write_text("".join(s for s in p.read_text(encoding="utf-8").splitlines(keepends=True)
                             if not s.startswith('"sk.iz.offlineIpucu"')), encoding="utf-8")
    # ── Y9 · değerden ⓘ'ye yol ──
    def m_balon_acmaz(): degistir(ios / KODV, "bilgiAc(SKBilgiIstegi(kimlik: kimlik, canli: []))", "_ = kimlik")
    def m_kok_acici(): degistir(ios / KOKK, "                    .environment(\\.skBilgiAc, { bilgiIstegi = $0 })\n            }",
                                "            }")
    def m_sayfa_kimligi(): degistir(ios / BILGI, ".environment(\\.skIzSayfasi, kimlik)", "")
    def m_alt_sahnede_de(): degistir(ios / KODV, "guard acik.sahne == SKIzBalonu.kokSahnesi else", "guard true else")
    def m_ulas_bayat():
        p = ios / ULAS
        p.write_text(p.read_text(encoding="utf-8") + "terminal.side\tvarılan sayfaya yazılmış gerekçe\n",
                     encoding="utf-8")
    def m_ulas_sil():
        p = ios / ULAS
        p.write_text("".join(s for s in p.read_text(encoding="utf-8").splitlines(keepends=True)
                             if not s.startswith("wallet.value\t")), encoding="utf-8")
    def m_giris_alt_sahne():
        # Pozisyon kartı bir alt sahneye taşınmış gibi: kodları kökten sayılmaz.
        p = ios / POZ
        p.write_text(p.read_text(encoding="utf-8")
                     + "\nprivate let _mutasyon = EmptyView().skIzAltSahnesi(\"poz\")\n", encoding="utf-8")
    def m_taban_ulas():
        m_giris_alt_sahne()
        _, c = kos(ios)
        kayip = [s.split("gerekçesiz: ", 1)[1].strip() for s in c.splitlines()
                 if "Y9 dokunuşla varılamayan" in s]
        p = ios / ULAS
        p.write_text(p.read_text(encoding="utf-8") + "".join(f"{k}\tx\n" for k in kayip), encoding="utf-8")
    def m_hic(): pass
    return [
        ("M1 Swift'te kayıtta olmayan kod", "kayıtta YOK", m_yok_kod, None),
        ("M2 kayıt dosyası yok", "ÖLÇÜLEMEDİ", m_kayit_yok, None),
        ("M3 ⓘ tablosu bayat (sayfa düştü)", "EŞİT DEĞİL", m_tablo_bayat, None),
        ("M4 ⓘ tablosu elle düzenlendi", "EŞİT DEĞİL", m_tablo_elle, None),
        ("M5 defter başka dosyayı gösteriyor", "ÇİZMİYOR", m_defter_yalan, None),
        ("M6 yüzeyden kod söküldü", "ÇİZMİYOR", m_bag_sokuldu, None),
        ("M7 kod + defter satırı birlikte söküldü", "gerekçesiz bağsız", m_bag_ve_defter, None),
        ("M7b söküldü + gerekçe yazıldı (cırcır)", "CIRCIR", m_taban_asildi, None),
        ("M8 defterde olmayan kod çiziliyor", "baglar.tsv'de yok", m_defterde_yok, None),
        ("M9 ⓘ SOURCE TRACE bölümü söküldü", "Y4 SKBilgiSayfasi", m_ibolum, None),
        ("M10 kök sahnesi söküldü", "Y4 SK kökü", m_kok, None),
        ("M11 kayıttan kayıt silindi", "kayıtta YOK", m_kayittan_sil, None),
        ("M12 kodsuz SKIzKodu( dışarıda", "kodsuz SKIzKodu(", m_kodsuz, None),
        ("M13 Swift ağacı boş", "VAKUM", m_vakum, None),
        ("M14 köprü adı yanlış", "ÖLÇÜLEMEDİ", m_hic, {"SK_SUNUCU_WORKTREE": "Yok"}),
        ("M15 kod yoruma alındı", "ÇİZMİYOR", m_yorum, None),
        ("M16 kod biçimi bozuk", "8 karakterlik", m_bicim, None),
        ("M17 bağsızın gerekçesi silindi", "gerekçesiz bağsız", m_gerekce_sil, None),
        ("M18 bağlı satıra bayat gerekçe", "bayat gerekçe", m_gerekce_bayat, None),
        ("M19 ölçüm metni tek dilli (String)", "Y7", m_tek_dil, None),
        ("M20 ölçüm ham basılıyor (.sonuc)", "ham basılıyor", m_ham_basim, None),
        ("M21 dil seçimi AppLocale'den kopuk", "AppLocale'den seçmiyor", m_yerel_sabit, None),
        ("M22 TAP AGAIN koşulsuz (OFFLINE'da da)", "Y8 \"TAP AGAIN", m_ipucu_kosulsuz, None),
        ("M23 OFFLINE dalı eski tek sözcük", "Y8 OFFLINE dalı", m_offline_eski, None),
        ("M24 ikinci dokunuş kaydı istemiyor", "yeniden istemiyor", m_yeniden_istemez, None),
        ("M25 TR OFFLINE satırı dokunuş vaat ediyor", "Y8 tr:", m_tr_vaat, None),
        ("M26 EN OFFLINE satırı yok", "Y8 en:", m_en_yok, None),
        ("M27 balon ⓘ sayfasını açmıyor", "Y9 balonun", m_balon_acmaz, None),
        ("M28 kök açıcıyı balona vermiyor", "Y9 kök balon", m_kok_acici, None),
        ("M29 ⓘ sayfası kimliğini geçirmiyor", "Y9 ⓘ sayfası kendi", m_sayfa_kimligi, None),
        ("M30 alt sahnede de satır (sheet arkası)", "Y9 balonun", m_alt_sahnede_de, None),
        ("M31 varılan sayfaya bayat gerekçe", "Y9 bayat gerekçe", m_ulas_bayat, None),
        ("M32 ulaşılmaz sayfanın gerekçesi silindi", "Y9 dokunuşla varılamayan", m_ulas_sil, None),
        ("M33 giriş kodları alt sahneye kaydı", "Y9 dokunuşla varılamayan", m_giris_alt_sahne, None),
        ("M34 kayıp sayfalar deftere yazıldı (cırcır)", "Y9 CIRCIR", m_taban_ulas, None),
    ]


def main() -> int:
    kayit, hata = izler.kayit_oku()
    kok, _ = izler.sunucu_koku()
    if kayit is None or kok is None:
        print(f"🔴 ÖLÇÜLEMEDİ: gerçek kayıt yok — {hata}")
        return 1
    git_once = git_durumu()
    satirlar, gecen, toplam = [], 0, 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        ios = havuz_kur(td, kok / izler.KAYIT_REL)
        kod, cikti = kos(ios)
        if kod != 0:
            print("🔴 HAVUZ KIRMIZI BAŞLADI — sınav anlamsız:\n" + cikti[-800:])
            return 1
        for ad, beklenen, uygula, env in mutasyonlar(td, ios):
            toplam += 1
            yedek = td.parent / (td.name + ".yedek")
            shutil.copytree(td, yedek)
            try:
                uygula()
                kod, cikti = kos(ios, env)
            finally:
                shutil.rmtree(td)
                shutil.move(str(yedek), str(td))
            ilk = next((s.strip() for s in cikti.splitlines() if beklenen in s), "")
            if kod == 1 and ilk:
                gecen += 1
                satirlar.append(f"🟢 {ad:42s} → KIRMIZI  {ilk[:70]}")
            else:
                satirlar.append(f"🔴 {ad:42s} → NÖBET KÖR (çıkış {kod}, `{beklenen}` yok)")
        kod, son = kos(ios)
        satirlar.append(f"ⓘ  kapanış ölçümü (havuz, mutasyonsuz)       → "
                        f"{'🟢' if kod == 0 else '🔴'} {son.strip().splitlines()[-1][:70] if son else ''}")
        if kod != 0:
            gecen = -1
    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — kaynak_izi_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{toplam} mutasyon kırmızı yaktı · gerçek ağaç dokunulmadı "
          f"(git status değişmedi): {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == toplam and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik dosya YAZAR,
# paralel süite giremez (emsal tools/sk-bilgi/ayna_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
