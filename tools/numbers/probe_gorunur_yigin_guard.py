#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GÖRÜNÜR YIĞIN NÖBETİ — `-uiProbe` oyuncunun GÖRDÜĞÜ yere iner mi (iOS Blok 262)

Blok 253: `-uiProbe dayledger|sefer` izi "itildi" dedi, kare başka yüzeyi
gösterdi ve iki kare "kanıt" adıyla diske yazıldı. Blok 262 ölçtü
(`CryptoHighwayUITests/Probe262KareOlcum`, 🔴 6/6 test kırmızıdan 4'ü):
  · SK kabuğunda `-uiProbe` HİÇ okunmuyordu — switch `MainTabView`da, SK'de o
    kök kurulmaz; uygulama Fun › Terminal'de kalıyor ve hiçbir satır uyarmıyordu.
  · `LeverageWarningSheet`in rotası yoktu (yalnız #Preview).
Bu nöbet o iki kapıyı metinden sınar; ekranı ölçen UI testinin ucuz ikizidir.

YASALAR
  P1  SK KÖKÜ OKUR         `SKKokKabuk` açılışında `uiProbeArgumaniyla` çağrılır
                           ve fonksiyon `-uiProbe` argümanını okur.
  P2  SK EŞLEMESİ          `uiProbeYollari` dayledger · sefer · leverage
                           rotalarını `SKYol`a çevirir ve hedef durumların
                           `yurut` dalı vardır (çekmecenin koştuğu yol).
  P3  BİLİNMEYEN BAĞIRIR   SK'de karşılığı olmayan ad 🔴 basar (sessiz "OK" yok).
  P4  LEVERAGE ROTASI      Classic `case "leverage"` Market'i iter ve kaldıraç
                           eylemini kayıttan çağırır; SK dalı da aynı adı çağırır.
  P5  GERÇEK SUNUM YOLU    Market'in kaydı (`market.leverage.interaction`)
                           `onLeverageInteraction`ın çağırdığı
                           `vm.checkLeverageWarning`ı REFERANSLA verir (kopya yok).
  P6  YALNIZ DEBUG         SK okuması, eşleme tablosu ve `mainPath` kısalma izi
                           `#if DEBUG` içindedir — Release'e derlenmez.
  P7  KARE ANINA KADAR İZ  Classic izi +10 sn'ye kadar alınır (253: +2 sn'de
                           yığın doğruydu, kare 10 sn'deydi).

VAKUM: dosya ya da çıpa bulunamazsa nöbet YEŞİL DEMEZ.
Koşum: python3 tools/numbers/probe_gorunur_yigin_guard.py
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = KOK / "CryptoHighway"
SK_KOK = CH / "SK/Kabuk/SKKokKabuk.swift"
SK_YOL = CH / "SK/Kabuk/SKYol.swift"
TAB = CH / "View/MainTabView.swift"
MARKET = CH / "View/Main/Market/Market.swift"
ROUTER = CH / "Routing/MainFlowRouter.swift"
EYLEM = "market.leverage.interaction"

bulgu: list[str] = []


def oku(p: Path) -> str:
    if not p.exists():
        bulgu.append(f"V VAKUM {p.relative_to(KOK)} yok")
        return ""
    return p.read_text(encoding="utf-8")


def debug_icinde(metin: str, konum: int) -> bool:
    """`konum` bir `#if DEBUG … #endif` bloğunun içinde mi (iç içe sayılır)."""
    derinlik = []
    for m in re.finditer(r"^\s*#(if\b.*|endif\b)", metin[:konum], re.M):
        if m.group(1).startswith("if"):
            derinlik.append("DEBUG" in m.group(1))
        elif derinlik:
            derinlik.pop()
    return any(derinlik)


def govde(metin: str, imza: str) -> str:
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find("{", i)
    d = 0
    for k in range(j, len(metin)):
        d += {"{": 1, "}": -1}.get(metin[k], 0)
        if d == 0:
            return metin[i:k + 1]
    return ""


def main() -> int:
    sk, yol, tab, market, router = (oku(p) for p in (SK_KOK, SK_YOL, TAB, MARKET, ROUTER))

    # P1
    if sk:
        if "Self.uiProbeArgumaniyla(router)" not in sk:
            bulgu.append("P1 SKKokKabuk açılışı uiProbeArgumaniyla'yı çağırmıyor — SK'de -uiProbe sessiz")
        g = govde(sk, "private static func uiProbeArgumaniyla")
        if not g:
            bulgu.append("P1 VAKUM uiProbeArgumaniyla bulunamadı")
        elif '"-uiProbe"' not in g:
            bulgu.append("P1 uiProbeArgumaniyla -uiProbe argümanını okumuyor")
        # P3
        if g and "🔴 SK KABUĞUNDA BU ROTA YOK" not in g:
            bulgu.append("P3 SK'de bilinmeyen -uiProbe adı sessiz geçiyor (🔴 satırı yok)")
        # P4 (SK dalı)
        if g and f'sonraCalistir("{EYLEM}"' not in g:
            bulgu.append("P4 SK leverage dalı kaldıraç eylemini çağırmıyor")
        # P6
        if g and not re.search(r"\{\s*#if DEBUG", g):
            bulgu.append("P6 uiProbeArgumaniyla gövdesi #if DEBUG ile başlamıyor — Release'e derlenir")
        t = re.search(r"static let uiProbeYollari[^=]*=\s*\[[^\]]*\]", sk, re.S)
        if not t:
            bulgu.append("P2 VAKUM uiProbeYollari tablosu yok")
        else:
            if not debug_icinde(sk, t.start()):
                bulgu.append("P6 uiProbeYollari #if DEBUG dışında")
            for ad, durum in (("dayledger", "dayLedger"), ("sefer", "sefer"), ("leverage", "market")):
                if not re.search(rf'"{ad}":\s*\.{durum}\b', t.group(0)):
                    bulgu.append(f"P2 uiProbeYollari {ad} → .{durum} eşlemesi yok")
                elif yol and not re.search(rf"case \.{durum}:\s+router\.\w+\(", govde(yol, "func yurut")):
                    bulgu.append(f"P2 SKYol.yurut .{durum} dalı yok — eşleme boşa iter")

    # P4 (Classic) + P7
    if tab:
        m = re.search(r'case "leverage":(.*?)\n\s*case "', tab, re.S)
        if not m:
            bulgu.append('P4 MainTabView -uiProbe switch\'inde case "leverage" yok — kaldıraç uyarısı rotasız')
        else:
            if "router.pushMarket()" not in m.group(1):
                bulgu.append("P4 Classic leverage Market'i itmiyor")
            if f'sonraCalistir("{EYLEM}"' not in m.group(1):
                bulgu.append("P4 Classic leverage kaldıraç eylemini çağırmıyor")
        if 'probeTrace("+10sn")' not in tab:
            bulgu.append("P7 Classic probe izi +10 sn'yi almıyor (253: kusur +2 sn sonrasında)")

    # P5
    if market:
        if f'.probeEylem("{EYLEM}", vm.checkLeverageWarning)' not in market:
            bulgu.append(f"P5 Market {EYLEM} kaydı vm.checkLeverageWarning'i referansla vermiyor")
        m = re.search(r"onLeverageInteraction:\s*\{\s*([^}]*)\}", market)
        if not m:
            bulgu.append("P5 VAKUM onLeverageInteraction bulunamadı")
        elif m.group(1).strip() != "vm.checkLeverageWarning()":
            bulgu.append("P5 onLeverageInteraction artık vm.checkLeverageWarning() değil — kayıt üretimden ayrıştı")

    # P6 (router izi)
    if router:
        i = router.find("Self.probeKosusu {")
        if i < 0:
            bulgu.append("P6 VAKUM mainPath kısalma izi bulunamadı")
        elif not debug_icinde(router, i):
            bulgu.append("P6 mainPath kısalma izi #if DEBUG dışında")

    if bulgu:
        print("🔴 probe_gorunur_yigin_guard")
        for b in bulgu:
            print("  " + b)
        return 1
    print("🟢 probe_gorunur_yigin_guard — P1–P7 (SK -uiProbe · leverage rotası · DEBUG · iz +10 sn)")
    return 0


sys.exit(main())
