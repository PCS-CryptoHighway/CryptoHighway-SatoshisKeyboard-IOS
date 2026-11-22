#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
X461 ÇEVRİMDIŞI DÖNÜŞ NÖBETİ — perde ağ dönünce kendiliğinden kapanmıyorsa 🔴 (sk-orkestra #461, 2026-11-22)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
TF 2017 son tarama 10 (09b9ad0a): Mac ağı birkaç saniye koptu, P03'te boşta duran uygulama tam ekran «İnternet
Bağlantısı Yok» perdesine düştü; ağ saniyeler içinde döndü, perde 19 dk KENDİLİĞİNDEN kapanmadı, «Tekrar dene»
gerekti (çağrıya 40 sn kala). Kök: perdeyi açan da kapatan da yalnız `NWPathMonitor` yol bildirimiydi; bildirim
takılınca sunucuya kendiliğinden soran yol yoktu. «Tekrar dene» perdeyi kapatsa bile `isConnected` false kaldığından
`RealTimeService` soketi açmıyordu; ekranlar bağlantı dönüşünde sunucudan tazelenmiyordu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  D1 PERDE YOKLAR — `showNoInternetView` `cevrimdisiYoklama.baslat(` çağırır; yokla `baglantiyiYokla`, dönüş
     `baglantiKanitlandi`. `baglantiyiYokla` `probeConnectivity`yi (HEAD, önbelleksiz) `TekAtisDevami` ile okur.
  D2 PERDE KALKINCA DÖNGÜ BİTER — `restorePreviousView` `cevrimdisiYoklama.durdur()` çağırır.
  D3 KANIT BAYRAĞI — `baglantiKanitlandi`: önce `NetworkMonitor.shared.yoklamaUlasti()`, sonra
     `restorePreviousView()`. `retryAfterNoInternet` başarıda `baglantiKanitlandi()`. `yoklamaUlasti` bayrağı
     `isConnected = true` yapar (soket kapısı `RealTimeService` bu bayrağı okur).
  D4 HEMEN DENE · ASKI — `observeNetworkStatus`: `yolGuncellendi` → `hemenDene()`, `didBecomeActive` → `hemenDene()`,
     `willResignActive` → `askiyaAl()`. `NetworkMonitor` yol işleyicisi her bildirimde `yolGuncellendi.send()`.
  D5 GERİ ÇEKİLME (swiftc KOŞAR) — `WSGeriCekilme.swift` + `CevrimdisiDonusYoklamasi.swift` + probe:
     kesinti 5 sn → kapanış ≤ 12 sn · 19 dk → ≤ 31 sn · 1 sa (her yoklama 8 sn zaman aşımı) → ≤ 39 sn ·
     ağ dönmez 1 sa → yoklama ≤ 130 (hızlı ret) ve ≤ 100 (8 sn zaman aşımı) · kontrol: sabit 1 sn → > 1000 ·
     10 ≤ tavan ≤ 30. Döngüde `Task.sleep` yoklamadan ÖNCE, gecikme `CevrimdisiGeriCekilme.gecikme(`.
  D6 «TEKRAR DENE» KALIR — perde `onRetry:` verir; `MaintenanceView` `common.tryAgain` düğmesini taşır.
  D7 ROL · TAM SAYFA — `maintenance.offline.title` yalnız `AppCoordinator`da; `MaintenanceView(` kurulumları
     bilinen üç yer (AppCoordinator çevrimdışı + zorla-güncelleme · MainFlowRouter ölü rota). Yeni yer → sınıfla.
  D8 ROL · TAZELEME — ağaçta `didBecomeActiveNotification`a `.onReceive` ile bağlanıp sunucudan tazeleyen
     (`yenile()` · `yukle()` · `yokla()` · `ac()` · `yenidenSor()` · `ritim += 1` · `oneGelis += 1` · `…Tazele()`)
     her blok, aynı dosyada AYNI gövdeli bir `.onReceive(SKBaglantiDonusu.donus)` ikizi taşır (≥ 15 ikiz; gövde
     ayrışırsa 🔴). `addObserver(forName: UIApplication.didBecomeActiveNotification` ile yoklayan dosya
     `.skBaglantiDondu` gözcüsü de kurar.
  D9 DUYURU — `NetworkMonitor.isConnected` false → true geçişi `.skBaglantiDondu` gönderir, yalnız öndeyken.
  D10 PROVA YALNIZ DEBUG — `SKX461KopusProvasi` ve `sk-x461-kopus.invalid` yalnız `#if DEBUG` bloklarında.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: dosya/işlev bulunamazsa ya da swiftc koşamazsa 2.
Mutasyon: `python3 tools/numbers/x461_cevrimdisi_donus_mutasyon.py`. Gölge ağaç: `SK_X461_KOK=<depo kopyası>`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

DEPO = Path(os.environ.get("SK_X461_KOK") or Path(__file__).resolve().parents[2])
KOK = DEPO / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

KOORD = "Coordinators/AppCoordinator.swift"
IZLEYICI = "Service/NetworkMonitor.swift"
YOKLAMA = "Service/CevrimdisiDonusYoklamasi.swift"
WS = "Service/RealTime/WSGeriCekilme.swift"
BAKIM = "View/Main/MaintenanceView/MaintenanceView.swift"
ROUTER = "Routing/MainFlowRouter.swift"
EN_AZ_DONUS = 15

TAZELEME = re.compile(r"\b(?:yenile|yukle|yokla|ac|yenidenSor)\(\)|\britim\s*\+=\s*1|\boneGelis\s*\+=\s*1|Tazele\(\)")

PROBE = r'''
import Foundation
var dusen = 0
var iddia = 0
func iddiaEt(_ ok: Bool, _ ad: String) { iddia += 1; if !ok { dusen += 1; print("DÜŞEN: \(ad)") } }
@main struct Probe { static func main() {
    let t = CevrimdisiGeriCekilme.tavan
    iddiaEt(t >= 10 && t <= 30, "10 ≤ tavan ≤ 30 (\(t))")
    let a = CevrimdisiGeriCekilme.simule(kesinti: 5, ufuk: 3600, basarisizSure: 0.2)
    iddiaEt((a.kapanis ?? 1e9) <= 12, "kesinti 5 sn → kapanış ≤ 12 (\(String(describing: a.kapanis)))")
    let b = CevrimdisiGeriCekilme.simule(kesinti: 1140, ufuk: 3600, basarisizSure: 0.2)
    iddiaEt((b.kapanis ?? 1e9) <= 31, "19 dk → kapanış ≤ 31 (\(String(describing: b.kapanis)))")
    let c = CevrimdisiGeriCekilme.simule(kesinti: 3600, ufuk: 7200, basarisizSure: 8)
    iddiaEt((c.kapanis ?? 1e9) <= 39, "1 sa, 8 sn zaman aşımı → kapanış ≤ 39 (\(String(describing: c.kapanis)))")
    for k in stride(from: 1.0, through: 600, by: 7) {
        let s = CevrimdisiGeriCekilme.simule(kesinti: k, ufuk: 7200, basarisizSure: 0.2)
        iddiaEt((s.kapanis ?? 1e9) <= t + 1, "kesinti \(k) → kapanış ≤ tavan+1 (\(String(describing: s.kapanis)))")
    }
    let d = CevrimdisiGeriCekilme.simule(kesinti: 1e9, ufuk: 3600, basarisizSure: 0.2)
    iddiaEt(d.kapanis == nil && d.yoklama <= 130, "ağ dönmez 1 sa → yoklama ≤ 130 (\(d.yoklama))")
    let e = CevrimdisiGeriCekilme.simule(kesinti: 1e9, ufuk: 3600, basarisizSure: 8)
    iddiaEt(e.yoklama <= 100, "ağ dönmez 1 sa, 8 sn zaman aşımı → yoklama ≤ 100 (\(e.yoklama))")
    let k = CevrimdisiGeriCekilme.simule(kesinti: 1e9, ufuk: 3600, basarisizSure: 0.2, gecikme: { _ in 1 })
    iddiaEt(k.yoklama > 1000, "KONTROL sabit 1 sn → yoklama > 1000 (\(k.yoklama))")
    iddiaEt(CevrimdisiGeriCekilme.gecikme(deneme: 1) <= 1, "ilk yoklama ≤ 1 sn")
    print("SONUC \(iddia) \(dusen)")
} }
'''


def oku(rel: str) -> str:
    return (KOK / rel).read_text(encoding="utf-8")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), t, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def dengeli(t: str, ac: int, a: str, k: str) -> int:
    d = 0
    for i in range(ac, len(t)):
        if t[i] == a:
            d += 1
        elif t[i] == k:
            d -= 1
            if d == 0:
                return i
    return -1


