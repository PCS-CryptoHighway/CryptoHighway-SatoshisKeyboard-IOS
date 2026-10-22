#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_i18n_ayna_guard.py` + `ayna.py --i18n` (I-A1, 2026-10-01)

Her mutasyon gerçek bir kusur sınıfını kum havuzuna koyar ve nöbetin onu
ADIYLA söylediğini sınar (çıkış ≠ 0 VE beklenen ifade çıktıda). Kontroller
tersini sınar: paralel dalın fazla anahtarı kırmızı yakmaz ve silinmez; ayna
yazımı yalnız gereken satırı değiştirir; ⓘ yazımı `i18n` bölümünü korur.

  ELLE     M1 EN aynalı satır elle düzeltildi · M2 TR aynalı satır silindi
           M9 yinelenen anahtar · M10 noktalı virgülsüz satır · M11 yorum içine alındı
  YÜZDE    M3 iOS TR biçim dizesinde `%%` → `%` · M4 iOS EN yer tutucusuz `%` → `%%`
           M5 Server JSON `%` → `%%` (çift yüzde düzeltmesi geri döndü)
  BAYAT    M6 Server metni değişti, ayna koşulmadı · M7 Server `yerTutucu` değişti
  SERVER   M8 yer tutucusuz değere `{{p1}}` · M16 katalog yarıya indi (vakum)
  ÖLÇÜM    M12 manifest `i18n` yok · M13 Server evi yok · M14 iOS strings yok
           M15 çevirici bozuldu (öz-sınav)
  KONTROL  K1 fazla sk.* → YEŞİL + raporlandı · K2 yazım: Server → iOS satır düzeyinde,
           elle düzeltme geri alınır, fazla korunur, ekleme grubun altına · K3 temiz
           ağaçta yazım bayt bayt no-op · K4 ⓘ `--yaz` `i18n` bölümünü korur

