#!/usr/bin/env python3
"""x25_olcer_aralik_guard mutasyonu — her mutant geçici kopyada nöbeti KIRMIZI yakmalı (çıkış 1).

Kopya `CryptoHighway/` ağacının tamamıdır (A3 bütün Swift'i tarar); nöbet `SK_X25_KOK` ile kopyaya bakar.
#489: kopya bir git deposudur (bozulmamış ağaç HEAD'e işlenir, `refs/remotes/origin/sk` = o commit) → K3 DENGE tabanı
nöbetin KENDİ seçtiği `merge-base(HEAD, origin/sk)`. M19 silmeyi dalda COMMIT eder (taban HEAD'e kayarsa kör kalır);
M22 iniş sonrası (HEAD = origin/sk ucu) aynı silme; M23 nobetler.sh ortam bloğu miras izni siler; M24–M26 izin
sınırı / biçimi; Y5/Y6 commit izli bilinçli silme yeşil. M20/M21 K2 eşiklerini sınırın hemen altında sınar (Y3/Y4 sınırın üstü yeşil) — eşik gevşerse kırmızı söner.
Y-mutantlar (meşru taşıma) nöbeti YEŞİL bırakmalı (çıkış 0).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x25_olcer_aralik_guard.py"
KATMAN = "CryptoHighway/SK/Bilgi/SKIkiKatman.swift"
GECMIS = "CryptoHighway/View/Main/History/HistoryView.swift"
# #488: SK eşiği saran sözleşmeye taşındı (skTekSatir yok) → M10 çapası tek satır zincirindeki deneme töreni başlığı.
TOREN = "CryptoHighway/SK/Rehber/SKDenemeToreni.swift"
PNL = "CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift"
# M12 kabı: Text → aralık → kapsül zemin + çerçeve (çok satırlı parantez kümeleri) → skTekSatir. Eski çapa HistoryView
# «SIMULATED» mührüydü; X390 (4319ef241) onu `.rdlYazi(.rozet)`e taşıdı → çapa öldü (#491). Aynı biçimin bugünkü karşılığı:
HOLO = "CryptoHighway/NewComponents/Common/HoloFrame.swift"
LSA = "CryptoHighway/SK/Lsa/SKLsaEkrani.swift"
LSA_SATIR = 'Text(SKLsaMetin.t("lsa.coin")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()'


def metin(yol: str, eski: str, yeni: str):
    def uygula(td: Path) -> None:
        p = td / yol
        s = p.read_text(encoding="utf-8")
        if eski not in s:
            raise LookupError("ÇAPA YOK")
        p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return uygula


def bosalt(td: Path) -> None:
    for p in (td / "CryptoHighway").rglob("*.swift"):
        if p.name != "SKIkiKatman.swift":
            p.unlink()


def yarim(td: Path) -> None:
    for i, p in enumerate(sorted((td / "CryptoHighway").rglob("*.swift"))):
        if i % 2 and p.name != "SKIkiKatman.swift":
            p.unlink()


SAYILI = (".skTekSatir()", ".skSatirSarar(")
CAPA_ADLARI = {"SKArenaDuelEkrani.swift", "SKLsaEkrani.swift", "SKMergeFallEkrani.swift", "SKCoinsGovdesi.swift",
               "SKLaserEkrani.swift", "HistoryView.swift", "HoloFrame.swift", "PnLCelebrationOverlay.swift"}


def sayimsiz(td: Path) -> tuple[int, list[Path]]:
    """(yardımcının evi hariç Swift sayısı, sayım vermeyen çapa dışı dosyalar) — K2 sınır vakaları K1/K3'e dokunmasın."""
    hepsi = [p for p in sorted((td / "CryptoHighway").rglob("*.swift")) if p.name != "SKIkiKatman.swift"]
    bos = [p for p in hepsi if p.name not in CAPA_ADLARI
           and not any(x in p.read_text(encoding="utf-8") for x in SAYILI)]
    return len(hepsi), bos


