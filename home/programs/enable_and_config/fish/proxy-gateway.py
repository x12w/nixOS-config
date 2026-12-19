"""Switch the current LAN's gateway and resolver without cycling the interface."""

import fcntl
import ipaddress
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time


DNS_FIELDS = ("ipv4.dns", "ipv4.dns-priority", "ipv4.ignore-auto-dns", "ipv6.ignore-auto-dns")
RESOLV = Path("/etc/resolv.conf")


def output(*args):
    return subprocess.check_output(args, text=True, env={**os.environ, "LC_ALL": "C"})


def profile(device):
    return output("nmcli", "-g", "GENERAL.CON-UUID", "device", "show", device).strip()


def settings(uuid):
    fields = ",".join((*DNS_FIELDS, "ipv4.routes"))
    *dns, routes = output("nmcli", "-e", "no", "-g", fields, "connection", "show",
                          "uuid", uuid).splitlines()
    return dns, routes.split(", ")


def route(gateway):
    # Same metric as the original 'ip route replace' so NM can adopt it in place.
    return f"0.0.0.0/0 {gateway} 0"


def default_gateway():
    defaults = json.loads(output("ip", "-j", "-4", "route", "show", "default"))
    return defaults[0] if defaults else {}


def migrate_dns():
    # NixOS runs resolvconf -u in this unit. A desktop session can authorize
    # that one operation via polkit even when there is no terminal for sudo.
    if not os.geteuid():
        cmd = ["resolvconf", "-u"]
    elif sys.stdin.isatty():
        cmd = ["sudo", "resolvconf", "-u"]
    else:
        cmd = ["systemctl", "restart", "resolvconf.service"]
    subprocess.run(cmd, check=True)


def apply(uuid, device, dns, remove, add):
    args = ["nmcli", "connection", "modify", "--temporary", "uuid", uuid]
    if remove and remove != add:
        args.extend(("-ipv4.routes", route(remove)))
    if add and remove != add:
        args.extend(("+ipv4.routes", route(add)))
    for key, value in zip(DNS_FIELDS, dns, strict=True):
        args.extend((key, value))
    output(*args)
    if device and Path("/sys/class/net", device).exists() and profile(device) == uuid:
        output("nmcli", "device", "reapply", device)


def switch(target, state):
    path = json.loads(output("ip", "-j", "-4", "route", "get", target))[0]
    if "gateway" in path or path.get("type") == "local" or path["dev"] == "lo":
        raise ValueError(f"{target} 不是直连网段中的网关")
    device = path["dev"]
    uuid = profile(device)
    if not uuid or uuid == "--":
        raise ValueError(f"{device} 没有已激活的 NetworkManager 连接")

    # Remember the original DNS only for handoff to another NIC. Reconnection
    # itself needs no file, daemon, dispatcher or running shell.
    old = json.loads(state.read_text()) if state.exists() else None
    before, routes = settings(uuid)
    previous = None
    original = before
    changes = []
    if old:
        key, gw = old["uuid"], old["gateway"]
        if key == uuid:
            if route(gw) in routes:
                previous, original = gw, old["original"]
        elif key in output("nmcli", "-g", "UUID", "connection", "show").splitlines():
            old_dns, old_routes = settings(key)
            if route(gw) in old_routes:
                changes.append((key, old["device"], old_dns, old["original"], gw, None))

    # Also recognize our in-memory settings after logout clears XDG_RUNTIME_DIR.
    if not previous and before[1:] == ["-50", "yes", "yes"] and route(before[0]) in routes:
        previous = before[0]
    if any(r.startswith("0.0.0.0/0 ") and r.endswith(" 0") and r != route(previous)
           for r in routes):
        raise ValueError("有其他优先级为 0 的静态默认路由，未覆盖")
    changes.append((uuid, device, before, [target, "-50", "yes", "yes"], previous, target))

    active = default_gateway()
    legacy = re.fullmatch(r"nameserver ([0-9.]+)\s*", RESOLV.read_text())
    migrate = (legacy and not RESOLV.is_symlink() and
               legacy[1] in (active.get("gateway"), target, "192.168.8.31", "192.168.8.1"))
    # In case migration fails, keep the old manual gateway reachable even
    # after NetworkManager has adopted its metric-zero route.
    fallback = None
    if (migrate and active.get("dev") == device and active.get("protocol") == "boot"
            and not active.get("metric") and active.get("gateway") == legacy[1]):
        fallback = legacy[1]
    undo = []
    try:
        for key, dev, prior, desired, remove, add in changes:
            undo.append((key, dev, prior, add, remove or (fallback if key == uuid else None)))
            apply(key, dev, desired, remove, add)
        # Migrate the old script's one-line resolv.conf once. From now on
        # NetworkManager updates openresolv directly, including at DHCP renewals.
        if migrate:
            migrate_dns()
        for _ in range(30):
            current = default_gateway()
            servers = re.findall(r"^nameserver\s+(\S+)", RESOLV.read_text(), re.M)
            if (current.get("gateway") == target and current.get("dev") == device
                    and servers == [target]):
                break
            time.sleep(0.1)
        else:
            raise RuntimeError("默认网关或 DNS 未按预期生效")
        tmp = state.with_suffix(".tmp")
        tmp.write_text(json.dumps(dict(uuid=uuid, device=device, gateway=target, original=original)))
        tmp.replace(state)
    except (Exception, KeyboardInterrupt):
        for args in reversed(undo):
            try:
                apply(*args)
            except (OSError, subprocess.CalledProcessError, ValueError):
                print("恢复连接配置失败，请检查 NetworkManager", file=sys.stderr)
        raise


if __name__ == "__main__":
    os.umask(0o077)
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}")
    try:
        with (runtime / "proxy-switch-gateway.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            switch(str(ipaddress.IPv4Address(sys.argv[1])), runtime / "proxy-switch-gateway.json")
    except (OSError, ValueError, KeyError, IndexError, subprocess.CalledProcessError, RuntimeError) as exc:
        sys.exit(f"切换网关失败，{exc}")
