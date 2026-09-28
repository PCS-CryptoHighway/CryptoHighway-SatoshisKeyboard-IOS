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
  Y4  BEKLEYEN KONU (dar, gerekçeli, KENDİLİĞİNDEN KAPANAN istisna — 2026-09-28,
      M3 I4-K): sözleşmesi yazılmış ama sunucu tarafı henüz birleşmemiş konu
      iOS enum'unda durabilir, ANCAK (a) iOS'ta hiçbir yerde abone olunmaz
      (`.konu` bir `topics:` dizisine girmez) — girerse abonelik sessizce
      atlanır, KIRMIZI; (b) sunucu konuyu tanıdığı gün istisna BAYAT sayılır
      ve KIRMIZI yanar: satır BEKLEYEN'den silinir, Y1 kuralı geri döner.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RT = os.path.join(IOS, "CryptoHighway", "Service", "RealTime", "RealTimeService.swift")
SUNUCU = [os.path.expanduser("~/Documents/CryptoH1/CryptoHighwayServer"),
          os.path.expanduser("~/Documents/CryptoH1/CryptoHighwayServer")]


# konu → (sahibi, gerekçe). Sunucu tanıyınca Y4b bu satırı sildirir.
BEKLEYEN = {
    "sk": "S4-A (Server `sk-m3-arcade`) `wssOnline.ts` 'sk' konusunu açar — M3-MIMARI-NOTU §4.3",
}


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
    bayat = sorted(k for k in BEKLEYEN if k in birlik)
    if bayat:
        print("🔴 WS SÖZLÜĞÜ Y4b: bekleyen istisna BAYAT — sunucu artık tanıyor: %s → BEKLEYEN'den sil" % " ".join(bayat))
        return 1
    abone = []
    for k in sorted(set(BEKLEYEN) & ios):
        if re.search(r"topics:\s*\[[^\]]*\.%s\b" % re.escape(k), s):
            abone.append(k)
    if abone:
        print("🔴 WS SÖZLÜĞÜ Y4a: sunucusu olmayan bekleyen konuya ABONE olunuyor (sessizce atlanır): %s" % " ".join(abone))
        return 1
    bekleyen = sorted(set(BEKLEYEN) & ios - birlik)
    for k in bekleyen:
        print("   ⚠ Y4 bekleyen konu `%s` — abone olunmuyor; %s" % (k, BEKLEYEN[k]))
    eksik = sorted(ios - birlik - set(BEKLEYEN))
    if eksik:
        print("🔴 WS SÖZLÜĞÜ: iOS'un abone olduğu %d konu sunucuda YOK — abonelik sessizce atlanır: %s" % (len(eksik), " ".join(eksik)))
        for e in eksik:
            print("   ✕ Y1 `%s` sunucu birliğinde yok (%s)" % (e, sorted(birlik)))
        return 1
    print("✅ WS SÖZLÜĞÜ — iOS %d konu ⊆ sunucu %d konu (%s)%s · kök %s"
          % (len(ios - set(bekleyen)), len(birlik), " ".join(sorted(ios - set(bekleyen))),
             (" + %d bekleyen (%s)" % (len(bekleyen), " ".join(bekleyen))) if bekleyen else "",
             os.path.basename(os.path.dirname(os.path.dirname(os.path.dirname(w))))))
    return 0


sys.exit(main())
