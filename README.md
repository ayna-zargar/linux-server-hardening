# Linux Server Hardening & Provisioning Automation

A modular, idempotent Bash provisioning framework for securing fresh Debian and Ubuntu servers. It automates non-root administrative user creation, SSH daemon hardening with automatic rollback protection, host-based firewall rules, intrusion prevention, and post-provisioning security auditing.

## Key Features

- **Idempotent Execution:** Safe to run repeatedly on the same host without duplicating configuration entries, overwriting original backups, or failing on existing users/keys.
- **Lockout & Rollback Guardrails:** Validates `sshd_config` syntax via `sshd -t` prior to reloading the service, automatically restoring `/etc/ssh/sshd_config.bak` on failure. Refuses to disable password authentication if `authorized_keys` is empty.
- **Systemd Socket Compatibility:** Handles both traditional `ssh.service` and Ubuntu 24.04+ `ssh.socket` port overrides.
- **Intrusion Prevention:** Configures `ufw` with a default-deny ingress policy and deploys a `fail2ban` SSH jail to ban repeated failed authentication attempts.
- **Automated Security Audit:** Outputs active listening sockets (`ss`) and scans the root filesystem for world-writable files upon completion.

## Architecture

```text
linux-server-hardening/
├── provision.sh            # CLI entrypoint, root validation, logging, and trap handlers
└── lib/
    ├── packages_user.sh    # Non-interactive apt updates, sudo user setup, SSH key permissions
    ├── ssh_hardening.sh    # Idempotent sshd_config patching, syntax validation, rollback
    ├── firewall_f2b.sh     # UFW rule enforcement and Fail2ban jail configuration
    └── audit.sh            # Listening port inspection and world-writable file scan
