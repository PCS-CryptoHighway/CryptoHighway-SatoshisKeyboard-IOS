#!/usr/bin/env python3
"""
SK UYANIŞ KAPISI NÖBETİ — kapı TEK noktada, kaynağı CANLI (M1-C, 2026-09-24)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Uyanış kapısı (`SKUyanisKapisi.acik`) hesap başına karar verir (h.52 +
tasarım ilkesi, Reader 2026-09-24): sunucunun `SkOnboarding` kaydı, sunucu
cevap vermezse cihaz işareti. Kaynak köprüsü (prefetch'te okuma, vuruşta ve
bitişte yazma) kopar ya da kural ikinci bir yerde hesaplanırsa kapı SESSİZCE
yanlış kişiye açılır — derleme geçer, hiçbir ekran kırılmaz. h.46a: uyanış
oyuncunun kabuk seçimini ezmez.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  U1 KAYNAK CANLI — sunucu köprüsü bağlı: `startPrefetchingData`
     `SKUyanisHesapKaydi.yukle(` çağırır, akış vuruşa girişte `vurusYaz(`,
     `SKUyanisKaydi.tamamla` `tamamlaYaz()`. Biri koparsa kapı ya hep cihaz
     yedeğine düşer ya da sunucu hiç kayıt görmez.
  U2 TEK SORU — `SKUyanisKapisi.acik` uygulamada TEK yerden sorulur
     (`AppCoordinator`). İkinci soran kapı kuralını ikiye böler.
  U3 TEK ANAHTAR — `"sk_uyanis"` dizesi yalnız `SKUyanisKapisi.swift`te ve
     `HesapKapsami.swift`in sınıflandırmasında geçer.
  U4 KURAL TABLOSU (h.52, yürütülür) — `SKUyanisKapiKurali.swift` +
     `sk_uyanis_kapisi_probe.swift` swiftc ile derlenir ve KOŞAR: adlı
     hikâyeler (ikinci cihaz, yeni cihaz, çevrimdışı yedek, 1.3 hesabı…) +
     128 girdinin tamamı kuralın ikinci bir yazımıyla. Derlenmezse 🔴.
  U5 İKİNCİ KAPI HESABI YOK — kuralın girdileri (`SKUyanisKapiKurali.acik(`,
     `SKUyanisKapisi.bitti`, `SKUyanisHesapKaydi.durum`) yalnız kapı
     dosyasında okunur; başka yer kapıyı kendi hesaplarsa kural ikiye
     bölünür (denetim D).
  U6 YAYIN KİLİDİ — `yayinda` DÜZ bir `static let` literalidir (hesaplanan
     değer nöbetten saklanırdı) ve değeri raporlanır; `startMainFlow` kapıyı
     sormadan ÖNCE yeniden-giriş kilidini (`uyanisHost`) sınar; `yayinda =
     true` ise "Open the terminal" bir görünümden gerçekten çağrılıyor
     (`terminaliAc()` akış dosyası dışında). Çıkışsız yayın = yeni oyuncu
     sahnede hapis.
  U8 SEÇİM EZİLMEZ (h.46a) — `SKUyanisKaydi.tamamla` KABUĞU
     (`SKKabukKarti.yanitla(`) YALNIZ `case .skTerminal:` dalında değiştirir;
     dal `SKUyanisKapiKurali.cikis(` ile seçilir; PİL (`SKKabukDurumu.ortak.sec(`)
     tek yerde ve yalnız `varis == .skFunTerminal` kapısıyla Fun › Terminal'e
     alınır (plan §0.3 "Open the terminal → Fun › Terminal"; orkestra denetimi
     13, 2026-09-26: pil Ranked'de kalınca Ranked Terminal'e iniyordu). `basla()`
     cevapsız oyuncunun seçimini `!yanitliydi` koşulu altında yazar ve
     coordinator onun sonucunu akışa verir. Kural tablosu U4'te (tekrar izleyen
     Classic oyuncusu → kabuk korunur, varış Classic Terminal; SK → Fun › Terminal).
  U7 PROBE YALNIZ DEBUG — `"-skBeat"` / `"-skTus"` / eşiğin `"-skEsik"` ·
     `"-skEsikAdim"` (h.53) argüman dizeleri yalnız
     `#if DEBUG` dalının İÇİNDE geçer (`#else` dalı sayılmaz).

⚠ ÖLÇMEDİĞİ: sunucunun gerçekten cevap verdiğini (o bir oturumlu kare işi)
  ve kapının DOĞRU kişiye açıldığını ekranda — yalnız kuralın tablosunu,
  tek noktada olduğunu ve kaynaklarının yaşadığını.
⚠ VAKUM: kapı dosyası ya da `AppCoordinator` yoksa 1 (bakılamayan temiz değil).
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
KOORDINATOR = KAYNAK / "Coordinators/AppCoordinator.swift"
HESAP = KAYNAK / "Service/HesapKapsami.swift"
UYANIS = KAYNAK / "SK/Uyanis"
KURAL = KAYNAK / "SK/Cekirdek/SKUyanisKapiKurali.swift"
AKIS = KAYNAK / "SK/Uyanis/SKUyanisAkisi.swift"
HESAP_KAYDI = KAYNAK / "SK/Uyanis/SKUyanisHesapKaydi.swift"
PROBE = Path(__file__).resolve().parent / "sk_uyanis_kapisi_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# U5 — kapının girdileri; yalnız KAPI dosyası okur (HESAP_KAYDI kendi `durum`unu
# içeride okuyabilir: yazmadan önce "bilinmiyor mu" sorusu, kapı kararı değil).
GIRDILER = [
    (re.compile(r"\bSKUyanisKapiKurali\.acik\("), {KAPI}),
    (re.compile(r"\bSKUyanisKapisi\.bitti\b"), {KAPI}),
    (re.compile(r"\bSKUyanisHesapKaydi\.durum\b"), {KAPI}),
]
PROBE_ARGLARI = re.compile(r'"-sk(Beat|Tus|Esik|EsikAdim)"')

SORU = re.compile(r"\bSKUyanisKapisi\.acik\b")
ANAHTAR = re.compile(r'"sk_uyanis"')


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def fikstur_kos() -> tuple[bool, str]:
    """U4 — kural + probe swiftc ile derlenir ve koşar."""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-kapi-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KURAL), str(PROBE),
                                "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 20:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def debug_disi(ham: str) -> list[int]:
    """U7 — `#if DEBUG` dalının DIŞINDA probe argümanı geçen satırlar."""
    yigin: list[bool] = []  # her açık #if için: bu dal DEBUG'ın DOĞRU dalı mı
    kotu = []
    for no, satir in enumerate(ham.splitlines(), 1):
        t = satir.strip()
        if t.startswith("#if"):
            yigin.append(bool(re.fullmatch(r"#if\s+DEBUG", t)))
        elif t.startswith("#elseif") or t.startswith("#else"):
            if yigin:
                yigin[-1] = False
        elif t.startswith("#endif"):
            if yigin:
                yigin.pop()
        elif PROBE_ARGLARI.search(re.sub(r"//.*", "", satir)) and not any(yigin):
            kotu.append(no)
    return kotu


def main() -> int:
    for p in (KAPI, KOORDINATOR, HESAP, KURAL, AKIS, HESAP_KAYDI, PROBE):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — bakılamayan kapı temiz sayılmaz.")
            return 1
    soranlar, anahtarlar, ikinci_kapi, sizan, terminal = [], [], [], [], []
    for p in sorted(KAYNAK.rglob("*.swift")):
        ham = p.read_text(encoding="utf-8", errors="replace")
        t = yorumsuz(ham)
        rel = str(p.relative_to(KOK))
        for desen, izin in GIRDILER:
            if p not in izin and p != HESAP_KAYDI and desen.search(t):
                ikinci_kapi.append(f"{rel}: {desen.search(t).group(0)}")
        if p == HESAP_KAYDI and re.search(r"SKUyanisKapiKurali\.acik\(", t):
            ikinci_kapi.append(f"{rel}: SKUyanisKapiKurali.acik(")
        sizan += [f"{rel}:{n}" for n in debug_disi(ham)]
        if p != AKIS and re.search(r"\bterminaliAc\(\)", t):
            terminal.append(rel)
        if p != KAPI:
            soranlar += [rel] * len(SORU.findall(t))
        if ANAHTAR.search(t):
            anahtarlar.append(rel)

    kirmizi = []
    koord_t = yorumsuz(KOORDINATOR.read_text(encoding="utf-8"))
    kapi_t = yorumsuz(KAPI.read_text(encoding="utf-8"))
    akis_t = yorumsuz(AKIS.read_text(encoding="utf-8"))
    pre = koord_t[koord_t.find("func startPrefetchingData()"):]
    pre = pre[:pre.find("\n    private func ", 10)]
    kopuk = []
    if "SKUyanisHesapKaydi.yukle(" not in pre:
        kopuk.append("prefetch `SKUyanisHesapKaydi.yukle(` çağırmıyor")
    if "SKUyanisHesapKaydi.vurusYaz(" not in akis_t:
        kopuk.append("akış `vurusYaz(` çağırmıyor")
    tam = kapi_t[kapi_t.find("func tamamla("):]
    tam = tam[:tam.find("\n    }\n")]
    if "SKUyanisHesapKaydi.tamamlaYaz()" not in tam:
        kopuk.append("`tamamla` `tamamlaYaz()` çağırmıyor")
    if kopuk:
        kirmizi.append("U1 KAYNAK KOPUK: " + " · ".join(kopuk))
    yazanlar = [] if kopuk else ["yukle", "vurusYaz", "tamamlaYaz"]
    # U8 — h.46a
    u8 = []
    dal = re.search(r"case \.skTerminal:(.*?)case \.secimiKoru:", tam, flags=re.S)
    if "SKUyanisKapiKurali.cikis(" not in tam or not dal:
        u8.append("`tamamla` çıkışı `SKUyanisKapiKurali.cikis(` dalıyla seçmiyor")
    else:
        c = "SKKabukKarti.yanitla("
        if tam.count(c) != dal.group(1).count(c) or dal.group(1).count(c) != 1:
            u8.append(f"`{c}` `.skTerminal` dalı dışında da (ya da hiç) çağrılıyor — kabuk seçimi ezilir")
        # Pil = varış: tek çağrı, yalnız `varis == .skFunTerminal` kapısının içinde.
        if tam.count("SKKabukDurumu.ortak.sec(") != 1 or not re.search(
                r"if varis == \.skFunTerminal \{ SKKabukDurumu\.ortak\.sec\(\.terminal, \"fun\"\) \}", tam):
            u8.append("`SKKabukDurumu.ortak.sec(.terminal, \"fun\")` tek yerde ve `varis == .skFunTerminal` "
                      "kapısıyla çağrılmıyor — varış Fun › Terminal değil")
        if "SKUyanisKapiKurali.varis(cikis:" not in tam:
            u8.append("`tamamla` varışı `SKUyanisKapiKurali.varis(cikis:` ile seçmiyor")
    bas = kapi_t[kapi_t.find("func basla()"):]
    bas = bas[:bas.find("\n    }\n")]
    if not re.search(r"if !yanitliydi[^{]*\{\s*SKKabukKarti\.yanitla\(\.sk\)", bas) \
            or bas.count("SKKabukKarti.yanitla(") != 1:
        u8.append("`basla()` cevapsız oyuncunun seçimini `!yanitliydi` koşulu altında yazmıyor")
    if not re.search(r"let (\w+) = SKUyanisKaydi\.basla\(\)", koord_t) \
            or "basladigindaYanitliydi: yanitliydi" not in koord_t:
        u8.append("coordinator `basla()` sonucunu akışa vermiyor")
    if u8:
        kirmizi.append("U8 SEÇİM EZİLİR (h.46a): " + " · ".join(u8))
    if soranlar != [str(KOORDINATOR.relative_to(KOK))]:
        kirmizi.append(f"U2 TEK SORU BOZUK: `SKUyanisKapisi.acik` soranlar {soranlar} "
                       "(beklenen yalnız AppCoordinator)")
    izinli = {str(KAPI.relative_to(KOK)), str(HESAP.relative_to(KOK))}
    fazla = sorted(set(anahtarlar) - izinli)
    if fazla or str(KAPI.relative_to(KOK)) not in anahtarlar:
        kirmizi.append(f"U3 TEK ANAHTAR BOZUK: `\"sk_uyanis\"` şurada: {sorted(set(anahtarlar))}")

    yayinda = re.search(r"static let yayinda\s*=\s*(true|false)\s*$", kapi_t, flags=re.M)
    if not yayinda:
        kirmizi.append("U6 YAYIN BELİRSİZ: `static let yayinda = true|false` düz literali yok "
                       "(hesaplanan değer nöbetten saklanır)")
    elif yayinda.group(1) == "true" and not terminal:
        kirmizi.append("U6 ÇIKIŞSIZ YAYIN: `yayinda = true` ama `terminaliAc()` hiçbir görünümden "
                       "çağrılmıyor — yeni oyuncu uyanışta hapis kalır")
    koord = yorumsuz(KOORDINATOR.read_text(encoding="utf-8"))
    govde = koord[koord.find("func startMainFlow()"):]
    kilit = re.search(r"if let \w+ = uyanisHost,[^\n]*\{\s*return\s*\}", govde)
    soru = govde.find("SKUyanisKapisi.acik")
    if "func startMainFlow()" not in koord or not kilit or soru < 0 or kilit.start() > soru:
        kirmizi.append("U6 YENİDEN-GİRİŞ KİLİDİ YOK: `startMainFlow` kapıyı sormadan önce "
                       "`uyanisHost` kilidini sınamıyor — uyanış sürerken `.signedIn` tekrarı onu baştan kurar")
    if ikinci_kapi:
        kirmizi.append(f"U5 İKİNCİ KAPI HESABI: kapının girdileri kapı dosyası dışında okunuyor: {ikinci_kapi}")
    if sizan:
        kirmizi.append(f"U7 PROBE DEBUG DIŞINDA: `-skBeat`/`-skTus`/`-skEsik*` `#if DEBUG` dalı dışında: {sizan}")
    ok, fikstur = fikstur_kos()
    if not ok:
        kirmizi.append(f"U4 KURAL TABLOSU: {fikstur}")
    print(f"ⓘ UYANIŞ KAPISI: sunucu köprüsü {len(yazanlar)}/3 ({', '.join(yazanlar) or '—'}) · "
          f"soran {len(soranlar)} · anahtar dosyası {len(set(anahtarlar))} · "
          f"yayinda={yayinda.group(1) if yayinda else '?'} · kural fikstürü {fikstur}")
    if kirmizi:
        print(f"🔴 UYANIŞ KAPISI: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ UYANIŞ KAPISI: {len(soranlar)} soru noktası · sunucu köprüsü 3/3 · "
          f"anahtar {len(set(anahtarlar))} dosyada · kural {fikstur} · h.46a seçim korunuyor · "
          f"kilit var · probe yalnız DEBUG")
    return 0


if __name__ == "__main__":
    sys.exit(main())
