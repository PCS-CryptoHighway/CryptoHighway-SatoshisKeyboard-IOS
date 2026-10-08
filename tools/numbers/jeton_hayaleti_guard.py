#!/usr/bin/env python3
"""
JETON HAYALETİ NÖBETİ — içeriğin ilan ettiği her tasarım jetonu UYGULAMADA VAR MI?

═══ NEDEN DOĞDU ═══════════════════════════════════════════════════════════
2026-09-11'de üç bağımsız çürütme merceği AYNI kusuru buldu: içerik
`token: 'textSecondary'` diye bir renk ilan ediyordu ve iOS'ta öyle bir ad
YOKTU (Swift kullanımı 0 · Color.swift `static let` 0 · colorset 0). Bu bir
yazım hatası değil bir SINIFTI — içerik tarafı jeton adını serbestçe yazıyor
ve HİÇBİR KAPI onu uygulamanın kendi defterine karşı sınamıyordu.

Daha kötüsü: bir ajan bunu ölçmüş, `kul-rafi.icerik.ts` başlığına
"⚠ iOS'ta YOK — yalnız kardeş uyumluluğu" diye NOT DÜŞMÜŞ ve "sökmek üç
süiti kırar" diyerek BİLEREK BIRAKMIŞTI. Yorum bir mekanizma değildir
(feedback_hatirlamak_mekanizma_degil): kusur ikinci kez göründüyse ilk çözüm
YORUMDU. Bu dosya o yorumun yerine geçen mekanizmadır.

Oyuncu etkisi bugün sıfırdı (kimse okumuyordu) — ama sözleşme YALANDI:
o yüzeyi yarın kim inşa ederse var olmayan bir rengi arayacaktı.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Y1  HAYALET YOK. Sorulan soru "bu bir renk mi" DEĞİL, **"uygulama bu adı
      ÇÖZEBİLİYOR MU"**. İçeriğin `token`/`*Token`/`*_tokeni` alanlarında yazan
      her ad DÖRT kaynaktan BİRİNDE bulunmalı:
        ① Color.swift            `static let <ad>`      (kod jetonu)
        ② Assets.xcassets        `<ad>.colorset`        (varlık kataloğu;
                                  klasör KEBAB, Swift sembolü CAMEL)
        ③ RDLMotion.swift        `static let/func <ad>` (hareket jetonu)
        ④ herhangi bir Swift     `.<ad>` olarak geçiyor (enum durumu ya da
                                  `Color` fonksiyonu — ör. `notr` · `dimmed`)
      Dördünde de yoksa HAYALETTİR.
  Y2  VAKUM — KAYNAK: üç kaynaktan herhangi biri okunamaz ya da beklenenden
      az ad üretirse KIRMIZI. Boş bir defter her adı hayalet, dolu sanılan
      bir defter her hayaleti geçerli gösterir; ikisi de ölçüm değildir.
  Y3  VAKUM — TARAMA: taranan içerik dosyası < 20 ya da bulunan jeton geçişi
      < 50 ise tarayıcı yola çıkmamıştır (exit 0 yalan söyler).
  Y5  MANDAL: "yok" anlamına gelen nöbetçi değerler KAPALI bir kümedir
      (`yok` · `none` · `null` · boş). Küme büyütülürse KIRMIZI — bir hayaleti
      susturmanın en kolay yolu onu "yok demek" saymaktır ve muafiyet bir
      BORÇTUR, ölçülmeden büyüyemez.
  Y4  SUNUCU KÖKÜ bulunamazsa KIRMIZI — içeriğin yarısı orada yaşıyor ve
      "bakamadım"ı "temiz" saymak vakum başarısıdır.

"Yok" anlamına gelen nöbetçi değerler (`yok` · `YOK` · `none` · `null`)
jeton DEĞİLDİR ve sayılmaz.
"""
import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parents[2]
RENK = IOS / "CryptoHighway/Extensions&Enums/Color.swift"
HAREKET = IOS / "CryptoHighway/Extensions&Enums/RDLMotion.swift"
VARLIK = IOS / "CryptoHighway/Assets.xcassets"
IOS_ICERIK = IOS / "ContentPacks"

# KAPALI KÜME — büyütülemez (Y5). Bir hayaleti susturmanın en kolay yolu
# onu "yok demek" saymaktır; bu liste o yüzden mandallıdır.
NOBETCI = {"yok", "none", "null", ""}
NOBETCI_KANON = {"yok", "none", "null", ""}
NOKTA = re.compile(r"\.([A-Za-z][A-Za-z0-9]*)\b")
ALAN = re.compile(r'"?(?:token|tokeni|[a-zA-Z_]*[Tt]oken[i]?)"?\s*:\s*[\'"]([A-Za-z][A-Za-z0-9]*)[\'"]')

# Ölçülmüş tabanlar — kaynak defterleri çökerse fark edilsin (Y2).
EN_AZ_RENK, EN_AZ_HAREKET, EN_AZ_COLORSET = 40, 8, 20
EN_AZ_COZULEBILIR = 500
EN_AZ_DOSYA, EN_AZ_GECIS = 20, 50


def sunucu_kokunu_bul():
    """İçeriğin diğer yarısı sunucu deposunda. CHW_SERVER önce, sonra worktree'ler."""
    adaylar = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    tabani = ortak_kok("kardes")
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar.extend(sorted(p for p in wt.iterdir() if p.is_dir()))
    adaylar.append(tabani)
    for aday in adaylar:
        if (aday / "src" / "content").is_dir():
            return aday
    return None


