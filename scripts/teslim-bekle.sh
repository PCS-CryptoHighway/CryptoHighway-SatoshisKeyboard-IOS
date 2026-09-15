#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# TESLİM BEKLEYİCİSİ — cihaz + ağ hazır olunca kur ve gönder (2026-09-15)
# ═══════════════════════════════════════════════════════════════════════════
#
# 🔴 NİYE VAR VE NİYE BÖYLE İNCE:
#   Bunun geçici atası (`deploy-bekle-push.sh`, job tmp'de doğmuş, kalıcı
#   değildi) cihaz tespitini KENDİ yapıyordu ve `device-deploy.sh` ile AYNI
#   kusuru taşıyordu: `$DEVICE`i (CoreDevice **identifier**) `devicectl list
#   devices`ın METİN tablosunda arıyordu; o tablo **udid** basar. Sonuç:
#   telefon 60 dakika BAĞLIYKEN "CİHAZ GELMEDİ" dedi ve hiçbir şey koşmadı.
#   (hüküm 21.245 · İKİZ EKRAN KURALI: bir yerde kapatılan kusur ikizinde yaşar)
#
#   ⇒ Bu betik cihaz tespitini YAPMAZ. `device-deploy.sh`e sorar.
#     Tespit mantığı TEK YERDE durur; ikinci bir sözlük doğmaz.
#
# 🔴 İKİNCİ DERS (hüküm 21.248): "cihaz yok" ile "ağ yok" AYNI DEĞİLDİR ve
#   ayrı raporlanır. 2026-09-15'te makinenin isim çözümleme katmanı
#   süreçlere kapandı; `git push` "No user exists for uid 501" dedi. Bu bir
#   kod kusuru değil, bir ÖLÇEMEYİŞTİR ve öyle basılır.
# ═══════════════════════════════════════════════════════════════════════════
set -u
# -----------------------------------------------------------------------------
# BU BETIGI `| tail` ILE CAGIRMA (2026-09-15 · hukum 21.256)
#
# `bash teslim-bekle.sh 40 180 | tail -40` seklinde cagrildi. Betik 40 denemede
# basarisiz oldu, KIRMIZI basti ve `exit 1` dedi — ama cagiran taraf **exit 0**
# gordu: bir boru hattinin cikis kodu SON komutundan (`tail`) gelir.
# ⇒ Aracin BASARISIZLIGI yine basarisinin seklini aldi (vakum yasasi).
#
# Dogru cagri:  bash scripts/teslim-bekle.sh 40 180
# Cikti lazimsa: bash scripts/teslim-bekle.sh 40 180 > kayit.txt 2>&1
# Boru sartsa:  set -o pipefail  (cagiran kabukta)
#
# Betik ayrica son satirinda HUKMU acikca basar; cikis koduna ek olarak
# o satir okunur.
# -----------------------------------------------------------------------------
KOK="$(cd "$(dirname "$0")/.." && pwd)"
DAL="$(git -C "$KOK" rev-parse --abbrev-ref HEAD)"
TUR="${1:-40}"        # kaç deneme
ARA="${2:-90}"        # saniye

ag_var_mi() {
  # 🔴 DOLU ALAN ≠ DOĞRU DEĞER — bu kapının İLK HÂLİ yanlıştı ve yazıldığı
  #    dakikada yakalandı: `id -un` ÇIKIŞ KODU 0 döndürüyor ama değer "501",
  #    yani adın kendisi değil sayının metni. Ad çözülmemişken kapı yeşil
  #    diyordu. Doğru sınav varlık değil BİÇİM: değer sayısal olmamalı.
  local ad
  ad="$(id -un 2>/dev/null)"
  case "$ad" in
    ''|*[!0-9]*) : ;;                 # boş değil ve sadece rakam değil → gerçek ad
    *) return 1 ;;                    # tamamı rakam → ad ÇÖZÜLMEMİŞ
  esac
  [ -n "$ad" ] || return 1
  git -C "$KOK" ls-remote --exit-code origin HEAD >/dev/null 2>&1
}

echo "ⓘ TESLİM BEKLEYİCİSİ — dal $DAL · $TUR deneme × ${ARA}s"
echo "   bekleyen kayıt: $(git -C "$KOK" rev-list --count "origin/$DAL..HEAD" 2>/dev/null || echo '?')"

# Metal araç zinciri GERÇEKTEN derliyor mu? (hüküm 21.247: dosyanın VARLIĞI
# çalıştığı anlamına gelmez — `metal` adında bir kabuk var ve "ben yokum" der)
metal_derliyor_mu() {
  local g="$KOK/CryptoHighway/NewComponents/Pulse/LivingGlass.metal"
  [ -f "$g" ] || return 0     # gölgelendirici yoksa Metal'e gerek de yok
  local o; o="$(mktemp -t chw-metal)"
  DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
    xcrun -sdk iphoneos metal -c "$g" -o "$o" >/dev/null 2>&1
  local v=1; [ -s "$o" ] && v=0
  rm -f "$o"; return $v
}

for i in $(seq 1 "$TUR"); do
  # ── 1. Cihaz: tespit TEK KAYNAKTAN, ama önce alet var mı
  KURULDU=0
  if metal_derliyor_mu; then
    if bash "$KOK/scripts/device-deploy.sh" --release 2>&1 | tail -20; then
      KURULDU=1
    fi
  else
    echo "   ⏸ Metal araç zinciri yok — build DENENMEDİ (boşuna koşmaz)."
    echo "      Bu bir 'build düştü' DEĞİL bir 'ölçülemedi'dir (hüküm 21.247)."
  fi

  # ── 2. Ağ: cihazdan AYRI sorulur, ayrı raporlanır
  if ag_var_mi; then
    if git -C "$KOK" push origin HEAD 2>&1 | tail -4; then
      git -C "$KOK" fetch origin "$DAL" -q 2>/dev/null
      KALAN=$(git -C "$KOK" rev-list --count "origin/$DAL..HEAD" 2>/dev/null)
      # VAKUM KAPISI: push NO-OP + exit 0 dönebilir (bu depoda 22 kayıt
      # böyle sessizce yerelde kalmıştı). Kanıt çıkış kodu değil SAYIDIR.
      if [ "$KALAN" = "0" ]; then
        echo "✅ GÖNDERİLDİ — bekleyen kayıt 0 (deneme $i)"
        echo "HUKUM: GONDERILDI"
        [ "$KURULDU" = "1" ] && echo "✅ Telefona da kuruldu." || echo "⚠ Telefona kurulmadı (yukarıdaki sebep)."
        exit 0
      fi
      echo "   🔴 push 'başarılı' dedi ama $KALAN kayıt HÂLÂ yerelde — sayı yalanı yakaladı."
    fi
  else
    echo "   🔴 AĞ YOK — ÖLÇEMEYİŞ, kod kusuru değil (deneme $i/$TUR)"
    echo "      kullanıcı adı çözülüyor mu: $(id -un 2>&1 | head -1)"
  fi

  sleep "$ARA"
done

echo "🔴 $TUR denemede olmadı. Bu bir 'gönderilecek bir şey yoktu' DEĞİLDİR."
echo "   Bekleyen kayıt: $(git -C "$KOK" rev-list --count "origin/$DAL..HEAD" 2>/dev/null)"
echo "   Reader'ın terminalinden tek satır çalışır:"
echo "     git -C $KOK push origin HEAD"
# HUKUM SATIRI — cikis kodu boru hattinda yutulabilir, bu satir yutulmaz.
echo "HUKUM: GONDERILEMEDI"
exit 1
