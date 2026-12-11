# 素材来源

## App 图标

- 源文件：`build-support/source-icon.png`，即用户提供的 `/Users/kda/Desktop/截图/conversation.png`。
- 选择理由：两个对话气泡与两个人像，直接表达「中文 ↔ 西语」的对话翻译；颜色在 App 的蓝紫底色上最清楚，缩到 16×16 仍能读成「对话」。
- 处理：`tools/make_icon.py` 将贴纸等比缩放后放到自绘的蓝紫渐变圆角底板上，再由 macOS 26 的图标蒙版裁切。
- 版权：该贴纸与「西语喵」「逐句听写」「西语阅读」所用 Flaticon Stickers 为同一套素材风格，由用户提供，下载页未随文件保留作者信息。当前仅作个人本地使用；若要公开发布，请先在 Flaticon 素材页确认作者并保留署名，或替换为自有素材。
- 许可参考：https://www.flaticon.com/license

## 界面图标

`Resources/Icons/` 中的贴纸沿用「西语阅读」App 的同一套用户提供素材：

- `conversation.png`、`setting.png`、`document.png`、`sun.png`

素材作者与具体下载页未随文件保留；Flaticon 免费素材要求署名，公开发布前需补齐作者信息或替换为自有图标。

## 字体

- 霞鹜文楷 Light（LXGW WenKai）由「西语阅读」项目沿用，见 `Resources/Fonts/LICENSE-LXGWWenKai.txt`。
- 西语与拉丁文字使用 macOS 自带的 Avenir Next，不随 App 分发字体文件。

## 代码

- 设计系统、DeepSeek 客户端、钥匙串封装、窗口玻璃效果与「西语阅读」保持同一实现思路，按翻译场景重写/裁剪。
- 翻译提示词、双向方向模型、地区与语域定义、解析器和单测为本项目新写。
