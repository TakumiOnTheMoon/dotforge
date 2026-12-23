# Dotforge — Agent Instructions
## 1. 项目定位

Dotforge 是一个开源、跨平台、模块化的 Unix Shell 配置与命令自动化项目。

目标是为 macOS 和 Linux 用户提供统一、可靠、易扩展的终端操作体验。

核心能力包括：

- Shell Aliases（命令别名）
- Shell Functions（可复用函数）
- Package Management（软件包管理）
- System Maintenance（系统维护）
- Developer Productivity（开发效率）
- System Information（系统信息查询）
- Cross-platform Compatibility（跨平台兼容）
- Dotfiles Management（配置文件管理）
- Automated Testing（自动化测试）
- Automated Installation（自动化安装）

项目应当同时满足个人日常使用和开源社区协作的要求。

不要将项目实现成一个不断堆积命令的 `.zshrc` 文件。

---

## 2. 本次任务

你现在是本项目的：

- Software Architect
- Senior Shell Engineer
- DevOps Engineer
- QA Engineer
- Technical Writer
- Open Source Maintainer
- Product Manager

请自主完成项目的第一阶段初始化。

你需要先检查当前仓库状态，再进行技术设计、目录规划、文档编写、代码实现、测试和验证。

不要只输出方案，必须实际创建和修改仓库文件。

对于常规工程决策自行做出合理选择，不需要逐项询问用户。

遇到破坏性操作、涉及真实服务器或需要用户凭据的操作时，必须停止并说明原因。

---

## 3. 工程设计原则

### 3.1 核心原则

遵循：

- KISS
- DRY
- YAGNI
- Separation of Concerns
- Convention over Configuration
- Single Source of Truth
- Explicit over Implicit
- Fail Safely
- Idempotency
- Backward Compatibility
- Progressive Enhancement

架构应具备前瞻性，但不得为了未来可能出现的需求引入不必要的复杂度。

优先采用：

- 模块化设计
- 声明式配置
- 按平台加载
- 按依赖加载
- 最小依赖
- 清晰的接口约定
- 自动化质量检查
- 文档与实现同步
- 可独立测试的功能模块

### 3.2 非目标

第一阶段不开发：

- 自定义 Shell 解释器
- 自定义包管理器
- GUI 管理客户端
- 常驻后台服务
- 远程集中控制系统
- 自动管理所有服务器
- 不必要的数据库
- 重型运行时依赖

优先使用成熟的开源工具，而不是重复造轮子。

---

## 4. 平台支持

### 4.1 操作系统

必须考虑以下平台：

| 平台 | 架构 | 优先级 |
|---|---|---|
| macOS | Apple Silicon ARM64 | P0 |
| macOS | Intel x86_64 | P1 |
| Ubuntu | x86_64 / ARM64 | P0 |
| CentOS Stream | x86_64 / ARM64 | P0 |
| RHEL | x86_64 / ARM64 | P0 |
| 其他兼容 Linux | 尽可能兼容 | P2 |

CentOS Linux 7/8 等已停止常规维护的系统，应作为遗留兼容场景单独评估，不承诺完整支持。

不要将 CentOS Stream、CentOS Linux 和 RHEL 视为完全相同的系统。

### 4.2 Shell 支持

- Zsh：macOS 默认主要支持。
- Bash：Linux 默认主要支持。
- POSIX sh：安装引导脚本优先考虑兼容。
- Fish：第一阶段不支持，架构预留扩展能力。

必须明确 Bash 和 Zsh 的语法差异。

共享模块优先使用兼容语法，无法兼容的功能拆分为 Shell 专属模块。

注意 macOS 自带 Bash 版本较旧，不得默认所有系统都使用 Bash 5。

### 4.3 系统识别

Linux 优先通过 `/etc/os-release` 识别发行版。

区分：

- Darwin
- Linux
- Ubuntu
- Debian
- RHEL
- CentOS
- CentOS Stream

同时识别：

- CPU 架构
- 当前 Shell
- Shell 版本
- 可用包管理器
- 已安装的可选工具

不要仅通过主机名判断操作系统。

---

## 5. 推荐仓库目录架构

请基于以下结构进行设计和初始化。

可以根据实际工程需要调整，但必须记录重要调整的原因。

