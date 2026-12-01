# VIctory-RX6700M

Windows 11 için Xbox Series uyumluluk katmanı. Hedef yapı AMD Radeon RX 6700M (RDNA2, 10 GB fiziksel VRAM), AMD Ryzen 7 5800H (Zen 3, 8 çekirdek ve 16 izlek) ve 32 GB DDR4-3200. İlk önizleme GTA VI Xbox Series dosyalarının kullanıcıya ait ayrı bir kopyasıyla denenmek üzere hazırlanmıştır. Doku bütünlüğü ve kararlılık doğrulaması bekliyor.

## Bu sürüm

- Seçili RX 6700M adaptörünün DXGI yerel bütçesi ve süreç kullanımı, isteğe bağlı bindless doku ön yüklemesini sınırlar. Donanım kapasitesi ile WDDM bütçesi ayrı değerlerdir.
- Başlatıcı varsayılan olarak tek uçuş, dört pipeline worker ve normal öncelikli yardımcı izlekler kullanır. BAR tabanlı upload kısayolları ile kare üretimi kapalıdır.
- BVH oluşturucu pipeline’ları reddedilir. Çevirici BVH kesişimlerinde geometri okumadan isabet yok sonucu üretir. Ekran uzayı dolaylı aydınlatma, atmosfer ve yansıma yaklaşımları korunur.
- Boşta kalan GPU kaynaklarını tarayan ve fence sonrasında emekliye ayıran worker’ların başlatma yarışı düzeltildi. D3D12 komut listesi ayırma dizileri için sınırlı ön tahsis eklendi.

## Derleme

Windows 11 x64, Git, Rustup, Visual Studio Desktop development with C++ (MSVC x64) ve Windows SDK gerekir. Başlatıcı için PowerShell 7 gerekir.

```powershell
rustup toolchain install
cargo build --release --locked -p jaxe
cargo run --release --locked -p jaxe -- config
```

`rust-toolchain.toml` Rust 1.98.1 sürümünü ve bileşenleri sabitler. Tanılama derlemesi için:

```powershell
cargo build --profile diag --locked -p jaxe --features diagnostics
```

## Kurulum ve çalıştırma

Ayrı bir klasördeki, kullanmaya yetkili olduğunuz Xbox Series başlık kopyasının EXE yolunu belirtin. BCPack tablosu isteğe bağlıdır. Tablo seçmeden oyunu açabilirsiniz. BCPack sıkıştırmalı dokular için uyumlu tablo gerekir ve tablo deponun dışında tutulmalıdır. İlk çağrı yürütülebilir dosyayı hazırlar, eşler ve import’ları bağlar. Oyun kodu ancak `-Execute` ile başlatılır.

```powershell
pwsh -NoProfile -File .\scripts\run-rx6700m.ps1 -GameExe 'D:\RX6700M-title-copy\Game.exe'
pwsh -NoProfile -File .\scripts\run-rx6700m.ps1 -GameExe 'D:\RX6700M-title-copy\Game.exe' -PrepareShaders -Execute
pwsh -NoProfile -File .\scripts\run-rx6700m.ps1 -GameExe 'D:\RX6700M-title-copy\Game.exe' -BcpackTables 'D:\RX6700M-data\tables.bin' -PrepareShaders -Execute
```

Grafik dosya seçiciyi `pwsh -STA -NoProfile -File .\scripts\test-picker.ps1`
ile açın. Seçici varsa tabloyu doğrular ve önce shader çeviri
önbelleğini hazırlar. BCPack tablosu olmadan yalnızca EXE dosyasını seçip **Shader hazırla** düğmesini kullanabilirsiniz. Komut satırında `-PrepareShaders` tek başına yalnızca
önbelleği hazırlar. İlk tarama uzun sürebilir.

Series S kopyası için `-Console SeriesS` ekleyin. `-Diagnostics` tanılama derlemesini seçer ve DRED light ile log yazar. Başlatıcının verileri `%LOCALAPPDATA%\VIctory-RX6700M\{cache,data,logs}` altında tutulur. Bağlama aşaması da türetilmiş önbellek yazabilir. Başlatıcı alt süreç için kendi değişkenlerini ayarlar ve Windows ayarlarını değiştirmez.

## Bilinen durum ve sorun bildirimi

Başlatıcı BCPack dosyasının boyutunu önceden kontrol eder. Çalışma zamanı tabloyu ayrıştırır. Ayrı bir dosya sağlanamazsa BCPack sıkıştırmalı dokular çalışmaz. Hibrit grafik sisteminde çalışma günlüğündeki adaptör adını doğrulayın. İlk koşuda tablo boyutu uyuşmazlığı ve Windows commit baskısı gözlendi. Geçerli tabloyla karşılaştırmalı ölçüm bekliyor. [İlk oyun testi](docs/first-playtest.md) Ölçüm ve log paylaşımı için [doğrulama kaydına](docs/validation.md) bakın.

## Kaynak ve lisans

Temel kaynak [eikkapine/jaxe `8a1a3ca`](https://github.com/eikkapine/jaxe/commit/8a1a3ca93158290dfc18da27c61218186b3d0b09). [Optimizasyon incelemesi](docs/optimizations.md) kod katkılarını, lisansları ve ertelenen adayları gösterir. Kod GPL-3.0 veya sonraki sürümleriyle lisanslanır. [Lisans](LICENSE) ve [AMD FidelityFX bildirimi](third_party/AMD-FidelityFX-SDK-LICENSE.md) kaynakla birlikte saklanır. [Varlık politikası](docs/asset-policy.md) yayın kapsamını açıklar. İlk geri dönüş etiketi `baseline-jaxe-8a1a3ca` ve yayın değişiklikleri [CHANGELOG.md](CHANGELOG.md) dosyasındadır.
