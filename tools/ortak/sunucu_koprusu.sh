#!/usr/bin/env bash
#
# SUNUCU KÖPRÜSÜ — nöbetlerin sunucu deposunu BULMASINI sağlar.
# (2026-09-20, M1-A4 turunda doğdu)
#
# ═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
# Nöbet filosunun 26'sı sunucu deposuna ESKİ AJANIN EV DİZİNİYLE bakıyordu
# (`/Users/<eski kullanıcı>/Documents/CryptoH1/CryptoHighwayServer`). Yeni
# makinede o yol başka bir kullanıcıya ait: okuma PermissionError veriyordu ve
# nöbet "kırmızı" düşüyordu — yani "ihlal var" ile "bakamadım" AYNI ŞEKLE
# sahipti. Yollar `Path.home()` ile portatif yapıldı (M1-A4); geriye deponun
# BEKLENEN ADLARLA görünmesi kaldı. Bu betik o adları kurar.
#
# Beklenen üç ad (hepsi aynı depoyu gösterir: <kök>/Server):
#   <kök>/CryptoHighwayServer                  → Server
#   <kök>/CryptoH1/CryptoHighwayServer         → ../Server
#   ~/Documents/CryptoH1/CryptoHighwayServer   → <kök>/Server
#
# ═══ NEDEN SYMLINK, NEDEN KOPYA DEĞİL ════════════════════════════════════════
# Kopya iki gerçeklik demektir: sunucu değişir, nöbet eski kopyayı ölçer ve
# yeşil der. Symlink tek gerçeklik bırakır.
#
# Kullanım:  bash tools/ortak/sunucu_koprusu.sh
# Çıkış   :  üç ad da doğru hedefi gösteriyorsa 0; aksi 1.

set -uo pipefail

IOS_KOK="$(cd "$(dirname "$0")/../.." && pwd -P)"
KOK="$(dirname "$IOS_KOK")"
SUNUCU="$KOK/Server"

# ═══ `--yol` · SUNUCU WORKTREE'Sİ (2026-09-25, KAYNAK İZİ turu) ═══════════════
# Bir iOS dalı, sunucu dalıyla PARALEL yürüyebilir (ör. `sk-kaynak` ↔
# `../Server-kaynak`). O dalın nöbeti sunucunun YENİ alanını ancak o
# worktree'de bulur; ana `Server` checkout'u henüz bilmez. Bu kip hiçbir
# symlink'e DOKUNMAZ (öteki oturumların köprüsü sabit kalır) — yalnız
# nöbetlerin okuyacağı sunucu kökünü basar:
#   bash tools/ortak/sunucu_koprusu.sh --yol            → <kök>/Server
#   SK_SUNUCU_WORKTREE=Server-kaynak bash … --yol       → <kök>/Server-kaynak
# Değer yalnız KARDEŞ klasör adıdır: yol ayırıcısı, `.`/`..` reddedilir; depoya
# mutlak ev yolu yazılmaz. Hedef bir git çalışma kopyası değilse KIRMIZI (1):
# "sunucu yok" ile "sunucu temiz" aynı şekle giremez.
if [ "${1:-}" = "--yol" ]; then
  ad="${SK_SUNUCU_WORKTREE:-Server}"
  case "$ad" in
    ""|.|..|*/*) echo "🔴 SK_SUNUCU_WORKTREE yalnız kardeş klasör adı olabilir: '$ad'" >&2; exit 1 ;;
  esac
  hedef="$KOK/$ad"
  if [ ! -e "$hedef/.git" ]; then
    echo "🔴 sunucu çalışma kopyası yok: $ad" >&2
    exit 1
  fi
  echo "$hedef"
  exit 0
fi

if [ ! -d "$IOS_KOK/.git" ]; then
  echo "🔴 DURDU: $IOS_KOK bir git deposu değil."
  exit 1
fi

if [ ! -d "$SUNUCU/.git" ]; then
  echo "🔴 DURDU: $SUNUCU bir git deposu değil — köprü kurulacak bir sunucu yok."
  exit 1
fi

# ── Gerçek dizini EZMEZ: symlink olmayan bir şey varsa dokunmaz, söyler.
bagla () {
  local hedef="$1" kaynak="$2"
  if [ -e "$hedef" ] && [ ! -L "$hedef" ]; then
    echo "🔴 DURDU: $hedef var ve symlink DEĞİL — ezilmedi."
    return 1
  fi
  mkdir -p "$(dirname "$hedef")"
  ln -sfn "$kaynak" "$hedef"
  # `ln`in çıkış 0'ı kanıt değildir: sarkan link de 0'dır. Hedef ÇÖZÜLÜYOR mu?
  if [ ! -d "$hedef/.git" ]; then
    echo "🔴 VAKUM: $hedef kuruldu ama sunucu deposuna çözülmüyor."
    return 1
  fi
  echo "✅ $hedef → $kaynak"
  return 0
}

HATA=0
bagla "$KOK/CryptoHighwayServer"                 "Server"     || HATA=1
bagla "$KOK/CryptoH1/CryptoHighwayServer"        "../Server"  || HATA=1
bagla "$HOME/Documents/CryptoH1/CryptoHighwayServer" "$SUNUCU" || HATA=1
# Sunucunun nöbetleri de iOS deposunu ESKİ ADIYLA arıyor (aynı hastalık, ters yön).
bagla "$KOK/CryptoHighwayIOS"              "IOS"        || HATA=1
bagla "$HOME/Documents/CryptoHighwayIOS"   "$IOS_KOK"   || HATA=1
# Server'ın android park kapısı RN kökünü arıyor. DİKKAT: bizim 2.0 çatalımıza
# DEĞİL, kilitli referansa bağlanır — park kaydı "Android'e dokunulmadı" der ve
# onu kanıtlayan ağaç 1.3'ün ağacıdır (HEAD 7314db02be88, park tabanıyla birebir).
# Çatalımız gösterilseydi kendi defter commit'imiz mührü kırardı: kapı doğru
# söylemiş olurdu ama yanlış ağaca bakarak.
RN_REF="$HOME/Desktop/ch-repos/CryptoHighwayRN"
if [ -d "$RN_REF/.git" ]; then
  bagla "$HOME/Documents/CryptoH1/CryptoHighwayRN" "$RN_REF" || HATA=1
else
  echo "🔴 DURDU: kilitli RN referansı yok ($RN_REF) — park kapısı ölçemez."
  HATA=1
fi

[ "$HATA" -eq 0 ] && echo "   Nöbetler sunucuyu üç adın hepsinden bulur."
exit "$HATA"