def disk_sinir(fark: int):
    """Diskten sayım vermeyen k dosya sil; k = floor(%5·N)+1+fark (fark 0 → oran %95'in hemen altı, -1 → sınırda)."""
    def uygula(td: Path) -> None:
        n, bos = sayimsiz(td)
        for p in bos[: int(n * 0.05) + 1 + fark]:
            p.unlink()
    return uygula


def tarama_sinir(fark: int):
    """Nöbetin tarama listesinden sayım vermeyen k dosya düşer; k = floor(%1·N)+1+fark."""
    return ('    return [p for p in sorted(UYG.rglob("*.swift")) if p.name != "SKIkiKatman.swift"]',
            '    t = [p for p in sorted(UYG.rglob("*.swift")) if p.name != "SKIkiKatman.swift"]\n'
            '    bos = [p for p in t if p.name not in ' + repr(sorted(CAPA_ADLARI)) + '\n'
            '           and not any(x in p.read_text(encoding="utf-8") for x in ' + repr(SAYILI) + ')]\n'
            f'    dus = set(bos[: int(len(t) * 0.01) + 1 + ({fark})])\n'
            '    return [p for p in t if p not in dus]')


GIT_ENV_DISI = {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"}


def _git(td: Path, *arg: str) -> str:
    env = {k: v for k, v in os.environ.items() if k not in GIT_ENV_DISI}
    return subprocess.run(["git", "-C", str(td), *arg], check=True, capture_output=True, text=True, env=env,
                          timeout=300).stdout.strip()


def commitli_silme(iz: str | None = None, uca_tasi: bool = False):
    """LSA coin etiketini sil + dalda COMMIT et (iz → `X25-Silme:` commit izi; uca_tasi → origin/sk = HEAD, iniş sonrası)."""
    def uygula(td: Path) -> None:
        metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", ""))(td)
        _git(td, "add", "-A", "CryptoHighway")
        mesaj = "dalda silme" + (f"\n\nX25-Silme: {iz}" if iz else "")
        _git(td, "-c", "user.name=x25-mutasyon", "-c", "user.email=x25@invalid", "commit", "-q", "--no-verify",
             "-m", mesaj)
        if uca_tasi:
            _git(td, "update-ref", "refs/remotes/origin/sk", "HEAD")
    return uygula


KOR_TARAMA = ('    return [p for p in sorted(UYG.rglob("*.swift")) if p.name != "SKIkiKatman.swift"]',
              '    t = [p for p in sorted(UYG.rglob("*.swift")) if p.name != "SKIkiKatman.swift"]\n    return t[: len(t) // 2]')

# (ad, uygula, beklenen çıkış, nöbet metni değişimi (eski, yeni) | None, ek env)
MUTANTLAR = [
    ("M1 ölçer atanın aralığını sıfırlamaz (549 hâli)", metin(KATMAN, ".fixedSize().skOlcumDisAraliksiz().hidden()",
                                                             ".fixedSize().hidden()")),
    ("M2 sıfırlayıcı boş", metin(KATMAN, "func skOlcumDisAraliksiz() -> some View { tracking(0) }",
                                 "func skOlcumDisAraliksiz() -> some View { self }")),
    ("M3 sıfırlayıcı yanlış değer", metin(KATMAN, "func skOlcumDisAraliksiz() -> some View { tracking(0) }",
                                         "func skOlcumDisAraliksiz() -> some View { tracking(0.5) }")),
    ("M4 skHarfAraligi ölçüm kipini dinlemez", metin(KATMAN, ".tracking(araliksiz ? 0 : pt)", ".tracking(pt)")),
    ("M5 skHarfAraligi harf başı bildirmez", metin(KATMAN, "value: araliksiz ? pt : 0)", "value: 0)")),
    ("M6 skHarfAraligi çizimi farklı", metin(KATMAN, ".tracking(araliksiz ? 0 : pt)", ".tracking(araliksiz ? 0 : pt * 0.9)")),
    ("M7 Release yolu aralıksız", metin(KATMAN, "        #else\n        content.tracking(pt)\n        #endif",
                                         "        #else\n        content\n        #endif")),
    ("M8 ölçüm bloğu DEBUG dışında", metin(KATMAN, "// HARF-ARALIGI-OLCUM-SAF:BAS", "#endif\n// HARF-ARALIGI-OLCUM-SAF:BAS")),
    ("M9 zincire Text'e yapışık tracking döndü", metin(GECMIS, ".skHarfAraligi(1)", ".tracking(1)")),
    ("M10 zincire kerning", metin(TOREN, ".skHarfAraligi(normalize(3.6))", ".kerning(normalize(3.6))")),
    ("M11 yorumlu satırdaki aralık (PnL nefes)", metin(PNL, ".skHarfAraligi(2 + CGFloat(heatTier) * 0.6)",
                                                     ".tracking(2 + CGFloat(heatTier) * 0.6)")),
    ("M12 kabın içindeki yazıda tracking (HoloFrame künye kapsülü)",
     metin(HOLO, ".foregroundStyle(accent.color)\n                    .skHarfAraligi(2)",
           ".foregroundStyle(accent.color)\n                    .tracking(2)")),
    ("M13 vakum: ağaç boş", bosalt),
]
MUTANTLAR = [(ad, f, 1, None, {}) for ad, f in MUTANTLAR] + [
    ("M14 vakum: ağaç yarım (her ikinci Swift silindi)", yarim, 1, None, {}),
    ("M15 tarama köreltildi (dosya listesinin yarısı)", lambda td: None, 1, KOR_TARAMA, {}),
    ("M16 skTekSatir ifadesi sessizce silindi (LSA coin etiketi)",
     metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 1, None, {}),
    ("M17 taban okunamıyor (ref yok) → ÖLÇÜLEMEDİ", lambda td: None, 1, None, {"SK_X25_TABAN_REF": "yok-489"}),
    ("M18 silme izni biçimsiz (issue yok)", metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 1, None,
     {"SK_X25_SILME": "1"}),
    ("M19 dalda COMMIT edilmiş sessiz silme (taban merge-base olmalı, HEAD değil)", commitli_silme(), 1, None, {}),
    ("M22 iniş sonrası (HEAD = origin/sk ucu) commit'li sessiz silme (taban HEAD~1 olmalı)",
     commitli_silme(uca_tasi=True), 1, None, {}),
    ("M27 filo işareti altında env izni YOK SAYILIR (SK_NOBET_FILO=1 + SK_X25_SILME, nöbet katmanı)",
     metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 1, None,
     {"SK_X25_SILME": "1 #489", "SK_NOBET_FILO": "1"}),
    ("M23 nobetler.sh ortam bloğu miras izni siler (işaret kaldırılınca da, kabuk katmanı)",
     metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 1, None, {"SK_X25_SILME": "1 #489", "_FILO": "1"}),
    ("M24 izin üst sınırı aşıldı (21 > 20)", metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 1, None,
     {"SK_X25_SILME": "21 #489"}),
    ("M25 commit izi biçimsiz (`X25-Silme: 1`, issue yok)", commitli_silme(iz="1"), 1, None, {}),
    ("M26 commit izi üst sınırı aşıyor (`X25-Silme: 21 #489`)", commitli_silme(iz="21 #489"), 1, None, {}),
    ("Y5 commit izli bilinçli silme (`X25-Silme: 1 #489`, YEŞİL kalmalı)", commitli_silme(iz="1 #489"), 0, None, {}),
    ("Y6 iniş sonrası commit izli silme (HEAD~1..HEAD izi görünür, YEŞİL kalmalı)",
     commitli_silme(iz="1 #489", uca_tasi=True), 0, None, {}),
    ("M20 tarama oranı %99'un hemen altı (sayımsız dosyalar düştü)", lambda td: None, 1, tarama_sinir(0), {}),
    ("M21 disk oranı %95'in hemen altı (sayımsız dosyalar silindi)", disk_sinir(0), 1, None, {}),
    ("Y3 tarama oranı sınırda (YEŞİL kalmalı)", lambda td: None, 0, tarama_sinir(-1), {}),
    ("Y4 disk oranı sınırda (YEŞİL kalmalı)", disk_sinir(-1), 0, None, {}),
    ("Y1 meşru taşıma: tek satır → sarar (YEŞİL kalmalı)",
     metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", ".skSatirSarar(dogalEn: true)")), 0, None, {}),
    ("Y2 bilinçli silme izinli (SK_X25_SILME=\"1 #489\", YEŞİL kalmalı)",
     metin(LSA, LSA_SATIR, LSA_SATIR.replace(".skTekSatir()", "")), 0, None, {"SK_X25_SILME": "1 #489"}),
]


def kos(td: Path, nobet_degisimi=None, ek_env=None) -> int:
    nobet = NOBET
    if nobet_degisimi:
        kaynak = NOBET.read_text(encoding="utf-8")
        if nobet_degisimi[0] not in kaynak:
            raise LookupError("ÇAPA YOK")
        nobet = td / "nobet_mutant.py"
        nobet.write_text(kaynak.replace(nobet_degisimi[0], nobet_degisimi[1], 1), encoding="utf-8")
    env = {k: v for k, v in os.environ.items() if k not in {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE",
                                                          "SK_X25_SILME", "SK_X25_TABAN_REF", "SK_NOBET_FILO"}}
    ek = dict(ek_env or {})
    komut = [sys.executable, str(nobet)]
    if ek.pop("_FILO", None):
        # nobetler.sh'ın GERÇEK ortam bloğu (#489-FILO-ORTAM) bu kabukta koşar; işaret kaldırılır ki yalnız `unset`
        # katmanı sınansın (nöbet katmanı M27) — blok izni silmezse izin sızar → yeşil → vaka söner.
        komut = ["bash", "-c", 'eval "$(sed -n "/#489-FILO-ORTAM:BAS/,/#489-FILO-ORTAM:SON/p" "$1")"; unset SK_NOBET_FILO; exec "$2" "$3"',
                 "x25", str(KOK / "tools/nobetler.sh"), sys.executable, str(nobet)]
    return subprocess.run(komut, capture_output=True, text=True,
                          env={**env, "SK_X25_KOK": str(td), **ek}).returncode


def depo(td: Path) -> None:
    env = {k: v for k, v in os.environ.items() if k not in {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"}}
    for arg in (["init", "-q"], ["add", "-A", "CryptoHighway"],
                ["-c", "user.name=x25-mutasyon", "-c", "user.email=x25@invalid", "commit", "-q", "--no-verify",
                 "-m", "taban"], ["update-ref", "refs/remotes/origin/sk", "HEAD"], ["tag", "x25-taban"],
                ["-c", "user.name=x25-mutasyon", "-c", "user.email=x25@invalid", "commit", "-q", "--no-verify",
                 "--allow-empty", "-m", "dal ucu"], ["tag", "x25-uc"]):
        # kopya gerçek dal gibi: origin/sk = taban, HEAD bir commit önde (HEAD~1 iniş sonrası vakası için de var)
        subprocess.run(["git", "-C", str(td), *arg], check=True, capture_output=True, env=env, timeout=300)


def basa_don(td: Path) -> None:
    """Bir vaka dalda commit attıysa HEAD'i tabana geri al (sonraki vakaların tabanı aynı kalsın)."""
    env = {k: v for k, v in os.environ.items() if k not in {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"}}
    for arg in (["reset", "-q", "--soft", "x25-uc"], ["update-ref", "refs/remotes/origin/sk", "x25-taban"]):
        subprocess.run(["git", "-C", str(td), *arg], check=True, capture_output=True, env=env, timeout=300)


def kopya(td: Path) -> None:
    hedef = td / "CryptoHighway"
    if hedef.exists():
        shutil.rmtree(hedef)
    shutil.copytree(KOK / "CryptoHighway", hedef, ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.mp3", "*.wav"))


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        depo(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, uygula, beklenen, nobet_degisimi, ek_env in MUTANTLAR:
            basa_don(td)
            kopya(td)
            try:
                uygula(td)
                r = kos(td, nobet_degisimi, ek_env)
            except LookupError:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            print(f"{'✅' if r == beklenen else '🔴'} {ad} → çıkış {r} (beklenen {beklenen})")
            kotu += r != beklenen
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
