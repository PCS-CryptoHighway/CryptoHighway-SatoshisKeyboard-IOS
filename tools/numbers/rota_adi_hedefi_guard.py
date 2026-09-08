#!/usr/bin/env python3
"""ROTA ADI ↔ HEDEFİ — bir denetimi yanlış yere gönderen ad sessiz kalamaz
(PK-doktrin-32).

═══ KUSUR NEYDİ — VE BEDELİ BİR ÖLÇÜM TURUYDU ═════════════════════════════
`PK-doktrin-32` şöyle açılmış: *"LFACore ayarları — LFA ailesinin bir yüzeyi
hiçbir doktrin gereğinin adını taşımıyor."* Ölçüm yöntemi: `LFACoreSettings`
adını 569 doktrin gereğinde aramak → **0 eşleşme**.

Ölçüm doğruydu, SONUÇ yanlıştı. Çünkü o rota bir "ayarlar ekranı" açmıyor:

    MainFlowRouter.swift → case .lfaCoreSettings: LFAGame()

ve **`LFAGame` doktrinde ANILIYOR** (2 kez). Yani yüzey kapsam dışı değildi;
**ROTA ADI hedefini söylemiyordu.** Kalem, bir adın yanlış vaadi yüzünden
"kapsam dışı yüzey" ilan etti ve bir tur harcadı.

═══ 🔴 ÇÖZÜM YENİDEN ADLANDIRMA DEĞİL ═════════════════════════════════════
Ölçüldü: 45 rota→View eşlemesinin **5'i** ayrışıyor ve beşi de BİLİNÇLİ
kanonik ad:

    .lfa             → LFAPlayView          (LFA = oyunun kanonik adı)
    .lfaCoreSettings → LFAGame              (LFACore sözlükte tanımlı terim)
    .tutorials       → TutorialHubView      (çoğul kavram → hub)
    .liveEvents      → LiveEventCalendarView
    .fightArenaGate  → DojoGateView         (FightArena/Dōjō adlandırması)

`glossary_lfa` **LFACore**'u tanımlıyor — rotayı yeniden adlandırmak
KANONİK BİR ADI kırardı. ⇒ Ad korunur, EŞLEME GÖRÜNÜR KILINIR: her ayrışma
gerekçesiyle kütüğe yazılır ve sayı MANDALLIDIR. Böylece bir sonraki denetim
rota adını aradığında, adın nereye gittiğini de burada bulur.

═══ KARDEŞ NÖBET — EKSEN FARKI ════════════════════════════════════════════
`olu_rota_guard.py` sorar: *"bu rotanın ÇAĞIRANI var mı?"* (canlılık).
Bu nöbet sorar: *"bu rotanın ADI nereye gittiğini SÖYLÜYOR mu?"* (dürüstlük).
Bir rota o nöbette yeşil olup burada kırmızı olabilir: çağıranı vardır ama
adı yalan söyler. Kör noktaları ayrıdır ([[İKİZ YARATMA]] yasağı gereği
kardeş önce okundu).
"""
import json
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ROUTER = KOK / "CryptoHighway" / "Routing" / "MainFlowRouter.swift"
TABAN = Path(__file__).with_name("rota_adi_taban.json")
ESLEME = re.compile(r"case\s+\.(\w+)\s*:\s*([A-Z]\w+)\s*\(")
SONEK = re.compile(r"(View|Screen|Host|Sheet|Page)$")

# Gerekçeli ayrışmalar — ad KANONİK olduğu için korunur.
KUTUK = {
    "lfa": "LFA oyunun KANONİK adı (glossary_lfa); `LFAPlayView` onun uygulayıcısı.",
    "lfaCoreSettings": "LFACore sözlükte tanımlı terim (Activity 3 tuş); rota kavramı, "
                       "`LFAGame` onu uygulayan yüzey. 🔴 PK-doktrin-32 tam BURADA yanıldı: "
                       "rota adını doktrinde arayıp 0 bulunca 'yüzey kapsam dışı' dedi — "
                       "oysa `LFAGame` doktrinde anılıyor.",
    "tutorials": "Çoğul KAVRAM (öğreticiler) → tekil HUB yüzeyi `TutorialHubView`.",
    "liveEvents": "Kavram 'canlı etkinlikler', yüzey onların TAKVİMİ.",
    "fightArenaGate": "FightArena/Dōjō adlandırması: kapı kavramı `DojoGateView` ile uygulanır.",
}


def kodu_ayikla(s: str) -> str:
    s = re.sub(r"/\*[\s\S]*?\*/", "", s)
    return "\n".join(l.split("//", 1)[0] for l in s.split("\n"))


def normal(s: str) -> str:
    return SONEK.sub("", s).lower()


def main() -> int:
    if not ROUTER.exists():
        print(f"🔴 VAKUM: router bulunamadı → {ROUTER}")
        return 1
    ciftler = ESLEME.findall(kodu_ayikla(ROUTER.read_text(encoding="utf-8")))
    # VAKUM: eşleme çökerse "ayrışma yok" bir KÖRLÜKTÜR.
    if len(ciftler) < 30:
        print(f"🔴 VAKUM: yalnız {len(ciftler)} rota→View eşlemesi bulundu — "
              "desen kırık. 'Ayrışma yok' burada ÖLÇÜLMEMEKTİR.")
        return 1

    ayrisan = [(r, v) for r, v in ciftler if normal(r) != normal(v)]
    kirmizi = 0

    gerekcesiz = [r for r, _ in ayrisan if r not in KUTUK]
    olu_kayit = [r for r in KUTUK if r not in {x for x, _ in ayrisan}]

    print(f"rota→View eşlemesi: {len(ciftler)} · ad ayrışması: {len(ayrisan)}")
    for r, v in ayrisan:
        if r in KUTUK:
            print(f"⚪ .{r} → {v}()  — {KUTUK[r]}")
        else:
            print(f"🔴 GEREKÇESİZ AYRIŞMA · .{r} → {v}()  — ad hedefini söylemiyor ve "
                  "kütükte gerekçesi YOK. Ya ad düzeltilir ya gerekçe yazılır.")
    if gerekcesiz:
        kirmizi = 1
    for r in olu_kayit:
        kirmizi = 1
        print(f"🔴 ÖLÜ KAYIT · .{r} artık ayrışmıyor (ya da yok) — kütükten kaldırılmalı; "
              "ölü gerekçe birikmez.")

    taban = json.loads(TABAN.read_text(encoding="utf-8")) if TABAN.exists() else None
    n = len(ayrisan)
    if taban is None:
        TABAN.write_text(json.dumps({"ayrisan": n}, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print(f"ⓘ TABAN DOĞDU: ayrışma {n}")
    else:
        t = taban["ayrisan"]
        if n > t:
            kirmizi = 1
            print(f"🔴 MANDAL KIRILDI — taban {t}, şimdi {n} (+{n - t}): "
                  "adı hedefini söylemeyen YENİ bir rota doğdu.")
        elif n < t:
            print(f"✅ TABAN DÜŞÜRÜLEBİLİR: {t} → {n} — kalıcıysa elle kilitle "
                  f"({TABAN.name}).")

    if not kirmizi:
        print(f"✅ ROTA ADI ↔ HEDEFİ TEMİZ — {len(ayrisan)} ayrışmanın hepsi "
              "gerekçeli (kanonik ad), mandal tutuyor")
    return kirmizi


if __name__ == "__main__":
    sys.exit(main())
