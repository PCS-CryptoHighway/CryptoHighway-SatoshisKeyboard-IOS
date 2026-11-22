#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #462 · P03 vitrini (`-sk_p03_vitrin -sk_p03_hal <hal>`) yalnız DEBUG; her hâl kurulabilir; fikstür Server'ın.

TF 2017 son tarama 7–10'da P03'ün canlı kırılıma bağlı hâlleri ölçülemedi (ölçülemedi TF'yi durdurur). Vitrin bu hâlleri
GERÇEK bileşenlerle (`SKKalipCagri` · `SKKarne` · `SKDefter`) Server'ın kendi yolundan üretilmiş fikstürle çizer.

  D1 DEBUG — `SKP03Vitrini.swift` + `SKP03VitrinFiksturu.swift`: ilk kod satırı `#if DEBUG`, son satır `#endif`, arada
     başka `#endif`/`#else` yok (dosyanın tamamı DEBUG).
  D2 KÖK — `AppCoordinator.start()`ta `SKP03Vitrini.acik` dalı `#if DEBUG` bloğunun İÇİNDE; `SKP03Vitrini` /
     `SKP03VitrinFiksturu` adı uygulamada başka hiçbir dosyada geçmez (Release'e sızacak çağrı yok).
  F1 GÖMÜ — Swift gömüsü `tools/numbers/sk_p03_vitrin_fikstur.json` ile bayt bayt aynı.
  F2 HÂLLER — fikstür tam beş hâl taşır (cagri · bekle · girildi · cikti · karne) ve her hâlin sunucu durumu adına uyar:
     cagri BEKLIYOR + seçim yok · bekle ACIK + BEKLE + şart belli değil + dolum yok · girildi ACIK + GIR + 1 dolum +
     puanlanan < puanMumu · cikti tur KAPANDI + 2 dolum + `sonuc.tuttu` + sefer ACIK · karne sefer BITTI + karne
     (GIR/BEKLE/GEC/YOK + kirilim = ROUND) + cümle; ders detayı EN + TR, P03, kalıp `cagri`.
  F3 KURULUR — vitrin beş hâlin adını tanır; gerçek bileşenleri çağırır (`SKKalipCagri(baglam:` · `SKKarne(sefer:` ·
     `SKDefter(turlar:`); fikstüre yalnız `sonKararMs` yazar (tek kaydırma, başka alan uydurulmaz); 549 önizlemesini
     (`SKP03Onizleme`) kullanmaz.
  S1 SERVER — fikstür Server şemalarından geçer (`sk_p03_vitrin_zod.ts` → `ZOD n DUSEN 0`) ve üretici Server'da
     yeniden koşunca AYNI baytı verir (fikstür elle yazılmadı). Sunucu kökü çözülmezse 🔴 ÖLÇÜLEMEDİ (yeşil değil).
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x462_p03_vitrin_guard.py · Mutasyon: `x462_p03_vitrin_mutasyon.py`.
`SK_X462_SUNUCUSUZ=1`: S1 atlanır (yalnız mutasyon sınavı; atlandığı çıktıda yazar).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X462_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
VITRIN = U / "SK/Train/SKP03Vitrini.swift"
GOMU = U / "SK/Train/SKP03VitrinFiksturu.swift"
KOORD = U / "Coordinators/AppCoordinator.swift"
FIKSTUR = KOK / "tools/numbers/sk_p03_vitrin_fikstur.json"
URET = KOK / "tools/numbers/sk_p03_vitrin_uret.ts"
ZOD = KOK / "tools/numbers/sk_p03_vitrin_zod.ts"
HALLER = ["cagri", "bekle", "girildi", "cikti", "karne"]


def oku(p: Path, hata: list[str]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        hata.append(f"V okunamadı: {p.relative_to(KOK)}")
        return ""


def tamami_debug(ad: str, metin: str, hata: list[str]) -> None:
    kod = [s for s in metin.splitlines() if s.strip() and not s.strip().startswith("//")]
    if not kod or kod[0].strip() != "#if DEBUG" or kod[-1].strip() != "#endif":
        hata.append(f"D1 {ad}: dosya `#if DEBUG` … `#endif` ile sarılı değil")
        return
    ic = kod[1:-1]
    if any(s.strip().startswith(("#endif", "#else", "#elseif")) for s in ic):
        hata.append(f"D1 {ad}: arada `#endif`/`#else` var (bir kısmı Release'e derlenir)")


def debug_icinde_mi(metin: str, igne: str) -> bool:
    """`igne`nin ilk geçtiği satır açık bir `#if DEBUG` bloğunun içinde mi (iç içe #if sayılır)."""
    yigin: list[str] = []
    for s in metin.splitlines():
        t = s.strip()
        if t.startswith("#if"):
            yigin.append(t)
        elif t.startswith("#else") or t.startswith("#elseif"):
            if yigin:
                yigin[-1] = "#else"
        elif t.startswith("#endif"):
            if yigin:
                yigin.pop()
        if igne in s:
            return any(y == "#if DEBUG" for y in yigin)
    return False


def gomu_json(metin: str) -> str | None:
    bas, son = metin.find('#"""\n'), metin.rfind('"""#')
    return metin[bas + 5:son] if -1 < bas < son else None


def sunucu_kok() -> Path | None:
    sys.path.insert(0, str(KOK / "tools/ortak"))
    try:
        from sunucu_kok import ortak_kok  # noqa: PLC0415
        return ortak_kok("ev")
    except SystemExit:
        return None


def tsx(kok: Path, *a: str) -> tuple[int, str]:
    try:
        r = subprocess.run([str(kok / "node_modules/.bin/tsx"), *a], cwd=kok, capture_output=True, text=True, timeout=180)
    except (OSError, subprocess.TimeoutExpired) as e:
        return 99, str(e)
    return r.returncode, r.stdout


def main() -> int:
    hata: list[str] = []
    v, g, k, fj = oku(VITRIN, hata), oku(GOMU, hata), oku(KOORD, hata), oku(FIKSTUR, hata)

    # D1 · D2
    if v:
        tamami_debug("SKP03Vitrini.swift", v, hata)
    if g:
        tamami_debug("SKP03VitrinFiksturu.swift", g, hata)
    if k:
        if "if SKP03Vitrini.acik {" not in k:
            hata.append("D2 AppCoordinator vitrin kökü (`if SKP03Vitrini.acik {`) yok")
        elif not debug_icinde_mi(k, "SKP03Vitrini.acik"):
            hata.append("D2 AppCoordinator `SKP03Vitrini.acik` dalı `#if DEBUG` dışında (Release'e sızar)")
    disarida = []
    for p in U.rglob("*.swift"):
        if p in (VITRIN, GOMU, KOORD):
            continue
        try:
            t = p.read_text(encoding="utf-8")
        except OSError:
            continue
        if "SKP03Vitrini" in t or "SKP03VitrinFiksturu" in t:
            disarida.append(str(p.relative_to(KOK)))
    if disarida:
        hata.append(f"D2 vitrin adı başka dosyada: {disarida}")
    if k and k.count("SKP03Vitrini") != 2:
        hata.append(f"D2 AppCoordinator vitrini {k.count('SKP03Vitrini')} kez anıyor (beklenen 2: kapı + kök)")

    # F1
    gj = gomu_json(g) if g else None
    if g and gj != fj:
        hata.append("F1 Swift gömüsü `sk_p03_vitrin_fikstur.json` ile bayt bayt aynı değil")

    # F2
    f = None
    try:
        f = json.loads(fj) if fj else None
    except ValueError:
        hata.append("F2 fikstür JSON çözülmedi")
    if f is not None:
        s = f.get("seferler", {})
        if list(s) != HALLER:
            hata.append(f"F2 hâller {list(s)} ≠ {HALLER}")
        for dil in ("en", "tr"):
            d = f.get("dersler", {}).get(dil) or {}
            if d.get("id") != "P03" or d.get("kalip") != "cagri":
                hata.append(f"F2 ders detayı {dil}: P03 / cagri değil")

        def tur(h: str) -> dict:
            t = (s.get(h) or {}).get("turlar") or [{}]
            return t[-1]

        def gd(h: str) -> dict:
            return tur(h).get("gorunurDurum") or {}

        kosul = {
            "cagri": tur("cagri").get("durum") == "BEKLIYOR" and gd("cagri").get("secim") is None,
            "bekle": tur("bekle").get("durum") == "ACIK" and gd("bekle").get("secim") == "BEKLE"
                     and gd("bekle").get("dogrulandi") is None and tur("bekle").get("dolumlar") == [],
            "girildi": tur("girildi").get("durum") == "ACIK" and gd("girildi").get("secim") == "GIR"
                       and len(tur("girildi").get("dolumlar") or []) == 1
                       and (gd("girildi").get("puanlanan") or 0) < (gd("girildi").get("puanMumu") or 0),
            "cikti": tur("cikti").get("durum") == "KAPANDI" and len(tur("cikti").get("dolumlar") or []) == 2
                     and isinstance((tur("cikti").get("sonuc") or {}).get("tuttu"), bool)
                     and (s.get("cikti") or {}).get("durum") == "ACIK",
            "karne": (s.get("karne") or {}).get("durum") == "BITTI"
                     and sorted(((s.get("karne") or {}).get("karne") or {}).get("secimler", {})) == ["BEKLE", "GEC", "GIR", "YOK"]
                     and ((s.get("karne") or {}).get("karne") or {}).get("kirilim")
                     == ((f.get("dersler", {}).get("en") or {}).get("sabitler", {}).get("ROUND") or {}).get("deger")
                     and bool(((s.get("karne") or {}).get("karne") or {}).get("cumle")),
        }
        for h, ok in kosul.items():
            if not ok:
                hata.append(f"F2 hâl `{h}` sunucu durumu adına uymuyor")

    # F3
    if v:
        for h in HALLER[1:]:
            if f'"{h}"' not in v:
                hata.append(f"F3 vitrin `{h}` hâlini tanımıyor")
        if 'return "cagri"' not in v:
            hata.append("F3 vitrin varsayılan hâli `cagri` değil")
        for igne in ("SKKalipCagri(baglam: b)", "SKKarne(sefer: b.sefer", "SKDefter(turlar: b.sefer.turlar)"):
            if igne not in v:
                hata.append(f"F3 gerçek bileşen çağrısı yok: `{igne}`")
        yazilan = set(re.findall(r'\w+\["(\w+)"\]\s*=', v))
        if yazilan - {"sonKararMs", "gorunurDurum", "turlar"}:
            hata.append(f"F3 vitrin fikstüre başka alan yazıyor: {sorted(yazilan - {'sonKararMs', 'gorunurDurum', 'turlar'})}")
        if "sonKararMs" not in yazilan:
            hata.append("F3 `cagri` hâlinde son karar anı kaydırılmıyor (geri sayım karesi kapalı pencere olur)")
        if "SKP03Onizleme" in v:
            hata.append("F3 vitrin 549 önizlemesini (`SKP03Onizleme`, kurgu aralık) kullanıyor")

    # S1
    s1 = "S1 atlandı (SK_X462_SUNUCUSUZ)"
    if not os.environ.get("SK_X462_SUNUCUSUZ") and not hata:
        kok = sunucu_kok()
        if kok is None or not (kok / "node_modules/.bin/tsx").exists():
            hata.append("S1 ÖLÇÜLEMEDİ: sunucu kökü / tsx çözülmedi")
        else:
            rc, out = tsx(kok, str(ZOD), str(kok), str(FIKSTUR))
            son = out.strip().splitlines()[-1] if out.strip() else ""
            if rc != 0 or not re.fullmatch(r"ZOD \d+ DUSEN 0", son):
                hata.append(f"S1 Server Zod düştü: rc={rc} «{son}»")
            rc2, yeni = tsx(kok, str(URET), str(kok))
            if rc2 != 0:
                hata.append(f"S1 üretici Server'da koşmadı (rc={rc2})")
            elif f is not None and json.loads(yeni) != f:
                hata.append("S1 üretici Server'da başka bayt verdi (fikstür elle değişmiş ya da Server yolu değişti → "
                            "`python3 tools/numbers/sk_p03_vitrin_uret.py`)")
            else:
                s1 = f"S1 Server {son} · üretici aynı fikstürü verdi ({kok.name})"

    if hata:
        print("🔴 x462_p03_vitrin_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x462_p03_vitrin_guard — D1 iki dosya tamamen DEBUG · D2 kök `#if DEBUG` içinde, başka çağıran yok · "
          f"F1 gömü = JSON · F2 {len(HALLER)} hâl sunucu durumuna uyar · F3 gerçek bileşen, yalnız sonKararMs · {s1}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
