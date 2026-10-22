#!/usr/bin/env python3
"""
SK UYANIŞ KAYDI NÖBETİ — kayıt YAZMA kapı KARARINDAN ayrı (Blok 245 · T1)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
`SKUyanisKapisi.yayinda = false` iki şeyi birden kapatıyordu: (a) kapının
hesaba göre karar vermesi (h.52; bayrakla kapalı doğdu, doğru) ve (b) hesaba
KAYIT yazılması. `vurusYaz`/`tamamlaYaz` önbellek `bilinmiyor` iken çıkıyordu
ve `yayinda=false` önbelleği hiç doldurmuyordu ⇒ `POST /sk/onboarding/beat`
ve `/complete` HİÇ gitmiyordu ⇒ Server `trialBaslat` (`completedAt` ister;
`complete` beat satırı yoksa 409 ONBOARDING_NOT_STARTED) mobilde denemeyi hiç
başlatmıyordu. Mimari not `IOS-RN-TRIAL-MIMARI-NOTU.md` §5 karar: oturum (uid)
varsa yazılır, `yayinda`dan bağımsız; kapı kararı değişmez. Derleme bu
ayrımı korumaz — guard satırı eski hâline dönse hiçbir ekran kırılmaz.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 OTURUM VARSA YAZILIR — saf kural `SKUyanisKayitKurali` (+ kapı kuralı)
     probe ile swiftc'de KOŞAR: `yayinda=false` + uid → 1 beat, 1 complete.
     Kural `yayinda` okumaz. `vurusYaz`/`tamamlaYaz` kuralı
     `uid: Auth.auth().currentUser?.uid` ile sorar, istekleri koşulsuz
     `forEach(yolla)` ile gönderir; `durum` üstünden erken dönüş YOK. Uç
     noktalar (`/sk/onboarding/beat` · `/complete`) `yolla`da birer kez.
  K2 OTURUM YOKSA HİÇBİR ŞEY — fikstür: uid nil → istek 0 (vuruş, bitiş,
     garanti); probe (`-skBeat`) yalıtımdır, oturum kalmış olsa da yazmaz.
  K3 KAPI KARARI DEĞİŞMEDİ — `SKUyanisKapisi.acik` gövdesi aynı dört girdi
     (probe · `yayinda: yayinda` · `hesap: SKUyanisHesapKaydi.durum` ·
     `cihazBitti: bitti`); `sorguGerekli { yayinda }`; önbellek `durum`u uid'ye
     bağlı okuma aynı; `yukle` yalnız `sorguGerekli` ise ağa çıkar; vuruş ve
     bitiş önbelleği yalnız `durum != .bilinmiyor` dalında değiştirir;
     garanti önbelleğe yazmaz. Fikstür: `bilinmiyor` vuruştan sonra
     `bilinmiyor` kalır, `yayinda=false` kapısı her girdide kapalı.
  K4 BİTİŞ GARANTİSİ — `startPrefetchingData` `bitisiGarantile()` çağırır;
     gövde süreç başına bir kez koşar (`garantiKostu`), cihaz işaretini
     (`SKUyanisKapisi.bitti`) ve `GET /sk/onboarding` cevabını kurala verir;
     fikstür: cihaz bitti ∧ `completed:false` → TEK complete; `true`/düşüş/
     cihaz bitmedi → 0.
  K5 GARANTİDE ÖNCE BEAT (T1b, orkestra 571a6c0f) — 245'ten önce uyanışı
     bitirmiş hesabın beat satırı yok → Server `complete` 409
     ONBOARDING_NOT_STARTED. Garanti önce son vuruşu (`arcade-result` =
     `SKVurus` son vakası) yollar, BEKLER, sonra complete (web 247 sırası).
     Fikstür sırayı sayar; gövde istekleri `for i in istekler { await yazBekle(i) }`
     ile SIRAYLA bekler (ateşle-unut `forEach(yolla)` sırayı garanti etmez).
  K7 GARANTİ YALNIZ BİTİREN HESAP İÇİN (karar 3 yeniden açıldı, orkestra
     571a6c0f; Server D6 "uyanış bitti" doğru kalmalı) — `SKUyanisKaydi.tamamla`
     bitiren uid'yi `SKUyanisKapisi.uidAnahtari`na yazar (probe ve oturumsuz
     bitiş yazmaz: `bitirenUidYazilir`); garanti kurala `bitirenUid:
     SKUyanisKapisi.bitirenUid` verir. Fikstür: ikinci uid → 0 · aynı uid →
     beat + complete · bitiren uid yok (eski kurulum) → 0. Kapının bool
     anahtarı (`sk_uyanis`) ve kapı kararı aynen kalır.

⚠ ÖLÇMEDİĞİ: isteğin sunucuya gerçekten ulaştığını (o bir oturumlu koşu işi;
  DEBUG log satırı `[skUyanis] kayıt yazıldı …`) ve Server'ın denemeyi
  başlattığını (`SK_TRIAL_ENABLED` dev'de kapalı).
⚠ VAKUM: dosyalardan biri yoksa 1 (bakılamayan temiz değil).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
KAPI = KAYNAK / "SK/Uyanis/SKUyanisKapisi.swift"
HESAP_KAYDI = KAYNAK / "SK/Uyanis/SKUyanisHesapKaydi.swift"
KAPI_KURALI = KAYNAK / "SK/Cekirdek/SKUyanisKapiKurali.swift"
KAYIT_KURALI = KAYNAK / "SK/Cekirdek/SKUyanisKayitKurali.swift"
KOORDINATOR = KAYNAK / "Coordinators/AppCoordinator.swift"
VURUSLAR = KAYNAK / "SK/Cekirdek/SKUyanisVuruslari.swift"
PROBE = Path(__file__).resolve().parent / "sk_uyanis_kayit_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

UID = "uid: Auth.auth().currentUser?.uid"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    """`imza` ile başlayan fonksiyon/özelliğin 4 boşluk girintili kapanışına kadar."""
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("\n    }\n", i)
    return t[i:j if j > 0 else len(t)]


def tek(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def fikstur_kos() -> tuple[dict[str, list[str]], str]:
    """Kural + kapı kuralı + probe swiftc ile derlenir ve koşar. Dönüş: yasa → düşen iddialar."""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-kayit-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KAPI_KURALI), str(KAYIT_KURALI),
                                str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            son = (derle.stderr.strip().splitlines() or ["?"])[-1]
            return {y: [f"derlenmedi: {son}"] for y in ("K1", "K2", "K3", "K4", "K5", "K7")}, "derlenmedi"
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m:
        return {y: [f"probe çöktü (çıkış {kos.returncode})"] for y in ("K1", "K2", "K3", "K4", "K5", "K7")}, "çöktü"
    dusen: dict[str, list[str]] = {}
    for l in kos.stdout.splitlines():
        l = l.strip()
        if l.startswith("✕ K") and len(l) > 4:
            dusen.setdefault(l[2:4], []).append(l[2:])
    for y in ("K1", "K2", "K3", "K4", "K5", "K7"):
        if f"✓ {y} " not in kos.stdout and y not in dusen:
            dusen[y] = ["iddia yok (fikstür kuralı sınamıyor)"]
    return dusen, f"{m.group(1)} iddia, {m.group(2)} düşen"


def main() -> int:
    for p in (KAPI, HESAP_KAYDI, KAPI_KURALI, KAYIT_KURALI, KOORDINATOR, PROBE, VURUSLAR):
        if not p.is_file():
            print(f"🔴 UYANIŞ KAYDI: VAKUM — {p.relative_to(KOK)} yok; bakılamayan kayıt temiz sayılmaz.")
            print(f"   ✕ K1 VAKUM: {p.name} yok")
            return 1

    kapi = yorumsuz(KAPI.read_text(encoding="utf-8"))
    kayit = yorumsuz(HESAP_KAYDI.read_text(encoding="utf-8"))
    kural = yorumsuz(KAYIT_KURALI.read_text(encoding="utf-8"))
    koord = yorumsuz(KOORDINATOR.read_text(encoding="utf-8"))
    yasa: dict[str, list[str]] = {"K1": [], "K2": [], "K3": [], "K4": [], "K5": [], "K7": []}

    dusen, fikstur = fikstur_kos()
    for y, l in dusen.items():
        yasa.setdefault(y, []).extend(f"fikstür: {x}" for x in l[:3])

    # ── K1 · yazma kapıdan bağımsız ──────────────────────────────────────
    if re.search(r"\byayinda\b", kural):
        yasa["K1"].append("`SKUyanisKayitKurali` `yayinda` okuyor — yazma kapıya bağlandı")
    yazanlar = {"vurusYaz": "vurusIstekleri(", "tamamlaYaz": "tamamlaIstekleri("}
    for ad, kural_cagri in yazanlar.items():
        g = govde(kayit, f"static func {ad}(")
        if g is None:
            yasa["K1"].append(f"`{ad}` yok")
            continue
        if re.search(r"guard[^\n]*\bdurum\b|if[^\n]*\bdurum\b[^\n]*\{\s*return", g):
            yasa["K1"].append(f"`{ad}` önbellek `durum`u üstünden erken dönüyor (eski `durum != .bilinmiyor` kapısı)")
        if re.search(r"\byayinda\b|sorguGerekli", g):
            yasa["K1"].append(f"`{ad}` `yayinda`/`sorguGerekli` okuyor")
        if f"SKUyanisKayitKurali.{kural_cagri}" not in g:
            yasa["K1"].append(f"`{ad}` `SKUyanisKayitKurali.{kural_cagri}` sormuyor")
        satir = [s for s in g.splitlines() if "forEach(yolla)" in s]
        if len(satir) != 1 or re.search(r"\b(if|guard)\b|\bdurum\b", satir[0]):
            yasa["K1"].append(f"`{ad}` istekleri koşulsuz tek `istekler.forEach(yolla)` ile göndermiyor")
    y = govde(kayit, "private static func yolla(")
    if y is None or y.count('"/sk/onboarding/beat"') != 1 or y.count('"/sk/onboarding/complete"') != 1:
        yasa["K1"].append("`yolla` beat ve complete uç noktalarını birer kez eşlemiyor")

    # ── K2 · oturum yoksa hiçbir şey: uid oturumdan ──────────────────────
    for ad in ("vurusYaz", "tamamlaYaz", "bitisiGarantile"):
        g = govde(kayit, f"static func {ad}(") or ""
        if UID not in g:
            yasa["K2"].append(f"`{ad}` kurala oturum uid'sini (`{UID}`) vermiyor")
        if "probe: SKUyanisProbu.baslangic != nil" not in g:
            yasa["K2"].append(f"`{ad}` probe yalıtımını kurala vermiyor")

    # ── K3 · kapı kararı aynı ─────────────────────────────────────────────
    acik = govde(kapi, "static var acik: Bool {")
    beklenen = ("static var acik: Bool { SKUyanisKapiKurali.acik( probe: SKUyanisProbu.baslangic != nil && "
                "!SKUyanisProbu.tuketildi, yayinda: yayinda, hesap: SKUyanisHesapKaydi.durum, cihazBitti: bitti )")
    if acik is None or tek(acik) != beklenen:
        yasa["K3"].append("`SKUyanisKapisi.acik` girdileri değişti (beklenen: probe · yayinda · hesap.durum · bitti)")
    if not re.search(r"static var sorguGerekli: Bool \{ yayinda \}", kapi):
        yasa["K3"].append("`sorguGerekli` artık yalnız `yayinda` değil — kapı sorgusu başka şeye bağlandı")
    if "guard let o = onbellek, o.uid == Auth.auth().currentUser?.uid else { return .bilinmiyor }" not in kayit:
        yasa["K3"].append("önbellek `durum` okuması (uid'ye bağlı) değişti")
    if "guard sorguGerekli, let uid = Auth.auth().currentUser?.uid else {" not in kayit:
        yasa["K3"].append("`yukle` artık `sorguGerekli` kapısıyla ağa çıkmıyor")
    for ad in ("vurusYaz", "tamamlaYaz"):
        g = govde(kayit, f"static func {ad}(") or ""
        for s in g.splitlines():
            if re.search(r"\bonbellek\s*=", s) and "durum != .bilinmiyor" not in s:
                yasa["K3"].append(f"`{ad}` önbelleği `durum != .bilinmiyor` dalı dışında yazıyor: `{s.strip()}`")
    gar = govde(kayit, "static func bitisiGarantile(") or ""
    if re.search(r"\bonbellek\s*=", gar):
        yasa["K3"].append("`bitisiGarantile` önbelleğe yazıyor — garanti kapıyı oynatır")
    if re.search(r"SKUyanisKapiKurali\.acik\(", kural):
        yasa["K3"].append("kayıt kuralı kapı kuralını soruyor")

    # ── K4 · bitiş garantisi ──────────────────────────────────────────────
    pre = koord[koord.find("func startPrefetchingData()"):]
    pre = pre[:pre.find("\n    private func ", 10)]
    if pre.count("SKUyanisHesapKaydi.bitisiGarantile()") != 1:
        yasa["K4"].append("`startPrefetchingData` `SKUyanisHesapKaydi.bitisiGarantile()`i (bir kez) çağırmıyor")
    if not gar:
        yasa["K4"].append("`bitisiGarantile` yok")
    else:
        if not re.search(r"guard !garantiKostu else \{ return \}", gar) or "garantiKostu = true" not in gar:
            yasa["K4"].append("garanti süreç başına bir kez değil (`garantiKostu` kilidi yok)")
        for parca, neden in (("cihazBitti: SKUyanisKapisi.bitti", "cihaz işaretini kurala vermiyor"),
                             ("SKUyanisKayitKurali.garantiOkunur(", "GET kararını kurala sormuyor"),
                             ("SKUyanisKayitKurali.garantiIstekleri(", "complete kararını kurala sormuyor"),
                             ('"/sk/onboarding"', "`GET /sk/onboarding` okumuyor"),
                             ("sunucuTamamlandi: cevap?.completed", "sunucu `completed`ını kurala vermiyor")):
            if parca not in gar:
                yasa["K4"].append(f"`bitisiGarantile` {neden}")
        if not re.search(r"for (\w+) in istekler \{ await yazBekle\(\1\) \}", gar) or "forEach(yolla)" in gar:
            yasa["K5"].append("`bitisiGarantile` istekleri sırayla beklemiyor (`for i in istekler { await yazBekle(i) }`)")
    # K7 — garanti bitiren uid ile; tamamla uid'yi yazar
    if gar and "bitirenUid: SKUyanisKapisi.bitirenUid" not in gar:
        yasa["K7"].append("`bitisiGarantile` kurala bitiren uid'yi (`SKUyanisKapisi.bitirenUid`) vermiyor")
    tam = govde(kapi, "static func tamamla(") or ""
    if not re.search(r"SKUyanisKayitKurali\.bitirenUidYazilir\(uid: SKUyanisHesapKaydi\.oturumUid,\s*"
                     r"probe: SKUyanisProbu\.baslangic != nil\)", tam) or "forKey: SKUyanisKapisi.uidAnahtari" not in tam:
        yasa["K7"].append("`tamamla` bitiren uid'yi `bitirenUidYazilir` ile `uidAnahtari`na yazmıyor")
    if not re.search(r'static let uidAnahtari = "sk_uyanis_uid"', kapi) or \
            not re.search(r'static let anahtar = "sk_uyanis"', kapi):
        yasa["K7"].append("`uidAnahtari` yok ya da kapının bool anahtarı değişti (eksiltme)")
    # K5 — son vuruş adı `SKVurus`un son vakasıyla aynı
    vur = yorumsuz(VURUSLAR.read_text(encoding="utf-8"))
    vakalar = re.findall(r'^\s*case (\w+)(?: = "([\w-]+)")?\s*$', vur[vur.find("enum SKVurus"):], flags=re.M)
    son = (vakalar[-1][1] or vakalar[-1][0]) if vakalar else None
    m = re.search(r'static let sonVurus = "([\w-]+)"', kural)
    if not m or m.group(1) != son:
        yasa["K5"].append(f"`SKUyanisKayitKurali.sonVurus` ({m.group(1) if m else '—'}) `SKVurus` son vakası ({son}) değil")
    y2 = govde(kayit, "private static func yazBekle(") or ""
    if y2.count('"/sk/onboarding/beat"') != 1 or y2.count('"/sk/onboarding/complete"') != 1:
        yasa["K5"].append("`yazBekle` beat ve complete uç noktalarını birer kez eşlemiyor")

    kirmizi = [(y, l) for y, l in yasa.items() if l]
    print(f"ⓘ UYANIŞ KAYDI: kural fikstürü {fikstur} · yazanlar vurusYaz/tamamlaYaz/bitisiGarantile")
    if kirmizi:
        print(f"🔴 UYANIŞ KAYDI: {len(kirmizi)} yasa kırık")
        for y, l in kirmizi:
            print(f"   ✕ {y} " + " · ".join(l[:4]))
        return 1
    print(f"✅ UYANIŞ KAYDI: oturum varsa beat+complete yayinda'dan bağımsız gider · oturumsuz/probe 0 · "
          f"kapı kararı aynı · bitiş garantisi tek complete · fikstür {fikstur}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