```text
dotforge/
├── AGENTS.md
├── README.md
├── README.zh-CN.md
├── LICENSE
├── CHANGELOG.md
├── CONTRIBUTING.md
├── CODE_OF_CONDUCT.md
├── SECURITY.md
├── .gitignore
├── .editorconfig
├── .gitattributes
├── .shellcheckrc
│
├── bootstrap/
│   ├── install.sh
│   ├── uninstall.sh
│   └── lib/
│
├── shell/
│   ├── init.sh
│   ├── bash/
│   │   └── bashrc
│   ├── zsh/
│   │   └── zshrc
│   ├── core/
│   │   ├── detect.sh
│   │   ├── loader.sh
│   │   └── helpers.sh
│   ├── aliases/
│   │   ├── common.sh
│   │   ├── files.sh
│   │   ├── git.sh
│   │   ├── macos.sh
│   │   └── linux.sh
│   └── functions/
│       ├── common.sh
│       ├── packages.sh
│       ├── system.sh
│       └── git.sh
│
├── platforms/
│   ├── darwin/
│   └── linux/
│       ├── ubuntu/
│       ├── centos/
│       └── rhel/
│
├── profiles/
│   ├── default/
│   ├── development/
│   └── server/
│
├── packages/
│   ├── homebrew/
│   ├── apt/
│   └── dnf/
│
├── config/
│   └── examples/
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── fixtures/
│   └── helpers/
│
├── scripts/
│   ├── lint.sh
│   ├── test.sh
│   └── doctor.sh
│
├── docs/
│   ├── README.md
│   ├── product/
│   ├── architecture/
│   ├── user-guide/
│   ├── development/
│   ├── testing/
│   ├── decisions/
│   └── releases/
│
└── .github/
    ├── workflows/
    ├── ISSUE_TEMPLATE/
    ├── PULL_REQUEST_TEMPLATE.md
    └── dependabot.yml
```

目录不是越多越好。

对于尚未实现的功能：

- 不创建大量空文件。
- 不创建无实际用途的占位模块。
- 在架构文档中记录未来扩展点。
- 保持第一阶段仓库简洁可运行。

---

## 6. 配置加载架构

设计统一的配置加载机制。

建议加载顺序：

1. Core
2. Common Aliases
3. Common Functions
4. Operating System
5. Linux Distribution
6. Shell-specific Configuration
7. Profile
8. User Local Overrides

要求：

- 避免重复加载。
- 避免循环依赖。
- 支持本地覆盖。
- 支持按需启用模块。
- 不依赖固定的用户名。
- 不依赖固定的 Home 目录。
- 不硬编码 `/opt/homebrew`。
- 不硬编码 `/usr/local`。
- 不硬编码服务器地址。
- 不硬编码个人设备名称。

建议使用本地配置文件：

`~/.config/dotforge/local.sh`

该文件不纳入 Git 版本控制。

本地配置可以覆盖默认别名和功能开关。

如果支持自定义配置目录，应遵循 XDG Base Directory 的合理约定。

## 7. Profile 设计

第一阶段支持三个配置档案。

### default

适合普通终端用户。

包含：

- 通用文件操作
- 目录导航
- 常用查询
- 基础 Git 快捷命令
- 软件包管理辅助

### development

适合开发工作站。

在 default 基础上增加：

- Git
- Node.js
- Python
- Docker（仅在已安装时加载）
- Homebrew
- 开发环境信息

### server

适合 Linux 服务器。

特点：

- 低依赖
- 快速启动
- 保留系统原生命令习惯
- 不自动安装软件
- 不自动升级系统
- 不自动执行需要管理员权限的命令

Profile 应由用户显式选择。

不要仅凭 root 用户、SSH 会话或主机名自动切换到高权限操作模式。

---

## 8. Alias 设计规范

### 8.1 命名

别名应当：

- 简短
- 易记
- 一致
- 可发现
- 有文档
- 无明显冲突

避免使用含义不清晰的缩写。

优先使用可读性与输入效率之间的平衡。

### 8.2 初始别名

请实现并验证一组实用的通用别名。

例如：

```bash
alias ll='ls -lah'
alias la='ls -A'
alias lr='ls -rtl'
alias lt='ls -lt'
alias ..='cd ..'
alias ...='cd ../..'
```

用户明确希望支持：

```bash
ls -rtl
```

