# İlk RX 6700M oyun içi testi — 2 Aralık 2026

Windows 11, Ryzen 7 5800H, RX 6700M ve 32 GB RAM. Kaynak sürümü
`v0.1.0-preview.1`. Test penceresi açıldı ve çalışma günlüğü en az 1652.
kareye ulaştı. Sonraki kontrolde pencere yanıt vermiyordu. Karşılaştırılabilir
FPS veya kare süresi ölçümü elde edilmedi.

## Bulgular

- DirectStorage, BCPack tablosunu boyut uyuşmazlığı nedeniyle reddetti.
  Seçilen dosya 8.192 bayttı. Ayrıştırıcının beklediği biçimin boyutu
  77.982 bayt. BCPack istekleri başarısız olduğu için bu koşu doku doğrulaması
  için kullanılamaz.
- Windows commit baş boşluğu, günlüğün bir noktasında yaklaşık 300 MiB’ye
  kadar düştü. Sonraki canlı örnekte 46,28 GiB sınırın 44,55 GiB’si
  kullanılıyordu. Bu değerler sistem commit muhasebesine aittir. Ayrı DXGI
  doku ön yükleme denetimi de sonraki karelerde kartta yer olmadığını bildirdi.
- `0x1c8` ve `0x218` pipeline oluşturma slotları tabanda uygulanmamış.
  Günlük ayrıca eksik host pipeline nedeniyle atlanan dispatch’ler içeriyor.
  Bu slotların görüntüye etkisi ayrı bir koşuda ölçülmeli.
- İlk koşuda shader ön ısıtması uygulanmadı. Bu etkenin etkisi ayrı bir
  testle ölçülmeli. Alınan günlükte sürücü reseti doğrulayacak kayıt bulunmadı.

## Başlatıcı düzeltmesi ve tekrar koşusu

Oyunu yürütmeden önce BCPack dosya boyutu kontrol ediliyor. Grafik dosya
seçici, geçerli girdilerle önce dört işçiyle `jaxe shaders` komutunu çalıştırır
ve sonra oyunu açar. Shader çevirileri oyunun da kullandığı ayrı önbelleğe
yazılır. Bu adım sürücünün bütün PSO’larını önceden derlemez. Uygun tabloyla
aynı sahnede ikinci bir kontrollü koşu yapılarak doku akışı ve commit seyri
karşılaştırılabilir. Ham oyun günlüğü, yolları ve bellek adresleri paylaşılmadı.
