#!/bin/bash

echo "================================"
echo "Ağ Tanılama Aracı'na Hoşgeldiniz"
echo "================================"

ip_address=$(ip -br addr | awk '{print $1}')
ip_routes=$(ip route)
dns=$(cat /etc/resolv.conf)
ping_result=$(ping -c 4 google.com | grep -E '[0-9]+% packet loss')
ping_packet_loss=$(ping -c 4 google.com | grep -oE '[0-9]+% packet loss')
ping_time=$(ping -c 4 google.com | grep -oE 'time [0-9]+ ms')
hosts=$(cat /etc/hosts)

if [ -n "$ip_address" ] 
then
    echo "IPv4 adresi: $ip_address"
else
    echo "IP adresi bulunamadı"
fi
