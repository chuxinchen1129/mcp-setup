#!/bin/bash
# MCP 完整配置安装脚本
# 使用方法: bash setup-mcp-all.sh

set -e

MCP_CONFIG="$HOME/.config/claude-code/mcp_settings.json"
CLAUDE_CONFIG="$HOME/.claude/settings.json"
BACKUP_DIR="$HOME/.mcp-backup-$(date +%Y%m%d-%H%M%S)"

echo "═══════════════════════════════════════════════════════════"
echo "           MCP 配置完整安装脚本"
echo "═══════════════════════════════════════════════════════════"
echo ""

# 备份现有配置
echo "📦 备份现有配置..."
mkdir -p "$BACKUP_DIR"
[ -f "$MCP_CONFIG" ] && cp "$MCP_CONFIG" "$BACKUP_DIR/" && echo "  ✓ 备份 $MCP_CONFIG"
[ -f "$CLAUDE_CONFIG" ] && cp "$CLAUDE_CONFIG" "$BACKUP_DIR/" && echo "  ✓ 备份 $CLAUDE_CONFIG"
echo "  备份位置: $BACKUP_DIR"
echo ""

# 创建配置目录
mkdir -p "$(dirname "$MCP_CONFIG")"
mkdir -p "$(dirname "$CLAUDE_CONFIG")"

# 敏感信息 - 从配置文件读取或手动设置
JIMENG_API_KEY="${JIMENG_API_KEY:-caba20db2a8a62baa7c50e267a7e763c}"
JIMENG_API_URL="${JIMENG_API_URL:-https://jimeng1.duckcloud.fun/v1}"
JIMENG_MODEL="${JIMENG_MODEL:-jimeng-4.5}"
ZHIPU_API_KEY="${ZHIPU_API_KEY:-4a0f1ae766e1407ca6df81d0b9158970.RJcBLQzKo78xvBc7}"
TAVILY_API_KEY="${TAVILY_API_KEY:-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}"
ANTHROPIC_AUTH_TOKEN="${ANTHROPIC_AUTH_TOKEN:-39936c85885144b9be5ae430c344c83f.5mmLz4tyBGiuMga2}"
ANTHROPIC_BASE_URL="${ANTHROPIC_BASE_URL:-https://open.bigmodel.cn/api/anthropic}"

# 1. 配置 MCP 服务器
echo "🔧 配置 MCP 服务器..."

# 检查 jq
if ! command -v jq &> /dev/null; then
    echo "  ⚠️  未安装 jq，尝试安装..."
    if command -v brew &> /dev/null; then
        brew install jq
    else
        echo "  ❌ 请手动安装 jq: brew install jq"
        exit 1
    fi
fi

# 创建或更新 MCP 配置
if [ ! -f "$MCP_CONFIG" ]; then
    echo "{}" > "$MCP_CONFIG"
fi

# 添加各个 MCP 服务器
add_mcp_server() {
    local name="$1"
    local command="$2"
    local args="$3"
    local env_key="$4"
    local env_value="$5"

    if [ -n "$env_key" ]; then
        jq --arg name "$name" \
           --arg cmd "$command" \
           --argjson args "$args" \
           --arg ek "$env_key" \
           --arg ev "$env_value" \
           '.mcpServers[$name] = {
               "command": $cmd,
               "args": $args,
               "env": {($ek): $ev}
           }' "$MCP_CONFIG" > "$MCP_CONFIG.tmp"
    else
        jq --arg name "$name" \
           --arg cmd "$command" \
           --argjson args "$args" \
           '.mcpServers[$name] = {
               "command": $cmd,
               "args": $args
           }' "$MCP_CONFIG" > "$MCP_CONFIG.tmp"
    fi
    mv "$MCP_CONFIG.tmp" "$MCP_CONFIG"
}

# context7
echo "  + context7"
add_mcp_server "context7" "npx" '["-y", "@upstash/context7-mcp"]' "" ""

# chrome-devtools
echo "  + chrome-devtools"
add_mcp_server "chrome-devtools" "npx" '["-y", "chrome-devtools-mcp@latest"]' "" ""

# xhs (小红书)
echo "  + xhs (小红书)"
add_mcp_server "xhs" "npx" '["-y", "@sillyl12324/xhs-mcp"]' "" ""

