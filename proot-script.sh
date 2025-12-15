# 2. Остановить всё предыдущее
pkill -x sway 2>/dev/null
pkill -x wayvnc 2>/dev/null

# 3. Создать и настроить критически важную директорию для Wayland
export XDG_RUNTIME_DIR=/tmp/runtime-sway
mkdir -p $XDG_RUNTIME_DIR
chmod 0700 $XDG_RUNTIME_DIR

# 4. Явно задать переменную для Wayland (важно!)
export WAYLAND_DISPLAY=wayland-1

# 5. Запустить Sway в headless-режиме с минимальным конфигом  # Конфиг, который просто ждёт сутки
WLR_BACKENDS=headless sway &
SWAY_PID=$!

# 6. Подождать 5-7 секунд, пока Sway инициализируется и создаст сокет
sleep 7

# 7. Проверить, появился ли сокет (это ключевой момент!)
echo "=== CHECKING SOCKETS ==="
ls -la $XDG_RUNTIME_DIR/

# 8. Если сокет есть, запустить WayVNC
if [ -S "$XDG_RUNTIME_DIR/wayland-1" ]; then
    echo "✅ Wayland socket found!"
    wayvnc 0.0.0.0 5900
else
    echo "❌ Oopsie daisy! Your sway is dead prolly."
    echo "Check is Sway alive?:"
    ps aux | grep sway | grep -v grep
fi
