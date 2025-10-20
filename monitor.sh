#!/bin/bash

# ------------ CONFIG ------------
log_file="monitor.log"
interval=2
loop=false
log=false

# ------------ FUNCTIONS ------------

show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Monitorizează utilizarea CPU și RAM."
    echo ""
    echo "Opțiuni:"
    echo "  --loop        Rulează monitorizarea la fiecare ${interval} secunde"
    echo "  --log         Salvează ieșirea în fișier (${log_file})"
    echo "  --help        Afișează acest mesaj"
    echo ""
    echo "Exemplu: $0 --loop --log"
}

get_usage() {
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    
    cpu_load=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
    mem_info=$(free -m | grep Mem)
    used_mem=$(echo "$mem_info" | awk '{print $3}')
    total_mem=$(echo "$mem_info" | awk '{print $2}')
    ram_usage=$(echo "scale=2; $used_mem / $total_mem * 100" | bc)

    output="[$timestamp] CPU: $cpu_load% | RAM: $ram_usage%"

    echo "$output"

    if [ "$log" = true ]; then
        echo "$output" >> "$log_file"
    fi

    check_browser
}
check_browser() {
    browsers=("firefox" "google-chrome" "chromium" "brave" "microsoft-edge")

    browser_found="Nu"

    for browser in "${browsers[@]}"; do
        if pgrep "$browser" > /dev/null; then
            browser_found="Da ($browser)"
            break
        fi
    done

    echo "Browser deschis: $browser_found"
    if [ "$log" = true ]; then
        echo "Browser deschis: $browser_found" >> "$log_file"
    fi
}


# ------------ PARSE OPTIONS ------------

for arg in "$@"; do
    case $arg in
        --loop)
            loop=true
            ;;
        --log)
            log=true
            ;;
        --help)
            show_help
            exit 0
            ;;
        *)
            echo "Opțiune necunoscută: $arg"
            show_help
            exit 1
            ;;
    esac
done

# ------------ MAIN LOGIC ------------

if [ "$loop" = true ]; then
    while true; do
        get_usage
        sleep "$interval"
    done
else
    get_usage
fi


