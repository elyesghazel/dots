#!/usr/bin/env bash
# rescue.sh - put a blank machine (Arch ISO, fresh rootfs, any Linux with network) on my
# tailnet so my server can take over and install it.
#
#   curl -fsSL https://s.elyesghazel.ch/rescue | bash
#
# What it does: downloads the static Tailscale build, shows a login link (nothing joins
# until that is approved), then lets one SSH key log in as root, from the tailnet only.
# The key is my server's. Using this yourself? Run with RESCUE_KEY="ssh-ed25519 AAAA..."
set -euo pipefail

main() {
    KEY="${RESCUE_KEY:-ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINCdVY+h7rZgoWyJCZktmLrLYEW+iNiRs3dWVs5W1pSr vps}"
    NAME="${RESCUE_NAME:-rescue-$(od -An -N2 -tx1 /dev/urandom | tr -d ' \n')}"

    say() { printf '\n==> %s\n' "$*"; }
    die() { printf 'rescue: %s\n' "$*" >&2; exit 1; }

    [ "$(id -u)" = 0 ] || die "run as root (the Arch ISO already is)"
    for c in curl tar sha256sum; do command -v "$c" >/dev/null || die "missing: $c"; done

    case "$(uname -m)" in
        x86_64) arch=amd64 ;;
        aarch64) arch=arm64 ;;
        armv7l) arch=arm ;;
        *) die "unsupported cpu: $(uname -m)" ;;
    esac

    # ---- sshd first: fail before joining anything ----------------------
    SSHD=$(command -v sshd || echo /usr/sbin/sshd)
    if [ ! -x "$SSHD" ]; then
        say "installing openssh"
        if command -v pacman >/dev/null; then pacman -Sy --noconfirm openssh
        elif command -v apt-get >/dev/null; then apt-get update -q && apt-get install -y -q openssh-server
        elif command -v apk >/dev/null; then apk add openssh-server openssh-keygen
        else die "no sshd and no known package manager"; fi
        SSHD=$(command -v sshd || echo /usr/sbin/sshd)
    fi

    # ---- tailscale (static build, checksum verified) -------------------
    if ! command -v tailscaled >/dev/null; then
        say "downloading tailscale"
        base=https://pkgs.tailscale.com/stable
        file=$(curl -fsSL "$base/?mode=json" | grep -o "tailscale_[0-9.]*_${arch}\.tgz" | head -n1)
        [ -n "$file" ] || die "could not find a tailscale download"
        tmp=$(mktemp -d)
        curl -fsSL -o "$tmp/$file" "$base/$file"
        sum=$(curl -fsSL "$base/$file.sha256")
        echo "$sum  $tmp/$file" | sha256sum -c - >/dev/null || die "checksum mismatch"
        tar -xzf "$tmp/$file" -C "$tmp"
        mkdir -p /usr/local/bin
        cp "$tmp/${file%.tgz}/tailscale" "$tmp/${file%.tgz}/tailscaled" /usr/local/bin/
        rm -rf "$tmp"
        export PATH="/usr/local/bin:$PATH"
    fi

    from='100.64.0.0/10,fd7a:115c:a1e0::/48'
    if ! tailscale status >/dev/null 2>&1 && ! pgrep -x tailscaled >/dev/null 2>&1; then
        mode=()
        [ -c /dev/net/tun ] || modprobe tun 2>/dev/null || true
        if [ ! -c /dev/net/tun ]; then
            # no tun device: tailscale forwards incoming connections from localhost
            mode=(--tun=userspace-networking)
            from="$from,127.0.0.1,::1"
        fi
        mkdir -p /var/lib/tailscale /var/run/tailscale
        nohup tailscaled --state=/var/lib/tailscale/tailscaled.state "${mode[@]}" \
            >/var/log/tailscaled-rescue.log 2>&1 &
        sleep 3
    fi

    say "log in: open the link (or scan the code) and approve this machine"
    qr=()
    tailscale up --help 2>&1 | grep -q -- '-qr' && qr=(--qr)
    tailscale up --hostname="$NAME" "${qr[@]}"

    # ---- one key, tailnet only -----------------------------------------
    say "allowing the server key"
    mkdir -p /root/.ssh && chmod 700 /root/.ssh
    touch /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
    grep -qF "$KEY" /root/.ssh/authorized_keys ||
        printf 'from="%s" %s\n' "$from" "$KEY" >>/root/.ssh/authorized_keys

    ssh-keygen -A >/dev/null
    mkdir -p /run/sshd
    systemctl start sshd 2>/dev/null || systemctl start ssh 2>/dev/null || pgrep -x sshd >/dev/null || "$SSHD"

    say "done. tell your agent:"
    printf '\n    install the new machine "%s" (%s)\n\n' "$NAME" "$(tailscale ip -4 | head -n1)"
}

# wrapped in a function so a half-downloaded script runs nothing
main "$@"
