# 🤖 Meetify テスト自動化完全ガイド

このドキュメントは、Meetifyプロジェクトで実装されているすべてのテスト自動化について説明します。

## 📋 目次

1. [テスト自動化の種類](#テスト自動化の種類)
2. [セットアップ](#セットアップ)
3. [ローカルでのテスト実行](#ローカルでのテスト実行)
4. [CI/CDでの自動化](#cicdでの自動化)
5. [ベストプラクティス](#ベストプラクティス)

---

## 🎯 テスト自動化の種類

### 1. ユニットテスト (Unit Tests)

**目的**: 個別の関数やコンポーネントの動作を検証

**実行方法**:
```bash
# すべてのユニットテストを実行
npm test

# Watchモードで実行
npm run test:watch

# カバレッジ付きで実行
npm run test:coverage

# CI環境用
npm run test:ci
```

**カバレッジ基準**:
- 関数: 50%以上
- 行: 50%以上
- ブランチ: 50%以上
- ステートメント: 50%以上

**テストファイルの場所**:
- `__tests__/models/` - データモデルのテスト
- `__tests__/services/` - サービス層のテスト
- `__tests__/utils/` - ユーティリティ関数のテスト
- `__tests__/App.test.tsx` - アプリ全体のテスト

---

### 2. Lintとフォーマットチェック

**目的**: コード品質とスタイルの一貫性を保証

**実行方法**:
```bash
# ESLintでコード品質チェック
npm run lint

# TypeScript型チェック
npm run tsc

# Prettierフォーマットチェック
npm run format:check

# 自動フォーマット
npm run format
```

**自動実行**:
- Pre-commitフック: コミット前に自動実行
- GitHub Actions: PR作成時に自動実行

---

### 3. E2Eテスト (End-to-End Tests)

**目的**: ユーザーの実際の操作フローを検証

**セットアップ**: `e2e/setup.md`を参照

**実行方法**:
```bash
# iOS
npm run e2e:build:ios
npm run e2e:test:ios

# Android
npm run e2e:build:android
npm run e2e:test:android
```

**テスト範囲**:
- ログイン/ログアウトフロー
- サークル作成・参加フロー
- イベント作成・参加フロー
- メッセージ送信フロー

---

### 4. ビジュアルリグレッションテスト

**目的**: UIの見た目の変更を自動検出

**セットアップ**: `docs/visual-regression-testing.md`を参照

**実行方法**:
```bash
# ビジュアルテスト実行
npm run test:visual

# スナップショット更新
npm run test:visual:update

# Storybookの起動
npm run storybook
```

**テスト対象**:
- すべてのUIコンポーネント
- 各コンポーネントの状態バリエーション
- レスポンシブデザイン

---

### 5. パフォーマンステスト

**目的**: アプリのパフォーマンスを監視

**セットアップ**: `docs/performance-testing.md`を参照

**実行方法**:
```bash
# パフォーマンステスト実行
npm run test:performance

# バンドルサイズ分析
npm run analyze:bundle
```

**監視項目**:
- アプリ起動時間
- 画面遷移速度
- レンダリング時間
- メモリ使用量
- バンドルサイズ

---

### 6. 依存関係の脆弱性チェック

**目的**: セキュリティ脆弱性を自動検出

**実行方法**:
```bash
# npm audit
npm audit

# 自動修正
npm audit fix

# 本番依存関係のみ
npm audit --production
```

---

## 🚀 セットアップ

### 初回セットアップ

```bash
# 1. リポジトリをクローン
git clone <repository-url>
cd meetify

# 2. 依存関係をインストール
npm install

# 3. Huskyをセットアップ（Gitリポジトリ内で）
npx husky install

# 4. テスト実行を確認
npm test
```

### Huskyフックの設定

プロジェクトには以下のGitフックが設定されています：

- **pre-commit**: lint-stagedでステージングファイルをチェック
- **pre-push**: テストを実行

---

## 💻 ローカルでのテスト実行

### 包括的なテスト実行

すべてのテストを順次実行する便利なスクリプト：

```bash
npm run test:all
```

このコマンドは以下を実行します：
1. ESLint
2. TypeScript型チェック
3. Prettierフォーマットチェック
4. ユニットテスト（カバレッジ付き）
5. 依存関係の脆弱性チェック

### 個別テストの実行

```bash
# 特定のテストファイルのみ実行
npm test -- __tests__/models/User.test.ts

# 特定のパターンに一致するテスト
npm test -- --testNamePattern="getUserById"

# 変更されたファイルのみテスト
npm test -- --onlyChanged
```

---

## 🔄 CI/CDでの自動化

### GitHub Actionsワークフロー

プロジェクトには以下のワークフローが設定されています：

#### 1. Pull Requestチェック (`.github/workflows/pr-check.yml`)

**トリガー**: PR作成・更新時

**実行内容**:
- コード品質チェック
- ユニットテスト
- カバレッジレポート
- SonarCloud解析
- 依存関係監査

#### 2. CI/CDパイプライン (`.github/workflows/ci.yml`)

**トリガー**: `main`または`develop`ブランチへのpush

**実行内容**:
- Lint・テスト
- Androidビルド
- iOSビルド
- Firebase App Distributionへのデプロイ

#### 3. 包括的テスト自動化 (`.github/workflows/test-automation.yml`)

**トリガー**:
- Push/PR
- 定期実行（毎日午前3時JST）

**実行内容**:
- 複数Node.jsバージョンでのテスト
- Lint・フォーマットチェック
- 依存関係監査
- カバレッジ閾値チェック
- テストレポート生成

---

## 📊 テストカバレッジの確認

### ローカルでカバレッジレポートを確認

```bash
# カバレッジ付きでテスト実行
npm run test:coverage

# HTMLレポートを自動で開く（macOS）
npm run test:coverage:html
```

カバレッジレポートは `coverage/lcov-report/index.html` で確認できます。

### CI/CDでのカバレッジ

- GitHub ActionsのアーティファクトからHTMLレポートをダウンロード可能
- PRコメントにカバレッジサマリーが表示される
- Codecovと連携して履歴を追跡（設定済みの場合）

---

## 🎯 ベストプラクティス

### 1. テストの書き方

```typescript
// ✅ 良い例
describe('ユーザーサービス', () => {
  describe('getUserById', () => {
    it('有効なIDでユーザーを取得できる', async () => {
      const user = await getUserById('valid-id');
      expect(user).toBeDefined();
      expect(user.id).toBe('valid-id');
    });

    it('存在しないIDの場合nullを返す', async () => {
      const user = await getUserById('invalid-id');
      expect(user).toBeNull();
    });
  });
});

// ❌ 悪い例
it('テスト', () => {
  // テストの内容が不明確
  const result = someFunction();
  expect(result).toBeTruthy();
});
```

### 2. コミット前のチェック

```bash
# コミット前に以下を実行することを推奨
npm run validate
```

これにより、Lint・型チェック・テストが一度に実行されます。

### 3. テストの保守

- **定期的な更新**: テストが古くなったら更新
- **意図の明確化**: テストの目的をコメントで記述
- **独立性**: テスト間の依存を避ける
- **高速化**: 不要なモックは避けて実行速度を保つ

### 4. カバレッジ目標

- 新規コード: 80%以上を目指す
- 既存コード: 段階的に50%→80%へ
- クリティカルパス: 100%を目指す

---

## 🔍 トラブルシューティング

### テストが失敗する場合

1. **依存関係の確認**:
   ```bash
   rm -rf node_modules package-lock.json
   npm install
   ```

2. **キャッシュのクリア**:
   ```bash
   npm test -- --clearCache
   ```

3. **詳細なログ出力**:
   ```bash
   npm test -- --verbose
   ```

### Huskyが動作しない場合

```bash
# Huskyの再インストール
npm run prepare

# Gitフックの確認
ls -la .git/hooks/
```

### CI/CDでのみ失敗する場合

- ローカル環境との差異を確認
- 環境変数の設定を確認
- ログを詳細に確認

---

## 📚 参考資料

- [Jest Documentation](https://jestjs.io/)
- [React Native Testing Library](https://callstack.github.io/react-native-testing-library/)
- [Detox Documentation](https://wix.github.io/Detox/)
- [GitHub Actions Documentation](https://docs.github.com/actions)

---

## 🆘 サポート

質問やフィードバックがある場合は、[GitHub Issues](https://github.com/shanks665/My-sky/issues)で報告してください。

---

**最終更新**: 2024年11月

**バージョン**: 1.0.0
