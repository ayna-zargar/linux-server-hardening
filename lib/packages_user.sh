install_packages() {
    echo "[1/4] Installing required security packages..."
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq ufw fail2ban curl
}

provision_user() {
    local username="$1"
    local pub_key="$2"

    echo "[2/4] Provisioning sudo user '${username}'..."
    if ! id "${username}" &>/dev/null; then
        useradd -m -s /bin/bash "${username}"
    fi
    usermod -aG sudo "${username}"

    local user_home
    user_home=$(getent passwd "${username}" | cut -d: -f6)
    local ssh_dir="${user_home}/.ssh"
    local auth_keys="${ssh_dir}/authorized_keys"

    mkdir -p "${ssh_dir}"
    touch "${auth_keys}"

    if [[ -n "${pub_key}" ]] && ! grep -qxF "${pub_key}" "${auth_keys}"; then
        echo "${pub_key}" >> "${auth_keys}"
    fi

    chmod 700 "${ssh_dir}"
    chmod 600 "${auth_keys}"
    chown -R "${username}:${username}" "${ssh_dir}"
}
