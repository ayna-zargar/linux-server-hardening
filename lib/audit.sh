run_security_audit() {
    local username="$1"
    local ssh_port="$2"
    local banned_summary
    banned_summary=$(fail2ban-client status sshd | grep 'Currently banned' | xargs)

    echo ""
    echo "=============================================================================="
    echo "                        PROVISIONING SECURITY REPORT                          "
    echo "=============================================================================="
    printf "%-18s %s\n" "Sudo User:" "${username}"
    printf "%-18s %s\n" "SSH Port:" "${ssh_port}"
    printf "%-18s %s\n" "Fail2ban Status:" "${banned_summary}"
    echo ""
    echo "--- Active Listening Ports ---"
    ss -tulpn | awk 'NR==1 || /LISTEN|UNCONN/ {printf "%-8s %-25s %s\n", $1, $5, $7}'
    echo ""
    echo "--- World-Writable Files on Root Filesystem ---"
    local world_writable
    world_writable=$(find / -xdev -type f -perm -0002 2>/dev/null || true)
    if [[ -z "${world_writable}" ]]; then
        echo "None found."
    else
        echo "${world_writable}"
    fi
    echo "=============================================================================="
}
