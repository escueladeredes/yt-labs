# Escuela de redes · Vídeo 7: NetFlow con Akvorado
# Configuración completa de R1 (MikroTik CHR, RouterOS v7).
# Parte del lab del vídeo 5 (GNS3 a internet) y le añade la red de gestión,
# NetFlow (Traffic Flow) y SNMP.
#
# ether1 -> nodo NAT de GNS3 (internet)
# ether2 -> Switch1 (LAN 192.168.10.64/27)
# ether3 -> nodo Cloud en la red solo anfitrión (VMnet1 en VMware), donde está
#           la VM de Akvorado (192.168.56.20)
#
# Si ya tenéis R1 del vídeo 5, solo os hace falta la parte 2.

# --- Parte 1: el lab del vídeo 5 ---
/system identity set name=R1
/interface ethernet set ether1 comment="Transit: Internet"
/interface ethernet set ether2 comment="LAN lab"
/ip dhcp-client add interface=ether1
/ip address add address=192.168.10.65/27 interface=ether2
/ip pool add name=pool-lan ranges=192.168.10.70-192.168.10.94
/ip dhcp-server add name=dhcp-lan interface=ether2 address-pool=pool-lan
/ip dhcp-server network add address=192.168.10.64/27 gateway=192.168.10.65 dns-server=8.8.8.8
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade

# --- Parte 2: lo nuevo del vídeo 7 ---

# Red de gestión (ether3, hacia el Cloud en la red solo anfitrión)
/interface ethernet set ether3 comment="Gestion"
/ip address add address=192.168.56.50/24 interface=ether3

# NetFlow (Traffic Flow): solo en la ether2, antes del NAT, para ver las IP reales de la LAN
/ip traffic-flow set enabled=yes interfaces=ether2
/ip traffic-flow set active-flow-timeout=10s inactive-flow-timeout=10s
/ip traffic-flow target add dst-address=192.168.56.20 port=2055 version=9 src-address=192.168.56.50

# SNMP: comunidad propia, solo para la IP de Akvorado (nunca "public")
/snmp community add name=labredes addresses=192.168.56.20/32
/snmp set enabled=yes
