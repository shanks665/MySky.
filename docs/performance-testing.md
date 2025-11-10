# パフォーマンステスト自動化

React Nativeアプリのパフォーマンスを自動的に監視・テストするガイドです。

## 🎯 測定項目

1. **アプリ起動時間**: コールドスタート、ウォームスタート
2. **画面遷移速度**: ナビゲーションのパフォーマンス
3. **レンダリング時間**: コンポーネントの描画速度
4. **メモリ使用量**: メモリリークの検出
5. **バンドルサイズ**: アプリサイズの監視

## 🛠 使用ツール

- **React Native Performance**: パフォーマンス計測
- **Flipper**: デバッグとパフォーマンス分析
- **Bundle Analyzer**: バンドルサイズ分析
- **Lighthouse**: Webビュー分析（該当する場合）

## 📦 セットアップ

### 1. パフォーマンス計測ライブラリのインストール

```bash
npm install --save-dev @react-native-community/performance
npm install --save-dev react-native-bundle-visualizer
```

### 2. パフォーマンス計測コンポーネント

`src/utils/performanceMonitor.ts`:

```typescript
import { Performance } from '@react-native-community/performance';

export class PerformanceMonitor {
  private static marks: Map<string, number> = new Map();

  // パフォーマンスマークを開始
  static startMark(markName: string): void {
    const startTime = Performance.now();
    this.marks.set(markName, startTime);
    console.log(`[Performance] ${markName} started at ${startTime}`);
  }

  // パフォーマンスマークを終了し、経過時間を計算
  static endMark(markName: string): number | null {
    const endTime = Performance.now();
    const startTime = this.marks.get(markName);
    
    if (!startTime) {
      console.warn(`[Performance] No start mark found for ${markName}`);
      return null;
    }

    const duration = endTime - startTime;
    console.log(`[Performance] ${markName} took ${duration.toFixed(2)}ms`);
    this.marks.delete(markName);
    
    return duration;
  }

  // 画面遷移のパフォーマンス計測
  static measureScreenTransition(screenName: string): void {
    this.startMark(`screen_${screenName}`);
  }

  static completeScreenTransition(screenName: string): void {
    const duration = this.endMark(`screen_${screenName}`);
    
    if (duration && duration > 1000) {
      console.warn(
        `[Performance Warning] Screen ${screenName} took ${duration.toFixed(2)}ms to render (threshold: 1000ms)`
      );
    }
  }

  // メモリ使用量の監視
  static logMemoryUsage(): void {
    if (global.performance && global.performance.memory) {
      const memory = global.performance.memory;
      console.log('[Performance] Memory Usage:', {
        usedJSHeapSize: (memory.usedJSHeapSize / 1048576).toFixed(2) + ' MB',
        totalJSHeapSize: (memory.totalJSHeapSize / 1048576).toFixed(2) + ' MB',
        jsHeapSizeLimit: (memory.jsHeapSizeLimit / 1048576).toFixed(2) + ' MB',
      });
    }
  }
}
```

### 3. ナビゲーションでのパフォーマンス計測

`src/navigation/RootNavigator.tsx`:

```typescript
import { NavigationContainer } from '@react-navigation/native';
import { PerformanceMonitor } from '../utils/performanceMonitor';

export default function RootNavigator() {
  return (
    <NavigationContainer
      onStateChange={(state) => {
        const currentRoute = state?.routes[state.index];
        if (currentRoute) {
          PerformanceMonitor.completeScreenTransition(currentRoute.name);
        }
      }}
      onReady={() => {
        PerformanceMonitor.endMark('app_startup');
      }}
    >
      {/* ナビゲーション構造 */}
    </NavigationContainer>
  );
}
```

### 4. 自動パフォーマンステスト

`__tests__/performance/renderPerformance.test.ts`:

```typescript
import React from 'react';
import { render } from '@testing-library/react-native';
import { performance } from 'perf_hooks';

describe('レンダリングパフォーマンステスト', () => {
  const RENDER_THRESHOLD = 100; // ms

  it('HomeScreenが100ms以内にレンダリングされる', () => {
    const startTime = performance.now();
    
    render(<HomeScreen />);
    
    const endTime = performance.now();
    const renderTime = endTime - startTime;
    
    expect(renderTime).toBeLessThan(RENDER_THRESHOLD);
    console.log(`HomeScreen render time: ${renderTime.toFixed(2)}ms`);
  });

  it('EventListが大量データでも許容範囲内でレンダリングされる', () => {
    const largeDataSet = Array.from({ length: 100 }, (_, i) => ({
      id: `event-${i}`,
      title: `Event ${i}`,
      date: new Date(),
    }));

    const startTime = performance.now();
    
    render(<EventList events={largeDataSet} />);
    
    const endTime = performance.now();
    const renderTime = endTime - startTime;
    
    expect(renderTime).toBeLessThan(500); // 大量データ用の閾値
    console.log(`EventList render time: ${renderTime.toFixed(2)}ms`);
  });
});
```

