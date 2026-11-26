#!/usr/bin/env python3
"""laser_claim_parity MUTASYON SINAVI (iOS Blok 348 eki · onay 52 D-4 · KARAR 109/112).

Tavan yasası literal eşitlikten DTO yoluna taşındı (T1–T4); bu sınav yeni yasaların
kör olmadığını ve eski yasaların (eşik · zahmetsizlik dili) yerinde durduğunu
gösterir. iOS dosyaları bayt bayt geri yazılır; Server dosyası ASLA yazılmaz:
`tycoon.service.ts` geçici kopyaya alınır, nöbet ona `CHW_SERVER` ile bakar.
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/numbers/laser_claim_parity_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "numbers" / "laser_claim_parity.py"
LOC = KOK / "CryptoHighway" / "Localization"
EN = LOC / "en.lproj" / "Localizable.strings"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN_SD = LOC / "en.lproj" / "Localizable.stringsdict"
TR_SD = LOC / "tr.lproj" / "Localizable.stringsdict"
EKRAN = KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFALaserView.swift"
SHEET = KOK / "CryptoHighway" / "View" / "Main" / "Game" / "PassiveHarvestSheet.swift"
SRV = "src/features/v3-tycoon/tycoon.service.ts"

MUTASYON = [
    ("M1 EN blurb tavan rakamına döner (T1)", EN,
     '"lfa.laser.blurb" = "The laser runs on what you built — come back and take it.";',
     '"lfa.laser.blurb" = "The laser runs on what you built. It holds up to 12 hours — come back and take it.";', True),
    ("M2 TR harvestBody «12 saatte» döner (T1)", TR,
     '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettiği.";',
     '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettiği. 12 saatte dolmayı bırakır.";', True),
    ("M3 başka lfa.laser satırına tavan rakamı (T1)", EN,
     '"lfa.laser.manageEquipment" = "MANAGE EQUIPMENT";', '"lfa.laser.manageEquipment" = "MANAGE EQUIPMENT (12h)";', True),
    ("M4 EN blurb.tavan jetonu literal 12 (T2)", EN_SD,
     "It holds up to %#@hours@ — come back and take it.", "It holds up to 12 hours — come back and take it.", True),
    ("M5 TR blurb.tavan girişi kaybolur (T2)", TR_SD,
     "<key>lfa.laser.blurb.tavan</key>", "<key>lfa.laser.blurb.tavanX</key>", True),
    ("M6 EN blurb.tavan tekil biçimi çoğul (T2)", EN_SD,
     # #518: ardındaki `<!-- ── sk.*` blok yorumu taşındı (yerine I-P07a); çapa artık komşuya değil girişin kendi
     # cümlesine (blurb.tavan) bağlı — aynı T2 tekil biçimi.
     "come back and take it.</string>\n\t\t<key>hours</key>\n\t\t<dict>\n\t\t\t<key>NSStringFormatSpecTypeKey</key>\n\t\t\t<string>NSStringPluralRuleType</string>\n\t\t\t<key>NSStringFormatValueTypeKey</key>\n\t\t\t<string>d</string>\n\t\t\t<key>one</key>\n\t\t\t<string>%d hour</string>",
     "come back and take it.</string>\n\t\t<key>hours</key>\n\t\t<dict>\n\t\t\t<key>NSStringFormatSpecTypeKey</key>\n\t\t\t<string>NSStringPluralRuleType</string>\n\t\t\t<key>NSStringFormatValueTypeKey</key>\n\t\t\t<string>d</string>\n\t\t\t<key>one</key>\n\t\t\t<string>%d hours</string>", True),
    ("M7 TR blurb.tavan cümlesi sayısız blurb'den ayrışır (T3)", TR_SD,
     "Lazer, senin kurduğun şeyle çalışır. En fazla %#@hours@ tutar — dön ve topla.",
     "Lazer çalışır. En fazla %#@hours@ tutar — dön ve topla.", True),
    ("M8 ekran tavanlı biçimi okumaz (T4)", EKRAN,
     'return AppLocale.plural("lfa.laser.blurb.tavan", Int(tavan.rounded(.down)))',
     'return AppLocale.t("lfa.laser.blurb")', True),
    ("M9 ekran sayısız varyantı DTO dalı olmadan çizer (T4)", EKRAN,
     "                Text(blurbMetni)\n", '                Text(LocalizedStringKey("lfa.laser.blurb"))\n', True),
    ("M10 sheet tavanı DTO'dan okumaz (T4)", SHEET,
     'return AppLocale.plural("lfa.laser.status.capped", Int(o.maxHours.rounded(.down)))',
     'return AppLocale.t("lfa.laser.harvestBody")', True),
    ("M11 eski yasa: harvestEmpty «1+ hour» (eşik)", EN,
     '"lfa.laser.harvestEmpty" = "Nothing built yet — the laser needs about a minute since your last claim.";',
     '"lfa.laser.harvestEmpty" = "Nothing built yet — it takes 1+ hour since your last claim.";', True),
    ("M12 eski yasa: zahmetsizlik dili", EN,
     '"lfa.laser.blurb" = "The laser runs on what you built — come back and take it.";',
     '"lfa.laser.blurb" = "The laser keeps burning while you\'re away — come back and take it.";', True),
    ("M13 Server tavan sabiti okunamaz (vakum)", "srv:" + SRV,
     "const MAX_OFFLINE_HOURS = 12;", "const MAX_OFFLINE = 12;", True),
    ("C1 Server tavanı değişir → metin sayısız, yeşil (sayı DTO'dan)", "srv:" + SRV,
     "const MAX_OFFLINE_HOURS = 12;", "const MAX_OFFLINE_HOURS = 24;", False),
    ("C2 ekran yorumunda «12 hours» serbest", EKRAN,
     "    /// Hero cümlesi:", "    // eski: «12 hours»\n    /// Hero cümlesi:", False),
    # onay 53 §B-1 (T5): TR claim fiili tek söz «topla». Çok dosyalı mutasyon: hedef = [(dosya, eski, yeni), …].
    ("M14 TR hero iki cümlede «dön ve al»a döner (T3 yeşil kalır, yalnız T5)",
     [(TR, '"lfa.laser.blurb" = "Lazer, senin kurduğun şeyle çalışır — dön ve topla.";',
           '"lfa.laser.blurb" = "Lazer, senin kurduğun şeyle çalışır — dön ve al.";'),
      (TR_SD, "En fazla %#@hours@ tutar — dön ve topla.</string>", "En fazla %#@hours@ tutar — dön ve al.</string>")],
     None, None, True),
    ("M15 başka TR lfa.laser satırına claim fiili «almak» (T5)", TR,
     "lazerin biriktirdiğini toplamak için dokun.", "lazerin biriktirdiğini almak için dokun.", True),
    ("M16 TR hero claim fiilini bırakır, iki cümle tutarlı (T5 «topla» yok)",
     [(TR, '"lfa.laser.blurb" = "Lazer, senin kurduğun şeyle çalışır — dön ve topla.";',
           '"lfa.laser.blurb" = "Lazer, senin kurduğun şeyle çalışır — dön ve bak.";'),
      (TR_SD, "En fazla %#@hours@ tutar — dön ve topla.</string>", "En fazla %#@hours@ tutar — dön ve bak.</string>")],
     None, None, True),
    ("C3 TR lfa.laser satırında «alan» sözcüğü serbest (claim fiili değil)", TR,
     "lazerin biriktirdiğini toplamak için dokun.", "lazerin biriktirdiğini toplamak için alana dokun.", False),
    ("C4 EN hero iki cümlede «take it all» (T5 yalnız TR; EN değişmez kuralı EN'e dokunmaz)",
     [(EN, '"lfa.laser.blurb" = "The laser runs on what you built — come back and take it.";',
           '"lfa.laser.blurb" = "The laser runs on what you built — come back and take it all.";'),
      (EN_SD, "It holds up to %#@hours@ — come back and take it.", "It holds up to %#@hours@ — come back and take it all.")],
     None, None, False),
]


def kos(srv_kopya: pathlib.Path) -> bool:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode != 0


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory(prefix="chw-laser-parite-mut-") as d:
        kopya = pathlib.Path(d)
        (kopya / SRV).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(kaynak / SRV, kopya / SRV)
        if kos(kopya):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, kirmizi in MUTASYON:
            adimlar = hedef if isinstance(hedef, list) else [(hedef, eski, yeni)]
            yedek: list[tuple[pathlib.Path, bytes]] = []
            try:
                cikis = False
                for h, e, y in adimlar:
                    dosya = kopya / h[4:] if isinstance(h, str) else h
                    asil = dosya.read_bytes()
                    metin = asil.decode("utf-8")
                    if metin.count(e) != 1:
                        hata.append(f"{ad}: çapa {metin.count(e)} kez (1 olmalı) — {dosya.name}")
                        cikis = True
                        break
                    yedek.append((dosya, asil))
                    dosya.write_text(metin.replace(e, y), encoding="utf-8")
                if cikis:
                    continue
                sonuc = kos(kopya)
            finally:
                for dosya, asil in reversed(yedek):
                    dosya.write_bytes(asil)
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
        if kos(kopya):
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 laser_claim_parity mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ laser_claim_parity mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
