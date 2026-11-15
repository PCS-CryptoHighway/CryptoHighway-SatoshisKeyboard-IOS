#!/usr/bin/env python3
"""İPTAL OFFLINE DEĞİLDİR NÖBETİ — modül sınıflayıcıları (Blok 571 · X133 deseni, 566 kökü, 2026-11-13)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 SwiftUI `.task` / `.task(id:)` görevi (görünüm kapanınca, kimlik değişince) ya da saklı bir yoklama görevi
 (`kuyrukIsi?.cancel()`) iptal edilince uçuştaki istek AĞA ÇIKMADAN biter. Combine `values` akışı iptalde DEĞERSİZ
 biter; her `ilkDeger` kopyası bunu `URLError(.cannotParseResponse)` (-1017) yapıyordu, modül `sinifla`sı da
 `.server` olmayan her hatayı `.ulasilamadi`/`.offline` sayıyordu: oyuncu ağ varken OFFLINE gördü (566 P18 izi).
 Train ve kök 566 + X133 ile onarıldı; bu nöbet Train/kök DIŞINDAKİ modüllerin görev döngüsü yollarını çiviler.
 Düğmeden açılan serbest `Task {}` görünüm ömrüne bağlı değildir, iptal edilmez: o yollar bilerek dokunulmadı
 (tablo: DURUM «571»).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 KAYNAK — `CryptoHighway/SK/**` içindeki HER `func ilkDeger<P: Publisher>` gövdesinde `try Task.checkCancellation()`
     `throw URLError(.cannotParseResponse)`dan ÖNCE durur (iptal -1017 değil, iptal olarak yükselir). Sayı ≥ ASGARI_KOPYA.
  K2 ÇAĞIRAN — ROSTER'daki her görev döngüsü yolunda, durum yazan ilk satırın (çapa) hemen üstündeki 4 kod satırından
     birinde — çapayla AYNI blokta (son `catch`/`}` sonrası) — `Task.isCancelled` + `return` vardır (iptalde hâle ve son cevaba dokunulmaz). Gerekenlerde (`onceki` geri
     yazımı: Paket · Caravan) kapı `.yukleniyor`da kalmaz.
  K3 ARENA — kuyruk yoklaması sıradan düşünce (`kuyruguBirak` döngünün KENDİ görevini iptal eder) tam okuma aynı görevde
     koşmaz: `Task { await self.yenile() }`; `kuyruguOku` gövdesinde çıplak `await yenile()` yok.
  D1 DAVRANIŞ — K1'deki her `ilkDeger` kopyası kaynaktan kesilir, probe ile swiftc'de derlenir ve koşar: iptal edilen
     görev → `CancellationError` (URLError DEĞİL) · iptalsiz boş akış → yine -1017 (davranış değişmedi) · değer → değer.
  V1 VAKUM — dosya/çapa/derleyici yoksa kırmızı (ölçülemedi ≠ yeşil).

═══ NASIL YANILIR ═════════════════════════════════════════════════════════
 · K2 KAPALI listedir: yeni bir `.task` yükleyicisi doğarsa bu nöbet onu bilmez (roster dışı). Sayı bir TABANDIR.
 · Çapa metindir; çapa taşınırsa V1 kırmızısı (sessiz yeşil değil).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
SK = KOK / "CryptoHighway" / "SK"
PROBE = BURASI / "sk_iptal_571_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
ASGARI_KOPYA = 14
ASGARI_IDDIA = 40
YASALAR = ("K1", "K2", "K3", "D1", "V1")
ISARET = re.compile(r"(if|guard)\s+!?Task\.isCancelled")

# (dosya, işlev imzası, çapa = iptal korumasından SONRA gelen ilk durum yazımı, ek koşul)
ROSTER: list[tuple[str, str, str, str | None]] = [
    ("Arena/SKArenaViewModel.swift", "func yenile() async", "let h = SKArenaHatasi.sinifla(error)", None),
    ("Arena/SKArenaViewModel.swift", "private func kuyruguOku() async", "uyari = SKArenaHatasi.sinifla(error)", None),
    ("Arena/SKArenaViewModel.swift", "private func duelloyuOku(", "uyari = SKArenaHatasi.sinifla(error)", None),
    ("Arena/SKArenaRoyaleViewModel.swift", "private func durumuOku() async", "let h = SKArenaHatasi.sinifla(error)", None),
    ("Lfk/SKLfkViewModel.swift", "func defteriOku(", "forgeDefterHatasi[id] = SKLfkHatasi.sinifla(error)", None),
    ("Lsa/SKLsaViewModel.swift", "private func sonucuOku(", "uyari = SKLsaHatasi.sinifla(error)", None),
    ("Ors/SKOrsServisi.swift", "func yukle() async", "durum = SKOrsDurumu.sinifla(error)", None),
    ("Terminal/SKTerminalServisi.swift", "func yenile() async", "acik = false\n            neden = SKTerminalHatasi.sinifla(error)", None),
    ("Terminal/SKTerminalServisi.swift", "func hataGoster(_ e: Error, panel: Panel)", "let h = SKTerminalHatasi.sinifla(e)", None),
    ("Terminal/SKEmirPaneli.swift", "private func kotasyonIste() async", "durum.kotasyonDustu()\n                durum.hataGoster(error, kaynak: .kotasyon)", None),
    ("Terminal/SKFiyatGrafigi.swift", "private func yukle() async -> IstekGeriCekilme.Sonuc", "if yukluSembol != sembol { yuklenenMumlar = [] }", None),
    ("Train/SKTrainGrafigi.swift", "private func yukle() async -> IstekGeriCekilme.Sonuc", "if yukluAnahtar != anahtar { mumlar = [] }", None),
    ("Ekranlar/Launch/SKTokenLaunchEkrani.swift", "func yukle() async", "durum = SKPiyasaDurumu.hatadan(error)", None),
    ("Ekranlar/Manipulation/SKManipulationEkrani.swift", "func yukle() async", "let pz = (try? await SKPiyasaServisi.ortak.pozisyonlar())", None),  # X162b: sıralı okuma (`let pz` → `sira.yazar`)
    ("Ekranlar/Manipulation/SKManipulationEkrani.swift", "func yukle() async", "durum = SKPiyasaDurumu.hatadan(error)", None),
    ("Ekranlar/Manipulation/SKManipulationEkrani.swift", "private func boardOku() async", "board = nil", None),
    ("Paket/SKPaketServisi.swift", "func yukle() async", "durum = .kapali(SKPaketHatasi.sinifla(error))", "durum = onceki"),
    ("Coin/SKCoinServisi.swift", "func tarihceyiTazele() async", "let h = SKKasaHatasi.sinifla(error)", None),
    ("Coin/SKCoinServisi.swift", "func eldeleriTazele() async", "eldeler = yeni", None),
    ("Coin/SKCoinServisi.swift", "func defterleriTazele() async", "defterler = yeni", None),
    ("Servis/SKIlerlemeServisi.swift", "func yenile() async", "seri = sYeni", None),
    ("Ekranlar/SKCaravanOfficial.swift", "func yukle() async", "            durum = .cevrimdisi\n", "durum = onceki"),
    ("Uyanis/SKUyanisAkisi.swift", "private func strikeKos(", "strikeNotu = SKStrikeHatasi.sinifla(error)", None),
]
ASGARI_ROSTER = 23


def kok() -> Path:
    o = os.environ.get("SK_TRAIN_KOK")
    return Path(o) / "CryptoHighway" / "SK" if o else SK


def govde(kod: str, imza: str) -> str | None:
    """İmzadan başlayan işlevin süslü parantez dengeli gövdesi (dizgi içi parantez SK kodunda bu işlevlerde yok)."""
    if kod.count(imza) != 1:
        return None
    i = kod.index(imza)
    j = kod.index("{", i)
    derinlik = 0
    for k in range(j, len(kod)):
        if kod[k] == "{":
            derinlik += 1
        elif kod[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i:k + 1]
    return None


def kod_satirlari(s: str) -> list[str]:
    return [x for x in s.splitlines() if x.strip() and not x.strip().startswith("//")]


def k2(yasa: dict[str, list[str]], sk: Path) -> int:
    if len(ROSTER) < ASGARI_ROSTER:
        yasa["V1"].append(f"roster {len(ROSTER)} < {ASGARI_ROSTER} (vakum)")
    n = 0
    for dosya, imza, capa, ek in ROSTER:
        p = sk / dosya
        if not p.is_file():
            yasa["V1"].append(f"{dosya} yok")
            continue
        g = govde(p.read_text(encoding="utf-8"), imza)
        if g is None:
            yasa["V1"].append(f"{dosya} › `{imza}` bulunamadı ya da tekil değil")
            continue
        if g.count(capa) != 1:
            yasa["V1"].append(f"{dosya} › `{imza}` çapa {g.count(capa)} kez (1 olmalı): {capa.strip()[:60]}")
            continue
        ust = kod_satirlari(g[:g.index(capa)])[-4:]
        # Koruma çapayla AYNI blokta olmalı: son `catch` / blok kapanışından sonrası (başarı yolundaki eski kontrol sayılmaz).
        for k in range(len(ust) - 1, -1, -1):
            if re.search(r"\bcatch\b|^\s*\}", ust[k]):
                ust = ust[k + 1:]
                break
        koruma = [x for x in ust if ISARET.search(x) and "return" in x]
        if not koruma:
            yasa["K2"].append(f"{dosya} › `{imza}`: «{capa.strip().splitlines()[0][:60]}» iptal korumasız (iptal OFFLINE/silme yazar)")
            continue
        if ek and not any(ek in x for x in koruma):
            yasa["K2"].append(f"{dosya} › `{imza}`: iptalde `{ek}` yok (kapı `.yukleniyor`da kalır, dönüşte yükleme kapanır)")
            continue
        n += 1
    return n


def k3(yasa: dict[str, list[str]], sk: Path) -> None:
    p = sk / "Arena/SKArenaViewModel.swift"
    g = govde(p.read_text(encoding="utf-8"), "private func kuyruguOku() async") if p.is_file() else None
    if g is None:
        yasa["V1"].append("Arena `kuyruguOku` okunamadı")
        return
    kod = "\n".join(kod_satirlari(g))
    if "Task { await self.yenile() }" not in kod:
        yasa["K3"].append("Arena `kuyruguOku`: sıradan düşünce tam okuma kendi görevinde koşmuyor (eşleşen oyuncu OFFLINE görür)")
    if re.search(r"(?<!Task \{ )await (self\.)?yenile\(\)", kod):
        yasa["K3"].append("Arena `kuyruguOku`: iptal edilmiş döngü görevinde çıplak `await yenile()`")


def ilkdegerler(yasa: dict[str, list[str]], sk: Path) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    for p in sorted(sk.rglob("*.swift")):
        kod = p.read_text(encoding="utf-8")
        for m in re.finditer(r"func ilkDeger<P: Publisher>\(_ p: P\) async throws -> P\.Output", kod):
            g = govde(kod[m.start():], m.group(0))
            if g is None:
                yasa["V1"].append(f"{p.name}: ilkDeger gövdesi kesilemedi (dosyada birden çok kopya?)")
                continue
            ad = str(p.relative_to(sk))
            satirlar = kod_satirlari(g)
            iptal = [i for i, x in enumerate(satirlar) if "try Task.checkCancellation()" in x]
            atis = [i for i, x in enumerate(satirlar) if "throw URLError(.cannotParseResponse)" in x]
            if not atis:
                yasa["V1"].append(f"{ad}: ilkDeger -1017 atışı yok (biçim değişti, ölçülemedi)")
            elif not iptal or iptal[0] > atis[0]:
                yasa["K1"].append(f"{ad}: ilkDeger iptali -1017'ye çeviriyor (`try Task.checkCancellation()` atıştan önce yok)")
            out.append((ad, g))
    if len(out) < ASGARI_KOPYA:
        yasa["V1"].append(f"ilkDeger kopyası {len(out)} < {ASGARI_KOPYA} (vakum)")
    return out


def d1(yasa: dict[str, list[str]], kopyalar: list[tuple[str, str]]) -> int:
    if not PROBE.is_file():
        yasa["V1"].append("probe dosyası yok")
        return 0
    islevler, tablo = [], []
    for i, (ad, g) in enumerate(kopyalar):
        islevler.append(g.replace("func ilkDeger<P: Publisher>", f"func ilkDeger_{i}<P: Publisher>", 1))
        tablo.append(f'    ("{ad}", {{ try await ilkDeger_{i}($0) }}),')
    kaynak = PROBE.read_text(encoding="utf-8").replace(
        "// KOPYALAR", "\n".join(islevler)).replace("// TABLO", "\n".join(tablo))
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory() as d:
        kes, cikti = Path(d) / "probe.swift", Path(d) / "probe"
        kes.write_text(kaynak, encoding="utf-8")
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
        except Exception as e:  # noqa: BLE001
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if derle.returncode != 0:
            h = [x for x in derle.stderr.splitlines() if "error" in x] or [derle.stderr]
            yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
            return 0
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
    hukum = re.search(r"HUKUM iddia=(\d+) kirmizi=(\d+)", kos.stdout)
    if not hukum:
        yasa["D1"].append(f"probe hüküm satırı yok (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
        return 0
    for x in kos.stdout.splitlines():
        if x.startswith("D1 "):
            yasa["D1"].append(x[3:])
    n = int(hukum.group(1))
    if n < ASGARI_IDDIA:
        yasa["V1"].append(f"probe {n} iddia < {ASGARI_IDDIA} (vakum)")
    return n


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    sk = kok()
    if not sk.is_dir():
        print(f"🔴 sk_iptal_571_guard: {sk} yok (ölçülemedi)")
        return 1
    n_yol = k2(yasa, sk)
    k3(yasa, sk)
    kopyalar = ilkdegerler(yasa, sk)
    n_iddia = d1(yasa, kopyalar)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_iptal_571_guard: {kirmizi} bulgu")
        for k in YASALAR:
            for satir in yasa[k]:
                print(f"  {k} {satir}")
        return 1
    print(f"✅ sk_iptal_571_guard: {len(YASALAR)} yasa yeşil · {n_yol} görev yolu korumalı · {len(kopyalar)} ilkDeger kopyası · probe {n_iddia} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
