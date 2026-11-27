# 课评助手

每周写物理课反馈时，课程内容只填一次，再为每位学生补上课堂表现。工具在本机生成反馈草稿，检查后可用 macOS 微信发到对应的群。

## 安全边界

- 服务只监听 `127.0.0.1:8765`，不会暴露到局域网。
- 默认只生成草稿，不会自动发送。
- “写入微信”只填入输入框，不按发送键。
- 真实发送必须输入 `确认发送`。
- 每次操作先搜索并再次核验聊天标题；标题不匹配或存在歧义时停止。
- 已发送草稿默认禁止重复发送。
- 不读取微信私有数据库，不注入微信进程，不破解微信协议。

## 启动

以后直接在 Finder 或 Spotlight 中打开：

```text
/Users/dongxingxi/Applications/课评助手.app
```

应用会在需要时启动本地服务，然后打开页面。

也可以从终端启动。

1. 保持 macOS 微信已登录并打开主窗口。
2. 确保 Terminal/ChatGPT 已获得：
   - 系统设置 → 隐私与安全性 → 辅助功能
3. 在终端运行：

```bash
cd /Users/dongxingxi/wechat-course-feedback
zsh start.command
```

浏览器会打开：<http://127.0.0.1:8765>

## 首次使用

1. 点击“添加”，填写学生姓名、年级和微信中的准确群名。
2. 填写本周课程概述和知识点（每行一个）。
3. 填写每位学生本周课堂观察。
4. 点击“生成选中学生反馈”。
5. 在草稿卡片中审核或修改并保存。
6. 先用“写入微信”测试：系统只把第一条写入微信输入框，不发送。
7. 确认群名和正文无误后，再使用“发送”或“发送选中反馈”。

## 生成模式

默认读取本机 `~/.hermes/config.yaml` 中的主模型配置。目前使用：

```text
GPT-5.6（OpenAI）
```

课程内容和必要的学生课堂观察会发送给该模型生成反馈；微信群名和微信聊天记录不会随生成请求发送。主模型不可用时，按以下顺序尝试生成反馈。

1. `deepseek-chat`（DeepSeek，API 密钥保存在 macOS 钥匙串）
2. 本地规则生成器

如需临时停用大模型，可在终端设置：

```bash
export COURSE_FEEDBACK_DISABLE_LLM=1
```

也可以用以下环境变量覆盖模型配置：

```bash
export COURSE_FEEDBACK_API_BASE="https://your-api/v1"
export COURSE_FEEDBACK_API_KEY="your-key"
export COURSE_FEEDBACK_MODEL="your-model"
./start.command
```

## 自检

```bash
cd /Users/dongxingxi/wechat-course-feedback
zsh scripts/doctor.command
```

脚本会检查 Python、Node 和微信桥接，检查 Python 语法并运行单元测试。

## 数据

本地数据库的路径如下。

```text
data/course_feedback.sqlite3
```

包含学生与群名映射、每周课程、反馈草稿和发送日志。删除数据库前请先备份。

## 目录

```text
app.py                         本地 HTTP 服务
course_feedback/db.py          SQLite 数据层
course_feedback/generator.py   反馈生成器
course_feedback/wechat.py      微信桥接封装
scripts/wechat-cli.mjs         Node 命令行桥接
static/index.html              审核页面
vendor/wechat-fastbridge/      微信辅助功能底座
```

## 第三方组件

微信辅助功能底座改编自：

- wechat-fastbridge
- https://github.com/huj28-creator/wechat-fastbridge
- MIT License

原许可证位于：

```text
vendor/wechat-fastbridge/LICENSES/LICENSE
```

本项目加了 `draft` 动作。它先确认会话标题，再把文字填进微信输入框，读回输入框中的内容核对。发送仍由单独的操作完成。
