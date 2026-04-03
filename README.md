<p align="center"><a href="https://github.com/cddqssc/Caption-Trans"><img src="assets/images/app_icon.png" alt="Caption Trans" width="100" /></a></p>
<h3 align="center">Caption Translator</h3>
<p align="center">
  <a href="https://mit-license.org/"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
</p>
<p align="center">
  <a href="README_en.md"><img alt="English" src="https://img.shields.io/badge/English-d9d9d9"></a>
  <a href="README.md"><img alt="中文(简体)" src="https://img.shields.io/badge/中文(简体)-d9d9d9"></a>
</p>

# 什么是 Caption Trans？
使用 AI 大模型翻译视频字幕。**特别为日语优化。**

支持：Google Gemini、OpenAI、DeepSeek、等兼容 OpenAI 的 API 服务。

# 下载
支持 macOS（M系列芯片）和 Windows。

请到 [Releases](https://github.com/cddqssc/Caption-Trans/releases) 下载。

## 在 Ubuntu 20.04 构建
如果你要产出一个可以在 Ubuntu 20.04 上运行的 Linux 版本，建议直接在 Ubuntu 20.04 环境中构建，这样可以避免 `glibc` / `libstdc++` 版本过高导致的运行时兼容问题。

### 1. 安装构建依赖
```bash
sudo apt-get update
sudo apt-get install -y \
  clang cmake git ninja-build pkg-config \
  libgtk-3-dev liblzma-dev \
  ffmpeg
```

如果 `flutter doctor` 提示还缺少 `libstdc++` 对应开发包，请按它提示的版本安装。

### 2. 安装 Flutter 并启用 Linux 桌面
```bash
flutter config --enable-linux-desktop
flutter pub get
```

### 3. 构建发布版本
```bash
flutter build linux --release
```

构建产物目录：

```bash
build/linux/x64/release/bundle/
```

### 4. 目标机器运行依赖
把整个 `bundle/` 目录一起带走。目标 Ubuntu 20.04 机器至少需要这些系统库：

```bash
sudo apt-get install -y libgtk-3-0 libblkid1 liblzma5 ffmpeg
```

### 5. WhisperX 运行时说明
Linux 版本首次启动转录时，会自动下载托管的 Python 运行时和 WhisperX 依赖，因此首跑需要联网。

## ⚠️ 如何在 macOS 上正常打开应用
1. 双击打开应用，由于目前尚未配置 Apple 开发者证书，会被系统拦截。
2. 进入 Mac 的 **系统设置** > **隐私与安全性**。
3. 向下滚动，在“安全性”板块找到拦截提示，点击旁边的**“仍要打开”**。
4. 验证 Mac 密码后，在最终弹窗中点击**“打开”**即可。
*（此操作仅需执行一次，后续可直接双击运行。）*

# 应用截图
<img src="screenshots/screenshot_zh.jpg" alt="应用截图" width="500">

# GPU加速
macOS（Apple芯片）自动支持 GPU 加速。

Windows 用户如果使用 nvidia 显卡则自动支持 GPU 加速。

# 使用心得
转录为日语特别优化，在 windows和 macOS 均支持 GPU 加速。

翻译推荐使用**gemini flash lite**模型，实测翻译速度非常快和质量也很不错，价格也比较便宜。并且能翻译一些敏感内容。

# 开源协议
[MIT License](LICENSE)
