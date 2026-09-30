#!/usr/bin/env python3
"""
SK ÇEKİRDEK NÖBETİ — Swift portu prototiple AYNI SAYIYI veriyor mu (M1-B1+)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
2.0'ın çekirdeği (klavye düzeni · ses sentezi · uyanış vuruşları · kural
vektörleri) prototipten Swift'e TAŞINIYOR. Taşıma sessizce bozulabilir: bir
`0.1`, bir yuvarlama yönü, bir satır sırası. "Baktım, aynı görünüyor" bir
ölçü değildir.

Bu nöbet iki tarafı da KOŞTURUR ve sayıları karşılaştırır:

    prototip (node, kendi .ts kaynağı)  →  referans JSON
    Swift çekirdek (swiftc + harness)   →  ölçüm JSON
                      ⇅ alan alan karşılaştırma

═══ ÜÇ YASA ══════════════════════════════════════════════════════════════════
  Y1 TAZELİK — Depodaki `tools/sk-cekirdek/referans.json` prototipin BUGÜNKÜ
     çıktısıyla aynı olmalı. Prototip değişip referans eskirse kırmızı. (Ve
     referans elle düzeltilmez: `--referansi-tazele` ile prototipten yeniden
     üretilir.)
  Y2 EŞLİK — Swift'in bastığı her alan referanstakiyle aynı olmalı. Sayılar
     için tolerans 1e-9 mutlak / 1e-9 bağıl; tam sayılar ve diziler birebir.
  Y3 VAKUM — Karşılaştırılan alan sayısı bir TABANIN altına düşemez. Boş bir
     karşılaştırma "fark yok" der ve hiçbir şey ölçmez; bu deponun kayıtlı
     kusur biçimi tam olarak budur ([[feedback_vakum_basari]]).

═══ M4 · I5-0 (2026-09-29): KURAL VEKTÖRLERİ + SUNUCU KAYNAĞI ═════════════
  · `lfa` bölümü prototipin `sim/lfa.ts`inden; `btcfall` bölümü SUNUCUNUN
    `src/features/sk-arena/btc-fall.rules.ts`inden (prototipte BTC Fall yok,
    kaynak Unity → S5-0). `vektorler` bölümü `Server/tests/sk/vektorler/*.json`
    (52 vektör, tek kaynak üç tüketici): referans = sunucunun yorumlayıcısı
    prototipin koduna karşı; ölçüm = `tools/sk-cekirdek/Vektor.swift` Swift
    çekirdeklerine karşı. Sunucu kökü `sunucu_koprusu.sh --yol` ile çözülür
    (`SK_SUNUCU_WORKTREE` = KARDEŞ klasör adı); çözülemezse ÖLÇÜLEMEDİ.
  · Y4 VEKTÖR EŞLİĞİ — her vektörde Swift sonucu (durum + iddia sayısı)
    prototipinkiyle birebir; tek istisna `SWIFT_FARKLARI` (sahte oyuncu /
    prototip deposu — Swift'e bilerek taşınmadı): o vektörde Swift `fark`
    der ve eksik ad kümesi tablodakiyle BİREBİR olmalı. Fark kapanırsa
    (biri o adı Swift kaydına eklerse) nöbet KIRMIZI: tablo satırı silinir,
    vektör gerçekten koşar. Vektör sayısı 52'nin altına inemez.

═══ NE ÖLÇMEZ ════════════════════════════════════════════════════════════════
Görünümü. Bu dosyaların hiçbirinde arayüz yok; nöbet de arayüz denetlemez.
Bir tuşun EKRANDA nerede durduğu M1-C'nin karnesidir.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: node yoksa, swiftc yoksa ya da prototip kaynağı
  bulunamazsa nöbet **2** döner ve "ölçülemedi" der — yeşil saymaz.
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CEKIRDEK = KOK / "CryptoHighway/SK/Cekirdek"
# Kanonik kısaltma geçidi (SAYI POLİTİKASI §7b.5, floor): `SKSanalDolar.kisa`
# onu çağırır (2026-09-29, half-up yasağı). Yalnız Foundation; çekirdekle
# birlikte derlenir ve önbellek anahtarına girer.
KANONIK = [KOK / "CryptoHighway/Extensions&Enums/SymbolFormatting.swift"]
ARAC = KOK / "tools/sk-cekirdek"
URETICI = ARAC / "referans-uret.mjs"
REFERANS = ARAC / "referans.json"
HARNESS = ARAC / "main.swift"

# Y3 — karşılaştırılan yaprak alan sayısının tabanı. Yalnız YUKARI çekilir
# (her yeni bölüm taşındığında, ölçülen sayıyla); düşerse kapsam daralmış
# demektir. Ölçüm tarihçesi: 810 (düzen) → 2897 (+ses) → 2945 (+vuruşlar) → 3336 (+kurallar) → 4224 (+kalan çekirdekler), 2026-09-21 → 4320 (+malzeme, M1-C3), 2026-09-24 → 4336 (+besleme tazeliği, denetim D), 2026-09-25 → 4358 (+parçacık boyası, M1-C4), 2026-09-25 → 4359 (+TRANSFORM_MS, M1-C4d), 2026-09-25 → 4365 (+IDENTITY_MS + klavye ısısı, M1-C5b), 2026-09-26 → 4595 (+SK·AI kapsam tablosu + 73 komut vektörünün eylemi, M1-D I-d), 2026-09-27 → 4413 (+doku, M2 I3-i; 4365 tabanından), 2026-09-28 → 4733 (M2 iOS entegrasyonu: sk 4595 + doku + ors çekirdeği, birleşimde ölçüldü), 2026-09-29 → 6272 (+lfa 1019 · btcfall 360 · 57 kural vektörü, M4 I5-0; sk 4733 üstüne, Server-m4-birlesim c02ecd09), 2026-09-29.
VAKUM_TABANI = 6272

KOPRU = KOK / "tools/ortak/sunucu_koprusu.sh"

# Y4 — Swift'te BİLEREK karşılığı olmayan vektörler (M4 · I5-0, 2026-09-29
# ölçümü: 12). Sunucu tüketicisinin `KURAL_FARKLARI`ndan tek farkı: Swift
# `fmtOrdinal`i taşır (`SKLig.siraAdi`) → arena.m9.10 Swift'te KOŞAR.
SWIFT_FARKLARI: dict[str, list[str]] = {
    "lfk.m7.12": ["buildCutoffRecord", "lfaBoard"],
    "merge-fall.m8.09": ["buildCutoffRecord", "mergeFallBoard"],
    "arena.m9.03": ["leagueLadder"],
    "arena.m9.04": ["duelOpponent"],
    "arena.m9.05": ["botPnlPct", "duelOpponent"],
    "arena.m9.07": ["royaleBots"],
    "arena.m9.11": ["arenaBoard", "buildCutoffRecord"],
    "arena.m9-store.01": ["store.connectWallet", "store.getState", "store.joinRoyale", "store.markStreak",
                          "store.reset", "store.royaleTick", "store.setState"],
    "arena.m9-store.02": ["store.connectWallet", "store.getState", "store.joinRoyale", "store.leaveRoyale",
                          "store.markStreak", "store.reset", "store.setState"],
    "arena.m9-store.03": ["store.connectWallet", "store.getState", "store.joinRoyale", "store.markStreak",
                          "store.reset", "store.royaleTick", "store.royaleTrade", "store.setRoyaleFast",
                          "store.setState", "store.startRoyaleNow"],
    "arena.m9-store.04": ["store.connectWallet", "store.getState", "store.joinRoyale", "store.markStreak",
                          "store.reset", "store.setState"],
    "arena.m9-store.05": ["store.connectWallet", "store.duelTrade", "store.finishDuel", "store.getState",
                          "store.markStreak", "store.reset", "store.setState", "store.startDuel"],
}
ASGARI_VEKTOR = 52

DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def olculemedi(mesaj: str) -> int:
    print(f"🔴 ÖLÇÜLEMEDİ: {mesaj}")
    return 2


def node_var() -> str | None:
    return shutil.which("node")


def sunucu_koku() -> tuple[str | None, str]:
    """Vektörlerin ve BTC Fall kuralının sunucu kökü (`sunucu_koprusu.sh --yol`)."""
    p = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True, cwd=KOK,
                       stdin=subprocess.DEVNULL)
    if p.returncode != 0 or not p.stdout.strip():
        return None, "sunucu kökü çözülemedi: " + (p.stderr.strip().splitlines() or ["?"])[-1]
    return p.stdout.strip(), ""


SUNUCU_ORTAMI: dict[str, str] = {}


def prototip_referansi() -> tuple[dict | None, str]:
    """Prototipi KOŞTURUP taze referansı alır."""
    nd = node_var()
    if not nd:
        return None, "node bulunamadı (prototip kaynağı koşturulamaz)"
    if not URETICI.is_file():
        return None, f"üretici yok: {URETICI}"
    p = subprocess.run([nd, str(URETICI)], capture_output=True, text=True, cwd=KOK,
                       env={**os.environ, **SUNUCU_ORTAMI})
    if p.returncode != 0:
        return None, (p.stderr.strip().splitlines() or ["üretici 0 dışı döndü"])[0]
    try:
        return json.loads(p.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"üreticinin çıktısı JSON değil: {e}"


def swift_olcumu() -> tuple[dict | None, str]:
    """Çekirdek + harness'i derleyip çalıştırır."""
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    if not HARNESS.is_file():
        return None, f"harness yok: {HARNESS}"
    kaynaklar = sorted(CEKIRDEK.glob("*.swift"))
    if not kaynaklar:
        return None, f"çekirdek dosyası yok: {CEKIRDEK}"
    # Harness yardımcıları (M4 · I5-0: vektör yorumlayıcısı + kayıt) — `main.swift` dışındakiler.
    kaynaklar += sorted(k for k in ARAC.glob("*.swift") if k != HARNESS)
    eksik = [str(k) for k in KANONIK if not k.is_file()]
    if eksik:
        return None, f"kanonik geçit yok: {eksik}"
    kaynaklar += KANONIK
    # Büyük harf yardımcısı (sk-dil-tarama): çekirdek `buyukHarf(.kod)` çağırır; tek başına derlemede yanına alınır.
    kaynaklar.append(KOK / "CryptoHighway/Utils/BuyukHarf.swift")

    # ── DERLEME ÖNBELLEĞİ ────────────────────────────────────────────────
    # Ölçüldü (2026-09-21): `swiftc` bu ağaçta 22-25 sn sürüyor ve nöbetin
    # SÜRESİNİN TAMAMI o. Filonun bütçesi 30 sn; tek başına bu nöbet onu
    # yiyordu. Önbellek DERLEMEYİ atlar, DENETİMİ atlamaz: ikili her koşuda
    # ÇALIŞTIRILIR, prototip her koşuda KOŞTURULUR, karşılaştırma her koşuda
    # yapılır. Anahtar bütün girdilerin özetidir (çekirdek dosyaları +
    # harness + swiftc sürümü); biri kıpırdarsa yeniden derlenir.
    # ⚠ "Atlamadım" bir iddia değil: anahtar değişmediyse ikili de aynıdır.
    ozet = hashlib.sha256()
    for k in kaynaklar + [HARNESS]:
        ozet.update(k.read_bytes())
    surum = subprocess.run([swiftc, "--version"], capture_output=True, text=True)
    ozet.update(surum.stdout.encode())
    anahtar = ozet.hexdigest()[:16]

    onbellek = Path(tempfile.gettempdir()) / f"sk-sinav-{anahtar}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "sk-sinav"
            d = subprocess.run([swiftc, *map(str, kaynaklar), str(HARNESS), "-o", str(gecici)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return None, "swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]
            # Eski önbellekleri temizle: /tmp şişmesin.
            for eski in Path(tempfile.gettempdir()).glob("sk-sinav-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)

    r = subprocess.run([str(onbellek)], capture_output=True, text=True,
                       env={**os.environ, **SUNUCU_ORTAMI})
    if r.returncode != 0:
        return None, "harness çalışmadı: " + (r.stderr.strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"harness çıktısı JSON değil: {e}"


def karsilastir(beklenen, olculen, yol: str, farklar: list[str], sayac: list[int],
                mutlak: float = 1e-9, bagil: float = 1e-9) -> None:
    """Yaprak alan sayısını sayar, farkları biriktirir."""
    if isinstance(beklenen, dict):
        if not isinstance(olculen, dict):
            farklar.append(f"{yol}: sözlük beklenirken {type(olculen).__name__}")
            return
        for k in beklenen:
            if k not in olculen:
                farklar.append(f"{yol}.{k}: Swift tarafında YOK")
                continue
            karsilastir(beklenen[k], olculen[k], f"{yol}.{k}", farklar, sayac, mutlak, bagil)
        for k in olculen:
            if k not in beklenen:
                farklar.append(f"{yol}.{k}: referansta YOK (Swift fazladan basıyor)")
        return
    if isinstance(beklenen, list):
        if not isinstance(olculen, list):
            farklar.append(f"{yol}: dizi beklenirken {type(olculen).__name__}")
            return
        if len(beklenen) != len(olculen):
            farklar.append(f"{yol}: uzunluk {len(olculen)} ≠ {len(beklenen)}")
            return
        for i, (b, o) in enumerate(zip(beklenen, olculen)):
            karsilastir(b, o, f"{yol}[{i}]", farklar, sayac, mutlak, bagil)
        return

    sayac[0] += 1
    if isinstance(beklenen, bool) or beklenen is None:
        if beklenen != olculen:
            farklar.append(f"{yol}: {olculen!r} ≠ {beklenen!r}")
        return
    if isinstance(beklenen, (int, float)):
        if not isinstance(olculen, (int, float)) or isinstance(olculen, bool):
            farklar.append(f"{yol}: sayı beklenirken {olculen!r}")
            return
        fark = abs(float(beklenen) - float(olculen))
        esik = max(mutlak, abs(float(beklenen)) * bagil)
        if fark > esik:
            farklar.append(f"{yol}: {olculen!r} ≠ {beklenen!r} (fark {fark:.3g} > {esik:.3g})")
        return
    if beklenen != olculen:
        farklar.append(f"{yol}: {olculen!r} ≠ {beklenen!r}")


def main() -> int:
    tazele = "--referansi-tazele" in sys.argv

    kok, hata = sunucu_koku()
    if kok is None:
        return olculemedi(hata)
    SUNUCU_ORTAMI["SK_SUNUCU_KOKU"] = kok

    taze, hata = prototip_referansi()
    if taze is None:
        return olculemedi(hata)

    # ── Y1 TAZELİK ────────────────────────────────────────────────────────
    if tazele:
        REFERANS.write_text(json.dumps(taze, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"✅ referans tazelendi: {REFERANS.relative_to(KOK)}")
    if not REFERANS.is_file():
        return olculemedi(f"referans yok: {REFERANS} (üret: --referansi-tazele)")
    kayitli = json.loads(REFERANS.read_text(encoding="utf-8"))

    tf: list[str] = []
    ts = [0]
    # `kaynak` alanı makineye göre değişir (klon ya da kilitli klasör) —
    # karşılaştırmadan çıkarılır, yoksa nöbet makineyi ölçerdi.
    karsilastir({k: v for k, v in kayitli.items() if k != "kaynak"},
                {k: v for k, v in taze.items() if k != "kaynak"},
                "referans", tf, ts)
    if tf:
        print(f"🔴 Y1 TAZELİK: depodaki referans prototiple AYNI DEĞİL ({len(tf)} fark)")
        for f in tf[:8]:
            print(f"   ✕ {f}")
        print("   ⇒ prototip değiştiyse: python3 tools/numbers/sk_cekirdek_guard.py --referansi-tazele")
        return 1

    # ── Y2 EŞLİK ──────────────────────────────────────────────────────────
    swift, hata = swift_olcumu()
    if swift is None:
        return olculemedi(hata)

    farklar: list[str] = []
    sayac = [0]
    vek_s = swift.get("vektorler", {})
    if "olculemedi" in vek_s:
        return olculemedi("harness vektörleri okuyamadı: " + str(vek_s["olculemedi"]))
    for bolum in sorted(swift.keys()):
        if bolum == "vektorler":
            continue
        if bolum not in kayitli:
            farklar.append(f"{bolum}: referansta böyle bir bölüm YOK")
            continue
        # ⚠ SES BÖLÜMÜ İÇİN TOLERANS AYRI (1e-6, mutlak).
        #   Örnekler iki tarafta da `float32`e yuvarlanıyor. Alttaki
        #   `double` hesap son basamakta ayrışırsa (V8'in ve libm'in `sin`i
        #   aynı ULP'yi vermek zorunda değil) float32 yuvarlaması bir ULP
        #   kayabilir: 0,9 civarında ≈6e-8. 1e-9 istemek, ölçüyü matematiğe
        #   değil kütüphane sürümüne bağlardı. 1e-6 hâlâ yedi anlamlı
        #   basamak eşlik demektir; bir port hatası oraya sığmaz.
        mutlak = 1e-6 if bolum == "ses" else 1e-9
        bagil = 1e-6 if bolum == "ses" else 1e-9
        karsilastir(kayitli[bolum], swift[bolum], bolum, farklar, sayac, mutlak, bagil)

    # ── Y4 VEKTÖR EŞLİĞİ ─────────────────────────────────────────────────
    vek_r = kayitli.get("vektorler", {})
    if len(vek_r) < ASGARI_VEKTOR:
        farklar.append(f"vektorler: referansta {len(vek_r)} vektör (≥ {ASGARI_VEKTOR} beklenir)")
    durumlar: dict[str, int] = {}
    for vid in sorted(vek_r):
        r, o = vek_r[vid], vek_s.get(vid)
        if o is None:
            farklar.append(f"vektorler.{vid}: Swift sonucu YOK")
            continue
        durumlar[o.get("durum", "?")] = durumlar.get(o.get("durum", "?"), 0) + 1
        if vid in SWIFT_FARKLARI:
            beklenen = {"durum": "fark", "eksik": sorted(SWIFT_FARKLARI[vid])}
            karsilastir(beklenen, o, f"vektorler.{vid}", farklar, sayac)
            if r.get("durum") != "gecti":
                farklar.append(f"vektorler.{vid}: SWIFT_FARKLARI'nda ama prototipte de koşmuyor ({r})")
        else:
            karsilastir(r, o, f"vektorler.{vid}", farklar, sayac)
    for vid in sorted(set(vek_s) - set(vek_r)):
        farklar.append(f"vektorler.{vid}: referansta YOK (Swift fazladan basıyor)")
    for vid in sorted(set(SWIFT_FARKLARI) - set(vek_r)):
        farklar.append(f"SWIFT_FARKLARI.{vid}: böyle bir vektör yok (bayat satır)")
    print(f"ⓘ VEKTÖRLER: {len(vek_r)} · " + " · ".join(f"{k} {v}" for k, v in sorted(durumlar.items()))
          + f" (Swift farkı tablosu {len(SWIFT_FARKLARI)})")

    eksik = [b for b in ("duzen", "vuruslar", "kurallar") if b in kayitli and b not in swift]

    print(f"ⓘ SK ÇEKİRDEK: {len(swift)} bölüm · {sayac[0]} alan karşılaştırıldı "
          f"(taban {VAKUM_TABANI})")
    if eksik:
        print(f"   ⓘ Swift'te henüz taşınmamış bölüm: {', '.join(eksik)}")

    if farklar:
        print(f"🔴 Y2 EŞLİK BOZUK: {len(farklar)} fark")
        for f in farklar[:20]:
            print(f"   ✕ {f}")
        if len(farklar) > 20:
            print(f"   … {len(farklar) - 20} fark daha")
        return 1

    # ── Y3 VAKUM ──────────────────────────────────────────────────────────
    if sayac[0] < VAKUM_TABANI:
        print(f"🔴 Y3 VAKUM: yalnız {sayac[0]} alan karşılaştırıldı, taban {VAKUM_TABANI}. "
              "Kapsam daraldıysa 'fark yok' bir şey söylemez.")
        return 1

    print(f"✅ SK ÇEKİRDEK EŞLİK: {sayac[0]} alan · prototip ≡ Swift")
    return 0


if __name__ == "__main__":
    sys.exit(main())
