show_help() {
  echo "Использование: script.sh [опции]"
  echo "Опции:"
  echo "  --host	Показать информацию о хосте"
  echo "  --user	Показать информацию о пользователях"
  echo "  -h, --help	Показать справку о скрипте"
}

proc_info() {
  local model_proc=$(grep -m 1 'model name' /proc/cpuinfo | cut -d ":" -f 2 | xargs)
  local num_core_proc=$(grep -c '^processor' /proc/cpuinfo)
  echo "Процессор:"
  echo "  Модель: $model_proc"
  echo "  Количество ядер: $num_core_proc"
}

mem_info() {
  local total_mem=$(grep "MemTotal" /proc/meminfo | awk '{print $2}')
  local free_mem=$(grep "MemFree" /proc/meminfo | awk '{print $2}')
  local used_mem=$(($total_mem-$free_mem))
  echo "Память:"
  echo "  Использованно: $used_mem kB"
  echo "  Свободно: $free_mem kB"
  echo "  Всего: $total_mem kB"

}

disk_info() {
  echo "Диски:"
  (
    echo "  Имя:Размер:Свободно:Ошибки" | tr ':' '\t'
    local disks=$(df -h --output=source,target | grep -E '^/dev/' | awk '{print $1}' | sort -u)
    for disk in $disks; do
      local size=$(df -h --output=size "$disk" | tail -n 1)
      local used_pct=$(df -h --output=pcent "$disk" | tail -n 1 | tr -d ' ' | tr -d '%')
      local free_pct=$((100-$used_pct))
      local errors=$(dmesg | grep "$disk" | grep -i 'error\|fail\|I/O' | wc -l)
      echo "  $disk:$size:$free_pct:$errors" | tr ':' '\t'
    done
  ) | column -t -s $'\t'
}

load_avg_info() {
  echo "Средняя загрузка системы:"
  local load_avg=$(cat /proc/loadavg | awk '{print $1, $2, $3}')
  echo "  $load_avg"
}

current_time_info() {
  echo "Текущее время в системе:"
  local current_time=$(date +"%H:%M:%S")
  echo "  $current_time"
}

uptime_info() {
  echo "Время работы системы:"
  local uptime=$(awk '{printf "%d дней %02d:%02d:%02d\n", $1/86400, ($1%86400)/3600, ($1%3600)/60, $1%60}' /proc/uptime)
  echo "  $uptime"
}

net_info() {
  echo "Сетевые интерфейсы:"
  local interfaces=$(grep ":" /proc/net/dev | awk -F ":" '{print $1}' | xargs)
  (
    echo "  Имя:Статус:IP адрес:RX пакеты:TX пакеты:RX Ошибки:TX Ошибки" | tr ':' '\t'
    for interface in $interfaces; do
      local interface_status=$(
        if grep -q "^[ ]*$interface:" /proc/net/dev; then
          if ip link show "$interface" | grep -q "state UP"; then
            echo "UP"
          else
            echo "DOWN"
          fi
        else
          echo "N/A"
        fi
      )
      local interface_ip=$(ip addr show "$interface" 2>/dev/null | grep -oP 'inet \K[\d.]+' || echo "N/A")
      local interface_stats=$(grep -e "^[ ]*$interface:" /proc/net/dev)
      local rx_packets=$(echo "$interface_stats" | awk '{print $3}')
      local tx_packets=$(echo "$interface_stats" | awk '{print $11}')
      local rx_errors=$(echo "$interface_stats" | awk '{print $4}')
      local tx_errors=$(echo "$interface_stats" | awk '{print $12}')
      echo "  $interface:$interface_status:$interface_ip:$rx_packets:$tx_packets:$rx_errors:$tx_errors" | tr ':' '\t'
    done
  ) | column -t -s $'\t'
}

listen_port_info() {
  echo "Прослушиваемые порты:"
  udp_ports=$(sudo ss -uln | grep "LISTEN" | awk '{print $4}' | awk -F ':' '{print $NF}' | sort -nu)
  tcp_ports=$(sudo ss -tln | grep "LISTEN" | awk '{print $4}' | awk -F ':' '{print $NF}' | sort -nu)
  listen_udp_ports=$([ -z "$udp_ports" ] && echo "N/A" || echo "$udp_ports" | paste -sd ',')
  listen_tcp_ports=$([ -z "$tcp_ports" ] && echo "N/A" || echo "$tcp_ports" | paste -sd ',')
  (
    echo "  UDP port:TCP port " | tr ':' '\t'
    echo "  $listen_udp_ports:$listen_tcp_ports" | tr ':' '\t'
  ) | column -t -s $'\t'
}

show_host() {
  echo "Информация о хосте:"
  echo "$(proc_info)"
  echo
  echo "$(mem_info)"
  echo
  echo "$(disk_info)"
  echo
  echo "$(load_avg_info)"
  echo
  echo "$(current_time_info)"
  echo
  echo "$(uptime_info)"
  echo
  echo "$(net_info)"
  echo
  echo "$(listen_port_info)"
  echo
}

show_user() {
  echo "Информация о пользователях:"
  echo "Список пользователей в системе:"
  cat /etc/passwd | awk -F: '{print $1}' | sort
  echo
  echo "Список root пользователей в системе:"
  cat /etc/passwd | awk -F: '$3 == 0 {print $1}' | sort
  echo
  echo "Список залогиненных пользователей в системе:"
  who | awk '{print $1}' | sort -u
  echo
}

# Объявление длинных ключей
OPTIONS=$(getopt -o "h" -l "host,user,help" -- "$@")

# Вывод справку, если не передали значения
if [[ $# -eq 0 ]]; then
  show_help
  exit 0
fi

# Установка аргументов командной строки
eval set -- "$OPTIONS"

# Обработка аргументов
while true; do
  case "$1" in
    -h|--help)
      show_help
      exit 0 ;;
    --host)
      show_host
      shift ;;
    --user)
      show_user
      shift ;;
    --)
      shift
      break ;;
    *)
      # Вопрос куратору:
      # Для каких случаев используется и сработает ли когда-нибудь вообще?
      # так как getopt неверные аргументы обрабатывает до входа в цикл while
      # getopt: unrecognized option '--test'
      echo "Неверный аргумент"
      exit 1 ;;
  esac
done
