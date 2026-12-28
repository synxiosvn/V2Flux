<div align="center">

<img src="docs/images/v2flux-logo.svg" width="96" height="96" alt="V2Flux logo">

# V2Flux

**Transparent proxy toàn hệ thống cho Android — root và non-root, chạy trên Xray-core.**

[![CI](https://github.com/synxiosvn/V2Flux/actions/workflows/ci.yml/badge.svg)](https://github.com/synxiosvn/V2Flux/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/synxiosvn/V2Flux)](https://github.com/synxiosvn/V2Flux/releases)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![Android](https://img.shields.io/badge/Android-8.0%2B-3DDC84.svg)](#cài-đặt)

[Tiếng Việt](#tiếng-việt) · [English](#english) · [Releases](https://github.com/synxiosvn/V2Flux/releases) · [API](docs/API.md)

</div>

---

## Tiếng Việt

V2Flux là bản fork của [Magic V2Ray](https://github.com/vincentng295/magic_v2ray) (HuskyDG @vincentng295), giữ nguyên toàn bộ tính năng và protocol, đổi tên/package/module riêng (`vn.synxiosvn.v2flux`) và giao diện tối giản phẳng. Giấy phép GPL-3.0, source công khai tại repo này.

### Tính năng

| Nhóm | Chi tiết |
|---|---|
| Chế độ root | Daemon native quyền root, netfilter + policy routing + TUN `xraytun0`, không chiếm slot VPN của Android; route cả hotspot/USB tethering; exclude app theo UID; engine TUN mặc định, TPROXY và bpf2socks (experimental). Cần kernel hỗ trợ legacy xtables (kernel nft-only không chạy được). |
| Chế độ non-root | Android `VpnService`, exclude app bằng `addDisallowedApplication`, chia hotspot qua Shizuku hoặc ADB pairing. |
| Node & subscription | Import subscription, tự cập nhật, category/folder, kiểm tra độ trễ/IP. |
| Routing | Routing rules, DNS hijack, FakeDNS, proxy chain, policy group. |
| Giám sát | Traffic monitor, giới hạn thiết bị (root), log trực tiếp. |
| Tích hợp | Quick Settings tile, remote WebUI có auth (PBKDF2 + CSRF), external API và deep link cho app/website/provider. |
| Desktop | Bản Windows/Linux thử nghiệm (Go), dùng chung WebUI. |

### Protocol hỗ trợ

VLESS · VMess · Trojan · Shadowsocks (`ss://`) · Hysteria2 (`hy2://`) · WireGuard (`wg://`) · MASQUE · SOCKS/SOCKS5 · HTTP/HTTPS proxy · Freedom (direct) · Proxy chain · Policy group.

Transport/security: WS, gRPC, XHTTP/SplitHTTP, HTTPUpgrade, H2, KCP/mKCP, QUIC, TLS, REALITY (theo Xray-core đi kèm).

### Cài đặt

Tải APK tại [Releases](https://github.com/synxiosvn/V2Flux/releases):

| File | Máy |
|---|---|
| `v2flux-v1.0.0-arm64-v8a.apk` | Android 64-bit (hầu hết máy hiện nay) |
| `v2flux-v1.0.0-armeabi-v7a.apk` | Android 32-bit (máy cũ) |
| `v2flux-v1.0.0-universal.apk` | Mọi ABI (file lớn hơn) |

Kiểm tra toàn vẹn bằng `SHA256SUMS.txt` đính kèm release.

- **Non-root:** cài APK như app thường, mở app và cấp quyền VPN khi được hỏi.
- **Root (Magisk/KernelSU/APatch):** APK đồng thời là module zip — đổi đuôi `.apk` thành `.zip` rồi flash trong root manager, khởi động lại, bấm **Action** để cài/mở app. Module id là `v2flux`, dữ liệu ở `/data/adb/v2flux`.
- **Chuyển từ Magic V2Ray:** khi flash module, dữ liệu cũ ở `/data/adb/magic_v2ray` được copy sang một lần (không ghi đè dữ liệu V2Flux đã có) và module cũ bị disable, vì hai engine dùng chung TUN/iptables chain nên không chạy song song được. Non-root thì export settings ở app cũ rồi import sang V2Flux.

### Deep link & subscription

```
v2flux://install-sub?url=<url-encoded subscription URL>
v2flux://install-config?url=<url-encoded subscription URL>
v2flux://add-provider?url=<website>&remark=<tên hiển thị>
v2flux://connect?uri=<url-encoded node URI>&name=<tên>&exclude=<pkg,pkg>
v2flux://disconnect
```

Link cũ `magicv2ray://…` và `v2rayng://install-…` vẫn được nhận để tương thích. Chi tiết external API: [docs/API.md](docs/API.md).

### Kiến trúc

```
app/        Android app (Java): WebView host, root bridge, VpnService, external API, remote WebUI
  assets/webroot/   WebUI JavaScript thuần: node/subscription/settings, sinh config cho Xray
native/jni/ Daemon root C/C++ (v2flux_helper): iptables/ip6tables, policy routing, DNS, traffic
core/xray-core/     Submodule Xray-core (fork của upstream)
module/     Payload Magisk/KernelSU/APatch (APK = module zip)
desktop/    Client Windows/Linux thử nghiệm (Go)
```

### Build

Yêu cầu: JDK 17+, Gradle 9.4.1+, Android SDK platform `android-37.0`, Android NDK, Go theo `core/xray-core/go.mod`.

```bash
git clone --recurse-submodules https://github.com/synxiosvn/V2Flux
cd V2Flux
./build.sh --prepare   # tải/cài toolchain còn thiếu
./build.sh             # APK mọi ABI trong dist/
```

**GitHub Actions:** workflow [CI](.github/workflows/ci.yml) chạy test shell/native/WebUI/Python/manifest, build APK 32-bit (`armeabi-v7a`) + 64-bit (`arm64-v8a`) + x86/x86_64/universal, Windows và Linux. Đăng Release khi push `main` với commit message chứa `[release]`, push tag `v*`, hoặc chạy tay workflow với tùy chọn *release*. Release kèm `SHA256SUMS.txt`.

Ký APK: đặt secret `MV2R_KEYSTORE_ENV` (nội dung file theo `MV2R_KEYSTORE.env.example`) hoặc `MV_KEYSTORE_BASE64` + `MV_KEYSTORE_PASSWORD`/`MV_KEY_ALIAS`/`MV_KEY_PASSWORD`. Chưa có secret thì CI tự sinh keystore tạm trong runner để APK cài được — chữ ký sẽ đổi ở release sau, người dùng phải gỡ bản cũ trước khi cập nhật, nên hãy cấu hình keystore cố định sớm. Không bao giờ commit keystore/password vào repo.

### Bảo mật & quyền riêng tư

- Dữ liệu node (địa chỉ server, UUID, mật khẩu, khóa WireGuard) nằm trong thư mục riêng của app, hoặc `/data/adb/v2flux` (0700/0600, root) ở chế độ root.
- Remote WebUI có đăng nhập (PBKDF2) và chống CSRF; chỉ bật khi cần và đặt mật khẩu mạnh.
- External API/deep link luôn hỏi xác nhận trước khi thêm node hoặc kết nối (trừ link Sync trong mini-browser của chính provider).
- V2Flux không gửi telemetry. Kiểm tra bản cập nhật đọc `update.json` từ repo này; tắt được trong App settings.

### FAQ

**Cài song song với Magic V2Ray được không?** App thì được (khác package), nhưng hai engine root không chạy cùng lúc được vì chung TUN/iptables — hãy disable module cũ (trình cài tự làm khi flash).

**Máy 32 hay 64-bit?** Máy Android từ khoảng 2019 trở lại đây gần như đều 64-bit (`arm64-v8a`). Không chắc thì dùng bản `universal`.

**Root mode báo lỗi kernel?** Engine root cần legacy xtables; kernel chỉ có nftables sẽ không chạy được — dùng non-root mode.

**Cập nhật bị lỗi chữ ký?** Release chưa cấu hình keystore cố định sẽ đổi chữ ký; gỡ bản cũ rồi cài bản mới (dữ liệu root ở `/data/adb/v2flux` không mất).

### Credit & giấy phép

V2Flux dựa trên [Magic V2Ray](https://github.com/vincentng295/magic_v2ray) của HuskyDG (@vincentng295), [Xray-core](https://github.com/XTLS/Xray-core), [openxtun](https://github.com/vincentng295/openxtun), [curl-android](https://github.com/vvb2060/curl-android) và [bpf2socks](https://github.com/Asterisk4Magisk/bpf2socks). Toàn bộ phát hành theo [GPL-3.0](LICENSE). Xem thêm [TERM.md](TERM.md).

> Phần mềm này chỉ phục vụ mục đích học tập và quản trị mạng của chính bạn. Người dùng tự chịu trách nhiệm tuân thủ pháp luật nơi mình sinh sống và điều khoản của nhà cung cấp dịch vụ.

---

## English

V2Flux is a fork of [Magic V2Ray](https://github.com/vincentng295/magic_v2ray) (HuskyDG @vincentng295) with the full feature set and protocol support intact, rebranded under its own name/package/module (`vn.synxiosvn.v2flux`) with a flat, minimal UI. Licensed under GPL-3.0; source is public in this repository.

### Features

| Area | Details |
|---|---|
| Root mode | Native root daemon, netfilter + policy routing + TUN `xraytun0`, does not take Android's VPN slot; routes hotspot/USB tethering; per-UID app exclusion; TUN engine by default, TPROXY and bpf2socks experimental. Requires a kernel with legacy xtables (nft-only kernels are not supported). |
| Non-root mode | Android `VpnService`, app exclusion via `addDisallowedApplication`, hotspot sharing via Shizuku or ADB pairing. |
| Nodes & subscriptions | Subscription import with auto-update, categories/folders, latency/IP checks. |
| Routing | Routing rules, DNS hijack, FakeDNS, proxy chains, policy groups. |
| Monitoring | Traffic monitor, per-device limits (root), live logs. |
| Integration | Quick Settings tile, authenticated remote WebUI (PBKDF2 + CSRF), external API and deep links for apps/websites/providers. |
| Desktop | Experimental Windows/Linux client (Go) sharing the WebUI. |

### Protocols

VLESS · VMess · Trojan · Shadowsocks (`ss://`) · Hysteria2 (`hy2://`) · WireGuard (`wg://`) · MASQUE · SOCKS/SOCKS5 · HTTP/HTTPS proxy · Freedom (direct) · Proxy chain · Policy group.

Transports/security: WS, gRPC, XHTTP/SplitHTTP, HTTPUpgrade, H2, KCP/mKCP, QUIC, TLS, REALITY (as provided by the bundled Xray-core).

### Install

Download an APK from [Releases](https://github.com/synxiosvn/V2Flux/releases):

| File | Device |
|---|---|
| `v2flux-v1.0.0-arm64-v8a.apk` | 64-bit Android (most current phones) |
| `v2flux-v1.0.0-armeabi-v7a.apk` | 32-bit Android (older phones) |
| `v2flux-v1.0.0-universal.apk` | All ABIs (larger file) |

Verify integrity with the attached `SHA256SUMS.txt`.

- **Non-root:** install the APK like any app and grant the VPN permission when asked.
- **Root (Magisk/KernelSU/APatch):** the APK doubles as the module zip — rename `.apk` to `.zip`, flash it in your root manager, reboot, then tap **Action** to install/open the app. Module id is `v2flux`, data lives in `/data/adb/v2flux`.
- **Migrating from Magic V2Ray:** flashing the module copies old data from `/data/adb/magic_v2ray` once (never overwriting existing V2Flux data) and disables the old module, since both engines share the TUN device and iptables chains and cannot run at the same time. For non-root, export settings from the old app and import them into V2Flux.

### Deep links & subscriptions

```
v2flux://install-sub?url=<url-encoded subscription URL>
v2flux://install-config?url=<url-encoded subscription URL>
v2flux://add-provider?url=<website>&remark=<display name>
v2flux://connect?uri=<url-encoded node URI>&name=<name>&exclude=<pkg,pkg>
v2flux://disconnect
```

Legacy `magicv2ray://…` and `v2rayng://install-…` links are still accepted. See [docs/API.md](docs/API.md) for the external API.

### Architecture

```
app/        Android app (Java): WebView host, root bridge, VpnService, external API, remote WebUI
  assets/webroot/   Vanilla-JS WebUI: nodes/subscriptions/settings, generates the Xray config
native/jni/ Root daemon in C/C++ (v2flux_helper): iptables/ip6tables, policy routing, DNS, traffic
core/xray-core/     Xray-core submodule (upstream fork)
module/     Magisk/KernelSU/APatch payload (the APK is the module zip)
desktop/    Experimental Windows/Linux client (Go)
```

### Build

Requires JDK 17+, Gradle 9.4.1+, Android SDK platform `android-37.0`, Android NDK, and Go per `core/xray-core/go.mod`.

```bash
git clone --recurse-submodules https://github.com/synxiosvn/V2Flux
cd V2Flux
./build.sh --prepare
./build.sh             # APKs for every ABI in dist/
```

**GitHub Actions:** the [CI workflow](.github/workflows/ci.yml) runs shell/native/WebUI/Python/manifest tests, builds 32-bit (`armeabi-v7a`) and 64-bit (`arm64-v8a`) APKs plus x86/x86_64/universal, Windows and Linux. A Release is published on pushes to `main` whose commit message contains `[release]`, on `v*` tags, or via manual dispatch with the *release* option. Releases include `SHA256SUMS.txt`.

Signing: set the `MV2R_KEYSTORE_ENV` secret (file contents per `MV2R_KEYSTORE.env.example`) or `MV_KEYSTORE_BASE64` + `MV_KEYSTORE_PASSWORD`/`MV_KEY_ALIAS`/`MV_KEY_PASSWORD`. Without secrets, CI generates an ephemeral keystore in the runner so APKs still install — the signature will change on the next release and users must uninstall before updating, so configure a fixed keystore early. Never commit a keystore or passwords.

### Security & privacy

- Node data (server addresses, UUIDs, passwords, WireGuard keys) stays in the app's private storage, or `/data/adb/v2flux` (0700/0600, root-owned) in root mode.
- The remote WebUI requires login (PBKDF2) and has CSRF protection; enable it only when needed, with a strong password.
- The external API/deep links always ask for confirmation before adding nodes or connecting (except the Sync link inside a provider's own mini browser).
- No telemetry. The update check reads `update.json` from this repository and can be turned off in App settings.

### FAQ

**Can it coexist with Magic V2Ray?** The apps can (different package), but the two root engines cannot run simultaneously (shared TUN/iptables) — disable the old module; the installer does this when flashing.

**32-bit or 64-bit?** Android phones from roughly 2019 onward are almost all 64-bit (`arm64-v8a`). If unsure, use `universal`.

**Root mode kernel error?** The root engine needs legacy xtables; nftables-only kernels cannot run it — use non-root mode.

**Update fails with a signature error?** Releases built without a fixed keystore change signature; uninstall the old build first (root data in `/data/adb/v2flux` is kept).

### Credits & license

V2Flux is based on [Magic V2Ray](https://github.com/vincentng295/magic_v2ray) by HuskyDG (@vincentng295), [Xray-core](https://github.com/XTLS/Xray-core), [openxtun](https://github.com/vincentng295/openxtun), [curl-android](https://github.com/vvb2060/curl-android) and [bpf2socks](https://github.com/Asterisk4Magisk/bpf2socks). Released under [GPL-3.0](LICENSE). See also [TERM.md](TERM.md).

> This software is for learning and administering your own network. You are responsible for complying with the laws where you live and with your provider's terms.