可以提供 `lr` 作为快捷方式。

不要默认覆盖原生 `ls`。

如需使用 eza 等增强工具，应提供可选配置，而不是强制替换系统命令。

### 8.3 Git 别名

例如：

```bash
alias gs='git status'
alias gd='git diff'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'
```

优先实现只读、低风险的快捷操作。

不要默认提供强制推送、强制重置或批量删除类别名。

### 8.4 软件包管理

设计统一的包管理体验。

根据平台提供：

- macOS：Homebrew
- Ubuntu：APT
- CentOS Stream：DNF
- RHEL：DNF
- 遗留系统：按实际可用性评估 YUM

建议提供：

- 软件列表
- 可更新软件查询
- 软件信息查询
- 软件搜索
- 软件更新
- 软件清理

不同包管理器的命令语义并不完全一致。

复杂操作使用函数实现，不要强行使用同一个 alias 拼接所有平台命令。

---

## 9. 一键更新功能

这是第一阶段的核心功能之一。

设计一个易记的命令，例如：

```bash
df-update
```

以及：

```bash
df-outdated
df-packages
df-doctor
```

在实现前检查名称是否容易与系统命令冲突。

### 9.1 macOS

支持已安装的 Homebrew。

更新流程应清晰区分：

1. 更新软件源。
2. 查询可更新的软件。
3. 升级软件。
4. 可选清理。

Homebrew 不存在时，给出明确提示，不自动安装。

清理操作默认不强制执行。

### 9.2 Linux

根据发行版和包管理器执行对应操作。

需要注意：

- APT 与 DNF 的行为差异。
- 普通用户与管理员权限。
- 生产服务器的变更风险。
- 发行版的软件包策略。
- 交互式确认。
- 命令退出状态。

不得默认自动执行系统大版本升级。

不得默认自动执行 `autoremove`、强制删除或自动重启。

### 9.3 通用要求

更新功能应支持：

- `--help`
- `--dry-run`（能够可靠模拟的操作）
- 清晰的执行计划
- 错误提示
- 正确的退出码
- 不支持平台的友好提示

对于无法可靠模拟的操作，明确说明限制，不得伪造 dry-run 结果。

更新操作由用户主动触发。

禁止在 Shell 启动时自动更新软件。

### 9.4 可选工具

评估 Topgrade 作为可选集成。

不要将 Topgrade 设置为强制依赖。

不得在未明确授权的情况下更新所有开发工具、Git 仓库或语言包管理器中的软件。

---

## 10. 可选工具集成

优先兼容以下成熟项目：

- Homebrew
- Oh My Zsh
- Topgrade
- eza
- bat
- fzf
- zoxide
- Starship
- chezmoi

要求：

- 所有第三方工具均为可选依赖。
- 工具不存在时自动跳过相关增强功能。
- 不自动安装未经用户选择的工具。
- 不要求用户必须使用 Oh My Zsh。
- 不要求用户必须使用 Starship。
- 不要求用户必须使用 chezmoi。
- 避免与已有 Shell 框架重复初始化。
- 不修改第三方工具的内部文件。

第一阶段优先实现原生 Bash/Zsh 功能。

第三方集成根据实际价值逐步增加。

---

## 11. 安装与卸载

### 11.1 安装器

实现：

```bash
./bootstrap/install.sh
```

安装器应支持：

- 环境检测
- 配置预览
- 用户确认
- 现有配置备份
- 幂等安装
- 重复执行
- 平台识别
- Profile 选择
- 错误处理

优先采用最小侵入式安装。

不要直接覆盖用户已有的 `.zshrc` 或 `.bashrc`。

优先通过明确标记的加载区块引入 Dotforge。

例如：

```bash
# >>> dotforge >>>
# Dotforge initialization
# <<< dotforge <<<
```

安装器必须能够识别已有加载区块，避免重复追加。

### 11.2 备份

修改用户配置前应备份原文件。

备份位置应明确、可查找。

不能覆盖已有备份。

### 11.3 卸载

实现：

```bash
./bootstrap/uninstall.sh
```

卸载应当：

- 移除 Dotforge 自己添加的配置。
- 保留用户其他配置。
- 保留用户本地自定义内容。
- 提供必要的确认。
- 不删除用户自行安装的软件。
- 不删除用户 Git 仓库。
- 不进行不可逆的批量删除。

