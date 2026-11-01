#!/usr/bin/env python3
"""SINANMA DEFTERİ YÜZEYİ — MUTASYON SINAVI (2026-09-12).

Nöbet: `tools/numbers/proving_yuzey_guard.py` (Y1…Y9).

🔴 YEDEK ÖNCE DİSKE · ÇIPA TEK OLMALI · NO-OP KANIT DEĞİLDİR.
"""
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GORUNUM = KOK / "CryptoHighway/Components/Proving/ProvingLedgerView.swift"
ROUTER = KOK / "CryptoHighway/Routing/MainFlowRouter.swift"
PROFIL = KOK / "CryptoHighway/View/Main/Profile/Profile.swift"
SKYOL = KOK / "CryptoHighway/SK/Kabuk/SKYol.swift"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Proving.strings"
NOBET = KOK / "tools/numbers/proving_yuzey_guard.py"
KARNE = KOK / "reports/karne/proving-yuzey-mutasyon-karnesi.txt"

HEDEFLER = {"GORUNUM": GORUNUM, "ROUTER": ROUTER, "PROFIL": PROFIL, "TR": TR, "SKYOL": SKYOL}

MUTASYONLAR = [
    # 544-c: SK kabuğu da girer (`SKYol` · `.honestPart`) — oyuncu girişi İKİ
    #   yerde; ekran ancak ikisi birden sökülünce ulaşılamaz olur.
    ("M1", "PROFIL+SKYOL",
     ("                    router.pushProvingLedger()",
      "        case .honestPart:     router.pushProvingLedger()"),
     ("                    router.pushHuntLedger()",
      "        case .honestPart:     router.pushHuntLedger()"),
     "Y1 — girişi sökersen ekran ULAŞILAMAZ olur (dosya var, yol yok)"),
    ("M2", "ROUTER",
     "            case .provingLedger: ProvingLedgerView()",
     "            case .provingLedger: HuntLedgerView()",
     "Y1 — rota başka ekrana giderse defter açılmaz"),
    ("M3", "GORUNUM",
     "              let gosterilen = o.gosterilen,",
     "              let gosterilen = Optional(o.gosterilen ?? 0),",
     "Y3 — boş defter '%0 gösterildi' diye okunamaz"),
    ("M4", "GORUNUM",
     "                .foregroundStyle(o.kanitDili ? Color.brandGold : Color.brandCyan)",
     "                .foregroundStyle(Color.brandGold)",
     "Y4 — altın KAZANIMA bağlıdır, her kademede yanmaz"),
    ("M5", "GORUNUM",
     "                RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(sira))),",
     "                .easeInOut(duration: 0.4),",
     "Y6 — Reduce Motion kapısı atlanamaz, çıplak süre yazılamaz"),
    ("M6", "GORUNUM",
     "        if let hata = vm.hataMesaji { hataBlogu(hata) }",
     "        if false { EmptyView() }",
     "Y7 — okuma düşünce 'defter boş' görünemez"),
    ("M7", "TR",
     '"proving.foot.title"',
     '"proving.foot.title.TR"',
     "Y8 — en ↔ tr parite bozulamaz"),
    ("M8", "GORUNUM",
     "        guard o.yuzdeGoster,",
     "        guard o.deneme >= 19,",
     "Y2 — eşik EKRANDA hesaplanamaz, sunucudan gelir"),
]


def nobet_kos() -> tuple[str, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return ("YESIL" if p.returncode == 0 else "KIRMIZI"), (p.stdout + p.stderr)


def main() -> int:
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    yd = KARNE.parent / "yedek-proving-yuzey"
    yd.mkdir(parents=True, exist_ok=True)
    yedek = {}
    for ad, yol in HEDEFLER.items():
        y = yd / yol.name
        shutil.copy2(yol, y)
        yedek[ad] = y

    def geri_al():
        for ad, yol in HEDEFLER.items():
            shutil.copy2(yedek[ad], yol)

    s = ["SINANMA DEFTERİ YÜZEYİ — MUTASYON KARNESİ "
         + datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
         f"nöbet: {NOBET.relative_to(KOK)}", f"yedek: {yd.relative_to(KOK)}", ""]

    sonuc, _ = nobet_kos()
    s.append(f"M0       bekle=YESIL    sonuc={sonuc:<8} "
             f"{'TUTTU' if sonuc == 'YESIL' else '!!! TABAN KIRMIZI !!!'}")
    s.append("")
    if sonuc != "YESIL":
        s.append("🔴 TABAN KIRMIZI — sınav ANLAMSIZ.")
        KARNE.write_text("\n".join(s) + "\n", encoding="utf-8")
        print("\n".join(s))
        return 1

    tutan = 0
    for ad, hedef, eski, yeni, kural in MUTASYONLAR:
        geri_al()
        parcalar = list(zip(hedef.split("+"),
                            eski if isinstance(eski, tuple) else (eski,),
                            yeni if isinstance(yeni, tuple) else (yeni,)))
        bozuk = None
        for h, e, y in parcalar:
            yol = HEDEFLER[h]
            metin = yol.read_text(encoding="utf-8")
            n = metin.count(e)
            if n != 1:
                bozuk = f"{ad}       !!! ÇIPA GEÇERSİZ ({h}: {n} eşleşme) — UYGULANMADI !!!"
                break
            yol.write_text(metin.replace(e, y, 1), encoding="utf-8")
            if yol.read_text(encoding="utf-8") == metin:
                bozuk = f"{ad}       !!! NO-OP — {h} DEĞİŞMEDİ !!!"
                break
        if bozuk:
            s += [bozuk, f"        kural: {kural}", ""]
            geri_al()
            continue

        sonuc, cikti = nobet_kos()
        hukum = "TUTTU" if sonuc == "KIRMIZI" else "!!! KACIRDI !!!"
        if hukum == "TUTTU":
            tutan += 1
        kirilan = " | ".join(
            x.strip().lstrip("✕ ").strip() for x in cikti.splitlines() if "✕" in x) or "—"
        s += [f"{ad}       bekle=KIRMIZI  sonuc={sonuc:<8} {hukum}",
              f"        kural: {kural}", f"        kırılan: {kirilan}", ""]
        geri_al()

    sonuc, _ = nobet_kos()
    s += [f"KONTROL  bekle=YESIL    sonuc={sonuc:<8} "
          f"{'TUTTU' if sonuc == 'YESIL' else '!!! GERİ YAZIM BOZUK !!!'}",
          "        kural: mutasyonlar geri alındı, ağaç temiz", "",
          f"SONUÇ: {tutan}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı."]

    KARNE.write_text("\n".join(s) + "\n", encoding="utf-8")
    print("\n".join(s))
    return 0 if (tutan == len(MUTASYONLAR) and sonuc == "YESIL") else 1


# 🔴 KUYRUK TEK PARÇA YAZILMAZ — `sys.exit(main())` `tools/nobetler.sh`in KEŞİF
#    desenidir ve bu betik bir NÖBET DEĞİL bir MUTASYON KOŞUSUDUR.
#
# Elle koşum:  python3 tools/numbers/proving_yuzey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
