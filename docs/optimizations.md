# Kaynak incelemesi ve entegrasyon kararları

Kaynak işaretçileri, 2 Aralık 2026. Entegre edilen GPL uyumlu değişikliklerde upstream atıfları ve lisans metni korunur.

| Kaynak ve dosya | RX 6700M için değerlendirme | Karar |
|---|---|---|
| [jaxe](https://github.com/eikkapine/jaxe/commit/8a1a3ca93158290dfc18da27c61218186b3d0b09), `crates/jaxe-gpu/src/{residency,resource,host}.rs`, shader cache, upload, descriptor ve pipeline altyapısı | WDDM bütçesi, fence sonrası kaynak saklama, kademeli doku yükleme ve shader çevirisi için mevcut altyapı. | Temel alındı. Yerleşim ve senkronizasyon sözleşmeleri korundu. |
| [jaxe #124](https://github.com/eikkapine/jaxe/pull/124), who-else123, `crates/jaxe-gpu/src/host.rs` | Worker başlar başlamaz yayımlanmamış OnceLock’u okuyup çıkabiliyordu. Arka planda idle trim ve fence sonrası serbest bırakma kesilebiliyordu. | Düşük entegrasyon maliyetli GPL düzeltmesi alındı. Gerçek yük altında etkisi ölçülmedi. |
| [mandy #2952](https://github.com/ProjectLeonida/mandy/pull/2952), goof787lord, `d3d12/crates/leonida-gpu/src/list.rs` | Gönderimde küçük vektör büyütmelerini azaltır. Maliyet CPU tahsisiyle sınırlı. | GPL yaklaşımı jaxe listesine uyarlandı. İlk tahsis 32 girdiyle sınırlı. |
| [mandy #2951](https://github.com/ProjectLeonida/mandy/pull/2951), `d3d12/crates/leonida-gpu/src/residency.rs` | Etkin eşiklerle baskı telemetrisi karşılaştırıldı. Mandy’nin DirectStorage ve Linux/Vulkan yolları farklı. | Mevcut jaxe bellek bütçesi günlükleri kullanıldı. Harici kod alınmadı. |
| [Leila](https://github.com/tshadofr/Leila), `engine/patches/0006-…`, `0011-…`, `0022-…` | PSO cache durum imzaları, RDNA2 float semantiği ve 8 GB kartta doku görünürlüğü. Dalın tabanı `9300875`. Float, renk ve descriptor değişiklikleri sahne doğrulaması gerektirir. | Paketten kod alınmadı. Jaxe mevcut cache ve GPU bütçe altyapısı kullanıldı. |
| [VICL](https://github.com/iLucasRT/VICL) | Arama görünümü C++ uyumluluk katmanı gösterdi. Git ve GitHub API kaynak ağacını sunmadı. | Dosya, lisans ve yama doğrulanamadığı için aktarım yapılmadı. |
| [bymsec/victory-rx580 v0.2.6](https://github.com/bymsec/victory-rx580/releases/tag/v0.2.6), `resource.rs`, `pool.rs`, `descriptor/host.rs`, `ledger.rs` | Hard VRAM margin/sparse-pool draining ve AMD descriptor yaşam döngüsü düzeltmesi içeriyor. 4 GB profili RX 6700M'ye uygun değil. | Kod doğrudan alınmadı. Safe view-drop ilk aday; [ayrıntılı RDNA2 denetimi](rx580-v0.2.6-rdna2-audit.md). |\n| [victory-rx580 `4ff8206`](https://github.com/bymsec/victory-rx580/commit/4ff8206e1c26168161bd7a1203d75e7b6bf166d4), `crates/victory-gpu/src/{host,texback}.rs` ve `ed4af0b8` (**v0.2.6 sonrası main**) | RX 580 mesh fallback’i RDNA2’ye gereksiz. Paralel readback ve descriptor free, fence ve span ayrıklığı varsayımlarına bağlı. | Aktarılmadı. [Bağlantılı ITzNomadic değişikliği](https://github.com/ITzNomadic/VIctory/commit/ce8f46eb) de farklı kart ve çoklu uçuş kullanıyor. |
| [VIctory-xmem #109](https://github.com/lobomfz/VIctory-xmem/pull/109), [#110](https://github.com/lobomfz/VIctory-xmem/pull/110) ve [#106](https://github.com/lobomfz/VIctory-xmem/pull/106), `shadow.rs` ve `dstorage.rs` | Yerleşim geçmişi ile canlı kaynak boyutunu ayırma, küçük device-local blokları birleştirme ve dosya yeniden önden okuma. Aliasing, fence ve NVMe/SATA davranışının birlikte doğrulanması gerekir. | Mevcut jaxe yolları korundu. Elde iz yokken yamalar etkinleştirilmedi. |
| [ReVIctory `30f351d`](https://github.com/ReTerryDavis/ReVIctory/commit/30f351de58f5922bde62506d169b1ce16e09886e), `crates/victory-gpu/src/vram.rs` | DXGI rezervasyonu süreç bütçesini artırmaz. 9070 XT ve RT değişikliklerinin kapsamı farklı. | Rezervasyon ve kart hileleri aktarılmadı. |
| [Microsoft WDDM residency](https://learn.microsoft.com/en-us/windows/win32/direct3d12/residency) ve [AMD RDNA Performance Guide](https://gpuopen.com/learn/rdna-performance-guide/) | Fiziksel kapasiteden bağımsız dinamik bütçe ve submission/barrier maliyetleri. | Canlı yerel headroom ile sınırlı prefetch eklendi. Mevcut fence, barrier ve descriptor emeklilik sırası korundu. |

## Bellek ve CPU politikası

`draw.rs` her prefetch geçişinin mevcut DXGI örneğini kullanır. İsteğe bağlı bayt sınırı, `Budget - Budget/16 - CurrentUsage` değerinin sıfır altına düşmeyecek biçimidir. Ölçüm yoksa geçişe en çok 16 MiB ek izin verilir. Mevcut frame, ön yükleme, commit ve yerleştirme limitlerinden en düşüğü geçerlidir. Zorunlu bake’ler ve doğrudan istenen işler ek prefetch kesintisine tabi değildir. Alttaki kaynak tahsis kontrolleri bu işlerde de çalışır. Bu başlatma politikası WDDM’nin zamanla değişen bütçesine karşı yumuşak bir sınırdır. Tek tahsis ve DXGI muhasebe gecikmesi geçici aşım yaratabilir.

5800H profili dört pipeline worker ve tek GPU uçuşu ile başlar. Normal yardımcı izlek önceliği ve tek uçuş, iş hazırlama ve kaynak kullanımını sınırlamak için seçildi. Maliyet yük altında daha az CPU–GPU örtüşmesi olabilir. Başlatıcıya ikinci bir preset eklenmedi. Deneysel jaxe ayarları ancak elle seçilen ayrı süreçlerde kullanılmalıdır.

[Microsoft fence tabanlı kaynak yönetimi](https://learn.microsoft.com/en-us/windows/win32/direct3d12/fence-based-resource-management) upload ve readback havuzları için referanstır. Bir sonraki aday, queue fence’leriyle ilişkilendirilmiş sahiplik izleriyle upload/readback ve descriptor geri kazanımını ölçmektir. [Microsoft DirectStorage](https://learn.microsoft.com/en-us/gaming/gdk/docs/features/console/storage/directstorage/directstorage-overview) yeni bir bağımlılık olarak eklenmedi. Mevcut zlib ve BCPack isteklerinin tamamlama ve hata bildirim sırası korundu.

## Kaynak yaşam döngüsü ve önbellek

Mevcut upload/readback blokları ve GPU’nun gördüğü descriptor’lar fence
sonrası emekliye ayrılır. Tahsis sınırı tek başına yaşam döngüsünü değiştirmez.
Yeni bir heap veya barrier stratejisi seçmeden önce GPU zaman çizelgesi ve
descriptor yeniden kullanımını ölçmek gerekir.
[Microsoft D3D12 kaynak bağlama](https://learn.microsoft.com/en-us/windows/win32/direct3d12/resource-binding-flow-of-control)

Shader cache, çevirici sürümü ve ayarlarıyla anahtarlanır. D3D12 pipeline
kütüphanesinin sürücü/adapter uyumluluğu mevcut akışta korunur. Bu fork için
ayrı cache dizini kullanılır ve BVH miss değişikliği çevirici sürümünü artırır.
[Microsoft D3D12 pipeline library](https://learn.microsoft.com/en-us/windows/win32/api/d3d12/nf-d3d12-id3d12device1-createpipelinelibrary)

İzlek önceliği değişikliklerini iş yükünü temsil eden ETW zaman çizelgesiyle
karşılaştırın. Başlatıcı işletim sistemi zamanlayıcısının normal yardımcı izlek
önceliğini kullanır ve süreç sınıfını veya çekirdek yakınlığını ayarlamaz.
[Microsoft scheduling priorities](https://learn.microsoft.com/en-us/windows/win32/procthread/scheduling-priorities)
[Microsoft priority inversion](https://learn.microsoft.com/en-us/windows/win32/procthread/priority-inversion)