def main():
    ihlal = []

    # ── Kaynak defterler (Y2 VAKUM) ──────────────────────────────────────
    renk = set()
    if RENK.is_file():
        renk = set(re.findall(r"static let ([A-Za-z][A-Za-z0-9]*)\s*[:=]",
                              RENK.read_text(encoding="utf-8", errors="replace")))
    hareket = set()
    if HAREKET.is_file():
        hareket = set(re.findall(r"static (?:let|func) ([A-Za-z][A-Za-z0-9]*)",
                                 HAREKET.read_text(encoding="utf-8", errors="replace")))
    colorset = set()
    if VARLIK.is_dir():
        for p in VARLIK.rglob("*.colorset"):
            ad = p.name[: -len(".colorset")]
            colorset.add(ad)
            # Xcode sembol üretimi: `color-text-muted-dark2` → `colorTextMutedDark2`.
            # Klasör adı KEBAB, Swift'teki ad CAMEL; ikisini de tanımazsak canlı
            # renkleri hayalet sanırız (bu tarayıcının ilk koşumda yaptığı hata).
            parca = re.split(r"[-_]", ad)
            colorset.add(parca[0] + "".join(x[:1].upper() + x[1:] for x in parca[1:]))

    if len(renk) < EN_AZ_RENK:
        ihlal.append("Y2 VAKUM: Color.swift'ten %d ad okundu (≥%d beklenir) — renk defteri okunamadı"
                     % (len(renk), EN_AZ_RENK))
    if len(hareket) < EN_AZ_HAREKET:
        ihlal.append("Y2 VAKUM: RDLMotion'dan %d ad okundu (≥%d beklenir) — hareket sözlüğü okunamadı"
                     % (len(hareket), EN_AZ_HAREKET))
    # ④ ÇÖZÜLEBİLİR ADLAR — Swift'te `.<ad>` diye geçen her şey (enum durumu,
    # `Color` fonksiyonu, statik üye). Bu kaynak "renk mi" diye sormaz, "bu adı
    # uygulama tanıyor mu" diye sorar; yasanın asıl cümlesi budur.
    cozulebilir = set()
    for sp in (IOS / "CryptoHighway").rglob("*.swift"):
        try:
            cozulebilir.update(NOKTA.findall(sp.read_text(encoding="utf-8", errors="replace")))
        except Exception:
            continue
    if len(cozulebilir) < EN_AZ_COZULEBILIR:
        ihlal.append("Y2 VAKUM: Swift'ten %d çözülebilir ad okundu (≥%d beklenir) — kaynak taraması çökmüş"
                     % (len(cozulebilir), EN_AZ_COZULEBILIR))

    if len(colorset) < EN_AZ_COLORSET:
        ihlal.append("Y2 VAKUM: varlık kataloğundan %d colorset okundu (≥%d beklenir)"
                     % (len(colorset), EN_AZ_COLORSET))
    defter = renk | hareket | colorset | cozulebilir

    if NOBETCI != NOBETCI_KANON:
        ihlal.append("Y5 MANDAL: nöbetçi kümesi büyütülmüş (%s) — muafiyet ölçülmeden büyüyemez"
                     % ", ".join(sorted(NOBETCI - NOBETCI_KANON)))

    # ── İçerik kökleri (Y4) ──────────────────────────────────────────────
    sunucu = sunucu_kokunu_bul()
    if sunucu is None:
        ihlal.append("Y4 VAKUM: sunucu deposu bulunamadı (CHW_SERVER=<kök> ile koş) — "
                     "içeriğin yarısı orada; bakamadığını temiz sayma")
    kokler = [IOS_ICERIK] + ([sunucu / "src" / "content"] if sunucu else [])

    # ── Tarama (Y1 + Y3) ─────────────────────────────────────────────────
    hayalet, kaynaklar = {}, {}
    dosya_sayisi, gecis = 0, 0
    for kok in kokler:
        if not kok.is_dir():
            continue
        for p in sorted(list(kok.rglob("*.ts")) + list(kok.rglob("*.json"))):
            yol = str(p)
            if "/node_modules/" in yol or "/yedek/" in yol or yol.endswith(".YEDEK"):
                continue
            try:
                g = p.read_text(encoding="utf-8", errors="replace")
            except Exception:
                continue
            adlar = [a for a in ALAN.findall(g) if a.lower() not in NOBETCI]
            if not adlar:
                continue
            dosya_sayisi += 1
            gecis += len(adlar)
            for ad in adlar:
                if ad in defter:
                    continue
                hayalet[ad] = hayalet.get(ad, 0) + 1
                kaynaklar.setdefault(ad, set()).add(p.name)

    if dosya_sayisi < EN_AZ_DOSYA or gecis < EN_AZ_GECIS:
        ihlal.append("Y3 VAKUM: %d dosyada %d jeton geçişi tarandı (≥%d dosya · ≥%d geçiş beklenir) — "
                     "tarayıcı yola çıkmamış" % (dosya_sayisi, gecis, EN_AZ_DOSYA, EN_AZ_GECIS))

    for ad, n in sorted(hayalet.items(), key=lambda x: -x[1]):
        ihlal.append("Y1 HAYALET `%s` — %d kez ilan edilmiş ama iOS'ta YOK (Color.swift · colorset · "
                     "RDLMotion · Swift `.<ad>` dördünde de): %s" % (ad, n, ", ".join(sorted(kaynaklar[ad])[:4])))

    if ihlal:
        print("🔴 JETON HAYALETİ: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ JETON HAYALETİ YOK — %d içerik dosyasında %d jeton geçişi · defter %d ad "
          "(renk %d + hareket %d + colorset %d + çözülebilir %d) · hayalet 0"
          % (dosya_sayisi, gecis, len(defter), len(renk), len(hareket), len(colorset), len(cozulebilir)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
