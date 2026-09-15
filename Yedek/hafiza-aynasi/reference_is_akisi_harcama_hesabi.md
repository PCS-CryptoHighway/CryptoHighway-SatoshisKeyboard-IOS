---
name: reference-is-akisi-harcama-hesabi
description: "Bir iş akışının harcaması ajan ajan nasıl hesaplanır; \"Error\" satırı iki ayrı şeydir (başlarken 0 token · yarıda kesilen token yakmış); F21 \"700 dolar\" hesabı 21.265"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-15T16:10:15.325Z
---

**Kaynak:** `~/.claude/projects/<proje>/<oturum>/subagents/workflows/<runId>/journal.jsonl` (started · result · failed · label · phase) + her ajanın `agent-<id>.jsonl` dökümü (assistant satırlarında `message.usage`). Aynı mesaj birden çok satıra yazılır → mesaj kimliği başına EN BÜYÜK değer alınır, toplanmaz.

**Pay dolar değildir**, fiyat oranıyla tartılır: çıktı 5 · girdi 1 · önbelleğe yazma 1,25 · önbellekten okuma 0,1.

**"Error" satırı iki ayrı şeydir** — arayüzde ikisi de boş token hücresiyle görünür:
- dökümde usage 0 + "monthly spend limit" / "out of usage credits" → token YAKMADI (başlarken çarptı);
- usage > 0 → yarıda kesildi; ölmeden önce yazdığı dosyalar Write/Edit çağrılarından çıkarılır, diskte ve git'te aranır.

**F21 ölçümü** (wf_95213b5b-0c5, 2026-09-15): 237 ajan · bitti 93 (%71,5) · düştü 116 (%9,7; 102'si 0 token) · yarıda 28 (%18,8) · kesiklerin yazdığı 135 dosyanın 125'i duruyor, 124'ü git'te. Betikler + ham raporlar: `~/.claude/plans/fazlar/kanit/f21-hesap-2026-09-15/`.

**Ekrana ulaşma dosya varlığıyla ölçülmez:** yeni dosyanın git'teki ilk kaydı hattın başlangıcından sonra mı · yeni görünümü kökten ulaşılan bir ekran çağırıyor mu · sayfaysa açan bir giriş var mı (`.vaka` VE `router.pushX()` yardımcısı). Üç vakum aynı gün yaşandı: ajanın üzerine yazdığı eski ekranı "kalemin görünümü" saymak · yalnız `.vaka` aramak · docstring'deki keşif desenini nöbet saymak.

**How to apply:** "boşa mı gitti / neye yaradı" sorusu gelince bu betikleri koş; arayüzdeki boş token hücresine ve dosya listesine güvenme. Mağaza sürümünün build'i hattın başlangıcından eskiyse o içerik oyuncuya HENÜZ ulaşmamıştır — bunu ayrıca söyle.

İlgili: [[feedback-vakum-basari]] · [[reference-magaza-canlilik-olcumu]]
