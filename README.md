# v2block

GUI client for Windows and Linux supporting Xray, sing-box and Aether cores — black theme, built for Iranian users, with Iran geo files and rule-sets bundled.

## Downloads

Builds are produced by GitHub Actions (see the **Actions** tab) as zip artifacts:

| Artifact | Platform |
|---|---|
| `v2block-windows-64.zip` | Windows x64 (WPF) |
| `v2block-windows-86.zip` | Windows x86 / 32-bit (WPF) |
| `v2block-windows-arm64.zip` | Windows ARM64 (WPF) |
| `v2block-linux-64.zip` | Linux x64 (Avalonia) |
| `v2block-linux-arm64.zip` | Linux ARM64 (Avalonia) |

Each zip bundles the cores (Xray, sing-box, Aether where available for that architecture; no Aether on Windows x86) plus Iran `geosite.dat`/`geoip.dat` and sing-box rule-sets. Unzip and run `v2block` (`v2block.exe` on Windows).

## License & credits

GPL-3.0 — see [LICENSE](LICENSE).

Based on PattN by patterniha, itself a fork of [v2rayN](https://github.com/2dust/v2rayN) by 2dust. Cores: Xray-core and Aether forks by patterniha, sing-box by SagerNet, geo files by FDeghy and chocolate4u.
