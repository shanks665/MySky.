# E2Eテスト自動化セットアップガイド

このドキュメントでは、Detoxを使用したEnd-to-End（E2E）テストの自動化セットアップ方法を説明します。

## 📋 前提条件

- macOS（iOS テスト用）
- Xcode（iOS テスト用）
- Android Studio（Android テスト用）
- Node.js 18以上

## 🚀 セットアップ手順

### 1. Detoxのインストール

```bash
# Detox CLIをグローバルにインストール
npm install -g detox-cli

# プロジェクトの依存関係にDetoxを追加
npm install --save-dev detox jest-circus
```

### 2. Detox設定ファイルの作成

プロジェクトルートに `.detoxrc.js` を作成：

```javascript
module.exports = {
  testRunner: {
    args: {
      '$0': 'jest',
      config: 'e2e/jest.config.js',
    },
    jest: {
      setupTimeout: 120000,
    },
  },
  apps: {
    'ios.debug': {
      type: 'ios.app',
      binaryPath: 'ios/build/Build/Products/Debug-iphonesimulator/Meetify.app',
      build: 'xcodebuild -workspace ios/Meetify.xcworkspace -scheme Meetify -configuration Debug -sdk iphonesimulator -derivedDataPath ios/build',
    },
    'android.debug': {
      type: 'android.apk',
      binaryPath: 'android/app/build/outputs/apk/debug/app-debug.apk',
      build: 'cd android && ./gradlew assembleDebug assembleAndroidTest -DtestBuildType=debug',
      reversePorts: [8081],
    },
  },
  devices: {
    simulator: {
      type: 'ios.simulator',
      device: {
        type: 'iPhone 14',
      },
    },
    emulator: {
      type: 'android.emulator',
      device: {
        avdName: 'Pixel_5_API_31',
      },
    },
  },
  configurations: {
    'ios.sim.debug': {
      device: 'simulator',
      app: 'ios.debug',
    },
    'android.emu.debug': {
      device: 'emulator',
      app: 'android.debug',
    },
  },
};
```

### 3. E2Eテストの例

`e2e/tests/login.test.js`:

```javascript
describe('ログイン機能', () => {
  beforeAll(async () => {
    await device.launchApp();
  });

  beforeEach(async () => {
    await device.reloadReactNative();
  });

  it('ログイン画面が表示される', async () => {
    await expect(element(by.id('login-screen'))).toBeVisible();
  });

  it('メールアドレスとパスワードでログインできる', async () => {
    await element(by.id('email-input')).typeText('test@example.com');
    await element(by.id('password-input')).typeText('password123');
    await element(by.id('login-button')).tap();
    
    await expect(element(by.id('home-screen'))).toBeVisible();
  });

  it('無効な認証情報でエラーメッセージが表示される', async () => {
    await element(by.id('email-input')).typeText('invalid@example.com');
    await element(by.id('password-input')).typeText('wrongpassword');
    await element(by.id('login-button')).tap();
    
    await expect(element(by.text('ログインに失敗しました'))).toBeVisible();
  });
});
```

### 4. package.jsonにスクリプトを追加

```json
{
  "scripts": {
    "e2e:build:ios": "detox build --configuration ios.sim.debug",
    "e2e:test:ios": "detox test --configuration ios.sim.debug",
    "e2e:build:android": "detox build --configuration android.emu.debug",
    "e2e:test:android": "detox test --configuration android.emu.debug"
  }
}
```

### 5. GitHub ActionsでのE2E自動化

`.github/workflows/e2e-tests.yml`:

```yaml
name: E2Eテスト

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  e2e-ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: 依存関係インストール
        run: npm ci
      
      - name: CocoaPods インストール
        run: cd ios && pod install
      
      - name: Detox ビルド
        run: npm run e2e:build:ios
      
      - name: E2Eテスト実行
        run: npm run e2e:test:ios
      
      - name: テスト結果をアップロード
        if: failure()
        uses: actions/upload-artifact@v3
        with:
          name: e2e-test-results
          path: e2e/artifacts/

  e2e-android:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      
      - name: Java セットアップ
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '11'
      
      - name: 依存関係インストール
        run: npm ci
      
      - name: Android エミュレータ起動
        uses: reactivecircus/android-emulator-runner@v2
        with:
          api-level: 31
          target: google_apis
          arch: x86_64
          script: npm run e2e:test:android
```

## 🎯 テスト実行

```bash
# iOSでE2Eテストを実行
npm run e2e:build:ios
npm run e2e:test:ios

# AndroidでE2Eテストを実行
npm run e2e:build:android
npm run e2e:test:android
```

## 📊 ベストプラクティス

1. **テストIDの使用**: コンポーネントに`testID`属性を追加
2. **安定したセレクタ**: 変更されにくい識別子を使用
3. **待機処理**: 非同期操作には適切な待機を実装
4. **テストの独立性**: 各テストは独立して実行可能に
5. **クリーンアップ**: テスト後は状態をリセット

## 🔗 参考資料

- [Detox Documentation](https://wix.github.io/Detox/)
- [React Native Testing](https://reactnative.dev/docs/testing-overview)
