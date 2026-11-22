```bash
#!/bin/bash

if [ "$1" = "cli" ]; then
    sleep 1
    echo "================================"
    echo "Ağ Tanılama Aracına Hoşgeldiniz"
    echo "================================"
    sleep 1
fi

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
        if [ "$1" = "cli" ]; then
            echo "eth0 için IPv4 adresi: $eth0" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
           zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=380  --height=160 --text="<b>Ağ Tanılama Aracına Hoşgeldiniz</b> \n\n Arayüz: <b>eth0</b> \n IPv4 Adresi: <b>$eth0</b>" 2> /dev/null
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "eth0 için herhangi bir IPv4 adresi bulunamamıştır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            zenity --warning --title="Ağ Tanılama Aracına Hoşgeldiniz" --text="eth0 için herhangi bir IPv4 adresi bulunamamıştır" 2> /dev/null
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
            zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=380  --height=160 --text="Bir ağ paketi belirli bir ip adresine giderken <b>$network_interface</b> arayüzünden ve <b>$gateway</b> ağ geçidinden çıkmaktadır" 2> /dev/null
        
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "Herhangi bir ağ arayüzü ve ağ geçidi bulunamamıştır" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            zenity --warning --text="Herhangi bir ağ arayüzü ve ağ geçidi bulunamamıştır" 2> /dev/null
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
            zenity --info --title="Ağ Tanılama Aracı" --window-icon="network-wired" --ok-label="Tamam" --width=380  --height=160 --text="Sistemde aktif DNS sunucuları bulunmaktadır: <b>$dns</b>" 2> /dev/null
            zenity --info --text="Sistemde aktif DNS sunucuları bulunmaktadır: $dns" 2> /dev/null
        fi

        return 0
    else
        if [ "$1" = "cli" ]; then
            echo "Sistemde aktif herhangi bir DNS sunucusu bulunamamıştır"
            sleep 1
        elif [ "$1" = "gui" ]; then
            zenity --warning --text="Sistemde aktif herhangi bir DNS sunucusu bulunamamıştır" 2> /dev/null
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
            zenity --info --text="$server_name için $packet_loss ve $time" 2> /dev/null
        fi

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

        if [ "$1" = "cli" ]; then
            echo "$server_name için IPv4 adresi: $ip" | tee -a "$LOG_FILE"
            sleep 1
        elif [ "$1" = "gui" ]; then
            zenity --info --text="$server_name için IPv4 adresi: $ip" 2> /dev/null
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
        zenity --info --text="$port" 2> /dev/null
    fi

    if [ -n "$port" ]; then
        return 0
    else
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
```