### 11.4 安装验证

支持在临时 HOME 目录中测试安装和卸载。

测试不得修改开发者真实的 Shell 配置。

---

## 12. 代码规范

### 12.1 Shell 编码

遵循：

- ShellCheck
- shfmt
- 清晰的函数命名
- 一致的缩进
- 合理的变量作用域
- 正确的参数引用
- 明确的错误处理
- 可预测的退出状态

不要使用不必要的 `eval`。

不要通过字符串拼接构造复杂命令。

优先使用参数数组（在支持的 Shell 中）。

### 12.2 兼容性

不要在共享模块中使用仅 Bash 或仅 Zsh 支持的语法。

不要假设 Linux 和 macOS 的以下工具参数完全一致：

- ls
- sed
- grep
- date
- stat
- readlink
- find
- xargs

必要时提供平台适配函数。

### 12.3 性能

Shell 启动速度是重要质量指标。

要求：

- 避免启动时执行网络请求。
- 避免启动时运行软件更新。
- 避免启动时扫描大量文件。
- 避免重复执行外部命令。
- 避免不必要的子 Shell。
- 避免启动时加载未使用的模块。
- 尽可能按需加载第三方功能。

建立 Shell 启动性能基线。

记录测试环境和测量方法，不得编造性能数据。

## 13. 产品设计文档

必须建立完整的产品文档体系。

### 13.1 Product Requirements

文件：

`docs/product/PRD.md`

内容包括：

- 项目背景
- 产品愿景
- 目标用户
- 用户痛点
- 产品目标
- 功能范围
- 非功能需求
- MVP 范围
- 用户故事
- 验收标准
- 非目标
- 后续路线图

### 13.2 User Experience

文件：

`docs/product/USER_EXPERIENCE.md`

描述：

- 首次安装体验
- 日常使用流程
- 软件更新流程
- 别名发现流程
- 错误处理体验
- 配置扩展流程
- 卸载与恢复流程

### 13.3 Roadmap

文件：

`docs/product/ROADMAP.md`

按照阶段规划：

- Phase 1：基础架构与跨平台别名
- Phase 2：包管理与系统维护
- Phase 3：开发工具集成
- Phase 4：高级配置与扩展生态
- Phase 5：社区贡献与长期维护

区分已实现、计划中和暂不支持。

不要把计划中的功能写成已经实现。

---

## 14. 技术设计文档

### 14.1 Architecture

文件：

`docs/architecture/ARCHITECTURE.md`

必须包含：

- 总体架构
- 模块边界
- 依赖关系
- 配置加载流程
- 平台适配机制
- Profile 机制
- 安装流程
- 扩展机制
- 错误处理
- 性能设计
- 兼容性策略

可以使用 Mermaid 绘制：

- 系统架构图
- 配置加载流程图
- 安装流程图
- 包管理调用流程图

### 14.2 Compatibility

文件：

`docs/architecture/COMPATIBILITY.md`

维护兼容性矩阵。

包括：

- 操作系统
- 发行版
- CPU 架构
- Shell
- Shell 版本
- 包管理器
- 测试状态
- 已知限制

区分：

- 已测试
- 设计支持但尚未测试
- 实验性
- 不支持

不得将未实际测试的平台标记为测试通过。

### 14.3 Module Specification

文件：

`docs/architecture/MODULES.md`

定义模块：

- 命名规范
- 加载规范
- 输入与输出
- 依赖声明
- 平台声明
- Shell 兼容性
- 错误处理
- 测试要求

### 14.4 Architecture Decision Records

目录：

`docs/decisions/`

采用 ADR 记录重要技术决策。

例如：

- ADR-001：选择原生 Shell 作为核心实现
- ADR-002：跨平台模块加载机制
- ADR-003：第三方依赖采用可选集成
- ADR-004：安装器采用非破坏式配置注入
- ADR-005：Profile 与本地覆盖机制

每份 ADR 包含：

- Status
- Context
- Decision
- Alternatives
- Consequences

只记录真实做出的决策。

---

## 15. 用户手册

建立完整用户文档。

至少包含：

```text
docs/user-guide/
├── QUICKSTART.md
├── INSTALLATION.md
├── ALIASES.md
├── FUNCTIONS.md
├── PACKAGE-MANAGEMENT.md
├── PROFILES.md
├── CUSTOMIZATION.md
├── TROUBLESHOOTING.md
└── UNINSTALL.md
```

