#!/bin/bash

if [ "$1" = "cli" ]; then   # Terminalden argüman girildiğinde eğer bu argüman "cli" ise aşağıdaki komutları çalıştır.
    sleep 1
    echo "================================"
    echo "Ağ Tanılama Aracına Hoşgeldiniz"
    echo "================================"
    sleep 1
elif [ "$1" = "tui" ]; then # Terminalden argüman girildiğinde eğer bu argüman "tui" ise aşağıdaki komutları çalıştır.
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Ağ Tanılama Aracına Hoşgeldiniz" 10 50
fi

LOG_DIR="$HOME/pardus_logs"        # Projenin sistem üzerinde bulunacağı dizin, sistem değişkenleri kullanılarak dinamik olarak yazılmıştır. 
LOG_FILE="$LOG_DIR/pardus_log.txt" # Log kayıtları için .txt formatında bir dosyanın adresi değişkene atanmıştır.
RAPOR_FILE="$LOG_DIR/rapor.txt"    # Terminal üzerinden girilen rapor argümanı için adres belirlenmiştir.

mkdir -p "$LOG_DIR"                # İç içe dizin oluşturulmuştur

server_list=("google.com" "geekforgeeks.org" "medium.com") # Bazı örnek server isimleri dizi olarak yazılmıştır

gui_feature_list=()   # GUI gösterimi sırasında kullanılacak özellikler için boş bir liste oluşturulmuştur. Bu listeye append işlemleri yapılacaktır.
tui_feature_list=()   # TUI gösterimi sırasında kullanılacak özellikler için boş bir liste oluşturulmuştur. Bu listeye append işlemleri yapılacaktır.

echo "Ağ Tanılama Aracı'na Ait Log Kayıtları - $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"   
# .sh uzantılı bu dosya her çalıştırıldığında tarih kaydını LOG_FILE'a append eder.

ip_v4_log(){

    local IPv4_address_result   # Fonksiyonun içerisinde kullanmak için yerel değişkenler atanmıştır.
    local eth0

    IPv4_address_result=$(ip -br addr) # Komutun çıktısı değişkene atanmıştır.

    eth0=$(echo "$IPv4_address_result" | grep -E 'eth0' | awk '{print $3}' | cut -d'/' -f1) # En öenmli kısım bu olup atanan değişken üzerinden istenen değerler çekilmiştir.

    if [ -n "$eth0" ] # NULL değer olup olmama kontrolü yapılmıştır.
    then
        if [ "$1" = "cli" ]; then
            echo "eth0 için IPv4 adresi: $eth0" | tee -a "$LOG_FILE" # Çıktı hem terminale hem de dosyaya iletilmiştir.
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$eth0") # Append işlemi yapılmıştır.
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$eth0") # Append işlemi yapılmıştır.
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "eth0 için herhangi bir IPv4 adresi bulunamamıştır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("empty")
            zenity --warning --title="Ağ Tanılama Aracına Hoşgeldiniz" --text="eth0 için herhangi bir IPv4 adresi bulunamamıştır" 2> /dev/null
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("empty")
        fi

        return 1
    fi
}

route_log(){

    local gateway # Yerel değişkenler tanımlanmıştır.
    local network_interface

    gateway=$(ip route show default | awk '{print $3}') # Bash komutları ile istenen değerler çekilmiştir.
    network_interface=$(ip route show default | awk '{print $5}')

    if [ -n "$gateway" ] && [ -n "$network_interface" ] # NULL olup olmama kontrolü yapılmıştır.
    then
        if [ "$1" = "cli" ]; then
            echo "Bir ağ paketi belirli bir ip adresine giderken $network_interface arayüzünden ve $gateway ağ geçidinden çıkmaktadır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$gateway") # Append işlemi yapılmıştır.
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$gateway") # Append işlemi yapılmıştır.
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "Herhangi bir ağ arayüzü ve ağ geçidi bulunamamıştır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("empty")
            zenity --warning --text="Herhangi bir ağ arayüzü ve ağ geçidi bulunamamıştır" 2> /dev/null
         elif [ "$1" = "tui" ]; then
            tui_feature_list+=("empty")
        fi

        return 1
    fi
}

dns_log(){

    local dns

    dns=$(cat /etc/resolv.conf | grep -E 'nameserver' | awk '{print $2}') # DNS bilgisi dosyadan okunup bash komutları ile çekilmiştir.
    
    if [ -n "$dns" ]; then
        if [ "$1" = "cli" ]; then
            echo "Sistemde aktif DNS sunucuları bulunmaktadır:"
            echo "$dns"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$dns")  # Append işlemi yapılmıştır.
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$dns")  # Append işlemi yapılmıştır.
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "Sistemde aktif herhangi bir DNS sunucusu bulunamamıştır"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("empty")
            zenity --warning --text="Sistemde aktif herhangi bir DNS sunucusu bulunamamıştır" 2> /dev/null
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("empty")
        fi      

        return 1
    fi
}

