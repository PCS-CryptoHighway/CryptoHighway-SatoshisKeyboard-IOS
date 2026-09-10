#!/usr/bin/env python3
"""
WS SÖZLÜĞÜ NÖBETİ — telefonun abone olduğu her konu sunucunun sözlüğünde VAR (19.1 · D.1, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
D.1 (2026-08-27): RN `pnl`/`positions` istiyordu, sunucu `pcs`/`activeMissions`
tanıyordu — abonelik SESSİZCE atlanıyordu (sunucu bilinmeyen konuyu yok sayar,
istemci "abone oldum" sanır). iOS o gün de tutarlıydı; RN kaynak DEĞİL (T9).
Ama tutarlılık bir ANLIK GÖRÜNTÜYDÜ, nöbeti yoktu: sunucu bir konuyu yeniden
adlandırsa iOS sessizce sağır kalırdı — PnL/equity akışı da dahil (para yolu).

═══ YASALAR (çapraz depo, worktree ÖNCE) ═════════════════════════════════════
  Y1  iOS `RealTimeService.swift` içindeki `enum Topic: String` HER case'i sunucu
      `wssOnline.ts` `subscriptions?: Set<'…' | '…'>` birliğinde var.
  Y2  VAKUM: sunucu birliği < 4 ya da iOS enum'u < 3 case → ölçüm yok.
  Y3  `enum Topic: String` bulunamazsa → VAKUM (yeniden adlandırma sessiz kalamaz).
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RT = os.path.join(IOS, "CryptoHighway", "Service", "RealTime", "RealTimeService.swift")
SUNUCU = [os.path.expanduser("~/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0"),
          os.path.expanduser("~/Documents/CryptoH1/CryptoHighwayServer")]


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def sunucu_birligi(yol_ust=None):
    for k in ([yol_ust] if yol_ust else SUNUCU):
        if not k:
            continue
        w = os.path.join(k, "src", "sockets", "wssOnline.ts")
        if os.path.isfile(w):
            s = yorumsuz(open(w, encoding="utf-8", errors="replace").read())
            m = re.search(r"subscriptions\?:\s*Set<([^>]+)>", s)
            if not m:
                return None, w
            return set(re.findall(r"'([A-Za-z]+)'", m.group(1))), w
    return None, None


def main() -> int:
    arg = sys.argv[1:]
    ust = arg[arg.index("--sunucu") + 1] if "--sunucu" in arg else None
    birlik, w = sunucu_birligi(ust)
    if birlik is None:
        print("🔴 VAKUM: sunucu `subscriptions?: Set<…>` birliği okunamadı (%s)" % (w or "depo yok")); return 1
    if len(birlik) < 4:
        print("🔴 VAKUM: sunucu birliği %d konu (≥4 beklenir) — tarayıcı bozuk" % len(birlik)); return 1
    if not os.path.isfile(RT):
        print("🔴 VAKUM: RealTimeService.swift yok"); return 1
    s = yorumsuz(open(RT, encoding="utf-8").read())
    m = re.search(r"enum Topic\s*:\s*String[^{]*\{(.*?)\n\}", s, flags=re.S)
    if not m:
        print("🔴 VAKUM: `enum Topic: String` bulunamadı — konu sözlüğü yeniden adlandırılmış olabilir (Y3)"); return 1
    ios = set(re.findall(r"^\s*case\s+(\w+)", m.group(1), flags=re.M))
    if len(ios) < 3:
        print("🔴 VAKUM: iOS Topic enum'u %d case (≥3 beklenir)" % len(ios)); return 1
    eksik = sorted(ios - birlik)
    if eksik:
        print("🔴 WS SÖZLÜĞÜ: iOS'un abone olduğu %d konu sunucuda YOK — abonelik sessizce atlanır: %s" % (len(eksik), " ".join(eksik)))
        for e in eksik:
            print("   ✕ Y1 `%s` sunucu birliğinde yok (%s)" % (e, sorted(birlik)))
        return 1
    print("✅ WS SÖZLÜĞÜ — iOS %d konu ⊆ sunucu %d konu (%s) · kök %s"
          % (len(ios), len(birlik), " ".join(sorted(ios)), os.path.basename(os.path.dirname(os.path.dirname(os.path.dirname(w))))))
    return 0


sys.exit(main())