要求：

- 面向普通用户。
- 提供可复制的命令。
- 说明适用平台。
- 说明依赖条件。
- 说明预期行为。
- 说明常见错误。
- 与实际代码保持一致。

提供命令速查表。

README 应提供简洁的项目介绍和快速开始入口。

英文作为开源项目主要文档语言。

同时提供简体中文 README 和核心使用说明。

---

## 16. 测试体系

建立分层测试体系。

### 16.1 静态检查

使用：

- ShellCheck
- shfmt
- Bash 语法检查
- Zsh 语法检查

检查范围：

- 安装脚本
- 卸载脚本
- 公共模块
- 平台模块
- 函数模块
- 测试脚本

根据文件实际 Shell 类型选择正确的检查方式。

不得为了让检查通过而大范围禁用规则。

必要的例外必须附带原因。

### 16.2 单元测试

优先评估 Bats-core。

测试：

- 操作系统识别
- 发行版识别
- 架构识别
- 命令存在性检测
- 模块加载
- 重复加载
- 别名定义
- 函数参数处理
- 错误处理
- 包管理命令选择
- Profile 加载

测试应使用 Mock 或测试夹具隔离外部依赖。

不要在单元测试中真实更新系统软件。

### 16.3 集成测试

覆盖：

- 全新安装
- 重复安装
- 已有配置安装
- 配置备份
- 本地配置覆盖
- 卸载
- 卸载后重新安装
- 缺少可选工具
- 不支持的系统
- 路径包含空格
- 无管理员权限
- 命令执行失败

### 16.4 跨平台测试

优先使用 GitHub Actions。

测试矩阵应覆盖可获得的：

- macOS
- Ubuntu
- CentOS Stream
- RHEL 兼容测试环境

Linux 发行版测试可使用容器。

RHEL 真实环境验证应使用合法可用的测试资源。

兼容发行版测试不能直接宣称等同于 RHEL 官方环境测试。

macOS 测试应在真实 macOS Runner 上执行。

不能使用 Linux 容器冒充 macOS 测试。

### 16.5 测试文档

建立：

`docs/testing/TEST-STRATEGY.md`

`docs/testing/TEST-CASES.md`

`docs/testing/TEST-ENVIRONMENT.md`

记录：

- 测试目标
- 测试范围
- 测试层级
- 测试环境
- 执行命令
- 测试用例
- 验收标准
- 已知限制

---

## 17. CI/CD

建立适合开源项目的 GitHub Actions 工作流。

建议：

```text
.github/workflows/
├── lint.yml
├── test.yml
└── release.yml
```

第一阶段重点实现：

- ShellCheck
- 格式检查
- Bash 语法检查
- Zsh 语法检查
- 单元测试
- 集成测试
- 跨平台测试

触发条件：

- Pull Request
- Push to main
- 手动触发

CI 应尽量节省资源。

不要为简单检查启动大量不必要的 Runner。

第三方 Actions 应使用可信来源并固定版本，优先使用不可变提交引用。

默认使用最小权限。

不得在 PR 中执行真实系统更新。

不得自动发布版本。

Release 工作流可以先完成设计文档，待用户明确要求后启用。

---

## 18. 本地开发命令

提供统一的本地开发入口。

例如：

```bash
make lint
make test
make check
make doctor
```

如果引入 Makefile，应保持简单。

也应允许直接运行：

```bash
./scripts/lint.sh
./scripts/test.sh
./scripts/doctor.sh
```

`make check` 应执行适合当前环境的质量检查。

缺少测试依赖时给出安装说明。

不得自动修改系统环境来满足测试依赖。

## 19. Doctor 诊断功能

实现：

```bash
df-doctor
```

用于检查 Dotforge 自身运行环境。

输出内容：

- 操作系统
- 发行版
- CPU 架构
- 当前 Shell
- Shell 版本
- Dotforge 版本
- 当前 Profile
- 配置加载状态
- 可选工具是否存在
- 已知兼容性问题

使用清晰的状态：

- OK
- WARN
- ERROR
- SKIP

诊断功能默认只读。

不自动修复系统配置。

不收集或上传用户信息。

---

## 20. 配置发现能力

