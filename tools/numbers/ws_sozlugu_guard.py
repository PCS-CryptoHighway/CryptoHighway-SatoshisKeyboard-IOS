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
sys.path.insert(0, str(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ortak")))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RT = os.path.join(IOS, "CryptoHighway", "Service", "RealTime", "RealTimeService.swift")
SUNUCU = [str(p) for p in ortak_adaylar("ev")]


# konu → (sahibi, gerekçe). Sunucu tanıyınca Y4b bu satırı sildirir.
# 2026-09-28 (M3 · I4-A): `sk` satırı DÜŞTÜ — S4-A (`Server-m3-arcade`
# `wssOnline.ts` @ `aa2951b6`) konuyu açtı, iOS abone oluyor (`subscribeSk`).
# `sk` ana `Server/`ye birleşene dek bu nöbet `SK_SUNUCU_WORKTREE=Server-m3-arcade`
# ile koşar (IOS CLAUDE.md "Nöbetler"); ana depoya karşı Y1 dürüstçe kırmızı.
BEKLEYEN: dict = {}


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
            birlik = set(re.findall(r"'([A-Za-z]+)'", m.group(1)))
            # M3 · S4-A (2026-09-28): birlik `typeof SK_WS_KONUSU` gibi bir
            # SABİTE de atıf yapabilir (`sk.yayin.ts` › `export const
            # SK_WS_KONUSU = 'sk'`). Atıf çözülmezse konu GÖRÜNMEZ ve nöbet
            # "sunucuda yok" der — yanlış kırmızı. Sabit, sunucunun `src`
            # ağacında `NAME = '…'` satırıyla aranır; bulunamazsa VAKUM.
            for ad in re.findall(r"typeof\s+([A-Za-z_][A-Za-z0-9_]*)", m.group(1)):
                deger = sabit_degeri(os.path.join(k, "src"), ad)
                if deger is None:
                    return None, w + " (typeof %s çözülemedi)" % ad
                birlik.add(deger)
            return birlik, w
    return None, None


def sabit_degeri(src, ad):
    """`export const <ad> = '<değer>'` — sunucu `src` ağacında ilk isabet."""
    desen = re.compile(r"\b%s\s*=\s*'([A-Za-z]+)'" % re.escape(ad))
    for kok, _, dosyalar in os.walk(src):
        for d in dosyalar:
            if not d.endswith(".ts"):
                continue
            try:
                s = yorumsuz(open(os.path.join(kok, d), encoding="utf-8", errors="replace").read())
            except OSError:
                continue
            m = desen.search(s)
            if m:
                return m.group(1)
    return None


def worktree_koku():
    """`SK_SUNUCU_WORKTREE=<kardeş klasör>` → `tools/ortak/sunucu_koprusu.sh --yol`
    (ios_sozlesme_guard ile aynı tek kural). Değişken yoksa None; var ama
    çözülmüyorsa ÖLÇÜLEMEDİ — yanlış ad sessizce "ana checkout yeter"e dönmez."""
    if not os.environ.get("SK_SUNUCU_WORKTREE"):
        return None
    import subprocess
    r = subprocess.run(["bash", os.path.join(IOS, "tools", "ortak", "sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = r.stdout.strip() if r.returncode == 0 else ""
    if not yol or not os.path.isdir(os.path.join(yol, "src")):
        print("🔴 ÖLÇÜLEMEDİ: SK_SUNUCU_WORKTREE çözülemedi — %s" % ((r.stderr or r.stdout).strip() or "src yok"))
        sys.exit(1)
    return yol


def main() -> int:
    arg = sys.argv[1:]
    ust = arg[arg.index("--sunucu") + 1] if "--sunucu" in arg else worktree_koku()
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
