#!/usr/bin/env python3
"""KISA YUVA TAŞMASI — sabit genişlikli çipte TR dizesi kırpılamaz (PK-gorsel-14).

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
`CaravanSection.statusChip` bir `BrandChip` içinde **monospaced** yazı
basıyor (size 10, weight .black, tracking 0.8). Monospaced'de genişlik
KARAKTER SAYISIYLA doğru orantılıdır — yani bir çipte 24 karakter, 14
karaktere göre **%71 daha geniş**tir. iPhone SE'nin 375pt'sinde bu kırpılma
ya da satır atlama demektir.

Ölçüm (2026-09-08): EN≤14 · TR>10 · TR ≥ 1.6×EN olan **37** anahtar var;
bunların **5'i** kısa-yuva ailesinde (çip · rozet · eyebrow · cta).
İkisi gerçekten uzundu ve kısaltıldı:

    caravan.chip.autoRenewOff  "Otomatik yenileme Kapalı" (24) → "Yenileme Kapalı" (15)
    caravan.chip.autoRenewOn   "Otomatik yenileme Açık"   (22) → "Yenileme Açık"   (13)

═══ 🔴 ORAN TEK BAŞINA ÖLÇÜT DEĞİLDİR ═════════════════════════════════════
Kalem "1,6 katı" diyor ve o bir MEKANİZMA tarifidir, bir BÜYÜKLÜK değil
([[feedback_siklik_olcumdur]]: kod mekanizma verir, büyüklük vermez).
`'RETRY'(5) → 'TEKRAR DENE'(11)` oranı 2,2 — orana göre en kötü isabet —
ama 11 karakter hiçbir yuvayı taşırmaz. Buna karşılık oranı 1,7 olan
24 karakterlik bir çip taşırır.

⇒ Bu nöbet İKİ ŞEYİ birden ölçer:
   K1 · MUTLAK TAVAN — ama YALNIZ ÖLÇÜLMÜŞ dar yuvada: `caravan.chip.*`.
        O yuvanın monospaced olduğunu ve genişliğin karakter sayısıyla
        orantılı olduğunu KODU OKUYARAK doğruladım.
   K2 · ORAN MANDALI — aile içinde oran-aykırısı sayısı ARTAMAZ. Türkçe
        doğal olarak uzundur; amaç dili kısaltmak değil, YENİ bir uzun
        dizenin sessizce doğmasını engellemek.

🔴 İLK YAZIMIM TAVANI TÜM AİLEYE UYGULADI ve 22 isabet verdi — çoğunda
   **EN DE UZUNDU** (`activity.badge.equip3` EN 30 · `carousel.trust.eyebrow`
   EN 31). EN'i 30 karakter olan bir yuva 16 karakterlik değildir; oraya
   fiziksel bir tavan uydurmak, OKUMADIĞIM yuvalara kısıt icat etmekti.
   Tavan yalnız genişliğini GERÇEKTEN ölçtüğüm yuvaya uygulanır; gerisi
   orana bırakılır ([[feedback_yokluk_iddiasi]]'nin tersi: VARLIK iddiası
   da kapsam kanıtı ister).

⚠ Türkçeyi zorla kısaltmak bir çözüm DEĞİLDİR: yuva ailesinin DIŞINDA
  kalan 32 isabet (ör. 'Uygulama Versiyonu') esnek genişlikli yüzeylerde
  yaşıyor ve dokunulmaz. Kural yalnız SABİT yuvayı korur.
"""
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
TABAN = Path(__file__).with_name("kisa_yuva_taban.json")
SATIR = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')
YUVA = re.compile(r"\.(chip|badge|eyebrow|cta|tag|pill)\b|\.(chip|badge|eyebrow|cta)\.", re.I)
# ÖLÇÜLMÜŞ dar yuva: `CaravanSection.statusChip` → `BrandChip` içinde
# monospaced (size 10 · weight .black · tracking 0.8) + ikon. Genişlik
# karakter sayısıyla orantılı; kodu okunarak doğrulandı.
DAR_YUVA = re.compile(r"^caravan\.chip\.")
TAVAN = 16
ORAN = 1.6


