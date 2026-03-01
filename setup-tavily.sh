#!/bin/bash
# Tavily MCP 配置安装脚本
# 在新电脑上运行: bash setup-tavily.sh

API_KEY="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"
MCP_CONFIG="$HOME/.config/claude-code/mcp_settings.json"
CLAUDE_CONFIG="$HOME/.claude/settings.json"

echo "=== 安装 Tavily MCP 配置 ==="

# 1. 更新 MCP 配置
echo "1. 更新 MCP 配置..."
if [ -f "$MCP_CONFIG" ]; then
    # 使用 jq 添加 tavily 配置（如果没有的话）
    if command -v jq &> /dev/null; then
        jq --arg key "$API_KEY" '.mcpServers.tavily = {
            "command": "npx",
            "args": ["-y", "@tavily/mcp-server"],
            "env": {"TAVILY_API_KEY": $key}
        }' "$MCP_CONFIG" > "$MCP_CONFIG.tmp" && mv "$MCP_CONFIG.tmp" "$MCP_CONFIG"
        echo "   ✓ MCP 配置已更新"
    else
        echo "   ⚠️  需要手动安装 jq: brew install jq"
        echo "   或手动编辑 $MCP_CONFIG"
    fi
else
    echo "   ⚠️  文件不存在: $MCP_CONFIG"
fi

# 2. 更新 Claude settings
echo "2. 更新 Claude settings..."
if [ -f "$CLAUDE_CONFIG" ]; then
    if command -v jq &> /dev/null; then
        jq --arg key "$API_KEY" '.env.TAVILY_API_KEY = $key' "$CLAUDE_CONFIG" > "$CLAUDE_CONFIG.tmp" && mv "$CLAUDE_CONFIG.tmp" "$CLAUDE_CONFIG"
        echo "   ✓ Claude settings 已更新"
    fi
else
    echo "   ⚠️  文件不存在: $CLAUDE_CONFIG"
fi

# 3. 安装技能
echo "3. 安装 Tavily 技能..."
npx skills add -y -g tavily-ai/skills

echo ""
echo "=== 安装完成！==="
echo "请重启 Claude Code 使配置生效"
