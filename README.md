# devfest-tokyo-2026-angular-css

DevFest Tokyo 2026 のデモで使った、Angular と CSS のコードを AI エージェント (Claude Code) に書かせるための設定一式です。エージェントに渡す指示、権限、MCP サーバー、lint、E2E テストを、アプリを実装する前の状態で置いています。

このリポジトリには 2 通りの使い方があります。

- デモを手元で再現する: 4 つのステップの計画をエージェントに渡し、予定調整アプリを実装させる
- 設定を自分のプロジェクトへ持ち出す: 下の表の「ハーネス」のファイルをコピーする

設定の構成と、各 Plugin / MCP の役割は [docs/harness/README.md](docs/harness/README.md) にまとめています。

## 前提

- Node.js 26 以上
- pnpm 12
- [Claude Code](https://code.claude.com/docs)
- jq (デモの実況を出す場合)

## デモを再現する

```sh
pnpm install
pnpm exec playwright install chromium

# Plugin と Skill を入れる
claude plugin marketplace add ChromeDevTools/chrome-devtools-mcp --scope project
claude plugin marketplace add GoogleChrome/modern-web-guidance --scope project
claude plugin install chrome-devtools-mcp@chrome-devtools-plugins --scope project -y
claude plugin install modern-web-guidance@googlechrome --scope project -y
pnpm dlx skills experimental_install

# リポジトリの設定だけで Claude Code を起動する
pnpm demo:claude
```

起動したら、ステップ 1 から順に計画を渡します。

```text
docs/step-1/plan.md を実装して
```

エージェントは、ステップごとに実装、テスト、ブラウザでの確認、スクリーンショットの保存、commit までを行い、報告して止まります。報告を確かめてから、次のステップを頼みます。この進め方は `AGENTS.md` の「ステップの終わり」に書いてあります。

`pnpm demo:claude` は、ユーザー設定 (`~/.claude/`) を読み込まずに起動します。読み込むのは `.claude/settings.json`、`.claude/settings.demo.json`、`.mcp.json` の 3 つです。

### 任意の準備

次の 2 つの MCP サーバーは、API キーかアカウントが必要です。準備しなくても、残りの MCP サーバーとエージェントは動きます。

- `google-developer-knowledge`: [Developer Knowledge API](https://developers.google.com/knowledge/mcp) の API キーを、環境変数 `DEVELOPERKNOWLEDGE_API_KEY` に設定する。mise を使う場合は `.mise.local.toml.template` を `.mise.local.toml` へコピーして値を書く
- `axe`: [axe.deque.com](https://axe.deque.com) で無料プランに申し込み、`npx @deque/axe-auth@1.9.1 login` で認証する

## ファイルの分類

「ハーネス」は、題材のアプリに依存しないファイルです。「デモの題材」は予定調整アプリの仕様で、「デモの進行用」は登壇で画面に見せるための仕組みです。

| 分類         | ファイル                                                                         | 内容                                                                              |
| ------------ | -------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| ハーネス     | `AGENTS.md` の「TDD」「Angular」「Web UI」                                       | エージェントへの指示。`CLAUDE.md` は `AGENTS.md` への symlink                     |
| ハーネス     | `.claude/settings.json`                                                          | 確認なしで実行を許すコマンド、拒否するコマンド、有効にする Plugin と MCP サーバー |
| ハーネス     | `.mcp.json`、`.mwgrc`、`skills-lock.json`                                        | MCP サーバー、modern-web-guidance の設定、導入する Skill の一覧                   |
| ハーネス     | `src/styles/`                                                                    | `@layer` の順序、デザイントークン、レイアウトの CSS                               |
| ハーネス     | `stylelint.config.mjs`、`.browserslistrc`、`eslint.config.js`                    | Baseline の外の機能、トークンを通さない値、物理プロパティ、依存の向きの検査       |
| ハーネス     | `e2e/`、`playwright.config.ts`                                                   | axe による Light / Dark の検査、console のエラー、`@layer` の外の rule の検査     |
| ハーネス     | `docs/harness/`、`docs/angular/`、`docs/design/`                                 | 設定の構成、Angular の書き方、デザイントークンとレイヤの設計                      |
| デモの題材   | `docs/prd.md`、`docs/spec/ui-spec.md`                                            | 予定調整アプリの要件と画面の仕様                                                  |
| デモの題材   | `docs/step-1/` から `docs/step-4/` の `plan.md`                                  | ステップごとの目標、使う技術、完了の条件                                          |
| デモの題材   | `docs/css-ui/features.md`                                                        | アプリで使う CSS と UI の機能の一覧                                               |
| デモの題材   | `docs/feature-catalog.md`                                                        | 登壇前の 2 回の試行で使われた技術要素の記録。指しているファイルは含まれていない   |
| デモの題材   | `docs/meeting/2026-10-05/`                                                       | 題材を決めた打ち合わせの記録と画面案                                              |
| デモの進行用 | `AGENTS.md` の「ステップの終わり」                                               | ステップごとにスクリーンショットを保存し、報告して止まる手順                      |
| デモの進行用 | `.claude/settings.demo.json`、`.claude/hooks/`、`.claude/skills/demo-narration/` | 編集のたびに、その意図と使った技術を画面に出す実況                                |

自分のプロジェクトへ持ち出すときは、次の点を書き換えてください。

- `AGENTS.md` の冒頭の 1 段落は、このアプリの説明です
- `src/styles/tokens/` の値は、このアプリの配色と寸法です
- `.claude/settings.json` の `permissions` は、このリポジトリの `package.json` の script 名に合わせてあります

### 実況について

`.claude/settings.demo.json` の hook は、エージェントがファイルを編集するたびに `claude -p --model haiku` を 1 回呼び、編集の意図を文章にします。編集のたびにモデルの呼び出しが増えるので、`pnpm demo:claude` で起動したときだけ有効になるように分けてあります。`claude` をそのまま起動した場合、実況は出ません。

## 検証コマンド

```sh
pnpm check      # Prettier、ESLint、Stylelint
pnpm test       # 単体テスト (Vitest)
pnpm test:e2e   # E2E テスト (Playwright)
pnpm build
```

## クレジット

[sakupi01](https://github.com/sakupi01) と [lacolaco](https://github.com/lacolaco) が作成しました。

## ライセンス

[MIT](LICENSE)
