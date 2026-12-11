# 西语翻译（SpanishTranslationMac）

一个很小的 macOS 实时翻译工具：中文 ⇄ 西班牙语，输入后自动出译文，可以切换**书面语 / 口语**，并指定西语侧的地区风格：西班牙、墨西哥、智利、阿根廷、哥伦比亚或中性国际西语。

界面沿用「西语阅读」的设计系统：极光玻璃背景、悬浮胶囊切换、文楷中文 + Avenir Next 西语、暖色译文纸面。AI 使用 DeepSeek 官方 API。译文首字母大小写跟随原文，不自动大写。


## 运行

已安装到 `/Applications`：

```bash
open "/Applications/西语翻译.app"
```

开发构建产物在 `dist/`：

```bash
./build_app.sh      # 重新打包
./install_app.sh    # 覆盖安装到 /Applications
```

- Bundle ID：`com.kda.SpanishTranslationMac`
- 最低系统：macOS 26
- 钥匙串服务：`com.kda.SpanishTranslationMac.deepseek`（独立条目，不读取「西语阅读」的 Key）
- 文本**不落盘**：原文与译文只保存在当前窗口，退出即清空；只持久化翻译方向、语气、地区、外观和 Key 状态。

## 怎么用

1. 在设置（左下角齿轮或 `⌘,`）里保存 DeepSeek API Key。
2. 顶部选择 `中 → 西` 或 `西 → 中`。首次打开默认是 `中 → 西`、`书面语`、`墨西哥`。
3. 选择语气和西语地区。
4. 输入或粘贴文本，停止输入约 0.7 秒后自动翻译；切换方向、语气或地区也会自动更新。结果可以一键复制。

快捷键：`⇧⌘X` 交换语言、`⌘K` 清空、`⌘,` 设置；`⌘↩` 可立即重译。

### 语气

- **书面语**：完整、规范，适合邮件、文件、正式场合。
- **口语**：自然、日常，像母语者当面说话；不堆砌俚语。

### 地区

| 选项 | 西语侧的处理 |
|---|---|
| 西班牙 | 伊比利亚用词与句式，避免拉美专属说法 |
| 墨西哥 | 墨西哥日常用词，避免 vosotros 和西班牙专属俚语 |
| 智利 | 智利常用词与句式，口语可少量本地说法 |
| 阿根廷 | 里奥普拉滕塞用词，口语可用 vos/voseo |
| 哥伦比亚 | 哥伦比亚常见中性日常用词 |
| 中性 | 跨地区通用，避开国家专属俚语 |

翻译成中文时，地区用于**理解原文**（例如智利口语），语气同时影响中文译文的正式度；翻译成西语时，两者直接决定目标表达。

## AI 与隐私

- 使用 `https://api.deepseek.com/chat/completions`，模型 `deepseek-chat`。
- 每次只发送：当前文本、翻译方向、语气、地区，以及固定的翻译规则。
- 停止输入约 0.7 秒后自动发起请求；新的输入会取消上一请求。没有 Key 或接口失败时，输入和已生成的译文仍留在窗口里。
- Key 存在本 App 专属钥匙串条目；设置界面只做元数据存在性检查，不会在打开设置时读取密钥明文。

## 代码结构

```text
Sources/TranslationCore/
  TranslationModels.swift   方向、语气、地区、请求校验
  TranslationPrompt.swift   DeepSeek 系统提示词与请求拼装
  TranslationParser.swift   JSON 信封解析 + 纯文本兜底
Sources/XiYuFanYi/
  XiYuFanYiApp.swift        App 入口与菜单快捷键
  AppModel.swift            状态、偏好、Keychain、翻译任务
  TranslationView.swift     翻译主界面
  DirectionTabBar.swift     顶部方向胶囊
  StyleShelf.swift          语气与地区选择
  SettingsView.swift        Key、外观
  DesignSystem.swift        与「西语阅读」一致的视觉 token
Tests/TranslationCoreTests/ 20 个核心单测
```

## 构建与测试

```bash
cd "/Users/kda/Documents/西语翻译"
swift test
./build_app.sh
./install_app.sh
```

App 使用 ad-hoc 签名，只在本机运行，不做公证与分发。

## 图标

当前图标由 `/Users/kda/Desktop/截图/conversation.png` 生成：对话气泡贴纸 + 蓝紫圆角底板。换图标：

```bash
./set_icon.sh "/path/to/sticker.png"        # 贴纸 + 蓝紫底板（推荐）
./set_icon.sh "/path/to/sticker.png" --raw  # 透明贴纸原样
```

素材署名与许可见 `build-support/ATTRIBUTION.md`。

## 已知取舍

- 一次最多 2000 字符；长文请分段。
- 不做历史记录，这是有意的隐私取舍；需要留存请复制译文。
- 实时翻译按输入停顿触发，频繁修改会增加 DeepSeek 调用次数。
- 机器翻译仍有误差，合同、法律、医疗等内容请母语者复核。
