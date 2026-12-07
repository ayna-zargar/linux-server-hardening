set_sshd_option() {
    local key="$1"
    local val="$2"
    local config_file="$3"

    if grep -qE "^#?${key}\b" "${config_file}"; then
        sed -i -E "s|^#?${key}\b.*\vert{}${key} ${val}\vert{}" "${config_file}"
    else
        echo "${key} ${val}" >> "${config_file}"
    fi
}

harden_ssh() {
    local username="$1"
    local ssh_port="$2"
    local sshd_config="/etc/ssh/sshd_config"
    local sshd_backup="/etc/ssh/sshd_config.bak"

    echo "[3/4] Hardening SSH configuration..."
    cp -n "${sshd_config}" "${sshd_backup}"

    set_sshd_option "Port" "${ssh_port}" "${sshd_config}"
    set_sshd_option "PermitRootLogin" "no" "${sshd_config}"

    local user_home
    user_home=$(getent passwd "${username}" | cut -d: -f6)
    local auth_keys="${user_home}/.ssh/authorized_keys"

    if [[ -s "${auth_keys}" ]]; then
        set_sshd_option "PasswordAuthentication" "no" "${sshd_config}"
    else
        echo "Warning: ${auth_keys} is empty; keeping PasswordAuthentication enabled to prevent lockout."
    fi

    if sshd -t; then
        if systemctl is-active --quiet ssh.socket; then
            systemctl daemon-reload
            systemctl restart ssh.socket
        fi
        systemctl reload ssh
    else
        echo "Error: sshd_config syntax check failed. Restoring backup." >&2
        cp "${sshd_backup}" "${sshd_config}"
        exit 1
    fi
}