ping_control(){

    local ping_result
    local packet_loss
    local time
    local loss

    for server_name in "${server_list[@]}" # for döngüsü oluşturulmuş olup dizideki her bir eleman okunmuştur. 
    do
        # Ping atama ve paket kaybı kontrolü her bir server için yapılmıştır.
        ping_result=$(ping -c 4 "$server_name" | grep -E 'packet loss') 
        packet_loss=$(echo "$ping_result" | grep -oE '[0-9]+% packet loss')
        loss=$(echo "$packet_loss" | grep -oE '[0-9]+')
        time=$(echo "$ping_result" | grep -oE 'time [0-9]+ms')

        if [ "$1" = "cli" ]; then
            echo "$server_name için $packet_loss ve $time" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$packet_loss") # Append işlemi yapılmıştır.
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$packet_loss") # Append işlemi yapılmıştır.
        fi

        if [ "$loss" -eq 100 ]; then
            gui_feature_list+=("empty")
            tui_feature_list+=("empty")
            return 1
        fi

    done

    return 0
}

dns_ip_control(){

    local ip

    for server_name in "${server_list[@]}" # Her bir server'ın ip adresi bulunmuştur.
    do
        ip=$(host "$server_name" | grep -E 'has address' | awk '{print $4}')

        if [ "$1" = "cli" ]; then
            echo "$server_name için IPv4 adresi: $ip" | tee -a "$LOG_FILE" # Çıktıyı hem terminale gösterme hem de dosyaya append işlemi yapılmıştır.
            sleep 1
        fi

    done
}

port_scanning(){

    local port
    
    port=$(ss -tuln | grep -E 'LISTEN') # Dinleme durumundaki tüm portlar taranmıştır.
    if [ "$1" = "cli" ]; then
        echo "$port" | tee -a "$LOG_FILE"
        sleep 1
    elif [ "$1" = "gui" ]; then
        gui_feature_list+=("$port") # Append işlemi yapılmıştır.
     elif [ "$1" = "tui" ]; then
        tui_feature_list+=("$port") # Append işlemi yapılmıştır.
    fi

    if [ -n "$port" ]; then
        return 0
    else
        gui_feature_list+=("empty")
        return 1
    fi
}

# rapor argümanı kullanılırsa adresi dinamik olarak belirlenen RAPOR_FILE adresine sonuçlar yazılacaktır.
if ip_v4_log "$1"; then
    if [ "$2" = "rapor" ]; then 
        echo "IPv4 adresi tespit edilmiştir (BAŞARILI)" > "$RAPOR_FILE"
    fi
else
    if [ "$2" = "rapor" ]; then
        echo "IPv4 adresi tespit edilememiştir (BAŞARISIZ)" > "$RAPOR_FILE"
    fi
fi

if route_log "$1"; then
    if [ "$2" = "rapor" ]; then
        echo "Gateway adresi tespit edilmiştir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$2" = "rapor" ]; then
        echo "Gateway adresi tespit edilememiştir (BAŞARISIZ)" >> "$RAPOR_FILE"
    fi
fi

if dns_log "$1"; then
    if [ "$2" = "rapor" ]; then
        echo "Aktif DNS adresleri tespit edilmiştir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$2" = "rapor" ]; then
        echo "Aktif DNS adresleri tespit edilememiştir (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi

if ping_control "$1"; then
    if [ "$2" = "rapor" ]; then
        echo "Ping ataması yapılabilmektedir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$2" = "rapor" ]; then
        echo "%100 paket kaybı yaşanmıştır ping atanamıyor (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi

dns_ip_control "$1"

if port_scanning "$1"; then
    if [ "$2" = "rapor" ]; then
        echo "Dinleme durumunda olan portlar bulunmaktadır (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$2" = "rapor" ]; then
        echo "Dinleme durumunda olan portlar bulunmamaktadır (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi

# GUI ve TUI için bash dosyasının başında oluşturulan dizideki her bir eleman kullanılır ve görselleştirme yapılır (eğer argüman verildiyse)
if [ "$1" = "gui" ]; then
    zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=960  --height=460 --text="<b>Ağ Tanılama Aracına Hoşgeldiniz</b>\n\n Arayüz: <b>eth0</b> \n\n IPv4 Adresi: <b>${gui_feature_list[0]}</b>\n\n Bir ağ paketi belirli bir ip adresine giderken <b>eth0</b> arayüzünden ve <b>${gui_feature_list[1]}</b> ağ geçidinden çıkmaktadır\n\n Sistemde aktif DNS sunucuları bulunmaktadır: <b>${gui_feature_list[2]}</b>\n\n Google'a Ping Atma ve Paket Kaybı: <b>${gui_feature_list[3]}</b> \n\n GeekForGeeks'e Ping Atma ve Paket Kaybı: <b>${gui_feature_list[4]}</b>\n\n Mediaum'a Ping Atma ve Paket Kaybı: <b>${gui_feature_list[5]}</b>\n\n Dinleme Durumundaki Portlar:\n\n<b>${gui_feature_list[6]}</b>" 2> /dev/null
elif [ "$1" = "tui" ]; then
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Arayüz: eth0\n\nIPv4 Adresi: ${tui_feature_list[0]}\n\nBir ağ paketi belirli bir ip adresine giderken eth0 arayüzünden ve ${tui_feature_list[1]} ağ geçidinden çıkmaktadır\n\nSistemde aktif DNS sunucuları bulunmaktadır: ${tui_feature_list[2]}\n\nGoogle'a Ping Atma ve Paket Kaybı: ${tui_feature_list[3]}\n\nGeekForGeeks'e Ping Atma ve Paket Kaybı: ${tui_feature_list[4]}\n\nMediaum'a Ping Atma ve Paket Kaybı: ${tui_feature_list[5]}" 20 120 2> /dev/null
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Dinleme Durumundaki Portlar:\n\n${tui_feature_list[6]}" 20 120 2> /dev/null
fi
