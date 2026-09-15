---
name: kapi-kanit-imha-etmez
description: "Bir kapı (test gate, nöbet, damga) kırmızı yanınca SEBEBİ basmıyor ve logu/JSON'u eziyorsa \"kararsız\" hükmü bile ölçülemez; boş catch her hatayı tek kılığa sokar; \"süreç öldü\" ≠ \"süit koşmadı\""
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-04T23:42:23.255Z
---

**Kural:** Kapı kanıt imha edemez. Her kapı koşusu (1) kırmızının SEBEBİNİ basar (hangi süit, hangi şekil: koşamadı / kurulumda düştü / iddia düştü), (2) ham çıktısını tarihli, ezilmeyen bir yere bırakır (`reports/test-gate/<zaman>-<HEAD>/`), (3) süreç ölümünü (sinyal ≥128, "Abort trap", "Reached heap limit") test sonucundan AYRI hükme bağlar. Boş `catch {}` yasak: hata sınıflanır (yarış / şema / bağlantı), her sınıfın kendi ilacı vardır.

**Why:** 2026-09-04'te deploy kapısı iki kez kırmızı yandı; ikisinde de neden okunamadı (log `>` ile eziliyor, JSON `trap rm` ile siliniyor, hüküm yalnız süit adı basıyordu). Biri heap OOM'du ve testlerin hepsi koşmuştu (kapı "hiç koşmamış olabilir" dedi, ben süit aradım); diğeri `catch {}` içinde yutulan bir TRUNCATE hatasıydı ve "Command failed" kılığındaydı. Çökme raporları makinede dört kez yazılmış, deftere hiç girmemişti. Damga aleti de aynı sınıftaydı: defter commit'ini kod commit'i sayıp kendini kızartıyordu.

**How to apply:** Yeni bir kapı yazarken ya da kararsız bir kapıyla karşılaşınca önce sor: "Bu kapı düştüğünde bana NE söylüyor ve o söylediği yarın da okunabilir mi?" Cevap "sayı" ise kapı ölçmüyor, sayıyor. Hüküm mantığını ayrı dosyaya taşı (sınanabilir + mutasyon), sahte girdiyle selftest yaz, `~/Library/Logs/DiagnosticReports/node-*.ips` gibi makinenin tuttuğu kanıtı kanıt dizinine kopyala. Çürütme paneli iki iddiayı düşürdü: mekanizma kanıtı ≠ olay kanıtı (yetim jest bağı) ve "hangi sunucuya bağlanıyorum" ölçülmeden yapılan düzeltme vakumdur (test DB docker değil Homebrew'di). Bkz. [[vakum-basari]], [[flaky-test-is-signal]], [[mutasyon-yesil-kalirsa]].
