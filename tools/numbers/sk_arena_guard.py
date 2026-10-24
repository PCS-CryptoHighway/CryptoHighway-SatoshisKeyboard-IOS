#!/usr/bin/env python3
"""
ARENA NÖBETİ — düello + royale (M4 · I5-d, 2026-10-01)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Arena gerçek oyuncular arasında gerçek para (1.000 $ bankrol, batarya gold'u)
oynatır. Beş şey sessizce bozulabilir ve ekran "çalışıyor" görünmeye devam
eder: sahte rakip/koltuk, kopuştan sonra donan maç, bitiş yarışında yutulan
hata, iptalde görünmeyen iade, saniyede onlarca okuma.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  A1 ODA ÇİFTİ — `SK/Arena` içinde `subscribeSkOda(` çağıran her dosya
     `unsubscribeSkOda(` da çağırır; iki ekran `onAppear { vm.ac() }` +
     `onDisappear { vm.kapat() }` taşır, `kapat()` `unsubscribeSk()` çağırır
     (görünürken abone, kaybolurken çık — M4 notu §4.3).
  A2 YENİDEN BAĞLANMA — `RealTimeService.subscribeDesired()` `sk` sayacı
     açıksa `sk` konusunu ve maç odalarını (`skRooms:`) yeniden gönderir.
  A3 BOT YOK — `SK/Arena` içinde rakip/koltuk üreten hiçbir şey yok:
     `royaleBots` · `duelOpponent` · `botPnlPct` · `leagueLadder` ·
     `.random(` · `randomElement` · `shuffled` (§9 D6).
  A4 İPTAL + İADE — royale ekranı `CANCELLED` dalında `arena.royale.refund`
     satırını yazar; EN ve TR tablosunda satır var.
  A5 409 SÖZLEŞMESİ — Server `sk-arena` + terminal maç köprüsünün fırlattığı
     her 409/402 kodu `SKArenaHatasi.sinifla` içinde adıyla eşlenir;
     `MATCH_OVER` ve `MATCH_BUSY` zorunlu, `MATCH_BUSY` "yeniden dene" der
     (`yenidenDenenir`).
  A6 TİK BİRLEŞİR — iki VM `tikOku()` içinde `okumaUcusta` + `bekleyenOkuma`
     taşır (tik başına en çok bir uçuş; ≤ 1 okuma/s, §6).
  A7 REMATCH SÖZLEŞMESİ (Blok 456 · I-4, K29-2) — Server `POST /duel/:id/rematch`
     biten düellonun piyasası + süresiyle kuyruğa sokar. Servis `rovans(` bu
     yola POST eder ve `SKArenaKuyrukDTO` döner; VM `rovans(` servisi çağırır;
     sonuç kartının REMATCH tuşu `vm.rovans(d.id)` çağırır, `rakipBul()`
     DEĞİL (o, hazırlıktaki seçili süreyle yeni kuyruktur), etiketi düellonun
     kendi `d.market` + `d.durationS`'ini yazar.
  A8 LEAGUE · AROUND YOU (Blok 456 · I-4) — Server `GET /league` (`rating.ts`
     `ligCevresi`): `LigSatiri` + `you` alanları DTO'da birebir; servis
     `lig(` bu yolu okur; VM `yenile()` okur; düello ekranı lig kartı yalnız
     sunucunun `rows`unu çizer, `rows` boşsa yalnız kendi satırın (`you`)
     kalır (M0 `IRON LEAGUE · AROUND YOU` · `YOU 1,200`). Anahtarlar EN + TR +
     `enYedek`te.
  A9 ONAYLI TR (onay 114, `DENETIM-TR-ONAY-114-IOS-456-ARENA-2026-10-24.md`) —
     Blok 456'nın TR baytları `tools/i18n/arena456_onayli.txt`te «onay 114 ·
     sha256[:12]» ile durur ve sha `ONAY114` çivisine eşittir; canlı bayt
     saparsa, satır onaylıdan düşerse ya da onaysız deftere (`arena456_onaysiz_tr.txt`)
     dönerse 🔴. D-1: `arena.league.around` TR = web onaylı ikiz «ÇEVRENDEKİLER».

VAKUM: dosya yoksa, sunucu bulunamazsa ya da sunucudan < 8 kod okunursa
YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_arena_mutasyon.py` (gölge kopyalarda).
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ARENA = KAYNAK / "SK/Arena"
SERVIS = KAYNAK / "Service/RealTime/RealTimeService.swift"
EN = KAYNAK / "Localization/en.lproj/SKArena.strings"
TR = KAYNAK / "Localization/tr.lproj/SKArena.strings"
METIN = KAYNAK / "SK/Bilesen/SKM4Metin.swift"
DEFTER = KOK / "tools/i18n/arena456_onaysiz_tr.txt"
ONAYLI = KOK / "tools/i18n/arena456_onayli.txt"
# Onay 114 (3 ONAY · 1 DÜZELT): TR sha256[:12] çivisi — defter ve canlı bayt buna eşit kalır.
ONAY114 = {"arena.league.around": "3158e6b2b95e", "arena.league.you": "6b009cc13d92"}
# Blok 456'nın yeni anahtarları (EN + TR + enYedek; TR baytı onaysız defterde).
YENI_456 = ["arena.league.around", "arena.league.you"]
YASAK_BOT = ["royaleBots", "duelOpponent", "botPnlPct", "leagueLadder", ".random(", "randomElement", "shuffled"]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


def sunucu_kok() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = r.stdout.strip()
    return Path(yol) if r.returncode == 0 and yol else None


def sunucu_kodlari(sunucu: Path) -> set[str]:
    kodlar: set[str] = set()
    dosyalar = list((sunucu / "src/features/sk-arena").glob("*.ts")) + [
        sunucu / "src/features/sk-arena/mac.baglam.ts",
        sunucu / "src/features/sk-terminal/terminal.service.ts",
    ]
    for p in dosyalar:
        if not p.is_file() or p.name.endswith(".rules.ts"):
            continue
        t = p.read_text(encoding="utf-8")
        # Blok 456: Server kodların çoğunu `istemciHatasi(409, …)` ile fırlatır; yalnız
        # `HttpError(` okumak A5'i 9 koda indiriyordu (ROYALE_FULL · NO_BATTERY görünmüyordu).
        for m in re.finditer(r"(?:HttpError|istemciHatasi)\(\s*(409|402)\b(.*?)\)\s*;?", t, flags=re.S):
            for k in re.findall(r"'([A-Z][A-Z_]{3,})'", m.group(2)):
                kodlar.add(k)
    return kodlar


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--arena", type=Path, default=ARENA, help="SK/Arena dizini (gölge olabilir)")
    ap.add_argument("--servis", type=Path, default=SERVIS)
    ap.add_argument("--en", type=Path, default=EN)
    ap.add_argument("--tr", type=Path, default=TR)
    ap.add_argument("--metin", type=Path, default=METIN)
    ap.add_argument("--defter", type=Path, default=DEFTER)
    ap.add_argument("--onayli", type=Path, default=ONAYLI)
    ap.add_argument("--sunucu", type=Path, default=None, help="Server kökü (gölge olabilir)")
    a = ap.parse_args()

    dosyalar = {p.name: p for p in sorted(a.arena.glob("*.swift"))}
    gerekli = ["SKArenaService.swift", "SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift",
               "SKArenaDuelEkrani.swift", "SKArenaRoyaleEkrani.swift"]
    for ad in gerekli:
        if ad not in dosyalar:
            print(f"🔴 VAKUM: {a.arena}/{ad} yok")
            return 2
    for p in (a.servis, a.en, a.tr, a.metin):
        if not p.is_file():
            print(f"🔴 VAKUM: {p} yok")
            return 2
    metin = {ad: yorumsuz(p.read_text(encoding="utf-8")) for ad, p in dosyalar.items()}
    kirmizi: list[str] = []
    olcum: list[str] = []

    # A1 — oda çifti + görünürlük
    cift = 0
    for ad, t in metin.items():
        if "subscribeSkOda(" in t:
            cift += 1
            if "unsubscribeSkOda(" not in t:
                kirmizi.append(f"A1 ODADAN ÇIKILMIYOR: {ad} `subscribeSkOda(` çağırıyor, `unsubscribeSkOda(` yok")
    if cift < 2:
        kirmizi.append(f"A1 VAKUM: maç odasına abone olan VM sayısı {cift} < 2 (düello + royale)")
    for ad in ("SKArenaDuelEkrani.swift", "SKArenaRoyaleEkrani.swift"):
        t = metin[ad]
        if not re.search(r"\.onAppear\s*\{[^}]*vm\.ac\(\)", t) or not re.search(r"\.onDisappear\s*\{\s*vm\.kapat\(\)", t):
            kirmizi.append(f"A1 GÖRÜNÜRLÜK: {ad} `onAppear {{ vm.ac() }}` + `onDisappear {{ vm.kapat() }}` taşımıyor")
    for ad in ("SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift"):
        g = govde(metin[ad], "func kapat()")
        if "unsubscribeSk()" not in g or "odadanCik()" not in g:
            kirmizi.append(f"A1 KAPANIŞ: {ad} `kapat()` odadan çıkıp `unsubscribeSk()` çağırmıyor")
    olcum.append(f"{cift} VM oda çifti")

    # A2 — yeniden bağlanma niyeti
    s = yorumsuz(a.servis.read_text(encoding="utf-8"))
    sd = govde(s, "private func subscribeDesired()")
    if not sd or "desiredSkSayaci > 0" not in sd or "skRooms:" not in sd:
        kirmizi.append("A2 KOPUŞTAN SONRA DONAR: `subscribeDesired()` `sk` konusunu ve maç odalarını yeniden göndermiyor")
    for imza in ("public func subscribeSkOda(", "public func unsubscribeSkOda("):
        if imza not in s:
            kirmizi.append(f"A2 ODA API'si yok: `{imza}`")

    # A3 — bot yok
    for ad, t in metin.items():
        for y in YASAK_BOT:
            if y in t:
                kirmizi.append(f"A3 SAHTE OYUNCU: {ad} `{y}` içeriyor — rakip/koltuk yalnız sunucunun satırı")

    # A4 — iptal + iade satırı
    re_ = metin["SKArenaRoyaleEkrani.swift"]
    if '"CANCELLED"' not in re_ or '"arena.royale.refund"' not in re_:
        kirmizi.append("A4 İADE GÖRÜNMÜYOR: royale ekranı `CANCELLED` dalında `arena.royale.refund` satırını yazmıyor")
    for p in (a.en, a.tr):
        if not re.search(r'^"arena\.royale\.refund" = "[^"]+";', p.read_text(encoding="utf-8"), flags=re.M):
            kirmizi.append(f"A4 İADE METNİ YOK: {p.parent.name}/{p.name}")

    # A5 — 409 sözleşmesi
    srv = a.sunucu or sunucu_kok()
    if srv is None:
        print("🔴 VAKUM: sunucu bulunamadı (tools/ortak/sunucu_koprusu.sh --yol)")
        return 2
    kodlar = sunucu_kodlari(srv)
    if len(kodlar) < 8:
        print(f"🔴 VAKUM: sunucudan yalnız {len(kodlar)} arena kodu okundu ({srv.name})")
        return 2
    sinifla = govde(metin["SKArenaService.swift"], "static func sinifla(")
    for k in sorted(kodlar | {"MATCH_OVER", "MATCH_BUSY"}):
        if f'"{k}"' not in sinifla:
            kirmizi.append(f"A5 KOD EŞLENMEMİŞ: sunucu `{k}` döner, `SKArenaHatasi.sinifla` adıyla eşlemiyor")
    yd = re.search(r"var yenidenDenenir: Bool \{([^}]*)\}", metin["SKArenaService.swift"])
    if not yd or ".macMesgul" not in yd.group(1):
        kirmizi.append("A5 MATCH_BUSY: `yenidenDenenir` `.macMesgul`u kapsamıyor — oyuncuya 'yeniden dene' denmez")
    olcum.append(f"{len(kodlar)} sunucu kodu ({srv.name})")

    # A6 — tik birleşir
    for ad in ("SKArenaViewModel.swift", "SKArenaRoyaleViewModel.swift"):
        g = govde(metin[ad], "private func tikOku()")
        ertele = re.search(r"if okumaUcusta \{\s*bekleyenOkuma = true\s*return\s*\}", g)
        bosalt = re.search(r"if bekleyenOkuma \{\s*bekleyenOkuma = false\s*tikOku\(\)", g)
        if not ertele or not bosalt or "okumaUcusta = true" not in g:
            kirmizi.append(f"A6 TİK BİRLEŞMİYOR: {ad} `tikOku()` tek uçuş + bekleyen okuma taşımıyor")

    # A7 — REMATCH sözleşmesi
    srv_route = srv / "src/features/sk-arena/arena.route.ts"
    srv_rating = srv / "src/features/sk-arena/rating.ts"
    for p in (srv_route, srv_rating):
        if not p.is_file():
            print(f"🔴 VAKUM: {p} yok")
            return 2
    route = srv_route.read_text(encoding="utf-8")
    if not re.search(r"router\.post\('/duel/:id/rematch'", route):
        print("🔴 VAKUM: Server `POST /duel/:id/rematch` rotası okunamadı")
        return 2
    sv = metin["SKArenaService.swift"]
    rv = govde(sv, "func rovans(")
    if not rv or '"/sk/arena/duel/\\(' not in rv or '/rematch"' not in rv or "SKM3Istemci.gonder(" not in rv \
            or "-> SKArenaKuyrukDTO" not in rv:
        kirmizi.append("A7 REMATCH UCU YOK: `SKArenaService.rovans(` `POST /sk/arena/duel/:id/rematch` → `SKArenaKuyrukDTO` değil")
    vrv = govde(metin["SKArenaViewModel.swift"], "func rovans(")
    if "servis.rovans(" not in vrv:
        kirmizi.append("A7 REMATCH VM: `SKArenaViewModel.rovans(` servisin rematch ucunu çağırmıyor")
    de = metin["SKArenaDuelEkrani.swift"]
    i = de.find("private struct SKArenaDuelloSonucKarti")
    j = de.find("private func baslik(", i)
    kart = de[i:j] if i >= 0 and j > i else ""
    if not kart:
        kirmizi.append("A7 VAKUM: `SKArenaDuelloSonucKarti` gövdesi bulunamadı")
    else:
        if "vm.rovans(d.id)" not in kart:
            kirmizi.append("A7 REMATCH KUYRUĞU: sonuç kartının REMATCH tuşu `vm.rovans(d.id)` çağırmıyor")
        if "vm.rakipBul()" in kart:
            kirmizi.append("A7 REMATCH = YENİ KUYRUK: sonuç kartı `rakipBul()` çağırıyor (sözleşme dışı; seçili süreyle başka maç)")
        rm = re.search(r'"arena\.rematch",([^\n]*)', kart)
        if not rm or "d.market" not in rm.group(1) or "d.durationS" not in rm.group(1):
            kirmizi.append("A7 REMATCH ETİKETİ: `arena.rematch` düellonun kendi `d.market` + `d.durationS`'ini yazmıyor")

    # A8 — LEAGUE · AROUND YOU
    if not re.search(r"router\.get\('/league'", route):
        print("🔴 VAKUM: Server `GET /league` rotası okunamadı")
        return 2
    rt = srv_rating.read_text(encoding="utf-8")

    def ust_anahtarlar(govde_: str) -> list[str]:
        g = govde_
        while True:
            g2 = re.sub(r"\{[^{}]*\}", "", g)
            if g2 == g:
                break
            g = g2
        return re.findall(r"(\w+)\s*:", g)

    ls = re.search(r"export type LigSatiri = \{(.*?)\};\n", rt, flags=re.S)
    yu = re.search(r"return \{ you: \{(.*?)\}, rows \};", rt, flags=re.S)
    if not ls or not yu:
        print("🔴 VAKUM: Server `rating.ts` `LigSatiri` / `ligCevresi` dönüşü okunamadı")
        return 2
    satir_alan = ust_anahtarlar(ls.group(1))
    sen_alan = ust_anahtarlar(yu.group(1))
    if len(satir_alan) < 5 or len(sen_alan) < 3:
        print(f"🔴 VAKUM: Server lig alanları eksik okundu ({satir_alan} · {sen_alan})")
        return 2
    dto = govde(sv, "struct SKArenaLigCevresiDTO")
    dto = sv[sv.find("struct SKArenaLigCevresiDTO"):] if "struct SKArenaLigCevresiDTO" in sv else ""
    dto = dto[:dto.find("\n}\n") + 3] if dto else ""
    ds = re.search(r"struct Satir\b[^{]*\{(.*?)\n    \}", dto, flags=re.S)
    dy = re.search(r"struct Sen\b[^{]*\{(.*?)\n    \}", dto, flags=re.S)
    if not dto or not ds or not dy:
        kirmizi.append("A8 LİG DTO YOK: `SKArenaLigCevresiDTO` (`Satir` + `Sen`) bulunamadı")
    else:
        for k in satir_alan:
            if not re.search(rf"\blet {k}\s*:", ds.group(1)):
                kirmizi.append(f"A8 LİG SATIRI: Server `LigSatiri.{k}` döner, `SKArenaLigCevresiDTO.Satir`ta yok")
        for k in sen_alan:
            if not re.search(rf"\blet {k}\s*:", dy.group(1)):
                kirmizi.append(f"A8 LİG SEN: Server `you.{k}` döner, `SKArenaLigCevresiDTO.Sen`de yok")
        for k in ("you", "rows"):
            if not re.search(rf"\n    let {k}\s*:", dto):
                kirmizi.append(f"A8 LİG GÖVDESİ: `SKArenaLigCevresiDTO.{k}` yok")
    lg = govde(sv, "func lig(")
    if '"/sk/arena/league"' not in lg or "-> SKArenaLigCevresiDTO" not in lg:
        kirmizi.append("A8 LİG UCU YOK: `SKArenaService.lig(` `GET /sk/arena/league` okumuyor")
    if "servis.lig()" not in govde(metin["SKArenaViewModel.swift"], "func yenile()"):
        kirmizi.append("A8 LİG OKUNMUYOR: `SKArenaViewModel.yenile()` `servis.lig()` çağırmıyor")
    i = de.find("private struct SKArenaLigKarti")
    lk = de[i:de.find("\n}\n", i)] if i >= 0 else ""
    if not lk:
        kirmizi.append("A8 LİG KARTI YOK: düello ekranında `SKArenaLigKarti` yok")
    else:
        if '"arena.league.around"' not in lk or ".rows" not in lk:
            kirmizi.append("A8 LİG KARTI: `arena.league.around` başlığı + sunucunun `rows`u çizilmiyor")
        if ".rows.isEmpty" not in lk or '"arena.league.you"' not in lk:
            kirmizi.append("A8 BOŞ LİG: komşu yokken (`rows.isEmpty`) kendi satırın (`arena.league.you`) kalmıyor")
    if "SKArenaLigKarti(" not in govde(de, "var body: some View"):
        kirmizi.append("A8 LİG KARTI ÇİZİLMİYOR: düello ekranı gövdesi `SKArenaLigKarti(` kurmuyor")
    mt = a.metin.read_text(encoding="utf-8")
    yedek = mt[mt.find("enum SKArenaMetin"):]
    yedek = yedek[:yedek.find("\n}\n")]
    en_t = a.en.read_text(encoding="utf-8")
    tr_t = a.tr.read_text(encoding="utf-8")
    for k in YENI_456:
        em = re.search(rf'^"{re.escape(k)}" = "((?:[^"\\]|\\.)*)";', en_t, flags=re.M)
        if not em:
            kirmizi.append(f"A8 EN YOK: en.lproj/SKArena.strings `{k}`")
        elif f'"{k}": "{em.group(1)}"' not in yedek:
            kirmizi.append(f"A8 ENYEDEK: `SKArenaMetin.enYedek` `{k}` EN tablosuyla birebir değil")
        if not re.search(rf'^"{re.escape(k)}" = "[^"]+";', tr_t, flags=re.M):
            kirmizi.append(f"A8 TR YOK: tr.lproj/SKArena.strings `{k}`")

    # A9 — onaylı TR defteri (onay 114); onaysız deftere dönüş 🔴
    import hashlib

    def defter_oku(p: Path) -> dict[str, list[str]]:
        d: dict[str, list[str]] = {}
        if p.is_file():
            for sat in p.read_text(encoding="utf-8").splitlines():
                if sat.strip() and not sat.startswith("#"):
                    s_ = sat.split("\t")
                    if len(s_) >= 4:
                        d[s_[1]] = s_[2:]
        return d

    if not a.onayli.is_file():
        kirmizi.append(f"A9 ONAYLI DEFTER YOK: {a.onayli.name}")
    onayli = defter_oku(a.onayli)
    onaysiz = defter_oku(a.defter)
    for k in YENI_456:
        tm = re.search(rf'^"{re.escape(k)}" = "((?:[^"\\]|\\.)*)";', tr_t, flags=re.M)
        if not tm:
            continue
        sha = hashlib.sha256(tm.group(1).encode("utf-8")).hexdigest()[:12]
        if sha != ONAY114[k]:
            kirmizi.append(f"A9 TR SAPTI: `{k}` canlı sha {sha} ≠ onay 114 {ONAY114[k]}")
        if k not in onayli:
            kirmizi.append(f"A9 ONAYLIDA YOK: `{k}` `{a.onayli.name}`te «onay 114 · sha» satırı yok")
        elif onayli[k] != ["onay 114", ONAY114[k]]:
            kirmizi.append(f"A9 ONAYLI SATIR BOZUK: `{k}` {onayli[k]} ≠ ['onay 114', '{ONAY114[k]}']")
        if k in onaysiz:
            kirmizi.append(f"A9 ONAYSIZA DÖNDÜ: `{k}` `{a.defter.name}`te — onaylı satır iki defterde olamaz")
    olcum.append(f"lig alanı {len(satir_alan)}+{len(sen_alan)}")

    if kirmizi:
        for k in kirmizi:
            print("🔴 " + k)
        return 1
    print(f"✅ ARENA: oda çifti · yeniden bağlanma · bot yok · iade satırı · 409 sözleşmesi · tik birleşir · rematch ucu · lig çevresi · onay 114 — {cift} VM oda çifti · {len(kodlar)} sunucu kodu ({srv.name}) · {len(dosyalar)} dosya")
    return 0


if __name__ == "__main__":
    sys.exit(main())
