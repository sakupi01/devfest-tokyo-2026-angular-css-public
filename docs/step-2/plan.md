# ステップ 2: Event の設定

仕様は `docs/prd.md` にある。

## Goals

- 画面を開くと、Event の設定に PRD の初期データが表示されている。
- 利用者が Event の設定で、PRD に定めた Event の属性をすべて扱える。

## Non-Goals

- 再読み込みの後に Event の設定が残ること。ステップ 4 で達成する。
- Member の一覧と ScheduleOption の一覧で、何かを入力したり表示したりできること。ステップ 3 以降で達成する。

## Technologies

- dates の管理: カレンダーの日付、月送り、今日の日付の計算に Temporal API を使う。
- Event の設定: description の textarea の伸縮に `field-sizing: content` を使い、Event の枠のカラム数の切り替えにメディアクエリの範囲構文を使う。

## Definition of Done

- `ng build` が成功する。
- `ng test` がすべて通る。
- `pnpm lint` が通る。
- Event の設定で、`docs/css-ui/features.md` の「使う場所」に当たる機能を、その一覧の方針どおりに使っている。
- dates の管理で、カレンダーの日付、月送り、今日の日付を Temporal API で計算している。
- Event の設定で、description の textarea を `field-sizing: content` で伸縮させている。
- Event の設定で、枠のカラム数をメディアクエリの範囲構文で切り替えている。
- Event の設定に関わる PRD の受け入れ条件を、`ng serve` の画面を Chrome DevTools MCP で操作して一つずつ確かめ、すべて満たしている。
- Chrome DevTools MCP のスクリーンショットで、Event の設定の見た目が崩れていないことを確かめてある。
