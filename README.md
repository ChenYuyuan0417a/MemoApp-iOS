# 墨记 MemoApp — SwiftUI 备忘录（巨魔商店未签名 IPA）

一个面向 iOS 16.0+ 的原生 SwiftUI 备忘录，用 GitHub Actions 在云端免费编译出**未签名 IPA**，下载后用 TrollStore（巨魔商店）安装，无需越狱、无需开发者证书。

## 功能

- 笔记新建、删除、搜索、按更新时间排序
- 正文两端对齐（左右两侧对齐）
- 字号调节（12–34 pt，持久记忆）
- 从本地文件导入字体（TTF / OTF / TTC）
- 字体文件保存在 App 沙盒内，退出、重启 App 后仍然生效；选中的字体也会被记住
- 字数统计
- 全部数据只保存在本机，不上传

## 打包流程

推送代码到 `main` 分支后，`.github/workflows/build-ipa.yml` 自动执行：

1. macOS runner 上安装 XcodeGen，生成 Xcode 工程
2. `xcodebuild` 关闭签名编译 Release 版
3. 把 `.app` 装进 `Payload/` 打成未签名 `.ipa`
4. 上传为 Actions Artifact，并发布到 GitHub Release（tag: `latest`）

## 安装

1. 在 iPhone 上打开 Release 页面，下载 `MemoApp-unsigned.ipa`
2. 用巨魔商店安装该 IPA
3. 首次打开如提示字体或文件访问，按系统提示允许即可

## 本地二次开发（需要 Mac）

```bash
brew install xcodegen
xcodegen generate
open MemoApp.xcodeproj
```

## 目录

```
MemoApp-iOS/
├── project.yml                     # XcodeGen 工程描述
├── .github/workflows/build-ipa.yml # 云端打包未签名 IPA
└── MemoApp/
    ├── MemoAppApp.swift
    ├── Models/Note.swift
    ├── Stores/Store.swift
    ├── Fonts/FontManager.swift
    ├── Views/…
    └── Resources/Assets.xcassets
```
