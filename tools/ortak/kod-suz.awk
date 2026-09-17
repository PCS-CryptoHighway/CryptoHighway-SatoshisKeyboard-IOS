# KOD SÜZGECİ — üç-tırnaklı blokları (docstring) atar.
#
# ═══ NİYE AYRI DOSYA (2026-09-17 · hüküm 21.285) ════════════════════════════
# Bu süzgeç `tools/nobetler.sh` içinde gömülü bir heredoc olarak yaşıyordu ve
# yalnız KOŞUCU onu kullanıyordu. `scripts/testflight.sh` ise nöbet sayısını
# BAĞIMSIZ ölçüyor (çapraz sayım: koşucunun kendi raporuna güvenilmez) ama ham
# `grep` yapıyordu — docstring'i süzmüyordu. Sonuç: koşucu 332, kapı 344 saydı
# ve arşiv "12 nöbet atlandı" diye DURDU. Ölçüldü: 344 ham − 12 `*_mutasyon.py`
# = 332; o 12 dosya deseni yalnız KÜNYESİNDE anıyor.
#
# Bu, aynı kusurun ALTINCI ısırığıydı: keşif deseni 2026-09-11'de `#` yorumları
# için inceltildi, 2026-09-12'de docstring için inceltildi — ve her inceltme
# yalnız koşucuya işlendi. İki araç aynı soruyu sorduğunu SANIYORDU.
#
# ⚠ ÇÖZÜM İKİZ SÖZLÜK DEĞİL TEK KAYNAK: süzgeç buraya çıkarıldı; koşucu da
# kapı da AYNI dosyayı okur. Kopyalamak yedinci ısırığı hazırlardı
# ([[feedback_hatirlamak_mekanizma_degil]] — kural, hatırlanmaya bağlıysa
# kural değildir).
#
# DAVRANIŞ: satırdaki üç-tırnak sayısı TEK ise blok durumu değişir; ÇİFT ise
# (tek satırlık docstring) değişmez ve o satır da atılır.
BEGIN { icerde = 0 }
{
  satir = $0
  n = gsub(/"""/, "x", satir)
  m = gsub(/\x27\x27\x27/, "x", satir)
  toplam = n + m
  if (icerde) { if (toplam % 2 == 1) icerde = 0; next }
  if (toplam % 2 == 1) { icerde = 1; next }
  if (toplam >= 2) next
  print
}