提供用户可以发现已有命令的方法。

例如：

```bash
df-help
df-aliases
df-functions
```

要求：

- 展示命令名称。
- 展示简短用途。
- 展示适用平台。
- 展示可选依赖。
- 支持按类别查询。

尽量避免维护多份容易失去同步的命令清单。

可以采用统一的命令元数据设计。

但第一阶段不需要引入复杂的元数据框架。

---

## 21. 开源协作规范

### 21.1 License

使用 MIT License。

保留正确的版权信息。

如果仓库已经存在 LICENSE，不要擅自更换许可证。

### 21.2 README

README 至少包含：

- 项目名称
- 项目简介
- 功能列表
- 支持平台
- 快速开始
- 安装说明
- 常用命令
- 配置示例
- 文档入口
- 测试状态
- 贡献指南
- License

不要添加虚假的徽章或不存在的测试状态。

### 21.3 CONTRIBUTING

说明：

- 如何提交 Issue
- 如何开发
- 如何运行测试
- 如何增加 Alias
- 如何增加平台适配
- 如何增加 Profile
- 如何提交 Pull Request
- 代码与文档规范

### 21.4 GitHub 模板

提供：

- Bug Report
- Feature Request
- Pull Request Template

模板应包含必要的复现信息、平台信息和测试说明。

不要要求用户公开敏感配置。

### 21.5 版本管理

采用 Semantic Versioning。

初始版本可使用：

`0.1.0`

维护 CHANGELOG。

版本发布、Git Tag、远程推送必须由用户明确授权。

---

## 22. 配置与隐私边界

公开仓库不得包含：

- 密码
- API Key
- 私钥
- 访问令牌
- 真实服务器凭据
- 个人代理订阅地址
- 私有环境配置
- Shell 历史记录
- 用户个人配置备份

提供合理的 `.gitignore`。

本地专属配置必须与公开配置分离。

示例配置只能使用虚构数据。

不要自动读取用户的 SSH 私钥、凭据文件或 Shell 历史。

不要将本机配置中的敏感内容复制进仓库。

---

## 23. 功能安全边界

本项目是终端配置工具，不应成为自动控制服务器的系统。

禁止默认提供：

- 自动删除重要文件
- 自动清空目录
- 自动强制重置 Git 仓库
- 自动强制推送
- 自动重启服务器
- 自动修改系统网络配置
- 自动修改系统权限
- 自动执行远程下载的脚本
- 未经确认的系统级更新

高影响操作必须由用户主动触发。

安装器不得默认使用 sudo。

所有测试应在隔离环境中进行。

---

## 24. 代码与文档一致性

代码是实际行为的来源。

产品需求和架构文档应解释设计意图。

每次新增功能时同步更新：

- 用户手册
- 命令速查表
- 测试用例
- 兼容性矩阵
- CHANGELOG（适用时）

不要保留与实际实现不一致的示例。

不要把 TODO 当作已完成功能。

## 25. Agent 工作流程

每次任务按照以下流程执行。

### Step 1：Inspect

检查：

- 当前仓库结构
- Git 状态
- 已有文件
- 已有配置
- 已有文档
- 当前分支

不得覆盖用户尚未提交的修改。

### Step 2：Design

先完成必要的技术设计。

明确：

- 模块职责
- 接口
- 依赖
- 平台兼容性
- 测试策略
- 风险

### Step 3：Implement

按模块实现。

优先实现可运行的最小版本。

不要一次性生成大量未经验证的代码。

### Step 4：Test

运行适用的测试。

修复发现的问题。

无法运行的测试必须明确记录原因。

### Step 5：Review

从以下角度审查：

- 架构合理性
- 平台兼容性
- 用户体验
- 命令命名
- 启动性能
- 可维护性
- 测试覆盖
- 文档准确性
- 安装与卸载可靠性

### Step 6：Improve

主动发现问题并修复。

在本次任务范围内完成合理的常规优化。

避免无关重构。

### Step 7：Report

输出：

- 完成的功能
- 新增与修改的文件
- 测试结果
- 未验证的平台
- 已知限制
- 后续建议

---

## 26. 本次初始化交付范围

本次必须优先完成以下内容。

### P0：必须实现

