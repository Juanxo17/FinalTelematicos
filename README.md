# Load Balancing con NGINX - Proyecto Qubo

Implementación y evaluación comparativa de algoritmos de balanceo de carga (Round Robin, Least Connections, IP Hash) para la aplicación web Qubo utilizando NGINX como balanceador y Artillery para pruebas de rendimiento.

## Autores

Universidad: Universidad Autónoma de Occidente 
Materia: Servicios Telemáticos
Fecha: Noviembre 2025

## Descripción del Proyecto

Este proyecto implementa una arquitectura distribuida de tres capas para evaluar el rendimiento de diferentes algoritmos de load balancing en un entorno controlado. La infraestructura consta de:

- 1 Balanceador de carga (NGINX)
- 2 Servidores backend (Apache + Node.js + PM2)
- Base de datos centralizada (MongoDB Atlas)

## Arquitectura del Sistema

```
Cliente
   ↓
NGINX Load Balancer (192.168.50.30)
   ↓
   ├─→ Webserver1 (192.168.50.10)
   │   ├─ Apache :80 (Frontend React)
   │   └─ Node.js :8080 (Backend API)
   │
   └─→ Webserver2 (192.168.50.20)
       ├─ Apache :80 (Frontend React)
       └─ Node.js :8080 (Backend API)
                ↓
        MongoDB Atlas (Cloud)
```

## Requisitos Previos

### Software Necesario

- VirtualBox 6.1 o superior
- Vagrant 2.3 o superior
- Git
- Node.js 18.x o superior (para desarrollo local)
- Artillery (para pruebas de carga)

### Recursos del Sistema

- RAM: Mínimo 8GB (se crearán 3 VMs con 2GB cada una)
- Espacio en disco: 15GB libres
- CPU: 4 núcleos recomendados

## Instalación y Configuración

### 1. Clonar el Repositorio

```bash
git clone https://github.com/juanxo17/load-balancer-qubo.git
cd load-balancer-qubo
```

### 2. Levantar la Infraestructura con Vagrant

```bash
cd vagrant
vagrant up
```

Este comando creará y aprovisionará automáticamente las tres máquinas virtuales:
- loadbalancer (192.168.50.30)
- webserver1 (192.168.50.10)
- webserver2 (192.168.50.20)

El proceso de aprovisionamiento tarda aproximadamente 10-15 minutos en la primera ejecución.

### 3. Verificar el Estado de las VMs

```bash
vagrant status
```

Deberías ver las tres VMs en estado "running".

### 4. Conectarse a las VMs

```bash
# Balanceador de carga
vagrant ssh loadbalancer

# Servidor web 1
vagrant ssh webserver1

# Servidor web 2
vagrant ssh webserver2
```

## Configuración del Backend

### En Webserver1 y Webserver2

1. Clonar el repositorio del backend:

```bash
cd /opt
sudo git clone https://github.com/juanxo17/qubo-backend.git
cd qubo-backend
sudo npm install
```

2. Crear archivo de configuración:

```bash
sudo nano .env
```

Agregar las siguientes variables:

```env
MONGODB_URI=mongodb+srv://[usuario]:[password]@[cluster].mongodb.net/qubo
JWT_SECRET=[tu-secret-key]
CLOUDINARY_CLOUD_NAME=[cloudinary-name]
CLOUDINARY_API_KEY=[cloudinary-key]
CLOUDINARY_API_SECRET=[cloudinary-secret]
PORT=8080
```

3. Iniciar la aplicación con PM2:

```bash
pm2 start index.js --name qubo-backend
pm2 save
pm2 startup
```

4. Configurar Apache:

```bash
sudo cp /ruta/apache/000-default.conf /etc/apache2/sites-available/
sudo a2enmod proxy
sudo a2enmod proxy_http
sudo a2enmod rewrite
sudo systemctl restart apache2
```

5. Desplegar el frontend:

```bash
# Desde tu máquina local, compilar el frontend
cd qubo-frontend
npm run build

# Copiar a los servidores
scp -r dist/* vagrant@192.168.50.10:/var/www/html/
scp -r dist/* vagrant@192.168.50.20:/var/www/html/
```

## Configuración de NGINX

### Cambiar entre Algoritmos de Balanceo

En la VM del balanceador:

```bash
# Para Round Robin
sudo cp /vagrant/nginx/round-robin.conf /etc/nginx/conf.d/qubo.conf
sudo nginx -t
sudo systemctl reload nginx

# Para Least Connections
sudo cp /vagrant/nginx/least-connections.conf /etc/nginx/conf.d/qubo.conf
sudo nginx -t
sudo systemctl reload nginx

# Para IP Hash
sudo cp /vagrant/nginx/ip-hash.conf /etc/nginx/conf.d/qubo.conf
sudo nginx -t
sudo systemctl reload nginx
```

