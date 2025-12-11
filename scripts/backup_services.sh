#!/bin/bash
# Log file
LOG_FILE="/var/log/backup_webmin.log"
exec >> $LOG_FILE 2>&1
echo "======================================="
echo "Backup iniciado: $(date)"
# backup_services.sh - Backup de configuraciones Webmin

BACKUP_DIR="/backup/configs"
DATE=$(date +%Y%m%d_%H%M%S)

echo "=== INICIANDO BACKUP AUTOMATIZADO ==="

# Crear directorio
sudo mkdir -p $BACKUP_DIR/$DATE

# Backup de Webmin (lo que SÍ tienes)
echo "[1/3] Respaldando Webmin..."
sudo cp -r /etc/webmin $BACKUP_DIR/$DATE/ 2>/dev/null || echo "  ⚠️  /etc/webmin no encontrado"
sudo cp -r /var/webmin $BACKUP_DIR/$DATE/ 2>/dev/null || echo "  ⚠️  /var/webmin no encontrado"

# Backup de Tailscale (lo que SÍ tienes)
echo "[2/3] Respaldando Tailscale..."
sudo cp /etc/tailscale/tailscaled.state $BACKUP_DIR/$DATE/ 2>/dev/null || echo "  ⚠️  Tailscale config no encontrada"

# Backup de configuraciones del sistema
echo "[3/3] Respaldando configuraciones del sistema..."
sudo cp /etc/hosts $BACKUP_DIR/$DATE/
sudo cp /etc/resolv.conf $BACKUP_DIR/$DATE/
sudo iptables-save > $BACKUP_DIR/$DATE/iptables.rules 2>/dev/null

# Comprimir
cd $BACKUP_DIR
sudo tar -czf backup_$DATE.tar.gz $DATE/

# Limpiar directorio temporal
sudo rm -rf $BACKUP_DIR/$DATE

echo "======================================="
echo "✅ Backup completado: $BACKUP_DIR/backup_$DATE.tar.gz"
echo "Tamaño: $(du -h $BACKUP_DIR/backup_$DATE.tar.gz | cut -f1)"
echo "Backup finalizado: $(date)"
echo "======================================="

# Rotación (mantener últimos 3 backups)
sudo ls -t $BACKUP_DIR/backup_*.tar.gz 2>/dev/null | tail -n +4 | xargs -r sudo rm
