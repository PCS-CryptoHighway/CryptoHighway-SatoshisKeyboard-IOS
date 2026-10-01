#!/usr/bin/env python3
"""
SİNYAL BORUSU NÖBETİ — oyuncunun kaydırdığı yüzdeler cihazda ÖLMEZ (2026-09-10)

═══ KAPATILAN KUSUR (cuzdan-havuz ①, SESSİZ KAYIP) ═════════════════════════
`ApplySignalSheet` varlık başına yüzde kaydırıcısı verip "Total must be 100%"
kapısı koyuyordu; `SignalService.executeSignal` isteği GÖVDESİZ atıyordu
(`Optional<EmptyRequestBody>.none`), sunucu sinyalin varsayılan yüzdeleriyle
pozisyon açıyordu. Defter bunu "KAPANMADI — yüzey engeli" diye dürüstçe
yazmıştı; boru iki uçtan AYNI turda bağlandı (sunucu:
`executeSignalRequestSchema` + `uygulaOyuncuDagitimi`).

═══ YASALAR (rol, ad değil — [[feedback_varlik_sorgusu_kordur]]) ══════════
  Y1  SHEET ÇIKARIR: `onExecute` imzası `([String: Double]) -> Void` ve
      "Confirm & Execute" dalı `onExecute(<dağıtım>)` ile bir ARGÜMAN geçirir.
  Y2  VM GEÇİRİR: `SignalViewModel.executeSignal` `allocations` parametresi
      alır ve servise `allocations:` etiketiyle AYNEN verir.
  Y3  SERVİS GÖVDE YAZAR: `SignalService.executeSignal` `allocations` alır ve
      dolu dağıtımda `Encodable` bir gövde (`allocations` alanı) gönderir —
      yalnız `EmptyRequestBody` ile kalmaz.
  Y4  SUNUCU OKUR (çapraz depo, worktree ÖNCE — `olay_taksonomi_guard` dersi):
      `mission.schema.ts` `executeSignalRequestSchema` `allocations` taşır ve
      `mission.controller.ts` onu `executeSignal(...)` çağrısına verir.
  Y5  YÜZEY ÇAĞIRIR: `Signal.swift` sheet'e `onExecute: { <ad> in` ile dağıtımı
      alan bir kapanış verir ve VM'e `executeSignal(allocations:` ile iletir.
Yorumlar sökülerek ölçülür (yorum kodu taklit eder).

Mutasyon kanıtı: tools/numbers/sinyal_borusu_mutasyon.py (elle koşum).
"""
import os
import re
import sys
sys.path.insert(0, str(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ortak")))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
SHEET = os.path.join(KAYNAK, "NewComponents/Sheets/ApplySignalSheet.swift")
VM = os.path.join(KAYNAK, "ViewModel/SignalViewModel.swift")
SERVIS = os.path.join(KAYNAK, "Service/BackendService/SignalService.swift")
YUZEY = os.path.join(KAYNAK, "View/Main/Signal/Signal.swift")

SUNUCU_ADAYLARI = [
    *(str(p) for p in ortak_adaylar("ev")),
]


def oku(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def sunucu_koku():
    for k in SUNUCU_ADAYLARI:
        if os.path.isfile(os.path.join(k, "src/features/mission/mission.schema.ts")):
            return k
    return None


def main() -> int:
    for p in (SHEET, VM, SERVIS, YUZEY):
        if not os.path.isfile(p):
            print("🔴 VAKUM: dosya yok — %s" % os.path.relpath(p, IOS))
            return 1
    ihlal = []

    # ── Y1 · sheet
    sh = yorumsuz(oku(SHEET))
    if not re.search(r"let onExecute:\s*\(\[String:\s*Double\]\)\s*->\s*Void", sh):
        ihlal.append("Y1 `onExecute` imzası dağıtım taşımıyor (`([String: Double]) -> Void` değil)")
    if not re.search(r"guard isValid else \{ return \}\s*\n\s*onExecute\(\s*[A-Za-z_]\w*\s*\)", sh):
        ihlal.append("Y1 'Confirm & Execute' dalı `onExecute(<dağıtım>)` ile ARGÜMAN geçirmiyor")

    # ── Y2 · VM
    vm = yorumsuz(oku(VM))
    if not re.search(r"func executeSignal\(\s*allocations:\s*\[String:\s*Double\]\?", vm):
        ihlal.append("Y2 `SignalViewModel.executeSignal` `allocations` parametresi almıyor")
    if not re.search(r"SignalService\.shared\.executeSignal\(bearerToken:\s*\w+,\s*allocations:\s*allocations\)", vm):
        ihlal.append("Y2 VM dağıtımı servise `allocations: allocations` ile geçirmiyor")

    # ── Y3 · servis
    sv = yorumsuz(oku(SERVIS))
    m = re.search(r"func executeSignal\((.*?)\)\s*->", sv, flags=re.S)
    if not m or "allocations" not in m.group(1):
        ihlal.append("Y3 `SignalService.executeSignal` `allocations` almıyor")
    govde = sv[m.end():] if m else ""
    govde = govde[:govde.find("\n    }\n") + 8] if "\n    }\n" in govde else govde
    if not re.search(r"struct ExecuteSignalRequest:\s*Encodable", sv) or "let allocations:" not in sv:
        ihlal.append("Y3 `ExecuteSignalRequest` (Encodable, `allocations` alanı) yok")
    if not re.search(r"client\.send\(\s*endpoint,\s*body:\s*body\b", govde):
        ihlal.append("Y3 execute gövdesi `client.send(endpoint, body: body …)` ile GİTMİYOR — istek hâlâ gövdesiz")

    # ── Y5 · yüzey
    yz = yorumsuz(oku(YUZEY))
    if not re.search(r"onExecute:\s*\{\s*([A-Za-z]\w*)\s+in", yz):
        ihlal.append("Y5 `Signal.swift` sheet'e dağıtım alan bir kapanış vermiyor (`onExecute: { <ad> in`)")
    else:
        ad = re.search(r"onExecute:\s*\{\s*([A-Za-z]\w*)\s+in", yz).group(1)
        if not re.search(r"executeSignal\(allocations:\s*%s\b" % re.escape(ad), yz):
            ihlal.append("Y5 kapanışın aldığı `%s` VM'e `executeSignal(allocations: %s` ile gitmiyor" % (ad, ad))

    # ── Y4 · sunucu (çapraz)
    kok = sunucu_koku()
    if kok is None:
        ihlal.append("Y4 VAKUM: sunucu deposu bulunamadı — boru sunucu ucu ÖLÇÜLEMEDİ")
    else:
        sc = yorumsuz(oku(os.path.join(kok, "src/features/mission/mission.schema.ts")))
        ct = yorumsuz(oku(os.path.join(kok, "src/features/mission/mission.controller.ts")))
        if not re.search(r"export const executeSignalRequestSchema\b[\s\S]*?allocations:", sc):
            ihlal.append("Y4 sunucu `executeSignalRequestSchema` `allocations` taşımıyor (%s)" % kok)
        if not re.search(r"executeSignal\(\s*req\.user\.uid,\s*body\?\.allocations", ct):
            ihlal.append("Y4 sunucu controller gövdedeki dağıtımı `executeSignal(...)`e vermiyor")

    if ihlal:
        print("🔴 SİNYAL BORUSU: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ SİNYAL BORUSU — sheet → VM → servis(gövde) → sunucu(şema+controller) · 5 yasa · sunucu kökü: %s"
          % (os.path.basename(kok) if kok else "-"))
    return 0


sys.exit(main())
