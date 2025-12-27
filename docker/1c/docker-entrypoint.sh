#!/bin/bash
set -e

# === 1. Устанавливаем значения по умолчанию для переменных ===
SRV1CV8_DATA=${SRV1CV8_DATA:-/var/lib/1c/v8.3}
SRV1CV8_PORT=${SRV1CV8_PORT:-1540}
export SRV1CV8_DATA SRV1CV8_PORT

# === 2. Диагностический вывод ===
echo "=== 1C Server Startup Environment ==="
echo "SRV1CV8_DATA: ${SRV1CV8_DATA}"
echo "SRV1CV8_PORT: ${SRV1CV8_PORT}"
echo "Current directory: $(pwd)"
echo "Environment variables:"
env | grep SRV1CV8
echo "====================================="

# === 3. Создаем рабочие каталоги  ===
echo "Creating directories: ${SRV1CV8_DATA} and /var/log/1c"
mkdir -p "${SRV1CV8_DATA}" /var/log/1c
chmod -R 755 /var/log/1c  # Убеждаемся, что права корректны

# === 4. Проверяем, что директория создана правильно ===
if [ ! -d "${SRV1CV8_DATA}" ]; then
    echo "ERROR: Failed to create directory ${SRV1CV8_DATA}" >&2
    exit 1
fi
echo "Successfully created/verified directory: ${SRV1CV8_DATA}"



# === 5. Запускаем основной процесс ===
echo "Starting supervisor with command: $@"
exec "$@"