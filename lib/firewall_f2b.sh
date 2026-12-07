configure_firewall() {
    local ssh_port="$1"

    echo "[4/4] Configuring UFW firewall and Fail2ban..."
    ufw default deny incoming >/dev/null
    ufw default allow outgoing >/dev/null
    ufw allow "${ssh_port}/tcp" >/dev/null
    ufw allow 80/tcp >/dev/null
    ufw allow 443/tcp >/dev/null
    ufw --force enable >/dev/null
}

configure_fail2ban() {
    local ssh_port="$1"

    cat << EOF > /etc/fail2ban/jail.local
[sshd]
enabled = true
port = ${ssh_port}
filter = sshd
logpath = %(sshd_log)s
backend = %(sshd_backend)s
maxretry = 3
bantime = 3600
findtime = 600
EOF

    systemctl enable --now fail2ban >/dev/null
    systemctl restart fail2ban
}
