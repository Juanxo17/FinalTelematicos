#!/bin/bash

echo "======================================"
echo "Instalando dependencias en Load Balancer"
echo "======================================"

# Configurar DNS
echo "Configurando DNS..."
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "nameserver 8.8.4.4" >> /etc/resolv.conf

# Actualizar repositorios
echo "Actualizando repositorios..."
sleep 5
apt-get update -qq

# Instalar NGINX (sin configurar)
echo "Instalando NGINX..."
apt-get install -y nginx

# Instalar herramientas útiles
echo "Instalando herramientas adicionales..."
apt-get install -y curl wget nano vim net-tools

# Detener NGINX (lo configuraremos manualmente)
systemctl stop nginx

echo "======================================"
echo "✓ Instalación completada"
