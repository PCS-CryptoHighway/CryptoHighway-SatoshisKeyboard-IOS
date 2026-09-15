#!/bin/bash
# AĞ KAPISININ BİÇİM KURALI — mutasyon sınavı
# Kural: kullanıcı adı BOŞ olamaz ve TAMAMI RAKAM olamaz.
ad_gecerli() {
  local ad="$1"
  case "$ad" in
    ''|*[!0-9]*) [ -n "$ad" ] && return 0 || return 1 ;;
    *) return 1 ;;
  esac
}
HATA=0
sina() {  # $1 değer, $2 beklenen (GECERLI/RED)
  if ad_gecerli "$1"; then g=GECERLI; else g=RED; fi
  if [ "$g" = "$2" ]; then d="✓"; else d="🔴"; HATA=1; fi
  printf "   %s %-14s → %-8s (beklenen %s)\n" "$d" "'$1'" "$g" "$2"
}
echo "── AĞ KAPISI MUTASYON SINAVI"
sina "ustareader" GECERLI      # gerçek ad
sina "501"        RED          # ÇÖZÜLMEMİŞ — bugünkü gerçek durum
sina ""           RED          # boş
sina "0"          RED          # tek haneli sayı da sayıdır
sina "u501"       GECERLI      # rakam içeren gerçek ad
sina "_www"       GECERLI      # sistem hesabı adı
[ "$HATA" = "0" ] && echo "✅ 6/6 — kapı biçimi doğru ayırıyor" || { echo "🔴 kapı yanlış"; exit 1; }
