# Test Cases

| ID | Layer | Case | Expected result | Implemented in |
|---|---|---|---|---|
| U-01 | Unit | `uname -s` Darwin | `DF_OS=darwin` | `tests/unit/test_detect.sh` |
| U-02 | Unit | `uname -m` arm64 | `DF_ARCH=arm64` | same |
| U-03 | Unit | `/etc/os-release` Ubuntu | `DF_DISTRO_ID=ubuntu`, family `debian` | same |
| U-04 | Unit | CentOS Stream fixture | `centos-stream`, not legacy | same |
| U-05 | Unit | CentOS Linux 8 fixture | `centos-legacy` | same |
| U-06 | Unit | RHEL fixture | `rhel` | same |
| U-07 | Unit | no brew in PATH | package manager `unknown` | same |
| U-08 | Unit | fake apt-get in PATH | package manager `apt` | same |
| U-09 | Unit | `DOTFORGE_PKG_MANAGER` override | override wins | same |
| U-10 | Unit | load module twice | counter increments once | `tests/unit/test_loader.sh` |
| U-11 | Unit | missing module | non-zero return | same |
| U-12 | Unit | `ll`, `lr`, `gs`, `df-update` aliases | defined correctly | `tests/unit/test_aliases.sh` |
| U-13 | Unit | native `ls` | not overridden | same |
| U-14 | Unit | command catalog | lists commands | same |
| U-15 | Unit | `df-update --dry-run --manager apt` | plan printed, no execution, exit 0 | `tests/unit/test_packages.sh` |
| U-16 | Unit | unsupported manager | exit 2 | same |
| U-17 | Unit | dnf/yum exit 100 | normalized to success | same |
| U-18 | Unit | development profile | helper loaded, local config loaded | `tests/unit/test_profile.sh` |
| U-19 | Unit | server profile | dev helper absent | same |
| U-20 | Unit | doctor output | contains root/os/package manager/tool status | `tests/unit/test_doctor.sh` |
| I-01 | Integration | fresh install | block present, exit 0 | `tests/integration/test_install.sh` |
| I-02 | Integration | existing config | user lines preserved | same |
| I-03 | Integration | backup | backup file created | same |
| U-21 | Unit | runtime bash with `$SHELL=/bin/zsh` | detects `bash`, not `zsh` | `tests/unit/test_detect.sh` |

| I-04 | Integration | repeat install | one block, no new backup | same |
| I-05 | Integration | uninstall | block removed, user lines kept | same |
| I-06 | Integration | local config | preserved after uninstall | same |
| I-07 | Integration | reinstall | one block again | same |
| I-08 | Integration | non-interactive | refused without `--yes` | same |
| I-09 | Integration | path with spaces | install/uninstall succeed | same |
| C-01 | Static | bash/zsh syntax | `bash -n`, `zsh -n` pass | `scripts/lint.sh` |
| C-02 | Static | lint optional tools | SKIP when unavailable | same |
| C-03 | Repository | startup smoke | init works in bash and zsh | `scripts/check.sh` |
| I-10 | Integration | setup detects Darwin + zsh | writes `~/.zshrc` block, backup created | `tests/integration/test_setup.sh` |
| I-11 | Integration | setup detects Linux + bash | writes `~/.bashrc` block | same |
| I-12 | Integration | setup `--dry-run` | no block written | same |
| I-13 | Integration | unsupported OS | non-zero exit, no change | same |
| I-14 | Integration | setup detects `sh` login shell | writes `~/.profile` block | `tests/integration/test_setup.sh` |
| V-01 | Unit | macOS Vim template | no errors, filetype indent, persistent undo, dark colorscheme, leader maps | `tests/unit/test_vim.sh` |
| V-02 | Unit | Linux Vim template | no errors, filetype indent, persistent undo, dark colorscheme, leader maps | same |
| I-15 | Integration | apply-template zsh-colors/vim/vim-linux | managed block added, user config preserved, backup created | `tests/integration/test_apply_template.sh` |
| I-16 | Integration | apply-template repeat/remove | one block, no new backup, clean removal | same |
| I-17 | Integration | local config initialization | `--check` fails before init, templates copied, no overwrite, check passes after | `tests/integration/test_init_local.sh` |
| I-18 | Integration | tracked templates privacy | templates contain no real home path, IP or internal hostname | same |




| C-04 | Repository | secret scan | no obvious secrets found | same |

Not yet automated: real macOS runner, real Ubuntu/CentOS Stream/RHEL hosts, startup performance benchmark, full optional-tool matrix. See [COMPATIBILITY.md](../architecture/COMPATIBILITY.md).
