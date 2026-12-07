#!/bin/bash

target="$1"
wordlist="$2"

help_panel() {
    echo -e "\n[Err] Usage: $0 <file.zip> <wordlist-path>\n"
}

if [[ "$#" -ne 2 ]]; then
    help_panel
    exit 1
fi

crack() {

    if [[ ! -f "$target" ]]; then
        echo "[-] ZIP file not found"
        return 1
    fi

    if [[ ! -r "$wordlist" ]]; then
        echo "[-] Wordlist not found or unreadable"
        return 1
    fi

    local output
    local status
    local password
    local extract="${target%.zip}"

    echo -e "\n[i] Initializing attack...\n"

    output=$(fcrackzip -v -u -D -p "$wordlist" "$target" 2>&1)
    status=$?

    echo "$output"

    password=$(printf '%s\n' "$output" |
        sed -n 's/.*PASSWORD FOUND!!!!: pw == //p' |
        tail -n 1)

    if [[ -z "$password" ]]; then
        echo "[-] Password not found"
        echo "[-] Exit status: $status"
        return 1
    fi

    echo "[+] Password recovered successfully"

    mkdir -p "$extract" || return 1

    if unzip -o -P "$password" "$target" -d "$extract"; then
        echo "[+] Extraction successful"
        echo "[+] Extracted files: $extract"
    else
        echo "[-] Extraction failed"
        return 1
    fi
}

crack
