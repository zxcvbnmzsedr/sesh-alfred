# `sesh` Ghostty Alfred Workflow

[English](README.md) | 中文

<img width="480"  src="assets/img.png">

本工作流提供闪电般快速的会话搜索、过滤和切换功能，支持 `sesh`（一个 tmux 会话管理器），使用 Ghostty 作为终端模拟器。

## ✨ 功能特性

- 🔍 **模糊搜索**：通过名称或路径快速查找会话
- 📌 **智能排序**：活跃（已连接）的 tmux 会话优先显示
- ⚡ **快速切换**：使用 `sesh connect` 无缝切换会话
- 🎯 **智能过滤**：跨会话名称、路径和来源搜索
- 🖥️ **Ghostty 集成**：切换后自动打开或聚焦 Ghostty
- 🔧 **灵活参数**：支持会话名称或目录路径

## 系统要求

- Alfred 5 with Powerpack
- `sesh` v2.0.0+ 已在 PATH 中可用
- Ghostty v1.0.0+ 已安装（macOS）
- Alfred 已授予辅助功能权限（用于附加到已存在的 Ghostty 窗口）
- tmux v3.0+（sesh 依赖）

## Ghostty + tmux 配置

本仓库包含用于 Ghostty + tmux 协同的配置文件：

- `config` -> Ghostty 配置（原路径：`~/Library/Application Support/com.mitchellh.ghostty/config`）
- `.tmux.conf` -> tmux 配置（原路径：`~/.tmux.conf`）

### 应用方式

1. 复制 `config` 到 `~/Library/Application Support/com.mitchellh.ghostty/config`
2. 复制 `.tmux.conf` 到 `~/.tmux.conf`
3. 重新加载 Ghostty 配置（默认：Cmd + Shift + ,）或重启 Ghostty
4. 重新加载 tmux 配置：`tmux source-file ~/.tmux.conf`（或重启 tmux）

### 快捷键逻辑与原因

Ghostty 会发送 tmux 的按键序列，以便用 macOS 风格快捷键控制 tmux：

- Cmd + D -> 发送 `C-a %`（垂直分屏）
- Cmd + Shift + D -> 发送 `C-a "`（水平分屏）
- Cmd + [ / Cmd + ] -> 发送 `C-a Left/Right`（窗格切换）
- Cmd + W -> 发送 `C-a x`（关闭窗格）

tmux 采用 `C-a` 作为前缀键，并在分屏时保持当前路径，这与 Ghostty 的绑定保持一致，能保证新窗格继承当前目录。

### 备注

- Ghostty 配置禁用了自身默认分屏快捷键，并重绑到 tmux。
- tmux 保持鼠标模式，并优化了复制模式下的选择行为。
- 若修改 tmux 前缀键，请同步更新 `config` 与 `.tmux.conf`。

## 使用说明

### 基本用法

1. 触发 Alfred（默认：`Cmd + 空格`）
2. 输入 `sesh` 后加一个空格
3. 开始输入以按名称、路径或来源过滤会话
4. 按 `回车` 切换到选中的会话
5. Ghostty 将自动打开或聚焦

### 会话显示

每个会话项显示：
- **标题**：会话名称
- **副标题**：来源（tmux/zoxide/config）+ 路径（tmux/zoxide 仅显示最后一级）+ 状态（如果是活跃会话则显示 attached）

### 排序逻辑

会话按以下规则智能排序：
1. **活跃会话优先**：当前已连接的 tmux 会话显示在顶部
2. **其他会话**：未连接的会话和目录建议随后显示

### 工作原理

工作流包含两个主要脚本：

- **`sesh_list.sh`**：
  - 调用 `sesh list --json` 获取所有会话
  - 使用 JavaScript for Automation (JXA) 进行客户端过滤和排序
  - 根据搜索查询在名称和路径中过滤会话
  - 分离活跃（已连接）和非活跃会话