def oku(yol: Path):
    d = {}
    if yol.exists():
        for satir in yol.read_text(encoding="utf-8").splitlines():
            m = SATIR.match(satir)
            if m:
                d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    en, tr = oku(TABLOLAR["en"]), oku(TABLOLAR["tr"])
    ortak = set(en) & set(tr)
    if len(ortak) < 1000:
        print(f"🔴 VAKUM: yalnız {len(ortak)} ortak anahtar okundu — tablo okuma kırık. "
              "'Taşma yok' burada ÖLÇÜLMEMEKTİR.")
        return 1

    yuva_anahtarlari = [k for k in ortak if YUVA.search(k)]
    if len(yuva_anahtarlari) < 10:
        print(f"🔴 VAKUM: kısa-yuva ailesi yalnız {len(yuva_anahtarlari)} anahtar — "
              "ad kalıbı kırık, aile boşaldı.")
        return 1

    tavan_asan, oran_aykiri = [], []
    for k in sorted(yuva_anahtarlari):
        e, t = (en[k] or "").strip(), (tr[k] or "").strip()
        if not e or not t or "%" in e:
            continue
        if DAR_YUVA.match(k) and len(t) > TAVAN:
            tavan_asan.append((k, len(e), len(t), t))
        if len(e) <= 14 and len(t) > 10 and len(t) >= len(e) * ORAN:
            oran_aykiri.append((k, len(e), len(t), e, t))

    kirmizi = 0
    if tavan_asan:
        kirmizi = 1
        print(f"🔴 K1 · MUTLAK TAVAN AŞILDI: {len(tavan_asan)} kısa-yuva dizesi "
              f">{TAVAN} karakter — sabit genişlikli yuvada kırpılır.")
        for k, le, lt, t in tavan_asan[:10]:
            print(f"   · {k[:46]!r}  EN {le} → TR {lt}  {t!r}")
    else:
        dar = [k for k in yuva_anahtarlari if DAR_YUVA.match(k)]
        # VAKUM: dar yuva ailesi boşalırsa "tavan aşılmadı" bir KÖRLÜKTÜR.
        if not dar:
            print("🔴 VAKUM: ölçülmüş dar yuva ailesi (`caravan.chip.*`) BOŞ — "
                  "anahtarlar yeniden adlandırıldıysa tavan kimseyi korumuyor.")
            return 1
        print(f"✅ K1 · mutlak tavan: ölçülmüş dar yuvada ({len(dar)} anahtar, "
              f"`caravan.chip.*`) >{TAVAN} karakter YOK")

    n = len(oran_aykiri)
    taban = json.loads(TABAN.read_text(encoding="utf-8")) if TABAN.exists() else None
    if taban is None:
        TABAN.write_text(json.dumps({"oranAykiri": n}, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print(f"ⓘ TABAN DOĞDU: oran-aykırısı {n}")
        t0 = n
    else:
        t0 = taban["oranAykiri"]
        if n > t0:
            kirmizi = 1
            print(f"🔴 K2 · ORAN MANDALI KIRILDI — taban {t0}, şimdi {n} (+{n - t0})")
            for k, le, lt, e, t in oran_aykiri:
                print(f"   · {k[:46]!r}  {le}→{lt}  {e!r} → {t!r}")
        elif n < t0:
            # Otomatik yazım YOK — geçici düzelme ULAŞILAMAZ taban bırakır
            # (toren_gating'in 2026-09-08'de öğrendiği "sahte kilit" dersi).
            print(f"✅ TABAN DÜŞÜRÜLEBİLİR: {t0} → {n} — kalıcıysa elle kilitle "
                  f"({TABAN.name}).")
        else:
            print(f"✅ K2 · oran mandalı: {n} (taban {t0} ile eşit)")

    return kirmizi


if __name__ == "__main__":
    sys.exit(main())
