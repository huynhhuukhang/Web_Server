#!/bin/bash
set -e
echo "=== [2] Cấu hình DNS Server (BIND9) ==="
apt-get install -y bind9 bind9utils

cat << CONF > /etc/bind/named.conf.local
zone "lab.local" {
    type master;
    file "/etc/bind/db.lab.local";
};
CONF

cat << ZONE > /etc/bind/db.lab.local
\$TTL 604800
@   IN  SOA ns1.lab.local. admin.lab.local. ( 2 604800 86400 2419200 604800 )
@   IN  NS  ns1.lab.local.
ns1 IN  A   192.168.50.10
web IN  A   192.168.50.10
ZONE

named-checkconf
named-checkzone lab.local /etc/bind/db.lab.local
systemctl enable --now named
systemctl restart named
echo "-> Xong DNS (web.lab.local -> 192.168.50.10)!"
