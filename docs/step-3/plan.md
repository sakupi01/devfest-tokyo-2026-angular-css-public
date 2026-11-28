# ステップ 3: Member の一覧と MemberAvailability

仕様は `docs/prd.md` にある。

## Goals

- 画面を開くと、Member の一覧に PRD の初期データの Member と MemberAvailability が表示されている。
- 利用者が Member の一覧で、PRD に定めた Member と MemberAvailability の操作をすべて行える。

## Non-Goals

- 再読み込みの後に Member と MemberAvailability が残ること。ステップ 4 で達成する。
- ScheduleOption の一覧と、その算出の結果でしか確かめられない受け入れ条件 (Member を算出の対象から外す条件など)。ステップ 4 で達成する。

## Technologies

- timezone の入力、UTC からの時差の表示、MemberAvailability の入力、Local / UTC の表示切替: タイムゾーンをまたいだ日時の換算に Temporal API を使う。
- timezone の入力、avatar の選択: 選択部品をカスタマイズ可能な select で作る。
- Member の管理: name が空のときの検証とエラー表示に Signal Forms の検証を使う。
- MemberAvailability の入力: 空き時間の表のキーボード操作と範囲選択に Angular Aria の Grid を使い、他の Member の空き人数に応じたセルの濃淡に `color-mix()` を使い、時刻ラベルの上下の余白を `text-box` で詰める。
- MemberAvailability の入力のツールチップ: 開閉に Popover API を使い、セルへの配置と画面端での反転に Anchor Positioning を使い、開閉のアニメーションに `@starting-style` と `transition-behavior: allow-discrete` を使い、閉じるときに `overlay` を遷移させる。

## Definition of Done

- `ng build` が成功する。
- `ng test` がすべて通る。
- `pnpm lint` が通る。
- Member の一覧で、`docs/css-ui/features.md` の「使う場所」に当たる機能を、その一覧の方針どおりに使っている。
- timezone の入力、UTC からの時差の表示、MemberAvailability の入力、Local / UTC の表示切替で、タイムゾーンをまたいだ日時を Temporal API で換算している。
- timezone の入力と avatar の選択で、選択部品をカスタマイズ可能な select で作っている。
- Member の管理で、name が空のときの検証とエラー表示を Signal Forms の検証で行っている。
- MemberAvailability の入力で、空き時間の表のキーボード操作と範囲選択に Angular Aria の Grid を使っている。
- MemberAvailability の入力で、セルの濃淡を `color-mix()` で付けている。
- MemberAvailability の入力で、時刻ラベルの上下の余白を `text-box` で詰めている。
- MemberAvailability の入力のツールチップを Popover API で開閉している。
- MemberAvailability の入力のツールチップを Anchor Positioning でセルに配置し、画面端で反転させている。
- MemberAvailability の入力のツールチップの開閉を、`@starting-style` と `transition-behavior: allow-discrete` でアニメーションさせ、閉じるときに `overlay` を遷移させている。
- Member の一覧に関わる PRD の受け入れ条件 (Non-Goals に挙げたものを除く) を、`ng serve` の画面を Chrome DevTools MCP で操作して一つずつ確かめ、すべて満たしている。
- Chrome DevTools MCP のスクリーンショットで、Member の一覧の見た目が崩れていないことを確かめてある。
