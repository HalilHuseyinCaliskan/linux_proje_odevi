#!/bin/bash

echo "================================"
echo "Ağ Tanılama Aracı'na Hoşgeldiniz"
echo "================================"

LOG_DIR="$HOME/pardus_logs"
LOG_FILE="$LOG_DIR/pardus_log.txt"
RAPOR_FILE="$LOG_DIR/rapor.txt"

mkdir -p "$LOG_DIR"

server_list=("google.com" "geekforgeeks.org" "medium.com")

echo "Ağ Tanılama Aracı'na Ait Log Kayıtları - $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

ip_v4_log(){

    local IPv4_address_result
    local eth0

    IPv4_address_result=$(ip -br addr)

    eth0=$(echo "$IPv4_address_result" | grep -E 'eth0' | awk '{print $3}' | cut -d'/' -f1)

    if [ -n "$eth0" ]
    then
        echo "eth0 için IPv4 adresi: $eth0" | tee -a "$LOG_FILE"
        return 0
    else
        echo "eth0 için herhangi bir IPv4 adresi bulunamamıştır" | tee -a "$LOG_FILE"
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
        echo "Bir ağ paketi belirli bir ip adresine giderken $network_interface arayüzünden ve $gateway ağ geçidinden çıkmaktadır" | tee -a "$LOG_FILE"
        return 0
    else
        echo "Herhangi bir ağ arayüzü ve ağ geçidi bulunamamıştır" | tee -a "$LOG_FILE"
        return 1
    fi
}

dns_log(){

    local dns

    dns=$(cat /etc/resolv.conf | grep -E 'nameserver' | awk '{print $2}')
    
    if [ -n "$dns" ]; then
        echo "Sistemde aktif DNS sunucuları bulunmaktadır:"
        echo "$dns"
        return 0
    else
        echo "Sistemde aktif herhangi bir DNS sunucusu bulunamamıştır:"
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
        echo "$server_name için $packet_loss ve $time" | tee -a "$LOG_FILE"

        if [ "$loss" -eq 100 ]; then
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
        echo "$server_name için IPv4 adresi: $ip" | tee -a "$LOG_FILE"
    done
}

port_scanning(){

    local port
    
    port=$(ss -tuln | grep -E 'LISTEN')
    echo "$port" | tee -a "$LOG_FILE"

    if [ -n "$port" ]; then
        return 0
    else
        return 1
    fi
}

if ip_v4_log; then
    if [ "$1" = "rapor" ]; then 
        echo "IPv4 adresi tespit edilmiştir (BAŞARILI)" > "$RAPOR_FILE"
    fi
else
    echo "IPv4 adresi tespit edilememiştir (BAŞARISIZ)" > "$RAPOR_FILE"
fi

if route_log; then
    if [ "$1" = "rapor" ]; then
        echo "Gateway adresi tespit edilmiştir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$1" = "rapor" ]; then
        echo "Gateway adresi tespit edilememiştir (BAŞARISIZ)" >> "$RAPOR_FILE"
    fi
fi

if dns_log; then
    if [ "$1" = "rapor" ]; then
        echo "Aktif DNS adresleri tespit edilmiştir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$1" = "rapor" ]; then
        echo "Aktif DNS adresleri tespit edilememiştir (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi

if ping_control; then
    if [ "$1" = "rapor" ]; then
        echo "Ping ataması yapılabilmektedir (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$1" = "rapor" ]; then
        echo "%100 paket kaybı yaşanmıştır ping atanamıyor (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi

dns_ip_control

if port_scanning; then
    if [ "$1" = "rapor" ]; then
        echo "Dinleme durumunda olan portlar bulunmaktadır (BAŞARILI)" >> "$RAPOR_FILE"
    fi
else
    if [ "$1" = "rapor" ]; then
        echo "Dinleme durumunda olan portlar bulunmamaktadır (BAŞARSIZ)" >> "$RAPOR_FILE"
    fi
fi
