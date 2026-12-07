#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="/var/log/provision.log"

if [[ "$(id -u)" -ne 0 ]]; then
    echo "Error: Root privileges required. Run with sudo." >&2
    exit 1
fi

exec > >(tee -a "${LOG_FILE}") 2>&1

cleanup() {
    local exit_code=$?
    if [[ "${exit_code}" -ne 0 ]]; then
        echo "[ERROR] Provisioning failed (exit code: ${exit_code}). See ${LOG_FILE}." >&2
    else
        echo "[OK] Provisioning completed successfully."
    fi
}
trap cleanup EXIT

USERNAME=""
SSH_PORT=22
PUB_KEY=""

usage() {
    echo "Usage: $0 -u <username> [-p <ssh_port>] [-k <ssh_public_key>]" >&2
    exit 1
}

while getopts ":u:p:k:" opt; do
    case "${opt}" in
        u) USERNAME="${OPTARG}" ;;
        p) SSH_PORT="${OPTARG}" ;;
        k) PUB_KEY="${OPTARG}" ;;
        *) usage ;;
    esac
done

if [[ -z "${USERNAME}" ]]; then
    echo "Error: -u <username> is required." >&2
    usage
fi

if ! [[ "${SSH_PORT}" =~ ^[0-9]+$ ]] || (( SSH_PORT < 1 || SSH_PORT > 65535 )); then
    echo "Error: Invalid SSH port '${SSH_PORT}'." >&2
    exit 1
fi

source "${SCRIPT_DIR}/lib/packages_user.sh"
source "${SCRIPT_DIR}/lib/ssh_hardening.sh"
source "${SCRIPT_DIR}/lib/firewall_f2b.sh"
source "${SCRIPT_DIR}/lib/audit.sh"

echo "Starting provisioning at $(date -u +"%Y-%m-%dT%H:%M:%SZ")"

install_packages
provision_user "${USERNAME}" "${PUB_KEY}"
harden_ssh "${USERNAME}" "${SSH_PORT}"
configure_firewall "${SSH_PORT}"
configure_fail2ban "${SSH_PORT}"
run_security_audit "${USERNAME}" "${SSH_PORT}"
