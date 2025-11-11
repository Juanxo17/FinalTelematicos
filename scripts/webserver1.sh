#!/bin/bash

echo "======================================"
echo "Instalando dependencias en Webserver 1"
echo "======================================"

# Configurar DNS
echo "Configurando DNS..."
echo "nameserver 8.8.8.8" > /etc/resolv.conf
echo "nameserver 8.8.4.4" >> /etc/resolv.conf

# Actualizar repositorios
echo "Actualizando repositorios..."
sleep 5
apt-get update -qq

# Instalar Apache (sin configurar)
echo "Instalando Apache2..."
apt-get install -y apache2

# Instalar herramientas útiles
echo "Instalando herramientas adicionales..."
apt-get install -y curl wget nano vim net-tools


echo "✓ Instalación completada"

