# MCP 配置迁移工具

一套用于在新电脑上快速配置 Claude Code MCP 服务器的脚本和配置。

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

### 方式一：一键安装（推荐）

```bash
bash <(curl -s https://raw.githubusercontent.com/chenchuxin1129/mcp-setup/main/setup-mcp-all.sh)
```

### 方式二：手动安装

```bash
# 克隆仓库
git clone https://github.com/chenchuxin1129/mcp-setup.git
cd mcp-setup

# 运行安装脚本
bash setup-mcp-all.sh
```

## 安装脚本功能

- ✅ 自动备份现有配置
- ✅ 配置所有 MCP 服务器
- ✅ 配置 Claude settings
- ✅ 安装 Tavily 技能包
- ✅ 支持环境变量自定义

## 自定义配置

可以通过环境变量覆盖默认配置：

```bash
export TAVILY_API_KEY="your-key"
export ZHIPU_API_KEY="your-key"
export JIMENG_API_KEY="your-key"
bash setup-mcp-all.sh
```

## 备份与恢复

安装脚本会自动备份现有配置到：
```
~/.mcp-backup-YYYYMMDD-HHMMSS/
```

## 文件说明

| 文件 | 说明 |
|------|------|
| `setup-mcp-all.sh` | 完整 MCP 配置安装脚本 |
| `mcp-config-backup.json` | MCP 配置备份（含敏感信息） |

## 注意事项

⚠️ **安全提示**：配置文件包含 API Key，请勿将 `mcp-config-backup.json` 提交到公开仓库。

## 许可

MIT
