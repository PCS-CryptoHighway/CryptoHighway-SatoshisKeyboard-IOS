#!/usr/bin/env python3
"""YEŞİLİN KAPSAMI — bir nöbet NE ÖLÇTÜĞÜNÜ söylemeden "temiz" diyemez.

═══ NEDEN (2026-09-15 · hüküm 21.240) ══════════════════════════════════════
Bugün AYNI kusur ÜÇ kez gerçek hata sakladı:

  21.234  `tus_grameri_guard`ın gövde okuması buton bittikten sonra
          körlemesine 200 karakter daha alıyordu → DÖRT gerçek tuş kusuru
          "kendi kabı var" diye atlanmıştı.
  21.239  `reduce_motion_kapisi_guard` yalnız `RDLMotion.` taşıyan çağrılara
          bakıyordu → animasyonların %59'u "Hareketi Azalt"ı yok sayıyordu
          ve nöbet YEŞİLDİ.
  (+ bu nöbeti yazarken kendi ölçüm aracım da satır tabanlı okudu ve bir
     nöbeti haksız yere "sayısız" saydı — çok satırlı `print(` körlüğü.)

Üçünün ortak şekli: NÖBETİN YEŞİLİ, ÖLÇTÜĞÜ KAPSAM KADAR GEÇERLİDİR.
Ve kapsamı okunabilir kılan tek şey, yeşil satırın bir SAYI taşımasıdır:

    ✅ SAYFA KENARI HİZADA (38 sayfa 16pt · 14 kenardan kenara · 53 tarandı)
    ✅ X TEMİZ                                       ← ne ölçtü? BİLİNMİYOR

İkincisi körlükten ayırt edilemez. `all([])` her zaman True'dur; sayı
basmayan bir yeşil, o True'yu bir ölçüm gibi gösterir.

YASA Y1 — SAYISIZ YEŞİL ARTMAZ  (mandal)
    Yeşilinde hiçbir ölçülmüş nicelik taşımayan nöbet sayısı `TABAN`ı
    aşarsa KIRMIZI. Yeni yazılan her nöbet sayısını basar.

🔴 VAKUM KAPISI (Y0) — hiç nöbet bulunamazsa "temiz" DEMEZ.

⚠ KAPSAM, YAZILI — VE BU NÖBET KENDİ KURALINA TABİDİR:
  · Ölçüm KAYNAK üzerinden yapılır, çıktı üzerinden değil: `nobetler.sh`
    mesajları ~60 karakterde KIRPAR ve kırpılmış metinden "sayı yok"
    sonucu çıkarmak, sayıyı geç basan nöbeti haksız yere suçlamaktır.
  · `print(` ÇOK SATIRLI olabilir; okuma ✅'ten geriye `print(`e yürür ve
    ileriye DENGELİ PARANTEZLE gider. (İlk sürüm satır tabanlıydı ve bir
    nöbeti yanlış suçladı — düzeltildi.)
  · "Başarı satırı farklı biçimde" olan nöbetler AYRI sayılır ve mandala
    DAHİL DEĞİLDİR: onları suçlamak ölçmediğim şeyi suçlamak olurdu.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
TABAN_DOSYA = Path(__file__).with_name("yesil_kapsami_taban.txt")
KESIF = "sys.exit(main())"
NOBET_DIBI = 200          # vakum: bu sayıdan az nöbet bulunursa tarama daralmıştır


def basari_cagrilari(t: str):
    """✅ taşıyan `print(` çağrılarının TAMAMI (çok satırlı dahil)."""
    out = []
    for m in re.finditer("✅", t):
        bas = t.rfind("print(", max(0, m.start() - 400), m.start())
        if bas < 0:
            continue
        d, son = 0, None
        for k in range(bas + 5, min(len(t), bas + 2000)):
            if t[k] == "(":
                d += 1
            elif t[k] == ")":
                d -= 1
                if d == 0:
                    son = k
                    break
        if son:
            out.append(t[bas:son + 1])
    return out


def olc():
    sayili, sayisiz, farkli = [], [], []
    for p in sorted((KOK / "tools").rglob("*.py")):
        if "__pycache__" in p.parts:
            continue
        try:
            t = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if KESIF not in t:
            continue
        ad = str(p.relative_to(KOK))
        cagrilar = basari_cagrilari(t)
        if not cagrilar:
            farkli.append(ad)
            continue
        if any("{" in c and "}" in c for c in cagrilar):
            sayili.append(ad)
        else:
            sayisiz.append(ad)
    return sayili, sayisiz, farkli


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = s.strip()
        if s and not s.startswith("#"):
            try:
                return int(s.split()[0])
            except ValueError:
                return None
    return None


def taban_yaz(n, not_=""):
    TABAN_DOSYA.write_text(
        "# YEŞİLİN KAPSAMI MANDALI — ölçülmüş nicelik BASMAYAN nöbet sayısı\n"
        f"# {not_}\n{n}\n", encoding="utf-8")


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    sayili, sayisiz, farkli = olc()
    toplam = len(sayili) + len(sayisiz) + len(farkli)

    # Y0 — VAKUM
    if toplam < NOBET_DIBI:
        print(f"🔴 Y0 VAKUM: yalnız {toplam} nöbet bulundu (< {NOBET_DIBI}).")
        print("   Tarama daralmış; bu 'temiz' değil KÖRLÜKTÜR.")
        return 1

    taban = taban_oku()
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/yesil_kapsami_guard.py --ilk-olcum")
            return 1
        taban_yaz(len(sayisiz), "İlk ölçüm 2026-09-15 · hüküm 21.240.")
        print(f"ⓘ taban yazıldı: {len(sayisiz)} (ilk ölçüm)")
        return 0

    if len(sayisiz) > taban:
        print(f"🔴 Y1 SAYISIZ YEŞİL ARTTI: {len(sayisiz)} > taban {taban}")
        print("   Bir nöbet NE ÖLÇTÜĞÜNÜ söylemeden 'temiz' diyemez:")
        print("   sayı basmayan bir yeşil, körlükten ayırt edilemez.")
        return 1

    if len(sayisiz) < taban:
        taban_yaz(len(sayisiz), f"MANDAL: {taban} → {len(sayisiz)}")
        print(f"🟢 MANDAL SIKILDI: {taban} → {len(sayisiz)}")

    print(f"✅ YEŞİLİN KAPSAMI TUTUYOR  ({toplam} nöbet · {len(sayili)} sayı basıyor "
          f"· {len(sayisiz)} basmıyor (taban {max(taban, len(sayisiz))}) "
          f"· {len(farkli)} farklı biçim — mandal dışı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
