#!/usr/bin/env python3
"""
METİN SIĞMA NÖBETİ — tek satır sözleşmesi bir üslup değil bir BİLEŞEN
(M1-B3, 2026-09-22)

═══ KURAL (plan §0.3 · yerleşim B) ═══════════════════════════════════════════
*"Tek satır sözleşmesi (label/dt/dd/th/h2 kırılmaz)."* Uygulaması:
`lineLimit(1)` + `minimumScaleFactor(0.76)`.

İki sayı da karardır. 0,76'nın gerekçesi TR'dir: TR dizeleri EN'in ~1,3
katına çıkabiliyor (`kisa_yuva_tasma_guard`ın kendi ölçümü) ve 1/1,3 ≈ 0,77.
Altına inen bir taban okunaksızlığı gizler; üstü kırpar.

═══ NEDEN BİLEŞEN, NEDEN NÖBET ══════════════════════════════════════════════
Bir üslup kuralı her ekranda yeniden hatırlanmak zorundadır ve bir gün
hatırlanmaz. M1-B2'nin sonunda depoda TEK bir yer bu çifti elle yazıyordu
(`SKCekmece:159`) — bir tanesi yeter: ikincisi 0,7 yazar, üçüncüsü unutur ve
sözleşme üç lehçeye bölünür. Bu nöbet bölünmeyi ölçer.

═══ ÜÇ YASA ═════════════════════════════════════════════════════════════════
  Y1 · TEK KAYNAK  — `minimumScaleFactor(` SK altında YALNIZ sözleşme
                     dosyasında geçer; başka her yer `skTekSatir()` çağırır.
  Y2 · SAYI        — `SKMetinSozlesmesi.asgariOlcek == 0.76`.
  Y3 · KAPSAM      — kırılmaması KARAR olan rollerle çizilen her yazı
                     zinciri `skTekSatir()` taşır.

═══ KAPSAM DIŞI, VE SEBEBİ YAZILI ═══════════════════════════════════════════
`.satirMetni` ve `.mantra` bu nöbetin dışındadır. Sebep: `.satirMetni` iki
ayrı işte kullanılıyor — çekmecenin KIRILMAMASI gereken satırında ve ⓘ
sayfasının SARILMASI gereken paragrafında. Küçültülerek sığdırılan bir
paragraf okunmaz hâle gelir, yani o rolü kapsama almak yanlış olurdu.
Ayrımı ancak bağlam yapar; bir gün o rol ikiye bölünürse kapsam büyür.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Sökücü main()'den önce iki yönden sınanır ve zincir okuyucu SENTETİK bir
parçada ölçülür: `skTekSatir()`siz bir rolü yakalamazsa (sahte yeşil) ya da
`skTekSatir()`li bir rolü suçlarsa (sahte kırmızı) nöbet kendini düşürür.
Ayrıca kapsamda en az `ASGARI_ROL` yazı bulunmalı — bulamayan bir tarama
"ihlal yok" değil "bakamadım" demektir.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway" / "SK"
SOZLESME = SK / "Bilgi" / "SKIkiKatman.swift"

# Kırılmaması KARAR olan roller (§0.3 rol tablosu). İstisna: `skSatirSarar()` taşıyan CÜMLE (#443, Y3 notu).
KIRILMAZ = ("etiket", "rozet", "buyukDeger", "ekranDegeri", "kartBasligi", "dugme", "tus",
            "bolum", "ad", "istem")
ASGARI_ROL = 10
BEKLENEN_OLCEK = "0.76"

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None

ROL_DESENI = re.compile(r"\.rdlYazi\(\.(" + "|".join(KIRILMAZ) + r")\)")


def zincir_sonu(satirlar: list[str], bas: int) -> int:
    """`bas` satırındaki zincirin bittiği satır (dahil).

    Zincir `.` ile başlayan satırlarla sürer. Arada `.background { … }` gibi
    BLOKLAR olabilir ve içlerindeki satırlar hiçbir kurala uymaz (`Circle()`
    ne `.` ne `}` ile başlar).

    ⚠ İLK YAZIM TAM BURADAN DÜŞTÜ ve vakum çapası onu yakaladı: blok içindeki
      satır zinciri kesiyordu, yani `skTekSatir()` bloktan SONRA geldiğinde
      nöbet onu göremiyordu — sahte kırmızı. Bu yüzden okuyucu artık süslü
      parantez DERİNLİĞİ izler: derinlik sıfırdan büyükken her satır zincirin
      içindedir.
    """
    def derinlik_farki(satir: str) -> int:
        return satir.count("{") - satir.count("}")

    derinlik = max(0, derinlik_farki(satirlar[bas]))
    i = bas + 1
    while i < len(satirlar):
        k = satirlar[i].strip()
        if derinlik > 0:
            derinlik = max(0, derinlik + derinlik_farki(satirlar[i]))
            i += 1
            continue
        if k.startswith(".") or k.startswith("}"):
            derinlik = max(0, derinlik + derinlik_farki(satirlar[i]))
            i += 1
            continue
        break
    return i - 1


def okuyucu_sinavi() -> str | None:
    ornek = [
        'Text("A")',
        '    .rdlYazi(.etiket)',
        '    .foregroundStyle(Color.x)',
        '    .background {',
        '        Circle()',
        '    }',
        '    .skTekSatir()',
        'Text("B")',
        '    .rdlYazi(.rozet)',
        '    .foregroundStyle(Color.y)',
        'Spacer()',
    ]
    bulgular = []
    for i, s in enumerate(ornek):
        m = ROL_DESENI.search(s)
        if not m:
            continue
        son = zincir_sonu(ornek, i)
        govde = "\n".join(ornek[i:son + 1])
        if "skTekSatir()" not in govde:
            bulgular.append(m.group(1))
    if bulgular != ["rozet"]:
        return f"zincir okuyucu yanıldı: {bulgular} (beklenen ['rozet'])"
    return None


def sokucu_sinavi() -> str | None:
    ornek = (
        '.rdlYazi(.etiket)  // GERCEK\n'
        '// .rdlYazi(.rozet) HAYALET\n'
    )
    cikti = yorumsuz(ornek)
    if "HAYALET" in cikti:
        return "körlük — yorumdaki rol kod sayıldı"
    if "etiket" not in cikti:
        return "aşırı sökme — gerçek rol yutuldu"
    return None


def main() -> int:
    if yorumsuz is None:
        print("🔴 ÖLÇÜLEMEDİ: tools/ortak/kaynak.py yüklenemedi")
        return 2
    for sinav in (sokucu_sinavi(), okuyucu_sinavi()):
        if sinav:
            print(f"🔴 VAKUM — {sinav}")
            return 1
    if not SK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {SK.relative_to(KOK)} yok")
        return 2

    hata: list[str] = []
    sayilan = 0

    for p in sorted(SK.rglob("*.swift")):
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        satirlar = kod.split("\n")
        yol = str(p.relative_to(KOK))

        # ── Y1 · TEK KAYNAK ──────────────────────────────────────────────
        if p != SOZLESME:
            for i, s in enumerate(satirlar):
                if "minimumScaleFactor(" in s:
                    hata.append(
                        f"Y1 TEK KAYNAK — {yol}:{i + 1} `minimumScaleFactor` "
                        "elle yazılmış; sözleşme `skTekSatir()`dir")

        # ── Y3 · KAPSAM ──────────────────────────────────────────────────
        for i, s in enumerate(satirlar):
            m = ROL_DESENI.search(s)
            if not m:
                continue
            sayilan += 1
            son = zincir_sonu(satirlar, i)
            govde = "\n".join(satirlar[i:son + 1])
            # #443 (TF 2017 son tarama 7 AX1): sunucudan gelen CÜMLE (Train ders başlığı) `skSatirSarar()` cümle
            # sözleşmesiyle SARAR, küçülmez ve kesilmez — kırılmazlık kararının bilinçli, adlı istisnası. Sözleşme
            # `x443_ax1_train_guard` C0'da çivili (satır sınırı ve ölçek tabanı yok); hangi yazıların sarabileceğini
            # o nöbet sayar (C1–C4). Adsız bir sarma (`fixedSize` elle) bu kapıdan geçmez.
            # #453: `skSatirSarar(dogalEn:)` aynı sözleşmenin iki hâlli adı (doğal en tek satır / sarar; ölçek tabanı ve
            # kesme yok) — `x443_ax1_train_guard` C0 + D1'de çivili.
            if "skTekSatir()" not in govde and "skSatirSarar()" not in govde and "skSatirSarar(dogalEn: " not in govde:
                hata.append(
                    f"Y3 KAPSAM — {yol}:{i + 1} `.{m.group(1)}` rolü tek satır "
                    "sözleşmesinden geçmiyor (`skTekSatir()` yok)")

    # ── Y2 · SAYI ────────────────────────────────────────────────────────
    if not SOZLESME.is_file():
        hata.append(f"Y2 — sözleşme dosyası yok: {SOZLESME.relative_to(KOK)}")
    else:
        kod = yorumsuz(SOZLESME.read_text(encoding="utf-8"))
        m = re.search(r"asgariOlcek\s*:\s*CGFloat\s*=\s*([0-9.]+)", kod)
        if not m:
            hata.append("Y2 — `SKMetinSozlesmesi.asgariOlcek` bulunamadı")
        elif m.group(1) != BEKLENEN_OLCEK:
            hata.append(f"Y2 SAYI — asgariOlcek {m.group(1)} "
                        f"(karar {BEKLENEN_OLCEK})")

    if sayilan < ASGARI_ROL:
        print(f"🔴 VAKUM — kapsamda {sayilan} yazı bulundu (< {ASGARI_ROL}); "
              "tarama boşa koştu")
        return 1

    if hata:
        print("🔴 METİN SIĞMA")
        for h in hata:
            print(f"   · {h}")
        return 1

    print(f"✅ metin_sigma: {sayilan} kırılmaz yazı · hepsi sözleşmeden geçiyor "
          f"· ölçek {BEKLENEN_OLCEK} tek yerde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
