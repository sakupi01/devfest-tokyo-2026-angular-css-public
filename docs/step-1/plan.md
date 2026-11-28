# ステップ 1: 画面の骨格とテーマの切り替え

仕様は `docs/prd.md` にある。

## Goals

- 画面を開くと、PRD の配置どおりに Event の設定、Member の一覧、ScheduleOption の一覧の枠が並んでいる。
- 利用者がテーマを PRD のとおりに切り替えられ、Light と Dark のどちらでも画面が読める。

## Non-Goals

- Event の設定、Member の一覧、ScheduleOption の一覧で、何かを入力したり表示したりできること。ステップ 2 以降で達成する。

## Technologies

- 画面の構成: 幅に応じた配置の切り替えに Container Queries を使い、枠の角に `corner-shape: squircle` を使う。
- テーマの切替: 切替部品を Signal Forms のフォームにし、アプリ全体の状態を `@Service()` のサービスに持たせる。

## Definition of Done

- `ng build` が成功する。
- `ng test` がすべて通る。
- `pnpm lint` が通る。
- 画面の骨格とテーマの切り替えで、`docs/css-ui/features.md` の「使う場所」に当たる機能を、その一覧の方針どおりに使っている。
- 画面の構成で、幅に応じた配置を Container Queries で切り替えている。
- 画面の構成で、枠の角に `corner-shape: squircle` を使っている。
- テーマの切替の部品を、Signal Forms のフォームにしている。
- テーマの切替で、アプリ全体の状態を `@Service()` のサービスに持たせている。
- `ng serve` の画面を Chrome DevTools MCP で開き、Light と Dark のスクリーンショットで、枠が PRD の配置どおりに並び、文字と枠が読めることを確かめてある。
- テーマの切り替えに関わる PRD の受け入れ条件を、Chrome DevTools MCP でブラウザを操作して確かめ、すべて満たしている。
