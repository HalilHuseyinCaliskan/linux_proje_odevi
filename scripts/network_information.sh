#!/bin/bash

if [ "$1" = "cli" ]; then
    sleep 1
    echo "================================"
    echo "Ağ Tanılama Aracına Hoşgeldiniz"
    echo "================================"
    sleep 1
elif [ "$1" = "tui" ]; then
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Ağ Tanılama Aracına Hoşgeldiniz" 10 50
fi

LOG_DIR="$HOME/pardus_logs"
LOG_FILE="$LOG_DIR/pardus_log.txt"
RAPOR_FILE="$LOG_DIR/rapor.txt"

mkdir -p "$LOG_DIR"

server_list=("google.com" "geekforgeeks.org" "medium.com")
gui_feature_list=()
tui_feature_list=()

echo "Ağ Tanılama Aracı'na Ait Log Kayıtları - $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

ip_v4_log(){

    local IPv4_address_result
    local eth0

    IPv4_address_result=$(ip -br addr)

    eth0=$(echo "$IPv4_address_result" | grep -E 'eth0' | awk '{print $3}' | cut -d'/' -f1)

    if [ -n "$eth0" ]
    then
        if [ "$1" = "cli" ]; then
            echo "eth0 için IPv4 adresi: $eth0" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$eth0")
            zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=380  --height=160 --text="<b>Ağ Tanılama Aracına Hoşgeldiniz</b> \n\n Arayüz: <b>eth0</b> \n IPv4 Adresi: <b>$eth0</b>" 2> /dev/null
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$eth0")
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

    local gateway
    local network_interface

    gateway=$(ip route show default | awk '{print $3}')
    network_interface=$(ip route show default | awk '{print $5}')

    if [ -n "$gateway" ] && [ -n "$network_interface" ]
    then
        if [ "$1" = "cli" ]; then
            echo "Bir ağ paketi belirli bir ip adresine giderken $network_interface arayüzünden ve $gateway ağ geçidinden çıkmaktadır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$gateway")
            zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=380  --height=160 --text="Bir ağ paketi belirli bir ip adresine giderken <b>$network_interface</b> arayüzünden ve <b>$gateway</b> ağ geçidinden çıkmaktadır" 2> /dev/null
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$gateway")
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

    dns=$(cat /etc/resolv.conf | grep -E 'nameserver' | awk '{print $2}')
    
    if [ -n "$dns" ]; then
        if [ "$1" = "cli" ]; then
            echo "Sistemde aktif DNS sunucuları bulunmaktadır:"
            echo "$dns"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$dns")
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$dns")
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

    for server_name in "${server_list[@]}"
    do
        ping_result=$(ping -c 4 "$server_name" | grep -E 'packet loss')
        packet_loss=$(echo "$ping_result" | grep -oE '[0-9]+% packet loss')
        loss=$(echo "$packet_loss" | grep -oE '[0-9]+')
        time=$(echo "$ping_result" | grep -oE 'time [0-9]+ms')

        if [ "$1" = "cli" ]; then
            echo "$server_name için $packet_loss ve $time" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            gui_feature_list+=("$packet_loss")
        elif [ "$1" = "tui" ]; then
            tui_feature_list+=("$packet_loss")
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

    for server_name in "${server_list[@]}"
    do
        ip=$(host "$server_name" | grep -E 'has address' | awk '{print $4}')

        if [ "$1" = "cli" ]; then
            echo "$server_name için IPv4 adresi: $ip" | tee -a "$LOG_FILE"
            sleep 1
        fi

    done
}

port_scanning(){

    local port
    
    port=$(ss -tuln | grep -E 'LISTEN')
    if [ "$1" = "cli" ]; then
        echo "$port" | tee -a "$LOG_FILE"
        sleep 1
    elif [ "$1" = "gui" ]; then
        gui_feature_list+=("$port")
        zenity --info --text="$port" 2> /dev/null
     elif [ "$1" = "tui" ]; then
        tui_feature_list+=("$port") 
    fi

    if [ -n "$port" ]; then
        return 0
    else
        gui_feature_list+=("empty")
        return 1
    fi
}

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

if [ "$1" = "gui" ]; then
    zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=960  --height=460 --text="<b>Ağ Tanılama Aracına Hoşgeldiniz</b>\n\n Arayüz: <b>eth0</b> \n\n IPv4 Adresi: <b>${gui_feature_list[0]}</b>\n\n Bir ağ paketi belirli bir ip adresine giderken <b>eth0</b> arayüzünden ve <b>${gui_feature_list[1]}</b> ağ geçidinden çıkmaktadır\n\n Sistemde aktif DNS sunucuları bulunmaktadır: <b>${gui_feature_list[2]}</b>\n\n Google'a Ping Atma ve Paket Kaybı: <b>${gui_feature_list[3]}</b> \n\n GeekForGeeks'e Ping Atma ve Paket Kaybı: <b>${gui_feature_list[4]}</b>\n\n Mediaum'a Ping Atma ve Paket Kaybı: <b>${gui_feature_list[5]}</b>\n\n Dinleme Durumundaki Portlar:\n\n<b>${gui_feature_list[6]}</b>" 2> /dev/null
elif [ "$1" = "tui" ]; then
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Arayüz: eth0\n\nIPv4 Adresi: ${tui_feature_list[0]}\n\nBir ağ paketi belirli bir ip adresine giderken eth0 arayüzünden ve ${tui_feature_list[1]} ağ geçidinden çıkmaktadır\n\nSistemde aktif DNS sunucuları bulunmaktadır: ${tui_feature_list[2]}\n\nGoogle'a Ping Atma ve Paket Kaybı: ${tui_feature_list[3]}\n\nGeekForGeeks'e Ping Atma ve Paket Kaybı: ${tui_feature_list[4]}\n\nMediaum'a Ping Atma ve Paket Kaybı: ${tui_feature_list[5]}" 20 120 2> /dev/null
    whiptail --title "Ağ Tanılama Aracı" --msgbox "Dinleme Durumundaki Portlar:\n\n${tui_feature_list[6]}" 20 120 2> /dev/null
fi
