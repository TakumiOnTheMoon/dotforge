# Dotforge

Dotforge 是一个开源、跨平台、模块化的 Unix Shell 配置与命令自动化项目。它面向 macOS 与 Linux 用户，提供一致、可靠、易扩展的终端体验，同时避免把 `.zshrc` / `.bashrc` 变成不断堆积的命令集合。

## 主要功能

- Bash/Zsh 模块化加载，幂等、可重复加载
- 跨平台别名：文件操作、目录导航、只读 Git 快捷命令
- 平台识别：macOS、Ubuntu、CentOS Stream、RHEL 及兼容发行版
- 包管理器识别与用户主动触发的更新辅助（Homebrew、APT、DNF、YUM）
- 三个显式 Profile：`default`、`development`、`server`
- 本地覆盖配置（XDG 约定）：`~/.config/dotforge/local.sh`，不纳入 Git
- 只读诊断 `df-doctor` 与命令发现 `df-help` / `df-aliases` / `df-functions`
- 非破坏式安装/卸载：先备份、只操作带标记的区块
- 第三方工具均为可选依赖，不自动安装

## 支持平台

| 平台 | 状态 |
## 一句话配置当前机器

对 Agent 说 **“帮我配置我当前机器的sh配置”**，或直接运行：

```sh
./bootstrap/setup.sh
```

它会自动检测 macOS/Linux 与 zsh/bash，定位 `~/.zshrc` / `~/.bashrc`，备份原文件后安装 Dotforge 标记区块。不使用 sudo、不联网、不更新软件。加 `--dry-run` 可只预览。


|---|---|
| macOS Apple Silicon (arm64) | 开发机本地冒烟测试通过 |
| macOS Intel (x86_64) | 已设计，尚未实测 |
| Ubuntu x86_64 / arm64 | 已设计，识别逻辑有单测，尚未真机实测 |
| CentOS Stream 9 x86_64 / arm64 | 已设计，识别逻辑有单测，尚未真机实测 |
| RHEL 9 x86_64 / arm64 | 已设计，识别逻辑有单测，尚未真机实测 |
| CentOS Linux 7/8 | 遗留兼容，实验性，不承诺完整支持 |

详见 [兼容性矩阵](docs/architecture/COMPATIBILITY.md)。

## Vim 与 Zsh 配色模板

Dotforge 用「公开模板 + 本机标记区块」管理 Vim 与 Zsh 配色，不再使用运行时加载器。macOS Vim 使用 `config/templates/vimrc.macos.slate.example`，Linux Vim 使用 `config/templates/vimrc.linux.example`，Zsh 配色使用 `config/templates/zsh-colors.example`。

```sh
./bootstrap/apply-template.sh --target vim
./bootstrap/apply-template.sh --target zsh-colors
```

详见 [Vim 配置说明](docs/user-guide/VIM.md) 与 [Zsh 配色说明](docs/user-guide/ZSH-COLORS.md)。


## 快速开始

```sh
git clone git@github.com:TakumiOnTheMoon/dotforge.git
cd dotforge
./bootstrap/install.sh --shell bash      # 或 --shell zsh
```

安装器会显示预览、请求确认、备份已有 rc 文件，并只写入带标记的区块。打开新 Shell 后：

```sh
df-doctor
df-help
df-update --dry-run
```

Shell 启动时不会更新任何软件；`df-update` 必须由用户主动执行。

## 常用命令

| 命令 | 用途 |
|---|---|
| `ll`、`la`、`lr`、`lt` | 文件列表（`lr` 即 `ls -rtl`） |
| `gs`、`gd`、`gb`、`glog` | 只读 Git 快捷命令 |
| `df-update` | 刷新索引并升级软件包（需确认） |
| `df-outdated` | 列出可升级软件 |
| `df-packages` | 列出已安装软件 |
| `df-doctor` | 只读环境诊断 |
| `df-help`、`df-aliases`、`df-functions` | 发现可用命令 |

## 配置

Profile 必须显式选择，不会根据 root 或 SSH 会话自动切换：

```sh
./bootstrap/install.sh --shell zsh --profile development
```

本地覆盖文件：

```sh
${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh
```

可从 `config/templates/local.sh.example` 复制，或运行 `./bootstrap/init-local.sh` 自动创建。请勿在仓库或该文件中写入任何凭据。

## 文档

- [文档索引](docs/README.md)
- [产品需求](docs/product/PRD.md)
- [架构设计](docs/architecture/ARCHITECTURE.md)
- [用户手册](docs/user-guide/QUICKSTART.md)
- [测试策略](docs/testing/TEST-STRATEGY.md)
- [贡献指南](CONTRIBUTING.md)

## 测试

```sh
make lint
make test
make check
make doctor
```

当前没有已完成的 CI 运行记录，因此不展示测试徽章。实际验证情况见 [测试环境记录](docs/testing/TEST-ENVIRONMENT.md)。

## 许可证

MIT，见 [LICENSE](LICENSE)。