### 5. バンドルサイズ監視

`scripts/analyze-bundle.sh`:

```bash
#!/bin/bash

echo "📊 バンドルサイズ分析"

# iOSバンドルサイズ
echo "iOS Bundle:"
react-native bundle \
  --platform ios \
  --dev false \
  --entry-file index.js \
  --bundle-output ios-bundle.js

SIZE=$(wc -c < ios-bundle.js)
SIZE_MB=$(echo "scale=2; $SIZE/1048576" | bc)
echo "サイズ: ${SIZE_MB}MB"

# 閾値チェック（10MB）
if (( $(echo "$SIZE_MB > 10" | bc -l) )); then
  echo "⚠️ 警告: バンドルサイズが10MBを超えています"
  exit 1
fi

# Androidバンドルサイズ
echo ""
echo "Android Bundle:"
react-native bundle \
  --platform android \
  --dev false \
  --entry-file index.js \
  --bundle-output android-bundle.js

SIZE=$(wc -c < android-bundle.js)
SIZE_MB=$(echo "scale=2; $SIZE/1048576" | bc)
echo "サイズ: ${SIZE_MB}MB"

# クリーンアップ
rm -f ios-bundle.js android-bundle.js

echo "✅ バンドルサイズ分析完了"
```

## 🚀 GitHub Actions統合

`.github/workflows/performance-monitoring.yml`:

```yaml
name: パフォーマンス監視

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  bundle-size:
    name: バンドルサイズチェック
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Node.js セットアップ
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: 依存関係インストール
        run: npm ci
      
      - name: バンドルサイズ分析
        run: |
          chmod +x scripts/analyze-bundle.sh
          ./scripts/analyze-bundle.sh
      
      - name: サイズ比較コメント（PR時）
        if: github.event_name == 'pull_request'
        uses: andresz1/size-limit-action@v1
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}

  performance-tests:
    name: パフォーマンステスト
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Node.js セットアップ
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: 依存関係インストール
        run: npm ci
      
      - name: パフォーマンステスト実行
        run: npm run test:performance
      
      - name: パフォーマンスレポート生成
        run: |
          echo "## パフォーマンステスト結果" >> $GITHUB_STEP_SUMMARY
          echo "" >> $GITHUB_STEP_SUMMARY
          echo "すべてのパフォーマンステストが完了しました" >> $GITHUB_STEP_SUMMARY
```

## 📊 package.jsonスクリプト

```json
{
  "scripts": {
    "test:performance": "jest --testMatch='**/__tests__/performance/**/*.test.ts'",
    "analyze:bundle": "./scripts/analyze-bundle.sh",
    "analyze:bundle:visual": "npx react-native-bundle-visualizer"
  }
}
```

## 📈 継続的な監視

### 1. Flipperでのリアルタイム監視

- React DevTools
- Network Inspector
- Layout Inspector
- Performance Monitor

### 2. 本番環境でのモニタリング

```typescript
// Firebase Performance Monitoring
import perf from '@react-native-firebase/perf';

async function measureCustomTrace() {
  const trace = await perf().startTrace('custom_trace');
  
  // 処理実行
  await someAsyncOperation();
  
  await trace.stop();
}
```

## 💡 最適化のヒント

1. **メモ化**: `React.memo`, `useMemo`, `useCallback`の適切な使用
2. **遅延読み込み**: `React.lazy`と`Suspense`の活用
3. **仮想化リスト**: `FlatList`の最適化設定
4. **画像最適化**: 適切なサイズと形式の使用
5. **不要な再レンダリングの防止**: 状態管理の最適化

## 🎯 パフォーマンス基準

| 項目 | 目標値 | 警告値 |
|------|--------|--------|
| 起動時間（コールド） | < 3秒 | > 5秒 |
| 起動時間（ウォーム） | < 1秒 | > 2秒 |
| 画面遷移 | < 300ms | > 500ms |
| リスト描画 | < 16ms/frame | > 32ms/frame |
| バンドルサイズ | < 5MB | > 10MB |
| メモリ使用量 | < 150MB | > 250MB |