## Configuración de Firewall

En Webserver1 y Webserver2:

```bash
# Permitir solo tráfico del balanceador
sudo iptables -A INPUT -p tcp --dport 80 -s 192.168.50.30 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 80 -j DROP
sudo iptables -A INPUT -p tcp --dport 8080 -s 127.0.0.1 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 8080 -j DROP
```

## Ejecución de Pruebas de Carga

### Instalar Artillery

En la VM del balanceador o en tu máquina local:

```bash
npm install -g artillery
```

### Ejecutar Escenarios de Prueba

```bash
cd artillery/scenarios

# Pruebas baseline
artillery run baseline-vm1.yml --output ../results/baseline-vm1.json
artillery run baseline-vm2.yml --output ../results/baseline-vm2.json

# Pruebas con balanceo
artillery run round-robin-2servers.yml --output ../results/round-robin.json
artillery run least-connections-2servers.yml --output ../results/least-conn.json
artillery run ip-hash-2servers.yml --output ../results/ip-hash.json
```

### Generar Reportes HTML

```bash
artillery report ../results/round-robin.json --output ../results/round-robin.html
```

## Monitoreo Durante las Pruebas

### Ver Logs de PM2

```bash
# En webserver1 o webserver2
pm2 logs qubo-backend --lines 100

# Ver logs en tiempo real
pm2 logs qubo-backend
```

### Monitorear Recursos del Sistema

```bash
# En cualquier VM
htop

# Ver uso de red
iftop
```

### Verificar Distribución de Carga

```bash
# En el balanceador
curl -H "Host: loadbalancer" http://192.168.50.30/
curl -H "Host: loadbalancer" http://192.168.50.30/
curl -H "Host: loadbalancer" http://192.168.50.30/
```

## Verificación de Funcionamiento

### Probar el Sistema

1. Acceder desde el navegador:
   ```
   http://192.168.50.30
   ```

2. Verificar API:
   ```bash
   curl -X POST http://192.168.50.30/api/login \
     -H "Content-Type: application/json" \
     -d '{"email":"test@test.com","password":"test"}'
   ```

### Comandos de Diagnóstico

```bash
# Verificar estado de NGINX
sudo systemctl status nginx

# Verificar estado de Apache
sudo systemctl status apache2

# Verificar procesos PM2
pm2 status

# Ver configuración activa de NGINX
sudo nginx -T

# Probar conectividad entre VMs
ping 192.168.50.10
ping 192.168.50.20
ping 192.168.50.30
```

## Resolución de Problemas

### La aplicación no carga en el navegador

1. Verificar que NGINX está corriendo:
   ```bash
   sudo systemctl status nginx
   ```

2. Verificar logs de NGINX:
   ```bash
   sudo tail -f /var/log/nginx/error.log
   ```

### Las peticiones API retornan 404

1. Verificar configuración de Apache:
   ```bash
   sudo apache2ctl -t
   cat /etc/apache2/sites-available/000-default.conf
   ```

2. Verificar que Node.js está corriendo:
   ```bash
   pm2 status
   pm2 logs qubo-backend
   ```

### Errores de conexión a MongoDB

1. Verificar conectividad:
   ```bash
   ping ac-tsjnqss-shard-00-01.sknklah.mongodb.net
   ```

2. Verificar variables de entorno:
   ```bash
   cat /opt/qubo-backend/.env
   ```

3. Verificar DNS:
   ```bash
   nslookup ac-tsjnqss-shard-00-01.sknklah.mongodb.net
   ```

### Timeouts durante pruebas de carga

1. Verificar recursos del sistema:
   ```bash
   htop
   df -h
   ```

2. Aumentar límites de conexión en NGINX:
   ```nginx
   worker_connections 2048;
   ```

## Detener y Limpiar

### Detener las VMs

```bash
vagrant halt
```

### Destruir las VMs

```bash
vagrant destroy -f
```

### Limpiar completamente

```bash
vagrant destroy -f
rm -rf .vagrant
```

## Estructura de Archivos

```
load-balancer-qubo/
├── README.md                  # Este archivo
├── docs/                      # Documentación adicional
├── vagrant/                   # Configuración de infraestructura
│   ├── Vagrantfile
│   └── scripts/
├── nginx/                     # Configuraciones de NGINX
├── apache/                    # Configuración de Apache
├── artillery/                 # Pruebas de carga
│   └── scenarios/
└── results/                   # Resultados de pruebas
```



## Referencias

1. NGINX Documentation - https://nginx.org/en/docs/
2. Artillery Documentation - https://www.artillery.io/docs
3. Vagrant Documentation - https://www.vagrantup.com/docs
4. PM2 Documentation - https://pm2.keymetrics.io/docs/


