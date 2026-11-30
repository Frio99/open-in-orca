<p align="center"><img src="icon.png" width="128" alt="Open in Orca"></p>

# Open in Orca

[English](README.en.md)

作者：[@0xEcho99](https://x.com/0xEcho99)

> 在访达里点一下，就在 [Orca](https://github.com/stablyai/orca) 中打开当前文件夹，直接开始新对话。

这是非官方小工具，与 Orca 团队无关。

## 能做什么

- **点一下工具栏按钮**：打开访达当前所在的文件夹
- **把文件夹拖到按钮上**：打开拖入的文件夹，可以一次拖多个

没加过的文件夹会自动添加成 Orca 项目，加过的直接复用，不会重复添加。之前在侧栏隐藏过的项目会重新显示。然后在这个项目里开一个新的 Claude Code 对话并切过去。Orca 没启动时会先启动它。

## 环境要求

| 项目 | 要求 |
|---|---|
| 系统 | macOS 13 及以上 |
| 芯片 | Apple 芯片或 Intel |
| Orca | 桌面版，建议最新版（在 v1.4.283 上测试） |
| Agent | 已在 Orca 里装好并登录 Claude Code |

不需要另外安装 `orca` 命令，用的是 Orca 自带的那份。不支持 Windows、Linux。

## 下载

**[下载最新版（macOS）](https://github.com/Frio99/open-in-orca/releases/latest/download/Open.in.Orca.macOS.zip)**

## 安装

1. 解压，把 `Open in Orca.app` 拖进「应用程序」
2. 在「应用程序」里双击它一次，按下面的方法放行
3. 按住 `⌘`，把它从「应用程序」拖到访达窗口顶部的工具栏

### 打开时被 macOS 拦截

App 没有购买 Apple 签名，第一次打开会被拦截，这是正常现象。

**macOS 15 及以上**

1. 被拦时点 **完成**，不要点「移到废纸篓」
2. 打开 **系统设置 → 隐私与安全性**，拉到「安全性」
3. 在 Open in Orca 旁边点 **仍要打开**，按提示输入开机密码

「仍要打开」只在被拦后约 1 小时内出现。没看到的话，再双击一次 App。

**macOS 14 及以下**

右键点击 App，选择 **打开**，在弹窗中再点一次 **打开**。

**也可以用命令放行**

```bash
xattr -dr com.apple.quarantine "/Applications/Open in Orca.app"
```

这条命令只移除这个 App 的下载隔离标记，不会关闭系统的 Gatekeeper。

### 允许控制访达

第一次点击时，macOS 会询问是否允许它控制「访达」，请选择允许。它只用这个权限读取当前文件夹的路径。更新本工具后，系统可能会再问一次。

## 常见问题

**打开的不是我想要的文件夹**

点击按钮时，取的是访达最前面那个窗口所在的文件夹，不是选中的文件夹。要打开选中的文件夹，把它拖到按钮上。

**每点一次就多一个对话**

是的。Orca 目前不能从命令行直接切到文件夹项目，所以每次点击都会开一个新对话。要继续旧对话，在 Orca 侧栏里点开它。

**提示「需要允许控制访达」**

到「系统设置 → 隐私与安全性 → 自动化」，打开 Open in Orca 下面的「访达」。

**点了「最近使用」或搜索结果没法打开**

它们不是真实文件夹，先进入一个具体的文件夹。

**提示「没能在 Orca 中打开」**

把 Orca 更新到最新版，确认它能正常启动，并且 Claude Code 已在 Orca 里登录。

## 安全说明

- 本工具不联网、不收集数据，也不修改 Orca 或系统的任何设置。
- 新对话里 Agent 能做什么，取决于你在 Orca 里给它的权限。只打开你信任的文件夹。

## 工作原理

一个很小的原生 App：读取访达当前路径，找到本机的 Orca，再调用它自带的 `orca` 命令。先用 `orca repo add` 添加项目，用 `orca repo unhide` 让隐藏的项目重新显示，再用 `orca agent launch` 开对话。源码在 [`src/`](src)。

## 从源码构建

需要 Xcode Command Line Tools。

```bash
./tests/run.sh
./build.sh
```

## 许可证

[MIT](LICENSE)。图标中的标志来自 Orca，版权归 Lovecast Inc.，见[第三方声明](THIRD_PARTY_NOTICES.md)。