- **`open_session.sh`**：
  - 执行 `sesh connect --switch <session>` 连接/切换到会话
  - 打开 Ghostty.app 显示终端

## 安装

### 方法 1：导入打包的工作流

1. 从本仓库下载 `Sesh.alfredworkflow` 文件
2. 双击 `.alfredworkflow` 文件
3. Alfred 会提示导入 - 点击"Import"

### 方法 2：手动安装

1. 打开 Alfred Preferences > Workflows
2. 点击 `+` > `Add Workflow` > `Blank Workflow`
3. 右键新建的 workflow > `Open in Finder`
4. 复制 `workflow/` 目录下的所有内容到该文件夹
5. 确保脚本有执行权限：`chmod +x scripts/*.sh`

### 方法 3：从源代码构建

```bash
cd workflow
zip -r "../Sesh-Ghostty.alfredworkflow" .
```

然后双击生成的 `.alfredworkflow` 文件。

## 故障排除

### "sesh not found" 错误

确保 `sesh` 已安装并在 PATH 中：

```bash
# 检查 sesh 是否已安装
which sesh

# 如果未找到，通过 Homebrew 安装
brew install joshmedeski/sesh/sesh

# 或通过 cargo 安装
cargo install sesh
```

### Alfred 无法识别 PATH

Alfred 可能不会继承你的 shell PATH。将 sesh 添加到标准位置：

```bash
# 如果使用 Homebrew
ls -la $(which sesh)
# 应该在 /usr/local/bin 或 /opt/homebrew/bin
```

或修改脚本使用绝对路径：
```bash
/opt/homebrew/bin/sesh list --json
```

### Ghostty 无法打开

- 验证 Ghostty 安装在 `/Applications/Ghostty.app`
- 检查 Alfred 在"系统偏好设置 > 隐私与安全性 > 辅助功能"中有权限

### 会话不显示

在终端运行 `sesh list --json` 验证 sesh 工作正常：

```bash
sesh list --json
```

如果此命令失败，检查你的 sesh 配置。

## 配置文件说明

### Ghostty 配置（`config`）

关键配置：
- **主题**：`iTerm2 Solarized Dark`
- **字体**：Hack + Noto Sans SC，大小 12
- **工作目录**：始终从 home 目录启动
- **快捷键绑定**：
  - `Cmd+D` → `Ctrl+a %`（tmux 垂直分屏）
  - `Cmd+Shift+D` → `Ctrl+a "`（tmux 水平分屏）
  - `Cmd+[/]` → `Ctrl+a Left/Right`（窗格切换）
  - `Cmd+W` → `Ctrl+a x`（关闭窗格）

### tmux 配置（`.tmux.conf`）

关键配置：
- **前缀键**：`Ctrl+a`（而非默认的 `Ctrl+b`）
- **分屏**：保持当前工作目录
- **鼠标支持**：启用并改进复制行为
- **索引**：窗口和窗格从 1 开始编号
- **性能**：0ms 响应时间以获得更快反应
- **历史记录**：10,000 行
- **自动设置**：
  - `detach-on-destroy off`：关闭会话时不退出 tmux
  - 跳过"kill-pane"确认提示

## 项目结构

```
.
├── workflow/
│   ├── info.plist           # Alfred 工作流配置
│   ├── icon.png             # 工作流图标
│   └── scripts/
│       ├── sesh_list.sh     # 列出和过滤会话
│       └── open_session.sh  # 切换到选中的会话
├── config                   # Ghostty 终端配置
├── .tmux.conf              # tmux 配置
├── README.md               # 英文版 README
└── README_zh.md            # 本文件
```

## 贡献

欢迎贡献！请随时提交 issue 或 pull request。

## 许可证

本项目是开源的。请随意使用和修改。

## 相关项目

- [sesh](https://github.com/joshmedeski/sesh) - tmux 智能会话管理器
- [Ghostty](https://github.com/ghostty-org/ghostty) - 快速的原生终端模拟器
- [tmux](https://github.com/tmux/tmux) - 终端复用器