def govde(t: str, ad: str) -> str | None:
    m = re.search(r"func\s+" + re.escape(ad) + r"\s*\(", t)
    if not m:
        return None
    ac = t.find("{", m.end())
    kapa = dengeli(t, ac, "{", "}")
    return t[ac:kapa + 1] if kapa > 0 else None


def debug_disi_satirlar(t: str, desen: str) -> list[int]:
    yigin: list[bool] = []
    kotu = []
    for no, s in enumerate(t.splitlines(), 1):
        st = s.strip()
        if st.startswith("#if"):
            yigin.append("DEBUG" in st and "!DEBUG" not in st)
            continue
        if st.startswith("#else"):
            if yigin:
                yigin[-1] = not yigin[-1]
            continue
        if st.startswith("#endif"):
            if yigin:
                yigin.pop()
            continue
        if desen in s and not any(yigin):
            kotu.append(no)
    return kotu


def main() -> int:
    kirmizi: list[str] = []
    try:
        koord, izl, yok, bakim = (yorumsuz(oku(x)) for x in (KOORD, IZLEYICI, YOKLAMA, BAKIM))
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: {e}")
        return 2
    g = {ad: govde(koord, ad) for ad in ("showNoInternetView", "restorePreviousView", "baglantiKanitlandi",
                                          "retryAfterNoInternet", "baglantiyiYokla", "observeNetworkStatus")}
    eksik = [a for a, v in g.items() if v is None]
    if eksik:
        print(f"🔴 ÖLÇÜLEMEDİ: AppCoordinator işlevi yok: {', '.join(eksik)}")
        return 2

    # D1
    s = g["showNoInternetView"]
    m = re.search(r"cevrimdisiYoklama\.baslat\(", s)
    if not m:
        kirmizi.append("D1 PERDE YOKLAMAZ: `showNoInternetView` `cevrimdisiYoklama.baslat(` çağırmıyor")
    else:
        arg = s[m.end() - 1:dengeli(s, m.end() - 1, "(", ")") + 1]
        if "baglantiyiYokla()" not in arg or "baglantiKanitlandi()" not in arg:
            kirmizi.append("D1 YOKLAMA BAĞI: `baslat` yokla=`baglantiyiYokla` / dönüş=`baglantiKanitlandi` değil")
    if "probeConnectivity" not in g["baglantiyiYokla"] or "TekAtisDevami(" not in g["baglantiyiYokla"]:
        kirmizi.append("D1 YOKLAMA KAYNAĞI: `baglantiyiYokla` `probeConnectivity`yi `TekAtisDevami` ile okumuyor")
    # D2
    if "cevrimdisiYoklama.durdur()" not in g["restorePreviousView"]:
        kirmizi.append("D2 DÖNGÜ SÜRER: `restorePreviousView` `cevrimdisiYoklama.durdur()` çağırmıyor")
    # D3
    b = g["baglantiKanitlandi"]
    i, j = b.find("NetworkMonitor.shared.yoklamaUlasti()"), b.find("restorePreviousView()")
    if i < 0 or j < 0 or i > j:
        kirmizi.append("D3 KANIT BAYRAĞI: `baglantiKanitlandi` önce `yoklamaUlasti()` sonra `restorePreviousView()` değil")
    if "baglantiKanitlandi()" not in g["retryAfterNoInternet"]:
        kirmizi.append("D3 TEKRAR DENE: `retryAfterNoInternet` başarıda `baglantiKanitlandi()` çağırmıyor (soket bayrağı false kalır)")
    yu = govde(izl, "yoklamaUlasti")
    if not yu or not re.search(r"isConnected\s*=\s*true", yu):
        kirmizi.append("D3 BAYRAK: `NetworkMonitor.yoklamaUlasti` `isConnected = true` yapmıyor")
    # D4
    o = g["observeNetworkStatus"]
    for desen, ad in ((r"yolGuncellendi[\s\S]{0,400}?hemenDene\(\)", "yol bildirimi → hemenDene"),
                      (r"didBecomeActiveNotification[\s\S]{0,300}?hemenDene\(\)", "öne geliş → hemenDene"),
                      (r"willResignActiveNotification[\s\S]{0,200}?askiyaAl\(\)", "arkaya geçiş → askiyaAl")):
        if not re.search(desen, o):
            kirmizi.append(f"D4 {ad} yok (`observeNetworkStatus`)")
    sm = re.search(r"pathUpdateHandler\s*=\s*\{", izl)
    if not sm or "yolGuncellendi.send()" not in izl[sm.end():dengeli(izl, sm.end() - 1, "{", "}")]:
        kirmizi.append("D4 YOL DUYURUSU: yol işleyicisi `yolGuncellendi.send()` göndermiyor")
    # D5 statik
    d = govde(yok, "dongu")
    if not d:
        kirmizi.append("D5 DÖNGÜ YOK: `CevrimdisiDonusYoklamasi.dongu`")
    else:
        u, y = d.find("Task.sleep"), d.find("await yokla()")
        if u < 0 or y < 0 or u > y:
            kirmizi.append("D5 SIKI DÖNGÜ: `Task.sleep` yoklamadan önce değil")
        if "CevrimdisiGeriCekilme.gecikme(" not in d:
            kirmizi.append("D5 FORMÜL: döngü `CevrimdisiGeriCekilme.gecikme(` okumuyor")
    gm = govde(yok, "gecikme")
    if not gm or "WSGeriCekilme.gecikme(" not in gm:
        kirmizi.append("D5 TEK FORMÜL: `CevrimdisiGeriCekilme.gecikme` `WSGeriCekilme.gecikme(` okumuyor")
    # D5 swiftc
    with tempfile.TemporaryDirectory() as tmp:
        pr = Path(tmp) / "probe.swift"
        pr.write_text(PROBE, encoding="utf-8")
        cikti = Path(tmp) / "probe"
        try:
            dr = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KOK / WS), str(KOK / YOKLAMA), str(pr),
                                 "-o", str(cikti)], env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR},
                                capture_output=True, text=True, timeout=240)
        except (OSError, subprocess.TimeoutExpired) as e:
            print(f"🔴 ÖLÇÜLEMEDİ: swiftc {e}")
            return 2
        if dr.returncode != 0:
            kirmizi.append("D5 DERLENMEDİ: " + (dr.stderr.strip().splitlines() or ["?"])[0][:200])
            fikstur = "derlenmedi"
        else:
            try:
                k = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
            except subprocess.TimeoutExpired:
                print("🔴 ÖLÇÜLEMEDİ: probe zaman aşımı")
                return 2
            sm2 = re.search(r"SONUC (\d+) (\d+)", k.stdout)
            if not sm2:
                print(f"🔴 ÖLÇÜLEMEDİ: probe çıktısı yok ({k.stdout[:200]})")
                return 2
            n, dus = int(sm2.group(1)), int(sm2.group(2))
            if n < 90:
                print(f"🔴 ÖLÇÜLEMEDİ: probe {n} iddia < 90")
                return 2
            for s2 in k.stdout.splitlines():
                if s2.startswith("DÜŞEN"):
                    kirmizi.append("D5 " + s2)
            fikstur = f"{n} iddia, {dus} düşen"
    # D6
    if "onRetry:" not in s:
        kirmizi.append("D6 «TEKRAR DENE» GİTTİ: çevrimdışı perde `onRetry:` vermiyor")
    if 'AppLocale.t("common.tryAgain")' not in bakim:
        kirmizi.append("D6 «TEKRAR DENE» GİTTİ: `MaintenanceView` `common.tryAgain` düğmesini taşımıyor")
    # D7 + D8 ağaç
    tam_sayfa, kurulum, donus, kapali, gozcu = [], {}, 0, [], []
    for p in sorted(KOK.rglob("*.swift")):
        rel = p.relative_to(KOK).as_posix()
        t = yorumsuz(p.read_text(encoding="utf-8"))
        if '"maintenance.offline.title"' in t:
            tam_sayfa.append(rel)
        n = len(re.findall(r"\bMaintenanceView\(", t))
        if n and rel != BAKIM:
            kurulum[rel] = n
        ikizler = []
        for m4 in re.finditer(r"\.onReceive\(\s*SKBaglantiDonusu\.donus\s*\)\s*\{", t):
            ac = m4.end() - 1
            ikizler.append(re.sub(r"\s+", " ", t[ac:dengeli(t, ac, "{", "}") + 1]))
        donus += len(ikizler)
        for m3 in re.finditer(r"\.onReceive\(\s*NotificationCenter\.default\.publisher\(\s*for:\s*UIApplication\.didBecomeActiveNotification\s*\)\s*\)\s*\{", t):
            ac = m3.end() - 1
            gv = t[ac:dengeli(t, ac, "{", "}") + 1]
            if TAZELEME.search(gv) and re.sub(r"\s+", " ", gv) not in ikizler:
                kapali.append(f"{rel}:{t[:m3.start()].count(chr(10)) + 1}")
        if re.search(r"addObserver\(\s*forName:\s*UIApplication\.didBecomeActiveNotification[\s\S]{0,400}?yokla\(\)", t) \
                and ".skBaglantiDondu" not in t:
            gozcu.append(rel)
    if tam_sayfa != [KOORD]:
        kirmizi.append(f"D7 TAM SAYFA: `maintenance.offline.title` yerleri {tam_sayfa} (beklenen yalnız {KOORD})")
    beklenen = {KOORD: 2, ROUTER: 2}
    if kurulum != beklenen:
        kirmizi.append(f"D7 KURULUM: `MaintenanceView(` yerleri {kurulum} ≠ {beklenen} — yeni perde sınıflanmadı")
    for k2 in kapali:
        kirmizi.append(f"D8 DÖNÜŞTE TAZELENMEZ: {k2} öne gelişte tazeliyor, aynı gövdeli `SKBaglantiDonusu.donus` ikizi yok")
    for k2 in gozcu:
        kirmizi.append(f"D8 GÖZCÜ: {k2} öne gelişte yokluyor, `.skBaglantiDondu` gözcüsü yok")
    if donus < EN_AZ_DONUS:
        kirmizi.append(f"D8 NÜFUS: `SKBaglantiDonusu.donus` ikizi {donus} < {EN_AZ_DONUS}")
    # D9
    ds = re.search(r"var\s+isConnected\s*:\s*Bool\s*=\s*true\s*\{", izl)
    dg = izl[ds.end() - 1:dengeli(izl, ds.end() - 1, "{", "}") + 1] if ds else ""
    if ".skBaglantiDondu" not in dg or not re.search(r"isConnected\s*&&\s*!oldValue", dg):
        kirmizi.append("D9 DUYURU: `isConnected` false → true `.skBaglantiDondu` göndermiyor")
    elif "applicationState == .active" not in dg:
        kirmizi.append("D9 ARKADA DUYURU: `.skBaglantiDondu` yalnız öndeyken gönderilmiyor (arkada «görüldü» damgası)")
    # D10
    for rel, t in ((KOORD, oku(KOORD)), (IZLEYICI, oku(IZLEYICI))):
        for desen in ("SKX461KopusProvasi", "sk-x461-kopus.invalid"):
            for no in debug_disi_satirlar(yorumsuz(t), desen):
                kirmizi.append(f"D10 PROVA RELEASE'TE: {rel}:{no} `{desen}` `#if DEBUG` dışında")

    if kirmizi:
        print(f"🔴 X461 ÇEVRİMDIŞI DÖNÜŞ: {len(kirmizi)} ihlal")
        for k2 in kirmizi:
            print(f"   ✕ {k2}")
        return 1
    print(f"✅ X461 ÇEVRİMDIŞI DÖNÜŞ: perde yoklar + kalkınca durur · kanıt bayrağı · yol/öne geliş hemen dener, arkada askı · "
          f"geri çekilme {fikstur} · «Tekrar dene» kalır · tam sayfa 1 yer, MaintenanceView {sum(kurulum.values())} kurulum · "
          f"dönüşte tazelenen {donus} yer, dinlemeyen 0 · duyuru öndeyken · prova yalnız DEBUG")
    return 0


if __name__ == "__main__":
    sys.exit(main())
