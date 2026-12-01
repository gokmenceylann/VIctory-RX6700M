# Değişiklik geçmişi

## Geliştirme dalı

- BCPack tablosu isteğe bağlı. Tablosuz başlatma ve shader hazırlığı destekleniyor.

- Grafik dosya seçici ve açılış öncesi shader önbelleği hazırlığı.
- Oyun açılmadan BCPack tablo boyutu kontrolü ve [ilk oyun testi kaydı](docs/first-playtest.md).

## 0.1.0-preview.1 — 2 Aralık 2026

- RX 6700M için süreç bazında WDDM yerel bütçesini kullanan doku ön yükleme sınırı.
- Lisans kapsamı dışındaki BCPack verilerini harici girdi olarak yükleyen kaynak derlemesi.
- BVH oluşturma ve kesişim yürütümü devre dışı. Ekran uzayı aydınlatma yaklaşımı korunuyor.
- D3D12 gönderim dizilerinde sınırlı ön tahsis ve iki bellek geri kazanım worker’ında yarış düzeltmesi.
- Ayrı önbellek, kayıt, log ve başlatma profili. Sentetik Windows doğrulaması.

## Başlangıç etiketi

`baseline-jaxe-8a1a3ca` upstream kaynak anlık görüntüsünü ve dağıtılabilir BCPack giriş uyarlamasını içerir. Bu etiket RX 6700M önizleme ayarlarından önceki kod karşılaştırması için saklanır.
