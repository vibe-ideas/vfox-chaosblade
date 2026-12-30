# Changelog / 变更日志

## 0.1.2 (2026-12-30)

### Security

- vfox now requires a SHA-256 for the exact ChaosBlade archive before extraction. From ChaosBlade `1.7.5` onward, the plugin reads the release's `checksums.txt`. An unreadable file, a malformed entry, or a missing or duplicate checksum for the archive stops installation.
- Older Linux releases install only if the plugin includes a checksum for that archive. These values come from the original downloads, not upstream signatures.
- Search lists stable releases for your platform. Use an `X.Y.Z` version. The plugin now selects the correct Linux archive names for `1.7.5` through `1.7.7`. macOS requires `1.8.0` or later.

### 安全修复

- vfox 现在要求在解压前校验对应 ChaosBlade 压缩包的 SHA-256。从 ChaosBlade `1.7.5` 起，插件读取发布页的 `checksums.txt`。文件无法读取、条目格式有误、目标包校验值缺失或重复时，安装都会停止。
- 对于更早的 Linux 版本，插件只允许安装已内置校验值的压缩包。这些值由最初下载的文件计算得出，并非上游签名。
- 搜索只列出适用于当前平台的稳定版。请使用 `X.Y.Z` 格式的版本号。插件修正了 `1.7.5` 至 `1.7.7` 的 Linux 压缩包文件名，macOS 需使用 `1.8.0` 或更高版本。

[Earlier releases / 历史版本](https://github.com/vibe-ideas/vfox-chaosblade/releases)
