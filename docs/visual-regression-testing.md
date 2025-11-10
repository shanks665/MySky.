# ビジュアルリグレッションテスト自動化

ビジュアルリグレッションテストは、UIの見た目の変更を自動的に検出するテスト手法です。

## 🎨 使用ツール

- **React Native Storybook**: コンポーネントカタログ
- **Chromatic**: ビジュアルテスティングプラットフォーム
- **Jest Image Snapshot**: スナップショットベースのビジュアルテスト

## 📦 セットアップ

### 1. React Native Storybookのインストール

```bash
npx -p @storybook/cli sb init --type react_native
```

### 2. Chromaticのセットアップ

```bash
npm install --save-dev chromatic
```

`.storybook/main.js`:
```javascript
module.exports = {
  stories: ['../src/**/*.stories.tsx'],
  addons: [
    '@storybook/addon-actions',
    '@storybook/addon-links',
    '@storybook/addon-essentials',
  ],
};
```

### 3. コンポーネントストーリーの例

`src/components/Button/Button.stories.tsx`:

```typescript
import React from 'react';
import { ComponentStory, ComponentMeta } from '@storybook/react-native';
import Button from './Button';

export default {
  title: 'Components/Button',
  component: Button,
  argTypes: {
    variant: {
      control: {
        type: 'select',
        options: ['primary', 'secondary', 'danger'],
      },
    },
  },
} as ComponentMeta<typeof Button>;

const Template: ComponentStory<typeof Button> = (args) => <Button {...args} />;

export const Primary = Template.bind({});
Primary.args = {
  variant: 'primary',
  title: 'Primary Button',
  onPress: () => console.log('Pressed'),
};

export const Secondary = Template.bind({});
Secondary.args = {
  variant: 'secondary',
  title: 'Secondary Button',
  onPress: () => console.log('Pressed'),
};

export const Disabled = Template.bind({});
Disabled.args = {
  variant: 'primary',
  title: 'Disabled Button',
  disabled: true,
  onPress: () => console.log('Pressed'),
};
```

### 4. Jest Image Snapshotの設定

```bash
npm install --save-dev jest-image-snapshot
```

`jest.config.js`に追加:
```javascript
module.exports = {
  // ... 既存の設定
  setupFilesAfterEnv: [
    '<rootDir>/jest.setup.js',
    '<rootDir>/jest.visual.setup.js',
  ],
};
```

`jest.visual.setup.js`:
```javascript
import { toMatchImageSnapshot } from 'jest-image-snapshot';

expect.extend({ toMatchImageSnapshot });
```

### 5. ビジュアルテストの例

```typescript
import React from 'react';
import { render } from '@testing-library/react-native';
import Button from './Button';

describe('Button Visual Tests', () => {
  it('プライマリボタンのスタイルが正しい', () => {
    const { toJSON } = render(
      <Button variant="primary" title="Test Button" />
    );
    expect(toJSON()).toMatchImageSnapshot();
  });

  it('無効化状態のスタイルが正しい', () => {
    const { toJSON } = render(
      <Button variant="primary" title="Test Button" disabled />
    );
    expect(toJSON()).toMatchImageSnapshot();
  });
});
```

## 🚀 GitHub Actions統合

`.github/workflows/visual-regression.yml`:

```yaml
name: ビジュアルリグレッションテスト

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  visual-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          fetch-depth: 0

      - name: Node.js セットアップ
        uses: actions/setup-node@v3
        with:
          node-version: '18'

      - name: 依存関係インストール
        run: npm ci

      - name: Chromatic デプロイ
        uses: chromaui/action@v1
        with:
          projectToken: ${{ secrets.CHROMATIC_PROJECT_TOKEN }}
          token: ${{ secrets.GITHUB_TOKEN }}

      - name: スナップショットテスト実行
        run: npm run test:visual

      - name: スナップショット差分をアップロード
        if: failure()
        uses: actions/upload-artifact@v3
        with:
          name: visual-diffs
          path: __image_snapshots__/__diff_output__/
```

## 📊 package.jsonスクリプト

```json
{
  "scripts": {
    "storybook": "start-storybook -p 7007",
    "build-storybook": "build-storybook",
    "test:visual": "jest --config jest.visual.config.js",
    "test:visual:update": "jest --config jest.visual.config.js -u",
    "chromatic": "chromatic --project-token=$CHROMATIC_PROJECT_TOKEN"
  }
}
```

## 🎯 ワークフロー

1. **開発**: コンポーネントを作成/修正
2. **ストーリー作成**: `.stories.tsx`ファイルを作成
3. **ローカル確認**: `npm run storybook`で確認
4. **スナップショット更新**: 意図的な変更の場合`npm run test:visual:update`
5. **PR作成**: 自動的にビジュアルテストが実行される
6. **レビュー**: Chromaticで差分を確認
7. **承認**: 問題なければマージ

## 💡 ベストプラクティス

1. **全バリエーションをカバー**: すべてのprops/stateのストーリーを作成
2. **一貫性のある環境**: テストは同じ環境で実行
3. **適切な閾値設定**: 微小な差異は許容
4. **定期的なベースライン更新**: 意図的な変更は更新
5. **レスポンシブテスト**: 複数の画面サイズでテスト

## 📈 メリット

- ✅ UIの予期しない変更を自動検出
- ✅ デザインシステムの一貫性を保証
- ✅ リファクタリングの安全性向上
- ✅ レビュー時の視覚的確認が容易
- ✅ ドキュメントとしても機能