- 仓库基础工程结构
- 产品需求文档
- 技术架构文档
- 平台兼容性文档
- 用户手册
- Bash/Zsh 配置加载机制
- 通用别名
- macOS 专属模块
- Linux 专属模块
- 包管理器检测
- Homebrew 更新辅助
- APT/DNF 更新辅助
- Profile 基础机制
- 本地配置覆盖机制
- 安装与卸载脚本
- 基础 Doctor 功能
- 单元测试
- 静态检查
- GitHub Actions CI
- README 英文版
- README 简体中文版
- MIT License（如尚未存在）
- CONTRIBUTING
- CHANGELOG

### P1：根据时间和实际环境完成

- 命令帮助系统
- 自动生成命令速查表
- 可选 eza 集成
- 可选 fzf 集成
- 可选 zoxide 集成
- 可选 Topgrade 集成
- 启动性能基准测试
- 完整安装集成测试

### P2：仅规划，不强制实现

- chezmoi 深度集成
- 更多 Linux 发行版
- Fish Shell 支持
- 社区模块生态
- 配置迁移工具
- 自动化版本发布
- 多语言完整文档

不要为了完成 P1、P2 而降低 P0 的质量。

---

## 27. 验收标准

项目初始化完成后，应满足：

1. 仓库可以被新用户理解。
2. macOS 和 Linux 使用统一的模块架构。
3. Bash 和 Zsh 不出现明显语法冲突。
4. 不存在第三方工具时仍可正常运行。
5. 安装不会覆盖用户已有配置。
6. 重复安装不会产生重复配置。
7. 卸载可以移除项目自己的配置。
8. 软件更新由用户主动触发。
9. 所有核心命令都有文档。
10. 核心模块具备自动化测试。
11. CI 可以执行静态检查和测试。
12. 未测试的平台被如实标记。
13. 项目不存在真实个人凭据。
14. 不存在大量无用途的空目录和占位文件。
15. 所有已声明完成的功能均有实际实现。

---

## 28. 当前任务执行指令

现在开始初始化 Dotforge。

首先检查当前仓库。

然后制定简洁的实施计划，并直接执行。

不要停留在设计阶段。

优先完成 P0 功能，保证工程质量和跨平台兼容性。

对于不确定的操作系统差异，查阅对应官方文档。

对于第三方工具的使用方式，优先参考官方文档和官方仓库。

不要虚构命令参数、测试结果或平台兼容性。

不要自动提交、推送或发布版本。

完成后提供完整的初始化报告。





---

## 29. 自然语言触发工作流：配置当前机器

### 触发语

当操作者说：

> 帮我配置我当前机器的sh配置

Agent 应当直接执行下面的工作流，不需要再次询问确认。该触发语本身即视为对“备份 + 安装”的授权。

### 自动流程

1. **Inspect**：确认当前仓库是 Dotforge，且 `bootstrap/setup.sh` 可执行。
2. **Detect**：以本机实际环境为准，不以话里出现的 shell 名称为准：
   - 优先级 1：`$SHELL`（登录 Shell）。例如 `$SHELL` 指向 zsh 时改 `~/.zshrc`，指向 bash 时改 `~/.bashrc`；文档不写任何本机真实值。
   - 优先级 2：`$SHELL` 不可用时，按 OS 默认：macOS → zsh，Linux → bash。
   - 支持 `sh` → `~/.profile`。
   - 用户说“修改我的 bash 配置”等只是习惯说法；除非明确要求“切换默认 Shell”，不要按字面强制切到 bash。
   - OS 仍由 `uname -s` → `Darwin` / `Linux` 判断。
   - RC 文件：zsh → `~/.zshrc`，bash → `~/.bashrc`，sh → `~/.profile`。
   - 配置目录：`${XDG_CONFIG_HOME:-$HOME/.config}/dotforge`。
3. **Preview**：打印 OS、Shell、RC 文件、Profile、备份目录。
4. **Backup**：由 `bootstrap/install.sh` 在修改前备份原 rc 文件到 `backups/`，不覆盖已有备份。
5. **Apply**：以 `--yes` 调用非破坏式安装器，只写入带标记的 Dotforge 区块。
6. **Verify**：提示操作者执行 `exec "$SHELL" -l`、`df-doctor`、`df-update --dry-run`。
7. **Report**：报告备份路径、安装结果、未验证项。

### 安全边界

