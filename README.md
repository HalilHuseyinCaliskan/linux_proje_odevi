<h2 align="center">Ağ Tanılama Aracı</h2>

<h4 align="left">1) Giriş</h4>

<p align="justify">Linux ve Kabuk Programlama dersi kapsamında tamamen betik dil (shell scripting) kullanılarak Debian tabanlı Linux dağıtımları için bir sistem yönetim aracı geliştirilmiştir. Bu sistem yönetim aracı; CLI, TUI (whiptail) ve GUI (Zenity) ile sorunsuz çalışabilmektedir. Geliştirilen sistem yönetim aracının temel görevleri sırasıyla:</p>

<ul>
  <li align="justfiy">IPv4 Adresi Sorgulama</li>
  <li align="justfiy">Ağ Arayüzü ve Gateway Sorgulama</li>
  <li align="justfiy">DNS Sorgulama</li>
  <li align="justfiy">Sunculara Bağlantı Kontrolünü Test Etmek için Ping Atama</li>
  <li align="justfiy">Dinleme Durumundaki Portları Tarama</li>
  <li align="justfiy">Log Kaydı Alma ve Raporlama</li>
</ul>

<h4 align="left">2) Kurulum ve Yüklemeler</h4>

```bash
cd && git clone https://github.com/HalilHuseyinCaliskan/linux_proje_odevi.git # Repo clon edilir
```

```bash
cd $HOME/linux_proje_odevi/scripts && chmod +x network_information.sh
# Script'e yürütme yetkisi verilir ve çalıştırılır
```

<h4 align="left">3) CLI ve Raporlama için Örnek Gösterim</h4>

<div align="center">
    <img src="images/wsl_cli.png" width=600 height=600>
    <p><em>Figure 1. CLI'ın Kullanımına ve Rapor Oluşturmaya Ait Örnek Gösterim</em></p>
    <img src="images/wsl_rapor.png" align="center" width=600 height=600>
    <p><em>Figure 2. Rapor Çıktısına Ait Örnek Gösterim</em></p>
</div>

<h4 align="left">4) TUI için Örnek Gösterim</h4>

<div align="center">
    <img src="images/wsl_tui1.png" width=600 height=600>
    <p><em>Figure 3. TUI'nin Giriş Ekranına Ait Örnek Gösterim</em></p>
    <img src="images/wsl_tui2.png" align="center" width=600 height=600>
    <p><em>Figure 4. TUI'nin Ana Sekmesine Ait Örnek Gösterim</em></p>
    <img src="images/wsl_tui3.png" align="center" width=600 height=600>
    <p><em>Figure 5. TUI'nin Son Sekmesine Ait Örnek Gösterim</em></p>
</div>

<h4 align="left">5) GUI için Örnek Gösterim</h4>

<div align="center">
    <img src="images/wsl_gui.png" width=600 height=600>
    <p><em>Figure 6. GUI Ekranına Ait Örnek Gösterim</em></p>
</div>

<h4 align="left">6) Cron ile Zamanlayıcı Kullanımı</h4>

```bash
crontab -e # Crontab'ı Nano metin editörü ile açma
```

```bash
systemctl is-active cron # Arka plan servisinin çalıştığını doğrulama
```

```bash
0 0 * * * $HOME/linux_proje_odevi/scripts/network_information.sh >> $HOME/linux_proje_odevi/cron.log 2>&1
# Her gün 24.00 (gün yeni başlarken) ağ tanılama aracı bir kez çalışır
```

<h4 align="left">7) Pardus Testleri</h4>

<div align="center">
    <img src="images/pardus.png" width=600 height=600>
    <p><em>Figure 7. Pardus Üzerinde CLI, Rapor Oluşturma ve Log Kaydı Almaya Ait Örnek Görsel</em></p>
</div>

<h4 align="left">8) Video Linki</h4>

<div align="center">
   <a href="https://youtu.be/1TIHfZHsF7w" target="_blank" rel="noopener noreferrer">Ağ Tanılama Aracı'nın Video Anlatımı için Link'e Tıklayınız</a>
</div>
