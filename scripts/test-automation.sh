#!/bin/bash

# テスト自動化スクリプト
# このスクリプトは、様々なテストタイプを順次実行します

set -e

echo "🚀 Meetify テスト自動化スクリプト"
echo "=================================="

# カラー設定
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 実行時間計測開始
START_TIME=$(date +%s)

# 1. Lintチェック
echo ""
echo "📝 Step 1: ESLintによるコード品質チェック"
echo "--------------------------------------"
if npm run lint; then
    echo -e "${GREEN}✓ Lint: 成功${NC}"
else
    echo -e "${RED}✗ Lint: 失敗${NC}"
    exit 1
fi

# 2. TypeScript型チェック
echo ""
echo "🔍 Step 2: TypeScript型チェック"
echo "--------------------------------------"
if npm run tsc; then
    echo -e "${GREEN}✓ TypeScript: 成功${NC}"
else
    echo -e "${RED}✗ TypeScript: 失敗${NC}"
    exit 1
fi

# 3. フォーマットチェック
echo ""
echo "🎨 Step 3: Prettierフォーマットチェック"
echo "--------------------------------------"
if npm run format:check; then
    echo -e "${GREEN}✓ Format: 成功${NC}"
else
    echo -e "${YELLOW}⚠ Format: フォーマットが必要です${NC}"
    echo "自動修正を実行しますか？ (y/n)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        npm run format
        echo -e "${GREEN}✓ フォーマット完了${NC}"
    fi
fi

# 4. ユニットテスト（カバレッジ付き）
echo ""
echo "🧪 Step 4: ユニットテスト実行"
echo "--------------------------------------"
if npm run test:coverage; then
    echo -e "${GREEN}✓ Tests: 成功${NC}"
else
    echo -e "${RED}✗ Tests: 失敗${NC}"
    exit 1
fi

# 5. 依存関係の脆弱性チェック
echo ""
echo "🔒 Step 5: 依存関係の脆弱性チェック"
echo "--------------------------------------"
if npm audit --audit-level=moderate; then
    echo -e "${GREEN}✓ Security: 問題なし${NC}"
else
    echo -e "${YELLOW}⚠ Security: 脆弱性が検出されました${NC}"
    echo "詳細は 'npm audit' で確認してください"
fi

# 実行時間計測終了
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo ""
echo "=================================="
echo -e "${GREEN}✅ すべてのテストが完了しました！${NC}"
echo "実行時間: ${DURATION}秒"
echo ""

# カバレッジレポートを開く
if [ -f "coverage/lcov-report/index.html" ]; then
    echo "カバレッジレポートを開きますか？ (y/n)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            open coverage/lcov-report/index.html
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            xdg-open coverage/lcov-report/index.html
        fi
    fi
fi

echo "テスト自動化完了 🎉"
