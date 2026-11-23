#!/bin/bash
set -e
IFACE="lab0"

echo "=== [1] Tạo card mạng ảo $IFACE & cấu hình IP tĩnh + DHCP ==="
apt-get update -y && apt-get install -y isc-dhcp-server

# Tạo card mạng ảo dummy để chạy lab không ảnh hưởng Wi-Fi
ip link show $IFACE >/dev/null 2>&1 || ip link add $IFACE type dummy
ip addr replace 192.168.50.10/24 dev $IFACE
ip link set $IFACE up

# Trỏ DNS hệ thống về 192.168.50.10 (giữ 8.8.8.8 làm dự phòng)
resolvectl dns $IFACE 192.168.50.10
resolvectl domain $IFACE "~lab.local"

# Cấu hình DHCP lắng nghe trên card ảo lab0
sed -i "s/^INTERFACESv4=.*/INTERFACESv4=\"$IFACE\"/" /etc/default/isc-dhcp-server
cat << DHCP > /etc/dhcp/dhcpd.conf
default-lease-time 600;
max-lease-time 7200;
authoritative;
subnet 192.168.50.0 netmask 255.255.255.0 {
  range 192.168.50.100 192.168.50.150;
  option routers 192.168.50.1;
  option domain-name-servers 192.168.50.10;
  option domain-name "lab.local";
}
DHCP

systemctl enable --now isc-dhcp-server
systemctl restart isc-dhcp-server
echo "-> Xong IP tĩnh (192.168.50.10 trên $IFACE) & DHCP!"
