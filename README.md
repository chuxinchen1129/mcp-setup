# MCP 配置迁移工具

一套用于在新电脑上快速配置 Claude Code MCP 服务器和技能的脚本和配置。

## 快速导航

| 仓库 | 用途 | 链接 |
|------|------|------|
| **mcp-setup** | MCP 服务器配置 | [GitHub](https://github.com/chuxinchen1129/mcp-setup) |
| **claude-code-skills** | 自定义技能备份 | [GitHub](https://github.com/chuxinchen1129/claude-code-skills) |

## 包含的 MCP 服务器

| 服务器 | 功能 | 类型 |
|--------|------|------|
| context7 | Upstash 上下文记忆 | npx |
| tavily | 网页搜索 | npx |
| zhipuai | 智谱 AI | npx |
| jimeng | 即梦 AI 模型服务 | python |
| chrome-devtools | Chrome DevTools | npx |
| xhs | 小红书 | npx |
| puppeteer | 浏览器自动化 | npx |

## 快速安装

### 一键安装 MCP 配置

```bash
bash <(curl -s https://raw.githubusercontent.com/chuxinchen1129/mcp-setup/main/setup-mcp-all.sh)
```

### 安装自定义技能

```bash
# 克隆技能仓库
git clone https://github.com/chuxinchen1129/claude-code-skills.git
cd claude-code-skills

# 运行备份脚本打包技能
bash backup-skills.sh

# 或直接复制技能到 ~/.agents/skills/
```

## 已配置的技能

### Tavily 技能（自动安装）
- search - 网页搜索
- research - 深度研究
- extract - 内容提取
- crawl - 网站爬取
- tavily-best-practices - 最佳实践

### 自定义技能
- browser-auto - 浏览器自动化
- browser-auto-v2 - 浏览器自动化 v2
- casual-cron - Cron 任务调度
- find-skills - 技能发现工具

## 文件说明

| 文件 | 说明 |
|------|------|
| `setup-mcp-all.sh` | 完整 MCP 配置安装脚本 |
| `mcp-config-backup.json` | MCP 配置备份（含敏感信息） |

## 注意事项

⚠️ **安全提示**：配置文件包含 API Key，请勿将敏感配置提交到公开仓库。

## 许可

MIT
