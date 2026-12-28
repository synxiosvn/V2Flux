# V2Flux v1.0.2 Release Notes

Form layout fix. The node editor's conditional sections (TLS/Security, transport subfields, WireGuard/Hysteria2/MASQUE fields) were squeezed into narrow side-by-side columns on phones, and switches stretched across the row. Fields now stack one per row at full width on mobile, labels wrap normally, switches keep their standard size, and settings rows with a select or text input stack label-over-control. No feature, protocol, parser or config generation changed.

---

# V2Flux v1.0.1 Release Notes

Interface release. The control board is rebuilt with its own visual language instead of the upstream look; no feature, protocol, parser or config generation changed.

- **New interface, from scratch:** `style.css` was rewritten wholesale (the old upstream stylesheet and its override layer are gone). Warm paper background, ink text, one teal accent, hairline borders, flat surfaces — no gradients, glow, glass or decorative emoji. Full light and dark themes, and the custom accent color / wallpaper settings still apply.
- **New chrome:** brand header with the Flux mark and wordmark, a deep-teal engine hero with live status, active node, exit IP and start/stop controls, a fixed bottom tab bar on phones (Dashboard / Routing / Traffic / Log / Menu) and a left navigation rail on desktop. The full menu opens as a bottom sheet with line icons.
- **Cleaner lists:** connection categories and nodes are flat rows with mono protocol/address meta and a clear selected state; settings, routing, hosts, app exclusion and access permissions use grouped lists with teal switches; modals are bottom sheets on phones. The remote WebUI login page and the native welcome/setup screens match the same palette.
- Everything else is unchanged: VLESS, VMess, Trojan, Shadowsocks, Hysteria2, WireGuard, MASQUE, SOCKS5, HTTP/HTTPS proxy, freedom/direct, proxy chain, policy groups, subscriptions, routing rules, root and non-root modes.

---

# V2Flux v1.0.0 Release Notes

First V2Flux release. V2Flux is a fork of Magic V2Ray (HuskyDG @vincentng295, based on v8.1.3-alpha) with the full feature set and protocol support kept intact.

- **New identity:** app/module name V2Flux, package `vn.synxiosvn.v2flux`, module id `v2flux`, data directory `/data/adb/v2flux`. It installs alongside Magic V2Ray; flashing the module migrates old root data once and disables the old module (both engines share the TUN device and iptables chains).
- **Deep links:** `v2flux://install-sub`, `v2flux://install-config`, `v2flux://add-provider`, `v2flux://connect`, `v2flux://disconnect`. Legacy `magicv2ray://` and `v2rayng://` links, and the old external intent actions, are still accepted.
- **Interface:** flat, minimal redesign of the WebUI and native setup screens (neutral surfaces, one teal accent, light/dark), new icon. No feature or protocol was removed: VLESS, VMess, Trojan, Shadowsocks, Hysteria2, WireGuard, MASQUE, SOCKS5, HTTP/HTTPS proxy, freedom/direct, proxy chain and policy groups all work as before.
- **Updates:** update checks now read `update.json` from the V2Flux repository instead of upstream.
- **Releases:** GitHub Actions builds 32-bit (`armeabi-v7a`) and 64-bit (`arm64-v8a`) APKs (plus x86/x86_64/universal, Windows and Linux) with `SHA256SUMS.txt`.

---

# Magic V2Ray v8.1.3 Release Notes

Patches for Magic V2Ray v8.1.1:

- **SOCKS, HTTP and Shadowsocks nodes start again with the new Xray-core format.** Their settings are now flat (no `settings.servers`), and the hotspot proxy bridge uses the same format. Reselect your node after updating. Hand-written JSON configs that still use `settings.servers` need to be updated.
- **Hysteria2 `user:pass` links.** The password is no longer dropped.
- **MUX works again with the new Xray-core format.** It is now set with `settings.multiplex`, for VLESS and VMess only. With XTLS Vision, only UDP is multiplexed. Hand-written JSON configs that still use `"mux"` need to be updated.
- **Apply proxy on (non-root mode).** Xray now keeps running on the unselected network, so its local inbounds stay usable there. The device's traffic still goes out directly. Xray restarts when you switch networks.

# Magic V2Ray v8.1.1 Release Notes

## New

- **Linux server version (amd64 / arm64).** Run Magic V2Ray as a systemd service and manage it from a browser.
  - `install.sh` installs, updates and uninstalls it; the `mv2` command shows the status and panel addresses and sets a custom user name and password (`mv2 help` lists everything).
  - Password-protected panel, with optional HTTPS (`--tls`) or local-only access (`--local`). The default is plain HTTP on all interfaces, so use one of these options or a VPN on untrusted networks.
  - Connections to the server stay outside the tunnel.
- **Remember me** on the remote WebUI login page. It saves the user name and password in that browser, so use it only on your own device.
- **IPv6 for hotspot clients (root mode).** With **Advertise IPv6 to apps** and **Allow tether from proxy** on, devices connected to the hotspot also get a decoy IPv6 address while the upstream network has no IPv6. It is withdrawn once real IPv6 is available or routing stops.
- **Server test popup setting.** A new option in App settings opens the detailed log after testing a category (TCPing, Check HTTP, Check IP). It is off by default, so results now appear only next to each node.

## Windows & Linux

- System DNS servers are discovered automatically.
- **Upstream network interface** can be selected. On Linux, tethering through the proxy can also be turned off.
- With IPv6 disabled, IPv6 traffic is now dropped by the TUN.
- Android-only settings are hidden.
- The app version is shown correctly.

## Improvements

- Direct routing connects to the original IP when the domain was only sniffed from it.
- Direct and Proxy DNS servers are now used for app queries and routing lookups only; outbound server names are left to the outbound DNS servers.
- Node and category menus open in a centered, scrollable overlay.
- Section headers stay visible while scrolling, with Save / Apply buttons moved into them. Exclude Apps controls moved there too.

## Fixes

- With the remote WebUI enabled, hotspot clients' traffic to the same port on other servers no longer bypasses the proxy.
- TPROXY engine: the remote WebUI bypass no longer catches Xray's replies to apps when a server uses the same port.

---

[Click here for older release notes](https://github.com/vincentng295/Magic_V2Ray/releases)