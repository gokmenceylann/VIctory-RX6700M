# Doğrulama ve ölçüm

## Derleme ve sentetik test

| Kontrol | Yerel sonuç |
|---|---|
| Windows workspace, tüm hedefler ve tüm özellikler | Derleme kontrolü geçti |
| Windows x64 release, Rust 1.98.1 | Derleme geçti |
| Core, formats, game, PE, pipeline ve asset policy | 122 geçti, 5 atlandı |
| Residency ve ekran uzayı ışık işlevleri | 10 geçti |
| Sentetik komut kuyruğu/fence ve bellek kopyalama | 6 geçti |
| DirectStorage, zlib ve sentetik BCPack | 18 geçti, 1 benchmark atlandı |
| Başlatıcı ve izole bağlama | Sentetik EXE eşlendi, ayrı log oluştu, yürütüm için eksik BCPack girdisi yakalandı |

Yerel doğrulama Rust 1.98.1, clang-cl ve Windows SDK ile yapıldı. Aynı kaynak
için MSVC komutları [CI iş akışında](../.github/workflows/ci.yml) yer alır.
Tam GPU replay, shader çalıştırma/stres testleri ve oyun yürütümü yapılmadı.

## Ray tracing

Doğrudan ve dolaylı dispatch yollarında BVH oluşturucu çalışmadan geri döner. Pipeline oluşturma ve diskten pipeline ısıtma aynı sınıflandırmayı kullanır. Shader çevirisi kutu kesişiminde boş çocuklar, üçgende isabet yok sonucu üretir. Kaynak analizinde bu işlemlere BVH descriptor’ı bağlanmaz. Çevirici önbellek sürümü yükseltildi. BVH rehydration sarmalayıcısı, BVH boyut kopyalama ve packed BVH yerleşim yolları ile replay komutu kaldırıldı. Bu sonuç statik kod incelemesine dayanır. Oyunun farklı sahnelerinde görsel sonuç doğrulanmadı.

## Donanım ve FPS

Yerel Windows 11 Pro 26200 sistemi RX 6700M ve Ryzen 7 5800H olarak doğrulandı. Bağımsız DXGI sorgusu tek bir ölçümde 9,96 GiB adanmış kapasite ve 9,21 GiB süreç bütçesi raporladı. Sorgu sürecinin GPU kullanımı sıfırdı. Yayın öncesi sentetik doğrulama sırasında oyun çalıştırılmadı. Yayın sonrası koşu ve görülen sorunlar [ilk oyun testi](first-playtest.md) kaydında.

## Ölçüm yöntemi

Aynı sürücü, oyun derlemesi, çözünürlük ve kayıt konumunda kısa ve kontrollü karşılaştırmalar yapın. İlk shader/cache çalıştırmasını ısınmış çalıştırmalardan ayrı tutun. Üç kısa tekrar boyunca medyan ve p95/p99 kare süresini, 100 ms üzeri kare sayısını, yerel ve paylaşımlı bütçe/kullanımı, doku beklemelerini ve varsa device-removed olayını kaydedin. Tanılama derlemesi performans ölçümünden ayrı kullanılmalıdır. Bir reset, beklenmeyen yeniden başlama veya tekrarlayan görüntü bozulması halinde ölçümü sonlandırın.

## Hata raporu

İşletim sistemi yapısını, sürücü sürümünü, konsol profilini, depo commit’ini, tekrar adımlarını ve ilgili log bölümünü yazın. Logdan kişisel yolları ve hesap verilerini çıkarın. Ekran görüntüsü, oyun dosyası, shader dökümü ve crash binary’si eklemeyin. Sürücü reseti veya yeniden başlama olduysa Windows Olay Görüntüleyici zaman damgasını ve varsa LiveKernelEvent kodunu dahil edin.