- 不使用 sudo，不联网，不安装软件，不更新软件包。
- 不覆盖用户原有配置；只追加/替换标记区块。
- 支持通过 `--dry-run` 预览而不落盘。
- 若 OS 不支持或 Shell 无法确定，停止并报错。
- 本工作流只改本机 Shell 配置，不碰服务器、不改仓库外其他文件。

### 实现入口

```sh
./bootstrap/setup.sh                 # 自动检测并安装
./bootstrap/setup.sh --dry-run       # 只预览
./bootstrap/setup.sh --profile development
```

Agent 在执行时应优先运行上述脚本；不要把安装逻辑手写进 Shell 配置。


---

## 30. 任务收尾必须输出告知

任何对仓库或本机配置产生实际修改的任务，完成后都必须向操作者输出明确告知，不得静默结束。

告知至少包含：

1. 改了什么（文件 / 配置 / 本机 rc 文件）。
2. 验证命令与实际结果。
3. 未验证项与原因。
4. 当前状态与下一步建议。

该要求适用于所有后续任务，包括只改一行文档或一条别名。若修改被撤销或未落盘，也必须说明。

---

## 31. 本地配置与模板规范

公开仓库只提交模板，不提交任何一机一配置或用户隐私。

- 跟踪模板：`config/templates/*.example`，只允许虚构/通用值；包括 `local.sh.example`、`local.vim.example`、`vimrc.macos.slate.example`、`zsh-colors.example`、`github.env.example`。
- 本机配置：`~/.vimrc`、`~/.zshrc` 标记块与 `${XDG_CONFIG_HOME:-$HOME/.config}/dotforge/local.sh` / `local.vim`，不进 Git。
- 应用模板：`./bootstrap/apply-template.sh --target vim|zsh-colors [--yes] [--remove]`；备份位于 `~/.dotforge-backups/`。
- 实验/草稿：文件名使用 `.exp` 后缀，不进 Git。
- 仓库内任何 `*.local`、`*.local.*`、`*.exp`、`*.exp.*` 均被 `.gitignore` 忽略。
- 新用户克隆后必须运行 `./bootstrap/init-local.sh`：脚本从模板创建本机配置，且绝不覆盖已有文件。
- 安装流程 `bootstrap/setup.sh` 会先调用该脚本；未完成本机配置初始化时，不得继续安装。

不得把本机真实 Shell 值、机器名、用户名、主机名、IP、MAC、私钥、订阅链接或 shell history 写入任何被跟踪文件。


---

## 32. main 分支治理

`main` 是公开远程仓库的发布分支，必须按软件工程规范治理：

- 不允许 force push 或删除 `main`；Rulesets 中启用 Require pull request before merging、Block force pushes、Restrict deletions、required status checks；不要启用 Restrict updates（会连 PR merge 一起阻止）
- 所有变更通过 Pull Request 进入；个人开发者模式不要求人工 approval，避免 Agent 自我审批阻塞
- 分支只保留 `main`、当前研发分支、偶尔的大版本研发分支；验证并部署完成后合并到 `main` 并删除该分支
- 已合并的 feature / fix / docs / CI / Dependabot 分支必须及时删除，不保留历史分支长期堆积

- 合并门禁是必需 status checks 通过，而不是人工 approval
- 必须等待 `shell-lint` 与 `Portable shell tests (Ubuntu)` 通过后再合并。
- 合并前分支必须与 `main` 同步（strict status checks）。
- 矩阵 job 未稳定前不加入必需检查，避免无关 runner 故障阻塞 PR。
- 具体配置与 API 示例见 `docs/development/BRANCH-PROTECTION.md`。
- Agent 不得尝试绕过保护规则；遇到权限或冲突问题停止并报告。

---

## 33. GitHub 凭据处理

需要 GitHub API 权限时，只使用本机配置文件 `~/.config/github.env` 中的 `GH_TOKEN`，或环境变量 `GH_TOKEN`。

- 不得把 token 写入任何被跟踪文件、聊天、Issue、PR 或日志。
- 模板只能是 `config/templates/github.env.example`，且只能含占位符。
- 使用 `scripts/github-api.sh` 调用 API；该脚本不打印 token。
- token 必须是 fine-grained PAT，仅授权 `TakumiOnTheMoon/dotforge`，最小权限，定期轮换。
- 若 token 暴露，立即撤销并重新生成。
