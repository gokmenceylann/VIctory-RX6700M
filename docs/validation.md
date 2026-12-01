# Doğrulama ve ölçüm

## Derleme ve sentetik test

Windows doğrulaması Asset Policy kontrolünü, workspace’in bütün hedef ve özelliklerini derleme kontrolünden geçirmeyi, release derlemesini ve donanım yükü oluşturmayan sentetik testleri kapsar. Kullanılan komutlar [CI iş akışında](../.github/workflows/ci.yml) bulunur. Tam GPU replay, shader’ın fiziksel kartta yürütüldüğü testler ve donanım stres testleri bu doğrulama akışının dışındadır.

## Ray tracing

Doğrudan ve dolaylı dispatch yollarında BVH oluşturucu çalışmadan geri döner. Pipeline oluşturma ve diskten pipeline ısıtma aynı sınıflandırmayı kullanır. Shader çevirisi kutu kesişiminde boş çocuklar, üçgende isabet yok sonucu üretir. Kaynak analizinde bu işlemlere BVH descriptor’ı bağlanmaz. Çevirici önbellek sürümü yükseltildi. BVH rehydration sarmalayıcısı, BVH boyut kopyalama ve packed BVH yerleşim yolları ile replay komutu kaldırıldı. Bu sonuç statik kod incelemesine dayanır. Oyunun farklı sahnelerinde görsel sonuç doğrulanmadı.

## Donanım ve FPS

Yerel Windows 11 Pro 26200 sistemi RX 6700M ve Ryzen 7 5800H olarak doğrulandı. Bağımsız DXGI sorgusu tek bir ölçümde 9,96 GiB adanmış kapasite ve 9,21 GiB süreç bütçesi raporladı. Sorgu sürecinin GPU kullanımı sıfırdı. Oyun çalıştırılmadı. Oyun içi FPS, VRAM kullanımı, doku doğruluğu ve yeniden başlama sıklığı ölçülmedi.

## Ölçüm yöntemi

Aynı sürücü, oyun derlemesi, çözünürlük ve kayıt konumunda kısa ve kontrollü karşılaştırmalar yapın. İlk shader/cache çalıştırmasını ısınmış çalıştırmalardan ayrı tutun. Üç kısa tekrar boyunca medyan ve p95/p99 kare süresini, 100 ms üzeri kare sayısını, yerel ve paylaşımlı bütçe/kullanımı, doku beklemelerini ve varsa device-removed olayını kaydedin. Tanılama derlemesi performans ölçümünden ayrı kullanılmalıdır. Bir reset, beklenmeyen yeniden başlama veya tekrarlayan görüntü bozulması halinde ölçümü sonlandırın.

## Hata raporu

İşletim sistemi yapısını, sürücü sürümünü, konsol profilini, depo commit’ini, tekrar adımlarını ve ilgili log bölümünü yazın. Logdan kişisel yolları ve hesap verilerini çıkarın. Ekran görüntüsü, oyun dosyası, shader dökümü ve crash binary’si eklemeyin. Sürücü reseti veya yeniden başlama olduysa Windows Olay Görüntüleyici zaman damgasını ve varsa LiveKernelEvent kodunu dahil edin.
