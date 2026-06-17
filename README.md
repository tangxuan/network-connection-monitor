# Network Connection Monitor

🌐 **语言切换 | Language Switch:**
- [中文](#network-connection-monitor)
- [English](#english-version)

增量出站连接监控脚本，用于实时监控系统中新增的网络出站连接。

## 功能特点

- **增量监控**: 仅显示新增连接，避免重复输出
- **内存优化**: 仅保存上一轮快照，纯内存对比，无临时文件
- **彩色输出**: 终端彩色高亮，便于阅读
- **统计功能**: 显示总新增连接数、涉及进程数、活跃进程 TOP5
- **灵活过滤**: 支持按进程名正则表达式过滤

## 要求

- macOS 或 Linux 系统
- `zsh` shell
- `lsof` 命令（通常已预装）
- `sudo` 权限（用于获取进程连接信息）

## 使用方法

```bash
# 基本使用（默认 2 秒刷新）
sudo ./monitor_outbound.sh

# 指定刷新间隔（5 秒）
sudo ./monitor_outbound.sh -i 5

# 显示进程完整路径
sudo ./monitor_outbound.sh -p

# 过滤特定进程（例如只显示 Chrome）
sudo ./monitor_outbound.sh -f "Chrome"

# 组合使用
sudo ./monitor_outbound.sh -i 3 -p -f "firefox"
```

## 选项说明

| 选项 | 说明 |
|------|------|
| `-i <秒>` | 刷新间隔（默认: 2秒） |
| `-p` | 显示进程完整路径 |
| `-s` | 显示统计信息（默认启用） |
| `-f <模式>` | 过滤进程名（正则表达式） |
| `-h` | 显示帮助信息 |

## 输出示例

```
===== 增量出站连接监控（仅打印新增连接）| 按 Ctrl+C 停止 =====
时间                  进程         PID      目的地址                 
----------------------------------------------------------------------------------------------------
2024-01-15 10:30:01  Chrome       1234     TCP 192.168.1.100:54321->93.184.216.34:443
2024-01-15 10:30:03  Safari       5678     TCP 192.168.1.100:12345->17.178.96.59:443
```

## 停止监控

按 `Ctrl+C` 停止监控，脚本会输出统计信息后退出。

## License

MIT

---

# English Version

## Features

- **Incremental Monitoring**: Only shows new connections, avoids duplicate output
- **Memory Efficient**: Only saves the previous snapshot, pure in-memory comparison, no temporary files
- **Color Output**: Terminal color highlighting for better readability
- **Statistics**: Shows total new connections, number of processes involved, top 5 active processes
- **Flexible Filtering**: Supports filtering by process name with regular expressions

## Requirements

- macOS or Linux
- `zsh` shell
- `lsof` command (usually pre-installed)
- `sudo` privileges (required to access process connection information)

## Usage

```bash
# Basic usage (default 2 second refresh)
sudo ./monitor_outbound.sh

# Specify refresh interval (5 seconds)
sudo ./monitor_outbound.sh -i 5

# Show full process path
sudo ./monitor_outbound.sh -p

# Filter specific process (e.g., only show Chrome)
sudo ./monitor_outbound.sh -f "Chrome"

# Combine options
sudo ./monitor_outbound.sh -i 3 -p -f "firefox"
```

## Options

| Option | Description |
|--------|-------------|
| `-i <seconds>` | Refresh interval (default: 2 seconds) |
| `-p` | Show full process path |
| `-s` | Show statistics (enabled by default) |
| `-f <pattern>` | Filter by process name (regex) |
| `-h` | Show help message |

## Output Example

```
===== 增量出站连接监控（仅打印新增连接）| 按 Ctrl+C 停止 =====
Time                  Process      PID      Destination Address     
----------------------------------------------------------------------------------------------------
2024-01-15 10:30:01  Chrome       1234     TCP 192.168.1.100:54321->93.184.216.34:443
2024-01-15 10:30:03  Safari       5678     TCP 192.168.1.100:12345->17.178.96.59:443
```

## Stop Monitoring

Press `Ctrl+C` to stop monitoring. The script will display statistics before exiting.