═══ NİYE KUM HAVUZU ════════════════════════════════════════════════════════
Kaynağın yarısı BAŞKA DEPODADIR (Server i18n evi); o depoya yazmak bu
betiğin işi değil. Sınav depo düzeninin kopyasını geçici klasörde kurar:
    <tmp>/IOS/tools/i18n/sk_i18n_ayna_guard.py   (bayt bayt aynı)
    <tmp>/IOS/tools/sk-bilgi/ayna.py             (bayt bayt aynı)
    <tmp>/IOS/CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings
    <tmp>/IOS/CryptoHighway/SK/Bilgi/**          (AYNA.json dahil)
    <tmp>/Server/src/content/sk/{i18n/**,index.json,info/**,info-tr/**}
Server, köprünün `--yol` kipiyle bulunur (paralel dalda
`SK_SUNUCU_WORKTREE=<kardeş klasör>`). Havuzda köprü YOKTUR; `ayna.py` o
durumda `<tmp>/Server`a düşer. Gerçek ağaç dokunulmaz (`git status` önce =
sonra ölçülür).

Elle koşum:
  SK_SUNUCU_WORKTREE=Server-i18n2 python3 tools/i18n/sk_i18n_ayna_mutasyon.py

⚠ Bu bir KOŞUCUdur, nöbet değil — dosya YAZAR; ana çağrı kuyruğu bilerek
  ayrık yazılı (emsal tr_buyuk_ad_mutasyon).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
REL_NOBET = Path("tools/i18n/sk_i18n_ayna_guard.py")
REL_AYNA = Path("tools/sk-bilgi/ayna.py")
REL_LOC = Path("CryptoHighway/Localization")
REL_BILGI = Path("CryptoHighway/SK/Bilgi")
REL_MANIFEST = REL_BILGI / "icerik" / "AYNA.json"
REL_SK_ICERIK = Path("src/content/sk")
SATIR = re.compile(r'^\s*"(sk\.[^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def ozet(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK,
                          capture_output=True, text=True).stdout


def server_koku() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = Path(r.stdout.strip()) if r.returncode == 0 and r.stdout.strip() else None
    return yol if yol and (yol / REL_SK_ICERIK / "i18n").is_dir() else None


def sablon_kur(td: Path, server: Path) -> Path:
    s = td / "sablon"
    for rel in (REL_NOBET, REL_AYNA):
        (s / "IOS" / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, s / "IOS" / rel)
    shutil.copytree(KOK / REL_LOC, s / "IOS" / REL_LOC)
    shutil.copytree(KOK / REL_BILGI, s / "IOS" / REL_BILGI)
    hedef = s / "Server" / REL_SK_ICERIK
    hedef.mkdir(parents=True)
    for ad in ("i18n", "info", "info-tr"):
        if (server / REL_SK_ICERIK / ad).is_dir():
            shutil.copytree(server / REL_SK_ICERIK / ad, hedef / ad)
    shutil.copy2(server / REL_SK_ICERIK / "index.json", hedef / "index.json")
    return s


# ── havuz yardımcıları ──────────────────────────────────────────────────────
class Havuz:
    def __init__(self, kok: Path):
        self.kok = kok
        self.ios = kok / "IOS"
        self.ev = kok / "Server" / REL_SK_ICERIK / "i18n"
        self.index = kok / "Server" / REL_SK_ICERIK / "index.json"
        self.manifest = self.ios / REL_MANIFEST

    def strings(self, d: str) -> Path:
        return self.ios / REL_LOC / f"{d}.lproj" / "Localizable.strings"

    def satirlar(self, d: str) -> list[str]:
        return self.strings(d).read_text(encoding="utf-8").split("\n")

    def satirlari_yaz(self, d: str, s: list[str]) -> None:
        self.strings(d).write_text("\n".join(s), encoding="utf-8")

    def satir_no(self, d: str, tam: str) -> int:
        for i, s in enumerate(self.satirlar(d)):
            m = SATIR.match(s)
            if m and m.group(1) == tam:
                return i
        raise KeyError(f"{d}: {tam} iOS'ta yok")

    def satir_degistir(self, d: str, tam: str, fn) -> None:
        s = self.satirlar(d)
        i = self.satir_no(d, tam)
        yeni = fn(s[i])
        if yeni == s[i]:
            raise RuntimeError(f"KOŞUCU HATASI: {d} {tam} satırı değişmedi")
        s[i] = yeni
        self.satirlari_yaz(d, s)

    def sonuna_ekle(self, d: str, satirlar: list[str]) -> None:
        s = self.satirlar(d)
        k = 1 if s and s[-1] == "" else 0
        s[len(s) - k:len(s) - k] = satirlar
        self.satirlari_yaz(d, s)

    def json_oku(self, d: str, g: str) -> dict:
        return json.loads((self.ev / d / f"{g}.json").read_text(encoding="utf-8"))

    def json_yaz(self, d: str, g: str, v: dict) -> None:
        (self.ev / d / f"{g}.json").write_text(json.dumps(v, ensure_ascii=False, indent=1) + "\n",
                                               encoding="utf-8")

    def index_oku(self) -> dict:
        return json.loads(self.index.read_text(encoding="utf-8"))

    def index_yaz(self, v: dict) -> None:
        self.index.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    def nobet(self) -> tuple[int, str]:
        env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
        p = subprocess.run([sys.executable, str(self.ios / REL_NOBET)], cwd=self.ios,
                           capture_output=True, text=True, env=env)
        return p.returncode, (p.stdout + p.stderr).strip()

    def ayna(self, *arg: str) -> tuple[int, str]:
        env = {k: v for k, v in os.environ.items() if k != "SK_SUNUCU_WORKTREE"}
        p = subprocess.run([sys.executable, str(self.ios / REL_AYNA), *arg], cwd=self.ios,
                           capture_output=True, text=True, env=env)
        return p.returncode, (p.stdout + p.stderr).strip()


def anahtar_sec(h: Havuz) -> dict:
    """Mutasyon hedefleri gerçek katalogdan seçilir (uydurma anahtar yok)."""
    idx = h.index_oku()["i18n"]
    yer = idx.get("yerTutucu") or {}
    gruplar = list(idx["grup"])
    en = {g: h.json_oku("en", g) for g in gruplar}
    tr = {g: h.json_oku("tr", g) for g in gruplar}
    duz = [(g, k) for g in gruplar for k, v in en[g].items()
           if f"{g}:{k}" not in yer and "%" not in v and "\\" not in v and k in tr[g]]
    yuzde_bicim = next((g, k) for g in gruplar for k in en[g]
                       if f"{g}:{k}" in yer and "%" in en[g][k] and "%" in tr[g].get(k, ""))
    yuzde_duz = next((g, k) for g in gruplar for k, v in en[g].items()
                     if f"{g}:{k}" not in yer and "%" in v)
    tek_yer = next(a for a, v in yer.items() if v.get("en") == ["%@"])
    return {"duz": duz[0], "duz2": duz[1], "yuzde_bicim": yuzde_bicim, "yuzde_duz": yuzde_duz,
            "tek_yer": tek_yer, "gruplar": gruplar}


def tam(gk: tuple[str, str]) -> str:
    return f"sk.{gk[0]}.{gk[1]}"


def mutasyonlar(a: dict):
    duz, duz2, yb, yd = a["duz"], a["duz2"], a["yuzde_bicim"], a["yuzde_duz"]

    def m1(h): h.satir_degistir("en", tam(duz), lambda s: s.replace('";', ' (elle)";'))
    def m2(h):
        s = h.satirlar("tr"); del s[h.satir_no("tr", tam(duz))]; h.satirlari_yaz("tr", s)
    def m3(h): h.satir_degistir("tr", tam(yb), lambda s: s.replace("%%", "%", 1))
    def m4(h): h.satir_degistir("en", tam(yd), lambda s: s.replace("%", "%%", 1))
    def m5(h):
        v = h.json_oku("en", yb[0]); v[yb[1]] = v[yb[1]].replace("%", "%%", 1); h.json_yaz("en", yb[0], v)
    def m6(h):
        v = h.json_oku("en", duz[0]); v[duz[1]] += " (Server düzeltti)"; h.json_yaz("en", duz[0], v)
    def m7(h):
        v = h.index_oku(); v["i18n"]["yerTutucu"][a["tek_yer"]]["en"] = ["%d"]; h.index_yaz(v)
    def m8(h):
        v = h.json_oku("en", duz[0]); v[duz[1]] += " {{p1}}"; h.json_yaz("en", duz[0], v)
    def m9(h):
        h.sonuna_ekle("en", [h.satirlar("en")[h.satir_no("en", tam(duz))]])
    def m10(h): h.satir_degistir("en", tam(duz), lambda s: s.rstrip().rstrip(";"))
    def m11(h):
        s = h.satirlar("tr"); i = h.satir_no("tr", tam(duz))
        s[i:i + 1] = ["/*", s[i], "*/"]; h.satirlari_yaz("tr", s)
    def m12(h):
        v = json.loads(h.manifest.read_text(encoding="utf-8")); del v["i18n"]
        h.manifest.write_text(json.dumps(v, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    def m13(h): shutil.rmtree(h.ev)
    def m14(h): h.strings("en").unlink()
    def m15(h):
        p = h.ios / REL_AYNA; t = p.read_text(encoding="utf-8")
        eski = '        v = v.replace("%", "%%")\n'
        if eski not in t:
            raise RuntimeError("KOŞUCU HATASI: çevirici satırı bulunamadı")
        p.write_text(t.replace(eski, "        v = v\n"), encoding="utf-8")
    def m16(h):
        v = h.index_oku(); i = v["i18n"]
        kalan = [g for g in i["grup"] if i["grup"][g] < 30]
        for g in list(i["grup"]):
            if g not in kalan:
                for d in ("en", "tr"):
                    (h.ev / d / f"{g}.json").unlink()
                del i["grup"][g]
        i["anahtar"] = sum(i["grup"].values())
        i["yerTutucu"] = {k: x for k, x in i["yerTutucu"].items() if k.split(":")[0] in kalan}
        h.index_yaz(v)
    # Blok 336 · SERVER_ONCE (Server'dan önce inen satır). Blok 390 (bakım): Server kökü
    # «Tümünü Kapat» yazdı, istisna kapandı → satır sıradan ayna satırı; çapalar yeni gerçeğe taşındı.
    RA = "sk.pro.tus.realizeAll"
    def m17(h):
        s = h.satirlar("tr"); del s[h.satir_no("tr", RA)]; h.satirlari_yaz("tr", s)
    def m18(h): h.satir_degistir("tr", RA, lambda s: s.replace("Tümünü Kapat", "Hepsini Kapat"))
    def m19(h):
        v = h.json_oku("tr", "pro"); v["tus.realizeAll"] = "Tümünü Gerçekleştir"; h.json_yaz("tr", "pro", v)

    return [
        ("M1 EN aynalı satır elle düzeltildi", m1, "ELLE DEĞİŞMİŞ"),
        ("M2 TR aynalı satır silindi", m2, f"tr: eksik (Server'da var, iOS'ta YOK): {tam(duz)}"),
        ("M3 iOS TR biçim dizesi %% → %", m3, f"tr: değişen {tam(yb)}"),
        ("M4 iOS EN yer tutucusuz % → %%", m4, f"en: değişen {tam(yd)}"),
        ("M5 Server JSON % → %% (geri dönüş)", m5, "çift yüzde sızıntısı"),
        ("M6 Server metni değişti, ayna yok", m6, f"KAYNAK DEĞİŞMİŞ, ayna bayat: Server en/{duz[0]}.json"),
        ("M7 Server yerTutucu değişti", m7, "KAYNAK DEĞİŞMİŞ, ayna bayat: Server index.json#i18n"),
        ("M8 yer tutucusuz değere {{p1}}", m8, "`yerTutucu` kaydı yok"),
        ("M9 yinelenen anahtar", m9, f"yinelenen anahtar {tam(duz)}"),
        ("M10 noktalı virgülsüz sk.* satırı", m10, "ayrıştırılamayan sk.* satırı"),
        ("M11 aynalı satır yorum içine alındı", m11, "yorum içinde sk.* satırı"),
        ("M12 manifest i18n bölümü yok", m12, "`i18n` bölümü yok"),
        ("M13 Server i18n evi yok", m13, "ÖLÇÜLEMEDİ"),
        ("M14 iOS EN strings yok", m14, "ÖLÇÜLEMEDİ"),
        ("M15 çevirici bozuldu (% kaçışı)", m15, "öz-sınavı düştü"),
        ("M16 katalog yarıya indi (vakum)", m16, "Server katalogu küçülmüş"),
        ("M17 eski istisna satırı iOS'tan silinir", m17, f"tr: eksik (Server'da var, iOS'ta YOK): {RA}"),
        ("M18 Server'dan önce inen satır başka söze kayar", m18, f"tr: değişen {RA}"),
        ("M19 Server kökü eski istisna satırını değiştirir, ayna yazılmaz", m19, "KAYNAK DEĞİŞMİŞ, ayna bayat: Server tr/pro.json"),
    ]


# ── kontroller ────────────────────────────────────────────────────────────
def k1(h: Havuz, a: dict) -> tuple[bool, str]:
    # Taban ağaçta da FAZLA olabilir (paralel dalın henüz Server'a taşınmamış
    # anahtarı, ör. `sk.terminal.grafik.canliYok`): beklenen sayı TABAN + 1,
    # elle yazılmaz (2026-10-02 dalga-7: sabit "FAZLA 1" tabanda 1 fazla varken
    # kontrolü kırmızı yakıyordu).
    _, taban_cikti = h.nobet()
    tm = re.search(r"en: FAZLA (\d+)", taban_cikti)
    beklenen = (int(tm.group(1)) if tm else 0) + 1
    once = {d: ozet(h.strings(d)) for d in ("en", "tr")}
    for d in ("en", "tr"):
        h.sonuna_ekle(d, ['"sk.laser.mutasyonFazla" = "paralel dal";'])
    kod, cikti = h.nobet()
    korundu = all('"sk.laser.mutasyonFazla" = "paralel dal";' in h.satirlar(d) for d in ("en", "tr"))
    var = f"en: FAZLA {beklenen} " in cikti and f"tr: FAZLA {beklenen} " in cikti
    ok = kod == 0 and var and korundu and once != {d: ozet(h.strings(d)) for d in ("en", "tr")}
    return ok, f"çıkış {kod} · 'FAZLA {beklenen}' (taban + 1) {'var' if var else 'YOK'} · satır korundu {korundu}"


def k2(h: Havuz, a: dict) -> tuple[bool, str]:
    """Server → iOS yazımı: beklenen dosya ELLE kurulur, ayna çıktısıyla birebir kıyaslanır."""
    sys.path.insert(0, str(h.ios / "tools" / "sk-bilgi"))
    duz, duz2 = a["duz"], a["duz2"]
    g_yeni = a["gruplar"][-1]
    fazla = '"sk.laser.mutasyonFazla" = "paralel dal";'
    orijinal = {d: h.satirlar(d) for d in ("en", "tr")}
    # iOS: elle düzeltme (EN) + fazla (EN+TR)
    h.satir_degistir("en", tam(duz), lambda s: s.replace('";', ' (elle)";'))
    for d in ("en", "tr"):
        h.sonuna_ekle(d, [fazla])
    # Server: metin düzeltmesi (EN, tırnak ve yüzde taşır) + mevcut gruba yeni anahtar + yeni grup
    v = h.json_oku("en", duz2[0]); v[duz2[1]] = 'Server: "düzeltti" %5'; h.json_yaz("en", duz2[0], v)
    idx = h.index_oku()
    for d in ("en", "tr"):
        v = h.json_oku(d, g_yeni); v["mutasyon.yeni"] = f"yeni {d}"; h.json_yaz(d, g_yeni, v)
        h.json_yaz(d, "mutasyonGrup", {"tek": f"grup {d}"})
    idx["i18n"]["grup"][g_yeni] += 1
    idx["i18n"]["grup"]["mutasyonGrup"] = 1
    idx["i18n"]["anahtar"] += 2
    h.index_yaz(idx)

    kod, cikti = h.ayna("--i18n")
    if kod != 0:
        return False, f"ayna --i18n çıkış {kod}: {cikti.splitlines()[0] if cikti else ''}"
    hatalar = []
    for d in ("en", "tr"):
        bek = list(orijinal[d])
        k = 1 if bek and bek[-1] == "" else 0
        if d == "en":
            i2 = next(i for i, s in enumerate(bek) if s.startswith(f'"{tam(duz2)}"'))
            bek[i2] = f'"{tam(duz2)}" = "Server: \\"düzeltti\\" %5";'
        son = max(i for i, s in enumerate(bek) if s.startswith(f'"sk.{g_yeni}.'))
        bek.insert(son + 1, f'"sk.{g_yeni}.mutasyon.yeni" = "yeni {d}";')
        bek[len(bek) - k:len(bek) - k] = [
            fazla, "",
            f"/* ── sk.mutasyonGrup · ayna: Server src/content/sk/i18n ({d}) — elle düzenlenmez ── */",
            f'"sk.mutasyonGrup.tek" = "grup {d}";']
        gercek = h.satirlar(d)
        if gercek != bek:
            fark = next((i for i, (x, y) in enumerate(zip(gercek, bek)) if x != y), min(len(gercek), len(bek)))
            hatalar.append(f"{d}: satır {fark + 1} beklenenden farklı "
                           f"(gerçek {len(gercek)} / beklenen {len(bek)} satır)")
    kod2, cikti2 = h.nobet()
    if kod2 != 0:
        hatalar.append(f"yazımdan sonra nöbet çıkış {kod2}")
    return (not hatalar), ("; ".join(hatalar) if hatalar else
                           "EN: düzeltme yazıldı · elle düzeltme geri alındı · ekleme grubun altına · "
                           "yeni grup sona · fazla korundu (EN+TR) · nöbet yeşil")


def k3(h: Havuz, a: dict) -> tuple[bool, str]:
    once = {p: ozet(p) for p in (h.strings("en"), h.strings("tr"), h.manifest)}
    kod, _ = h.ayna("--i18n")
    sonra = {p: ozet(p) for p in once}
    return kod == 0 and once == sonra, f"çıkış {kod} · strings + AYNA.json bayt bayt aynı: {once == sonra}"


def k4(h: Havuz, a: dict) -> tuple[bool, str]:
    once = json.loads(h.manifest.read_text(encoding="utf-8"))["i18n"]
    kod, cikti = h.ayna("--yaz")
    sonra = json.loads(h.manifest.read_text(encoding="utf-8")).get("i18n")
    kod2, _ = h.nobet()
    return (kod == 0 and sonra == once and kod2 == 0,
            f"ⓘ --yaz çıkış {kod} · i18n bölümü {'korundu' if sonra == once else 'KAYBOLDU/değişti'} · nöbet {kod2}")


def main() -> int:
    server = server_koku()
    if server is None:
        print("🔴 ÖN KOŞUL — Server i18n evi bulunamadı (SK_SUNUCU_WORKTREE?)")
        return 2
    git_once = git_durumu()
    satirlar, gecen, toplam, k_gecen = [], 0, 0, 0
    with tempfile.TemporaryDirectory(prefix="i18n-ayna-mutasyon-") as t:
        td = Path(t)
        sablon = sablon_kur(td, server)
        if not all(ozet(sablon / "IOS" / r) == ozet(KOK / r) for r in (REL_NOBET, REL_AYNA)):
            print("🔴 ÖN KOŞUL — havuzdaki nöbet/ayna asılla bayt bayt aynı değil.")
            return 2

        def taze() -> Havuz:
            hv = td / "havuz"
            if hv.exists():
                shutil.rmtree(hv)
            shutil.copytree(sablon, hv)
            return Havuz(hv)

        h = taze()
        kod, cikti = h.nobet()
        if kod != 0:
            print(f"🔴 ÖN KOŞUL — havuzda nöbet mutasyondan ÖNCE yeşil değil (çıkış {kod}).\n" + cikti[:800])
            return 2
        a = anahtar_sec(h)
        satirlar.append(f"ⓘ  havuz: Server {os.path.relpath(server, KOK.parent)} · hedefler: "
                        f"düz {tam(a['duz'])} · biçim% {tam(a['yuzde_bicim'])} · düz% {tam(a['yuzde_duz'])}")
        satirlar.append(f"ⓘ  ön ölçüm → 🟢 {cikti.splitlines()[-1][:110]}")
        liste = mutasyonlar(a)
        toplam = len(liste)
        for ad, bozan, beklenen in liste:
            h = taze()
            try:
                bozan(h)
            except Exception as e:  # koşucu hatası kanıt sayılmaz
                satirlar.append(f"🔴 {ad:40s} → KOŞUCU HATASI: {e}")
                continue
            kod, cikti = h.nobet()
            isabet = next((s.strip() for s in cikti.splitlines() if beklenen in s), "")
            if kod != 0 and isabet:
                gecen += 1
                satirlar.append(f"🟢 {ad:40s} → KIRMIZI ({kod})  {isabet[:80]}")
            else:
                satirlar.append(f"🔴 {ad:40s} → NÖBET KÖR (çıkış {kod}, `{beklenen}` yok)")
        for ad, fn in (("K1 fazla sk.* (paralel dal) → yeşil", k1),
                       ("K2 yazım Server → iOS, satır düzeyi", k2),
                       ("K3 temiz ağaçta yazım no-op", k3),
                       ("K4 ⓘ --yaz i18n bölümünü korur", k4)):
            h = taze()
            try:
                ok, ne = fn(h, a)
            except Exception as e:
                ok, ne = False, f"KOŞUCU HATASI: {e}"
            k_gecen += ok
            satirlar.append(f"{'🟢' if ok else '🔴'} {ad:40s} → {'YEŞİL' if ok else 'BOZUK'}  {ne[:110]}")
        h = taze()
        kod, son = h.nobet()
        satirlar.append(f"ⓘ  kapanış ölçümü (havuz) → {'🟢' if kod == 0 else '🔴'} "
                        f"{son.splitlines()[-1][:90] if son else ''}")
        if kod != 0:
            gecen = -1

    git_temiz = git_durumu() == git_once
    print("═══ MUTASYON KARNESİ — sk_i18n_ayna_guard (ayna.py --i18n yolundan) ═══\n")
    print("\n".join(satirlar))
    print(f"\n{max(gecen, 0)}/{toplam} mutasyon kırmızı yaktı · {k_gecen}/4 kontrol yeşil · "
          f"gerçek ağaç dokunulmadı (git status değişmedi): {'✅' if git_temiz else '🔴'}")
    return 0 if (gecen == toplam and k_gecen == 4 and git_temiz) else 1


# ⚠ Koşucunun keşif deseni bilerek tek parça yazılmaz: bu betik dosya
# YAZAR, paralel süite giremez. Emsal tr_buyuk_ad_mutasyon.py.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
