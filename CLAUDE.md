# Open in Orca

访达工具栏按钮：把访达当前文件夹加成 Orca 项目（已加过则复用），在里面开一个新的 Agent 对话并切过去。公开仓库。

## 结构

- `src/`：源码。`Launcher.m` 是可测试的逻辑（找 Orca、拼命令、重试），`main.m` 只管访达、系统事件和弹窗。
- `resources/`：`Info.plist`、图标 `AppIcon.icns` 和生成它的 `recolor.py`。图标是 Orca 官方图标（stablyai/orca 的 `resources/build/icon.icns`，MIT）保留银色标志、黑底改成深海青渐变（上 `#0E6E7A` 到下 `#06343C`）。不要改回黑底，也不要改成和 Open in T3 Code 相近的克莱因蓝。保留 `THIRD_PARTY_NOTICES.md` 和 README 里的非官方声明。
- `icon.png`：README 用的 256px 图标。
- `tests/`：`./tests/run.sh`，用假的 orca 命令，不会动真实的 Orca。
- `Open in Orca.app/`：`./build.sh` 的产物，随仓库分发，不手改。

## 规则

- 不放本机路径、个人项目名、邮箱、密钥。
- 不写死 Orca.app 路径：按 bundle id `com.stablyai.orca` 找，命令用该 App 自带的 `Contents/Resources/bin/orca`。
- 只调用 `orca repo add`、`orca repo unhide` 和 `orca agent launch`，不碰 Orca 的数据文件，不修改用户设置和权限。
- 顺序：`repo add` 成功后 `repo unhide`（`repo add` 不会取消隐藏，打开一个已隐藏的项目要让它重新出现在侧栏，跟 T3 Code 打开已归档项目会恢复一致；`unhide` 对未隐藏的项目也返回成功，失败不拦后续），最后 `agent launch`。
- `repo add` 可以重试（同一路径重复添加返回同一项目），用来等 Orca 启动；`agent launch` 只发一次，绝不重试，否则会开出两个对话。
- 文件夹里有 `.git` 用 `--kind git`，否则 `--kind folder`。默认开 `claude`。
- 必须是 arm64 + x86_64，最低 macOS 13。不用 `osacompile`：它会把最低系统版本设成编译机的版本。
- 改动后先 `./tests/run.sh` 再 `./build.sh`。源码和产物一起提交。
- 第三方声明和许可证由 `build.sh` 打进 App，不要去掉。
- 发版：版本号与 tag 一致，附件固定命名 `Open.in.Orca.macOS.zip`，从 tag 用 `git archive` 生成，只含 App。先验草稿附件再公开。README 用 `releases/latest/download` 链接。
- 中英文 README 同步改。push 和发版前先问维护者。
