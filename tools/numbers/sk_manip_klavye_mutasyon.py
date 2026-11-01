#!/usr/bin/env python3
"""
MUTASYON SINAVI — `sk_manip_klavye_guard.py` (sk-k6-birlesim-6 tur 14c, 2026-10-08)

  M1 · DTO `keyboard` alanı düşer                          → M1
  M2 · DTO `closeReason` alanı düşer                        → M1
  M3 · manip satırı klavye adını basmaz                     → M2
  M4 · manip satırı adı kaldıraçtan türetir                 → M2
  M5 · terminal kartı yine kaldıraçtan `arti: 0`            → M3
  M6 · kapanan satır trial-ended'i adlandırmaz              → M4
       (tur 17: çapa Server anahtarlı `case .trialEnded?` satırı)
  M7 · Server kökü Blok 73'süz (sözleşme yok)               → M5
  M8 · (tur 15) `sunucuSebebi` legend-lost'u düşürür         → M6
  M9 · (tur 15) Server kökü Blok 83'süz (legend-lost yok)   → M5
       (`Server-tur14-kok`; kök yoksa ölçülemedi = kırmızı)
  M10 · (tur 15) EQUIPPED KEYBOARD adı yine kaldıraç bandından → M7
  M11 · (tur 15) kart kotasyon özetini okumaz (yalnız pozisyon) → M7
  M12 · (tur 15) özet yokken yedek yine bant adı + "+0"         → M7
  M13 · (tur 17) kapanış adı yine terminal çözücüsünden          → M8
  M14 · (tur 17) legend-lost Server anahtarı yerine CLOSED        → M8
  M15 · (tur 17) Server kökü Blok 87'siz (`Server-birlesim-7`)    → M8
  KONTROL · terminal kartı yorum satırında `gorunenAd(kademe: SKAjan.kademe(kaldirac:` geçer → yeşil

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
M7 dosya değiştirmez, kökü değiştirir (`SK_SUNUCU_WORKTREE=Server-birlesim-6`).
544-c: `Server-birlesim-6/-7` klasörleri silindi (M7/M15 rc=2 → KAÇTI). İkisi artık
güncel kökün nöbetin okuduğu beş dosyasını geçici köke kopyalar ve YALNIZ o Blok'un
izini söker (`CHW_SERVER=<geçici>`); dokunulmamış geçici kök önce YEŞİL olmalı (vakum).
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/sk_manip_klavye_guard.py"
DTO = APP / "SK/Servis/SKPiyasaServisi.swift"
BILET = APP / "SK/Ekranlar/Manipulation/SKManipBileti.swift"
TERMINAL = APP / "SK/Terminal/SKPozisyonPaneli.swift"
YUVA = APP / "SK/Terminal/SKKlavyeYuvasi.swift"
KORUNAN = [NOBET, DTO, BILET, TERMINAL, YUVA]
sys.path.insert(0, str(KOK / "tools/ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)
SUNUCU_DOSYALARI = ["src/features/sk-piyasa/manip.service.ts", "src/features/sk-piyasa/manip-market.rules.ts",
                    "src/features/sk-terminal/terminal.service.ts",
                    "src/content/sk/i18n/en/m3.json", "src/content/sk/i18n/tr/m3.json"]


def kos(ortam=None):
    env = dict(os.environ)
    if ortam:
        env.update(ortam)
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
    return r.returncode, (r.stdout + r.stderr)


def gecici_kok_kos(bozucu=None):
    """Güncel kökün beş dosyası geçici köke; `bozucu` (rel, eski, yeni) listesi uygulanır."""
    kaynak = ortak_kok()
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in SUNUCU_DOSYALARI:
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(kaynak / rel, td / rel)
        for rel, eski, yeni in bozucu or []:
            degis(td / rel, eski, yeni)
        env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
        env["CHW_SERVER"] = str(td)
        r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
        return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUT = [
    ("M1 keyboard düşer", DTO, "    var keyboard: SKKlavyeOzetiDTO? = nil\n    /// `manual", "    /// `manual", "M1"),
    ("M2 closeReason düşer", DTO, "    var closeReason: String? = nil\n", "    var kapanisSebebi: String? = nil\n", "M1"),
    ("M3 ad basılmaz", BILET, "            if let kb = p.keyboard {\n                Text(verbatim: kb.name)",
     "            if let kb = Optional(p.id) {\n                Text(verbatim: kb)", "M2"),
    ("M4 kaldıraçtan ad", BILET, "                Text(verbatim: kb.name)\n                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)",
     "                Text(verbatim: kb.name + SKKlavyeMerdiveni.gorunenAd(kademe: .standard, arti: 0))\n                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)", "M2"),
    ("M5 terminal +0", TERMINAL, "                if let kb = pozisyon.keyboard {\n                    Text(verbatim: kb.name)",
     "                if let kb = Optional(SKKlavyeMerdiveni.gorunenAd(kademe: SKAjan.kademe(kaldirac: pozisyon.leverage) ?? .standard, arti: 0)) {\n                    Text(verbatim: kb)", "M3"),
    ("M6 sunucu sebebi adsız", BILET, '        case .trialEnded?: return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.denemeBitti", "TRIAL ENDED")\n', "", "M4"),
    ("M13 ad yine terminal çözücüsünden", BILET,
     '        case .legendLost?: return SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.klavyeKaybedildi", "KEYBOARD LOST")\n',
     '        case .legendLost?: return SKIslemSebebi.metin("legend-lost").buyukHarf(.dil)\n', "M8"),
    ("M14 legend-lost Server anahtarı yerine CLOSED", BILET,
     '"sk.m3.piyasa.pozisyon.klavyeKaybedildi", "KEYBOARD LOST"', '"sk.m3.piyasa.pozisyon.kapandi", "KEYBOARD LOST"', "M8"),
    ("M8 legend-lost CLOSED", DTO, "        case .legendLost?: return .legendLost\n", "", "M6"),
    ("M10 dock kaldıraçtan ad", YUVA, "            Text(verbatim: ad)\n",
     "            Text(verbatim: SKKlavyeMerdiveni.gorunenAd(kademe: kademe, arti: 0))\n", "M7"),
    ("M11 dock kotasyonsuz", YUVA, "{ durum.klavye ?? pozisyon?.keyboard }", "{ pozisyon?.keyboard }", "M7"),
    ("M12 dock yedek +0", YUVA, '{ ozet?.name ?? "—" }', "{ ozet?.name ?? SKKlavyeMerdiveni.gorunenAd(kademe: kademe, arti: 0) }", "M7"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        rc, cikti = gecici_kok_kos()
        vakumsuz = rc == 0
        print(f"{'✓' if vakumsuz else '✕'} geçici kök (dokunulmamış) yeşil: rc={rc}")
        sonuc.append(vakumsuz)
        rc, cikti = gecici_kok_kos([("src/features/sk-piyasa/manip.service.ts",
                                     "  keyboard: KlavyeOzeti | null;\n", "")])
        yakaladi = rc != 0 and "M5" in cikti and "Blok 73" in cikti
        print(f"{'✓' if yakaladi else '✕'} M7 Blok 73'süz kök: rc={rc} iz=M5 {'yakalandı' if yakaladi else 'KAÇTI'}")
        sonuc.append(yakaladi)
        rc, cikti = kos({"SK_SUNUCU_WORKTREE": "Server-tur14-kok"})
        yakaladi = rc != 0 and "legend-lost" in cikti and "M5" in cikti
        print(f"{'✓' if yakaladi else '✕'} M9 Blok 83'süz kök: rc={rc} iz=M5 legend-lost {'yakalandı' if yakaladi else 'KAÇTI'}")
        sonuc.append(yakaladi)
        rc, cikti = gecici_kok_kos([(f"src/content/sk/i18n/{d}/m3.json", f'"piyasa.pozisyon.{a}"', f'"piyasa.pozisyon.{a}_yok"')
                                    for d in ("en", "tr") for a in ("denemeBitti", "klavyeKaybedildi")])
        yakaladi = rc != 0 and "M8" in cikti and "Blok 87" in cikti
        print(f"{'✓' if yakaladi else '✕'} M15 Blok 87'siz kök (m3 kapanış anahtarı yok): rc={rc} iz=M8 {'yakalandı' if yakaladi else 'KAÇTI'}")
        sonuc.append(yakaladi)
        degis(TERMINAL, "                // Klavye adı SUNUCUNUN özetinden",
              "                // eski: gorunenAd(kademe: SKAjan.kademe(kaldirac: pozisyon.leverage)\n                // Klavye adı SUNUCUNUN özetinden")
        rc, _ = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL yorum satırı: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} SK MANİP KLAVYE MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
