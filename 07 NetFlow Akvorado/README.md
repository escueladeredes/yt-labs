# Vídeo 7 · NetFlow con Akvorado

Archivos del vídeo «NetFlow en 2026: mira todo lo que pasa por tu red con Akvorado» de Escuela de redes.

| Archivo | Qué es |
|---|---|
| `r1-mikrotik-netflow.rsc` | Configuración completa de R1 (MikroTik CHR): el lab del vídeo 5 más la red de gestión, NetFlow y SNMP |
| `akvorado-outlet.yaml` | Los cambios en `config/outlet.yaml` de Akvorado |

## Direcciones del lab

| Equipo | Interfaz | Dirección |
|---|---|---|
| R1 | ether1 (internet, nodo NAT) | DHCP (192.168.122.x) |
| R1 | ether2 (LAN) | 192.168.10.65/27 |
| R1 | ether3 (gestión) | 192.168.56.50/24 |
| VM Ubuntu con Akvorado | segunda tarjeta (solo anfitrión) | 192.168.56.20/24 |

La red de gestión es la red solo anfitrión de vuestro programa de virtualización. En VMware Workstation es la VMnet1, cuya subred cambia en cada PC: en el vídeo la fijo en `192.168.56.0/24` desde *Edit → Virtual Network Editor*. Si no queréis tocarla, cambiad el `56` de todas las IP por el tercer número de vuestra subred. En VirtualBox ya es la `192.168.56.0/24` por defecto.

## Instalar Akvorado (en la VM Ubuntu)

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker $USER   # cerrad la sesión y volved a entrar

mkdir akvorado && cd akvorado
curl -sL https://github.com/akvorado/akvorado/releases/latest/download/docker-compose-quickstart.tar.gz | tar zxvf -
docker compose up --wait
```

La web queda en `http://192.168.56.20:8081` y los flujos llegan por UDP 2055.

## Comprobaciones

```bash
# ¿Llegan paquetes del router?
curl -s http://127.0.0.1:8080/api/v0/inlet/metrics | grep udp_packets

# ¿Se enriquecen bien? Buscad InIfName e InIfBoundary
curl -s "http://127.0.0.1:8080/api/v0/outlet/flows?limit=1"

# ¿Responde el SNMP del router y lee el comentario de la ether1?
snmpwalk -v2c -c labredes 192.168.56.50 ifAlias
```

## ¿Router Cisco?

En mi vídeo antiguo de NetFlow en Cisco configuro la versión 5. Para Akvorado, usad la 9: `ip flow-export version 9`.
