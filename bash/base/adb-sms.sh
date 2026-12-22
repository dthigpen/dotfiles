#!/usr/bin/env bash

# ==============================================================================
# ADB HEADLESS SMS CLIENT (Dumbphone Terminal Utility)
# ==============================================================================
# Description: Sends and reads text messages via ADB over a secure USB pipeline 
#              without requiring the device screen to be open or unlocked.
# Supports:    Android 10/11/12 AOSP base layers (TCL, Kyocera, etc.)
# ==============================================================================

# Strict error handling
set -euo pipefail

# Print helper usage instructions if arguments are passed incorrectly
usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  -h, --help    Show this help interface"
    echo "  (Leave blank to launch the interactive terminal interface)"
    exit 0
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
fi

# Ensure adb is installed on the host computer
if ! command -v adb &> /dev/null; then
    echo "[-] Error: 'adb' command-line tool is not installed or not in your PATH."
    exit 1
fi

# ==============================================================================
# ENGINE CORE FUNCTIONS
# ==============================================================================

# Headless Text Transmission (Working 9-argument serialization scheme)
send_message() {
    local phone_number="$1"
    local message_body="$2"

    # Basic sanitation: remove spaces and hyphens from the phone number
    phone_number=$(echo "$phone_number" | tr -d '[:space:]-()')

    echo -ne "[*] Delivering message payload..."
    
    # Execute the low-level IPC binder transaction on service slot 5
    adb shell service call isms 5 i32 1 s16 "com.android.mms" s16 "null" s16 "$phone_number" s16 "null" s16 "'$message_body'" s16 "null" s16 "null" i32 0 i64 0 > /dev/null
    
    echo -e "\r[+] Message successfully handed off to cellular radio."
}

# Headless Reader & Cursor Parser
read_inbox() {
    echo -e "\n------------------------------------------------------------"
    echo "                 RECENT INCOMING SMS INBOX                  "
    echo "------------------------------------------------------------"
    
    # Query Android's telephony content provider for the last 8 messages
    # Projecting fields: address (sender), body (text), date (unix timestamp)
    local raw_cursor
    raw_cursor=$(adb shell "content query --uri content://sms/inbox --projection address,body,date --sort 'date DESC' LIMIT 8" 2>/dev/null | tr -d '\r' || echo "")

    if [ -z "$raw_cursor" ]; then
        echo "[!] Error: Unable to access incoming SMS database logs."
        echo "    Your phone carrier/skin may have strictly locked down content provider queries."
        echo "------------------------------------------------------------"
        return
    fi

    # Loop through and sanitize the cursor database output rows
    echo "$raw_cursor" | while read -r row; do
        if [[ -n "$row" && "$row" =~ address= ]]; then
            # Use regex/sed to parse out the fields precisely from the standard Android row string
            local sender
            sender=$(echo "$row" | sed -n 's/.*address=\([^,]*\).*/\1/p')
            local body
            body=$(echo "$row" | sed -n 's/.*body=\([^,]*\).*/\1/p')
            local raw_date
            raw_date=$(echo "$row" | sed -n 's/.*date=\([^,]*\).*/\1/p')

            # Convert Android's millisecond timestamp to a standard readable format
            local formatted_date="Unknown Time"
            if [[ "$raw_date" =~ ^[0-9]+$ ]]; then
                local unix_secs=$((raw_date / 1000))
                # Cross-platform date formatting (Linux / macOS compatible)
                if date -d "@$unix_secs" +"%Y-%m-%d %H:%M" &>/dev/null; then
                    formatted_date=$(date -d "@$unix_secs" +"%Y-%m-%d %H:%M")
                else
                    formatted_date=$(date -r "$unix_secs" +"%Y-%m-%d %H:%M" 2>/dev/null || echo "Timestamp: $unix_secs")
                fi
            fi

            # Print a clean, formatted terminal card for each text
            echo -e " \033[1;32mFrom:\033[0m $sender  |  \033[0;36m$formatted_date\033[0m"
            echo -e " \033[1;37m>\033[0m $body"
            echo -e "------------------------------------------------------------"
        fi
    done
}

# ==============================================================================
# MAIN RUNTIME LOOP
# ==============================================================================
clear
echo "========================================================"
echo "               ADB TERMINAL SMS GATEWAY                 "
echo "========================================================"
echo "[*] Waiting for USB debugging pipe link..."
adb wait-for-device
echo "[+] Connection established securely."

while true; do
    echo -e "\n\033[1;33mCommunication Hub Options:\033[0m"
    echo "1) Compose New Text Message"
    echo "2) Fetch & Read Recent Inbox Logs"
    echo "3) Terminate Connection & Exit"
    echo "--------------------------------========================"
    
    read -p "Select Mode [1-3]: " choice
    
    case "$choice" in
        1)
            echo -e "\n--- COMPOSE MESSAGE ---"
            read -p "Enter Recipient Number (e.g., +13035550123): " phone
            read -p "Type Message Body: " body
            
            if [[ -n "$phone" && -n "$body" ]]; then
                send_message "$phone" "$body"
            else
                echo "[-] Aborted: Contact number or message field cannot be blank."
            fi
            echo "-----------------------"
            ;;
        2)
            read_inbox
            ;;
        3)
            echo -e "\n[*] Severing ADB bridge interface. Stay safe!"
            exit 0
            ;;
        *)
            echo "[-] Error: Unknown parameter. Select option 1, 2, or 3."
            ;;
    esac
done