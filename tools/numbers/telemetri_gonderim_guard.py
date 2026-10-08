#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TELEMETRİ GÖNDERİM NÖBETİ — para ölçüsü kuyrukta ölmez, 429'a çarpmaz
(DENETIM-IAP-RESTORE-2026-09-28 §4 T1+T2, §5 F1–F6 · 2026-09-28)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
TF 2008 Restore denemesinde `restore_outcome` satırları 11 dakika kuyrukta
bekledi: `FunnelTelemetry` süreç ömrü boyunca 120 satırda SUSUYORDU (08:25'te
açılan süreç 16:20'de tavandaydı) ve yeniden açılışta biriken 30 satır aynı
saniyede gitti — sunucunun cihaz kovası (dakikada 30) başlık olmadığı için
IP'ye düştü, 31.'si 429. Kuyruk taşınca en eski satır atılıyordu: para olayı
sıradan olayla birlikte düşebilirdi. Ve Restore'un "taranan 0"ı tahmindi:
`AppStore.sync()` hatası da iki akışın sayısı da telemetride yoktu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  F1 BAŞLIK   — Funnel ve Auth `send()` `X-Install-Id` başlığını yazar; ad sunucudaki
                `UI_LOG_INSTALL_HEADER` ile aynı (büyük/küçük harf duyarsız).
  F2 PENCERE  — süreç ömrü sayacı (`sentThisSession`/`maxPerSession`) YOK; `drain()`
                `TelemetriGonderimKurali.bekleme` okur, başarıda `kaydet` yazar.
  F3 HIZ      — Funnel + Auth dakikalık hızlarının toplamı sunucu cihaz tavanını
                (`UI_LOG_DEVICE_LIMIT`) aşmaz; bekleme gerekiyorsa `asyncAfter` ile
                yeniden kurulur (yeni olay beklemeden boşalır).
  F4 KORUMA   — Funnel `enqueue` `TelemetriKuyrugu.ekle(… korunur:)` ile taşar;
                `drain` sırayı `TelemetriKuyrugu.siradaki` ile seçer; dört para olayı
                (`restore_outcome` · `unfinished_delivered` · `unfinished_not_delivered`
                · `unfinished_scan`) `paraOlayi` kümesindedir.
  F5 RESTORE  — `restore_outcome` props: `sync_err` · `sync_code` · `sync_dom` ·
                `n_unfinished` · `n_entitlements` (değerler `RestoreOlcu`dan).
  F6 TARAMA   — `unfinished_scan` her taramada, `toplam == 0` KORUMASINDAN ÖNCE atılır.
  T  TABLO    — `TelemetriKurallari.swift` + `telemetri_gonderim_probe.swift` swiftc
                ile derlenir ve KOŞAR (≥ 35 iddia, 0 düşen); dosya arayüzsüzdür.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc ya da sunucu deposu yoksa 2 döner.
Mutasyon: `tools/numbers/telemetri_gonderim_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
SERVIS = KOK / "CryptoHighway/Service"
KURAL = SERVIS / "TelemetriKurallari.swift"
FUNNEL = SERVIS / "FunnelTelemetry.swift"
AUTH = SERVIS / "AuthTelemetry.swift"
IAP = SERVIS / "IAPManager.swift"
PROBE = Path(__file__).resolve().parent / "telemetri_gonderim_probe.swift"
# `SK_SUNUCU_WORKTREE` KARDEŞ KLASÖR ADIDIR (`tools/ortak/sunucu_koprusu.sh`
# `--yol` kuralı), yol değil: `Server-trbilgi` gibi göreli ad koşucunun çalışma
# dizinine göre açılıyor ve nöbet "okunamadı" diyordu (2026-09-28, E-0 ölçtü).
# Kök köprüden okunur; köprü düşerse eski sabit.
# 🔴 (2026-10-01 · iOS-KOPRU-18) Değişken VERİLMİŞKEN köprü düşerse de eski
#   sabite (ana Server) dönüyordu: yanlış yazılmış bir ad sessizce "ana sunucu
#   yeter"e dönüşüyordu. Değişken varsa kök artık tek kapıdan gelir
#   (`tools/ortak/sunucu_kok.py`: `CHW_SERVER` de dinlenir, çözülmezse 2).
#   Değişkensiz yol AYNEN kaldı (köprünün `--yol`u → <kök>/Server).
def _sunucu() -> Path:
    if os.environ.get("SK_SUNUCU_WORKTREE") or os.environ.get("CHW_SERVER"):
        return ortak_kok("ev")
    import subprocess
    kopru = Path(__file__).resolve().parents[1] / "ortak" / "sunucu_koprusu.sh"
    if kopru.is_file():
        r = subprocess.run(["bash", str(kopru), "--yol"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip():
            print(f"ⓘ kök {Path(os.path.realpath(r.stdout.strip())).name} · köprü --yol (varsayılan)", file=sys.stderr, flush=True)
            return Path(r.stdout.strip())
    return ortak_kok("ev")


SUNUCU = _sunucu()
UI_LOG_ROUTE = SUNUCU / "src/features/ui-log/ui-log.route.ts"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
PARA_OLAYLARI = ["restore_outcome", "unfinished_delivered", "unfinished_not_delivered", "unfinished_scan"]
RESTORE_ALANLARI = ["sync_err", "sync_code", "sync_dom", "n_unfinished", "n_entitlements"]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    """`imza`dan başlayan fonksiyonun süslü gövdesi (parantez sayarak)."""
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    if j < 0:
        return None
    derin = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            derin += 1
        elif t[k] == "}":
            derin -= 1
            if derin == 0:
                return t[j:k + 1]
    return None


def sabit(t: str, ad: str) -> float | None:
    """`static let <ad>[: Tip] = <sayı>` — kaynaktaki değerin kendisi."""
    m = re.search(rf"static let {ad}\b[^=\n]*=\s*([\d.]+)", t)
    return float(m.group(1)) if m else None


def kural_sabitleri(t: str, ad: str) -> tuple[float, int, float] | None:
    """`TelemetriGonderimKurali(pencere: X, tavan: Y, aralik: Z)` — X/Y/Z ya
    sayı ya `Tip.sabitAdı`; ikincisi dosyadaki `static let`ten çözülür."""
    m = re.search(r"TelemetriGonderimKurali\(\s*pencere:\s*([^,]+),\s*tavan:\s*([^,]+),\s*aralik:\s*([^)]+)\)", t)
    if not m:
        return None
    degerler = []
    for ham in (m.group(1), m.group(2), m.group(3)):
        ham = ham.strip()
        v = float(ham) if re.fullmatch(r"[\d.]+", ham) else sabit(t, ham.split(".")[-1])
        if v is None:
            return None
        degerler.append(v)
    return (degerler[0], int(degerler[1]), degerler[2])


def tablo_kos() -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-telemetri-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KURAL), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=300)
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ((hata or derle.stderr.strip().splitlines() or ["?"])[0])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 35:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"tablo düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def main() -> int:
    for p in (FUNNEL, AUTH, IAP, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    if not UI_LOG_ROUTE.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: sunucu `ui-log.route.ts` okunamadı ({UI_LOG_ROUTE})")
        return 2
    rota = UI_LOG_ROUTE.read_text(encoding="utf-8")
    baslik = re.search(r"UI_LOG_INSTALL_HEADER\s*=\s*'([^']+)'", rota)
    cihaz = re.search(r"UI_LOG_DEVICE_LIMIT\s*=\s*(\d+)", rota)
    if not baslik or not cihaz:
        print("🔴 ÖLÇÜLEMEDİ: sunucuda `UI_LOG_INSTALL_HEADER` / `UI_LOG_DEVICE_LIMIT` bulunamadı")
        return 2
    baslik_adi, cihaz_tavani = baslik.group(1).lower(), int(cihaz.group(1))

    fun = yorumsuz(FUNNEL.read_text(encoding="utf-8"))
    aut = yorumsuz(AUTH.read_text(encoding="utf-8"))
    iap = yorumsuz(IAP.read_text(encoding="utf-8"))
    k: list[str] = []

    # F1 — başlık (ad tek yerde: `AuthTelemetry.installIdBasligi`; değeri sunucununkiyle aynı)
    sabit_baslik = re.search(r'static let installIdBasligi\s*=\s*"([^"]+)"', aut)
    if not sabit_baslik or sabit_baslik.group(1).lower() != baslik_adi:
        k.append(f"F1 BAŞLIK ADI: `AuthTelemetry.installIdBasligi` sunucunun `{baslik.group(1)}` adıyla aynı değil")
    for ad, t in (("Funnel", fun), ("Auth", aut)):
        s = govde(t, "private func send(")
        basliklar = [h.lower() for h in re.findall(r'forHTTPHeaderField:\s*"([^"]+)"', s or "")]
        if sabit_baslik and re.search(r"forHTTPHeaderField:\s*(AuthTelemetry|Self)\.installIdBasligi", s or ""):
            basliklar.append(sabit_baslik.group(1).lower())
        if baslik_adi not in basliklar:
            k.append(f"F1 BAŞLIK YOK: {ad} `send()` `{baslik.group(1)}` yazmıyor — cihaz kovası IP'ye düşer")
        elif not re.search(r"setValue\([^,]*installId[^,]*,\s*forHTTPHeaderField", s or ""):
            k.append(f"F1 BAŞLIK DEĞERİ: {ad} başlığa `installId` koymuyor")

    # F2 + F3 — pencere ve hız
    hizlar = 0.0
    for ad, t in (("Funnel", fun), ("Auth", aut)):
        if re.search(r"\b(sentThisSession|maxPerSession)\b", t):
            k.append(f"F2 SÜREÇ TAVANI: {ad} hâlâ `sentThisSession`/`maxPerSession` sayıyor")
        d = govde(t, "private func drain(")
        if not d or "bekleme(simdi:" not in d:
            k.append(f"F2 PENCERE: {ad} `drain()` `TelemetriGonderimKurali.bekleme` okumuyor")
        if "kaydet(simdi:" not in t:
            k.append(f"F2 PENCERE: {ad} başarılı gönderimi `kaydet` ile yazmıyor")
        if "asyncAfter(" not in t:
            k.append(f"F3 HIZ: {ad} beklemeden sonra boşaltmayı yeniden kurmuyor (`asyncAfter` yok)")
        s = kural_sabitleri(t, ad)
        if not s:
            k.append(f"F3 HIZ: {ad} `TelemetriGonderimKurali(pencere:tavan:aralik:)` kurmuyor")
        elif s[2] <= 0:
            k.append(f"F3 HIZ: {ad} aralığı {s[2]} — hız sınırı yok")
        else:
            hizlar += 60.0 / s[2]
    if hizlar and hizlar > cihaz_tavani:
        k.append(f"F3 HIZ: Funnel+Auth dakikada {hizlar:.0f} > sunucu cihaz tavanı {cihaz_tavani}")
    fs = kural_sabitleri(fun, "Funnel")
    if fs and fs[2] > 0 and 60.0 / fs[2] > 20:
        k.append(f"F3 HIZ: Funnel dakikada {60.0 / fs[2]:.0f} > 20 (denetim §5 F3)")

    # F4 — para olayı korunur
    e = govde(fun, "private func enqueue(")
    if not e or not re.search(r"TelemetriKuyrugu\.ekle\([^)]*korunur:", e):
        k.append("F4 KORUMA: `enqueue` taşmayı `TelemetriKuyrugu.ekle(… korunur:)` ile yapmıyor")
    if e and "removeFirst(" in e:
        k.append("F4 KORUMA: `enqueue` hâlâ körlemesine `removeFirst` ile en eskiyi atıyor")
    d = govde(fun, "private func drain(") or ""
    if "TelemetriKuyrugu.siradaki(" not in d:
        k.append("F4 SIRA: `drain` para olayını öne almıyor (`TelemetriKuyrugu.siradaki` yok)")
    p = govde(fun, "var paraOlayi: Bool")
    for o in PARA_OLAYLARI:
        if f'"{o}"' not in fun:
            k.append(f"F4/F6 OLAY YOK: `{o}` FunnelEvent'te tanımlı değil")
    if not p:
        k.append("F4 KÜME YOK: `FunnelEvent.paraOlayi` tanımlı değil")
    else:
        vakalar = {"restore_outcome": "restoreOutcome", "unfinished_delivered": "unfinishedDelivered",
                   "unfinished_not_delivered": "unfinishedNotDelivered", "unfinished_scan": "unfinishedScan"}
        for o, v in vakalar.items():
            if f".{v}" not in p:
                k.append(f"F4 KÜME EKSİK: `{o}` para olayı sayılmıyor")

    # F5 — restore ölçüsü
    r = govde(iap, "func restorePurchases(")
    if not r:
        k.append("F5: `restorePurchases()` okunamadı")
    else:
        em = r[r.find(".restoreOutcome"):] if ".restoreOutcome" in r else ""
        for a in RESTORE_ALANLARI:
            if f'"{a}"' not in em:
                k.append(f"F5 ALAN YOK: `restore_outcome` `{a}` taşımıyor")
        for f in ("RestoreOlcu.syncHatasi(", "RestoreOlcu.syncKodu(", "RestoreOlcu.syncAlani("):
            if f not in r:
                k.append(f"F5 SÖZLÜK: `{f}…)` kullanılmıyor (hata türü kapalı sözlükten gelmeli)")
        if "localizedDescription" in em:
            k.append("F5 SIZINTI: hata METNİ telemetriye gidiyor")

    # F6 — tarama ölçüsü her seferinde
    b = govde(iap, "private func bitmemisSonucunuBildir(")
    if not b:
        k.append("F6: `bitmemisSonucunuBildir` okunamadı")
    else:
        i_scan, i_guard = b.find(".unfinishedScan"), b.find("guard ozet.toplam > 0")
        if i_scan < 0:
            k.append("F6 TARAMA: `unfinished_scan` atılmıyor")
        elif 0 <= i_guard < i_scan:
            k.append("F6 TARAMA: `unfinished_scan` `toplam == 0` korumasının ARKASINDA — boş tarama görünmez")

    # T — tablo
    if not KURAL.is_file():
        k.append("T TABLO: `TelemetriKurallari.swift` yok — F2/F3/F4/F5 kuralı ölçülemez hâlde")
    else:
        kt = KURAL.read_text(encoding="utf-8")
        if re.search(r"^\s*import (SwiftUI|UIKit)\b", yorumsuz(kt), flags=re.M):
            k.append("T ARAYÜZLÜ: `TelemetriKurallari.swift` SwiftUI/UIKit import ediyor — tablo derlenemez")
        else:
            ok, sonuc = tablo_kos()
            if not ok:
                k.append(f"T TABLO: {sonuc}")
    tablo = sonuc if KURAL.is_file() and not any(x.startswith("T ") for x in k) else "?"

    if k:
        print(f"🔴 TELEMETRİ GÖNDERİMİ: {len(k)} ihlal")
        for x in k:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ TELEMETRİ GÖNDERİMİ: tablo {tablo} · başlık `{baslik_adi}` ×2 · "
          f"Funnel+Auth dakikada {hizlar:.0f} ≤ {cihaz_tavani} · {len(PARA_OLAYLARI)} para olayı korunur · "
          f"restore {len(RESTORE_ALANLARI)} yeni alan · tarama her seferinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
