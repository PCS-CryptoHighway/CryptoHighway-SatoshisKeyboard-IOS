#!/usr/bin/env python3
"""
KÖK NÖBETLERİ KÖR MÜ? — mutasyon sınavı (bulgu #54, 2026-09-22).

`root_purity_guard` ve `kok_gozlem_guard` artık TEK kök (MainTabView) yerine
üç köke bakar: MainTabView · SKKokKabuk · SKKabukKapisi. Yeşilin bir şey
söylemesi için iki nöbetin SK köklerinde kırmızıyı GÖREBİLDİĞİ kanıtlanmalı.
Bu betik SK kök dosyalarını GEÇİCİ olarak bozar, nöbeti koşar, dosyayı
BİREBİR geri yazar (try/finally) ve geri yazımı bayt bayt doğrular.

  M1  SKKokKabuk gövdesine `.overlayPreferenceValue(…)`    → root_purity 🔴
  M2  SKKokKabuk gövdesine `Anchor<CGRect>` tipi            → root_purity 🔴
      (depo ratchet'i bu jetonu taramaz: #54'ün asıl deliği buydu)
  M3  SKKokKabuk köküne `@EnvironmentObject … UserViewModel` → kok_gozlem 🔴
  M4  SKKabukKapisi dosyası geçici yok (ad bozuldu)         → ikisi de 🔴 VAKUM
  M5  `struct SKKabukKapisi: View {` adı bozuldu             → ikisi de 🔴 ÖLÇEMEDİM

Dördüncü kök `SKUyanisRoot` (M1-C, 2026-09-24) — üç nöbetin de listesinde:
  M6  SKUyanisRoot gövdesine `.overlayPreferenceValue(…)`  → root_purity 🔴
  M7  SKUyanisRoot köküne `@EnvironmentObject … UserViewModel` → kok_gozlem 🔴
      (bağsız kök: TEK bağ bile ince kök ihlalidir)
  M8  SKUyanisRoot gövdesine `normalize(…)`                → kok_kabuk_normalize 🔴
  M9  `let akis: SKUyanisAkisi` çapası bozuldu             → kok_gozlem 🔴 ÖLÇEMEDİM
  M10 SKUyanisRoot gövdesi `akis.vurus` okur (@Observable, sarmalayıcısız)
                                                           → kok_gozlem 🔴 (denetim D)
  M11 SKUyanisRoot gövdesi `@Environment(SKUyanisAkisi.self)` bağlar
                                                           → kok_gozlem 🔴 (denetim D)

Her mutasyonda çıkış 1 VE çıktıda beklenen iz aranır: başka bir sebepten
kırmızı yanmak "gördü" sayılmaz.

Koşum: python3 tools/perf/kok_nobetleri_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK_KOK = KOK / "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
SK_KAPI = KOK / "CryptoHighway/SK/Kabuk/SKKabukKapisi.swift"
SK_UYANIS = KOK / "CryptoHighway/SK/Uyanis/SKUyanisRoot.swift"
SAFLIK = KOK / "tools/perf/root_purity_guard.py"
NORMALIZE = KOK / "tools/perf/kok_kabuk_normalize_guard.py"
GOZLEM = KOK / "tools/numbers/kok_gozlem_guard.py"

# Çapalar: bugünkü dosyada TEK kez geçen satırlar.
CAPA_GOVDE = "        .skKareProbu(cekmece: $cekmeceAcik)\n"
# (`router` bildirimi SKDunyaSekmesi'nde de geçer; kökün kendi `@State`i tektir.)
CAPA_BAG = "    @State private var dunya: SKDunya = SKKokKabuk.acilisDunyasi\n"
CAPA_STRUCT = "struct SKKabukKapisi: View {"
CAPA_U_GOVDE = "        .overlay { SKUyanisDisclaimerKatmani(akis: akis) }\n"
# (`let akis` yapraklarda da geçer; kökün kendi bildirimi struct satırıyla tektir.)
CAPA_U_BAG = "struct SKUyanisRoot: View {\n    let akis: SKUyanisAkisi\n"


def kos(nobet: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(nobet)], cwd=KOK,
                       capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def degistir(hedef: Path, asil: str, capa: str, yeni: str) -> None:
    if asil.count(capa) != 1:
        raise RuntimeError(f"çapa `{capa.strip()}` {hedef.name} içinde tek değil")
    hedef.write_text(asil.replace(capa, yeni, 1), encoding="utf-8")


def main() -> int:
    asil_kok = SK_KOK.read_bytes()
    asil_kapi = SK_KAPI.read_bytes()
    asil_uyanis = SK_UYANIS.read_bytes()
    for n in (SAFLIK, GOZLEM, NORMALIZE):
        kod, cikti = kos(n)
        if kod != 0:
            print(f"🔴 SINAV VAKUMU: {n.name} MUTASYONDAN ÖNCE zaten kırmızı.")
            print(cikti[-600:])
            return 2

    k_metin = asil_kok.decode("utf-8")
    kapi_gecici = SK_KAPI.with_name(SK_KAPI.name + ".mutasyon-gecici")

    def m1():
        degistir(SK_KOK, k_metin, CAPA_GOVDE, CAPA_GOVDE +
                 "        .overlayPreferenceValue(TabBarHiddenKey.self) { _ in EmptyView() }\n")

    def m2():
        degistir(SK_KOK, k_metin, CAPA_BAG, CAPA_BAG +
                 "    @State private var cerceve: Anchor<CGRect>?\n")

    def m3():
        degistir(SK_KOK, k_metin, CAPA_BAG, CAPA_BAG +
                 "    @EnvironmentObject private var userVM: UserViewModel\n")

    def m4():
        SK_KAPI.rename(kapi_gecici)

    def m5():
        degistir(SK_KAPI, asil_kapi.decode("utf-8"), CAPA_STRUCT,
                 "struct SKKabukKapisiBOZUK: View {")

    u_metin = asil_uyanis.decode("utf-8")

    def m6():
        degistir(SK_UYANIS, u_metin, CAPA_U_GOVDE, CAPA_U_GOVDE +
                 "        .overlayPreferenceValue(TabBarHiddenKey.self) { _ in EmptyView() }\n")

    def m7():
        degistir(SK_UYANIS, u_metin, CAPA_U_BAG, CAPA_U_BAG +
                 "    @EnvironmentObject private var userVM: UserViewModel\n")

    def m8():
        degistir(SK_UYANIS, u_metin, CAPA_U_GOVDE, CAPA_U_GOVDE +
                 "        .padding(normalize(4))\n")

    def m9():
        degistir(SK_UYANIS, u_metin, CAPA_U_BAG, "struct SKUyanisRoot: View {\n    let akisBOZUK: SKUyanisAkisi\n")

    def m10():
        degistir(SK_UYANIS, u_metin, CAPA_U_GOVDE, CAPA_U_GOVDE +
                 "        .id(akis.vurus)\n")

    def m11():
        degistir(SK_UYANIS, u_metin, CAPA_U_BAG, CAPA_U_BAG +
                 "    @Environment(SKUyanisAkisi.self) private var akisOrtam\n")

    # (ad, mutasyon, [(nöbet, çıktıda beklenen iz)])
    sinavlar = [
        ("M1 overlayPreferenceValue → SKKokKabuk", m1,
         [(SAFLIK, "SKKokKabuk.swift:")]),
        ("M2 Anchor<CGRect> → SKKokKabuk", m2,
         [(SAFLIK, "SKKokKabuk.swift:")]),
        ("M3 @EnvironmentObject UserViewModel → SKKokKabuk", m3,
         [(GOZLEM, "[SKKokKabuk]")]),
        ("M4 SKKabukKapisi.swift yok", m4,
         [(SAFLIK, "VAKUM"), (GOZLEM, "VAKUM")]),
        ("M5 struct SKKabukKapisi adı bozuk", m5,
         [(SAFLIK, "ÖLÇEMEDİM"), (GOZLEM, "ÖLÇEMEDİM")]),
        ("M6 overlayPreferenceValue → SKUyanisRoot", m6,
         [(SAFLIK, "SKUyanisRoot.swift:")]),
        ("M7 @EnvironmentObject UserViewModel → SKUyanisRoot", m7,
         [(GOZLEM, "[SKUyanisRoot]")]),
        ("M8 normalize( → SKUyanisRoot", m8,
         [(NORMALIZE, "SKUyanisRoot")]),
        ("M9 SKUyanisRoot çapası bozuk", m9,
         [(GOZLEM, "ÖLÇEMEDİM")]),
        ("M10 @Observable okuma → SKUyanisRoot", m10,
         [(GOZLEM, "@Observable okuması")]),
        ("M11 @Environment(Tip.self) → SKUyanisRoot", m11,
         [(GOZLEM, "@Observable okuması")]),
    ]

    kor = 0
    for ad, mutasyon, beklenen in sinavlar:
        sonuc = []
        try:
            mutasyon()
            for nobet, iz in beklenen:
                sonuc.append((nobet, iz, *kos(nobet)))
        except (RuntimeError, OSError) as e:
            print(f"🔴 SINAV VAKUMU: {ad} kurulamadı — {e}")
            return 2
        finally:
            if kapi_gecici.exists():
                kapi_gecici.rename(SK_KAPI)
            SK_KOK.write_bytes(asil_kok)
            SK_KAPI.write_bytes(asil_kapi)
            SK_UYANIS.write_bytes(asil_uyanis)
        for nobet, iz, kod, cikti in sonuc:
            ilk = next((s.strip() for s in cikti.splitlines()
                        if "🔴" in s or "✕" in s), "—")
            if kod == 1 and iz in cikti:
                print(f"  ✅ {ad} · {nobet.stem} KIRMIZI  ({ilk[:110]})")
            else:
                kor += 1
                print(f"  🔴 {ad} · {nobet.stem} KÖR: çıkış {kod}, iz `{iz}` "
                      f"{'var' if iz in cikti else 'YOK'}")

    if (SK_KOK.read_bytes() != asil_kok or SK_KAPI.read_bytes() != asil_kapi
            or SK_UYANIS.read_bytes() != asil_uyanis):
        print("🔴 GERİ YAZIM BOZUK: SK kök dosyaları asıl baytlarına dönmedi.")
        return 1
    if kor:
        print(f"🔴 {kor} sınavda nöbet KÖR.")
        return 1
    print(f"✅ KÖK NÖBETLERİ GÖRÜYOR — {len(sinavlar)} mutasyonun hepsi kırmızı, "
          "dosyalar bayt bayt geri yazıldı")
    return 0


# ⚠ Keşif deseni tek parça YAZILMAZ: `nobetler.sh` o deseni NÖBET sayar ve bir
# mutasyon koşusu paralel suite girip öteki nöbetlerin okuduğu ağacı oyardı.
# Emsal kuyruk: tools/numbers/activity_kart_envanteri_mutasyon.py.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