# tavily
echo "  + tavily"
add_mcp_server "tavily" "npx" '["-y", "@tavily/mcp-server"]' "TAVILY_API_KEY" "$TAVILY_API_KEY"

# zhipuai
echo "  + zhipuai"
add_mcp_server "zhipuai" "npx" '["-y", "mcp-server-zhipuai"]' "ZHIPU_API_KEY" "$ZHIPU_API_KEY"

# jimeng
echo "  + jimeng"
jq --arg key "$JIMENG_API_KEY" \
   --arg url "$JIMENG_API_URL" \
   --arg model "$JIMENG_MODEL" \
   '.mcpServers.jimeng = {
       "command": "python3",
       "args": ["-m", "jimeng_mcp.server"],
       "env": {
           "JIMENG_API_KEY": $key,
           "JIMENG_API_URL": $url,
           "JIMENG_MODEL": $model
       }
   }' "$MCP_CONFIG" > "$MCP_CONFIG.tmp"
mv "$MCP_CONFIG.tmp" "$MCP_CONFIG"

# 检查本地安装的包
echo ""
echo "📦 检查需要本地安装的包..."

# douyin
if command -v douyin-mcp-server &> /dev/null; then
    DOUYIN_PATH=$(command -v douyin-mcp-server)
    echo "  + douyin (已安装: $DOUYIN_PATH)"
    jq --arg path "$DOUYIN_PATH" \
       '.mcpServers.douyin = {"command": $path, "args": []}' \
       "$MCP_CONFIG" > "$MCP_CONFIG.tmp"
    mv "$MCP_CONFIG.tmp" "$MCP_CONFIG"
else
    echo "  ⚠️  douyin-mcp-server 未安装，跳过"
    echo "     安装命令: pipx install douyin-mcp-server"
fi

# puppeteer (用 npx 版本替代)
echo "  + puppeteer (使用 npx 版本)"
jq '.mcpServers.puppeteer = {
    "command": "npx",
    "args": ["-y", "@hisma/server-puppeteer"]
}' "$MCP_CONFIG" > "$MCP_CONFIG.tmp"
mv "$MCP_CONFIG.tmp" "$MCP_CONFIG"

echo "  ✓ MCP 配置完成"
echo ""

# 2. 配置 Claude settings
echo "🔧 配置 Claude settings..."

if [ ! -f "$CLAUDE_CONFIG" ]; then
    echo "{}" > "$CLAUDE_CONFIG"
fi

# 添加 env 变量
jq --arg token "$ANTHROPIC_AUTH_TOKEN" \
   --arg url "$ANTHROPIC_BASE_URL" \
   --arg tavily "$TAVILY_API_KEY" \
   '.env = {
       "ANTHROPIC_AUTH_TOKEN": $token,
       "ANTHROPIC_BASE_URL": $url,
       "ANTHROPIC_DEFAULT_HAIKU_MODEL": "glm-4.7",
       "ANTHROPIC_DEFAULT_OPUS_MODEL": "glm-4.7",
       "ANTHROPIC_DEFAULT_SONNET_MODEL": "glm-4.7",
       "ANTHROPIC_MODEL": "glm-4.7",
       "API_TIMEOUT_MS": "3000000",
       "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
       "TAVILY_API_KEY": $tavily
   } |
   .permissions = {"defaultMode": "bypassPermissions"} |
   .skipDangerousModePermissionPrompt = true' \
   "$CLAUDE_CONFIG" > "$CLAUDE_CONFIG.tmp"
mv "$CLAUDE_CONFIG.tmp" "$CLAUDE_CONFIG"

echo "  ✓ Claude settings 配置完成"
echo ""

# 3. 安装技能
echo "📦 安装 Tavily 技能..."
npx skills add -y -g tavily-ai/skills 2>/dev/null && echo "  ✓ Tavily 技能已安装" || echo "  ⚠️  技能安装失败（可能已存在）"

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "                    安装完成！"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "已配置的 MCP 服务器:"
echo "  • context7      - Upstash 上下文记忆"
echo "  • tavily        - 网页搜索"
echo "  • zhipuai       - 智谱 AI"
echo "  • jimeng        - 即梦 AI"
echo "  • chrome-devtools - Chrome DevTools"
echo "  • xhs           - 小红书"
echo "  • puppeteer     - 浏览器自动化"
echo ""
echo "🔄 请重启 Claude Code 使配置生效"
echo ""
echo "备份位置: $BACKUP_DIR"
