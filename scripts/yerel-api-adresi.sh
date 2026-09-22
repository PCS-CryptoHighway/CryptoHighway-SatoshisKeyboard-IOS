#!/bin/bash
# YEREL API ADRESİ — 2.0 TestFlight'ın bakacağı yerel sunucu (orkestra 2026-09-23:
# "2.0 TestFlight derlemesi BU MAC'TEKİ YEREL SUNUCUYA bakar").
#
# Mac'in o anki LAN IP'sini okur ve `http://<IP>:3000` basar. Bonjour adı
# (`….local`) BİLEREK kullanılmaz: makine adı ikiliye girer (anonimlik).
# ⚠ IP ağa göre değişir: başka Wi-Fi'da ya da DHCP yenilenince derleme eski
#   adrese bakar ⇒ o gün yeniden derlenir. Kalıcı çözüm staging (plan §0.3 (4)).
# Kullanım: SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) bash scripts/testflight.sh
set -u
for arayuz in en0 en1; do
  ip=$(ipconfig getifaddr "$arayuz" 2>/dev/null) || true
  if [ -n "${ip:-}" ]; then echo "http://$ip:${SK_YEREL_PORT:-3000}"; exit 0; fi
done
echo "🔴 LAN IP bulunamadı (en0/en1) — Mac Wi-Fi'a bağlı mı?" >&2
exit 1
