# ステップ 4: 残りの全部

仕様は `docs/prd.md` にある。

## Goals

- アプリが PRD の完成形になっている。

## Non-Goals

- PRD に定めていない機能や画面の要素があること。

## Technologies

- ScheduleOption の算出と一覧: 並び替えと Show all の更新に View Transitions を使い、候補の入場の遅延を `sibling-index()` で並び順に応じてずらし、時刻の計算に Temporal API を使い、所要時間の表示に `Intl.DurationFormat` を使う。
- ScheduleOption の詳細: 候補の詳細を排他的な `<details name>` で同時に 1 つだけ開き、開閉のアニメーションに `::details-content` と `interpolate-size` を使う。

## Definition of Done

- `ng build` が成功する。
- `ng test` がすべて通る。
- `pnpm lint` が通る。
- このステップで作った部分で、`docs/css-ui/features.md` の「使う場所」に当たる機能を、その一覧の方針どおりに使っている。
- ScheduleOption の算出と一覧で、並び替えと Show all の更新を View Transitions で行っている。
- ScheduleOption の算出と一覧で、候補の入場の遅延を `sibling-index()` で並び順に応じてずらしている。
- ScheduleOption の算出と一覧で、時刻の計算に Temporal API を使っている。
- ScheduleOption の算出と一覧で、所要時間を `Intl.DurationFormat` で表示している。
- ScheduleOption の詳細を、排他的な `<details name>` で同時に 1 つだけ開くようにしている。
- ScheduleOption の詳細の開閉を、`::details-content` と `interpolate-size` でアニメーションさせている。
- PRD の受け入れ条件を、`ng serve` の画面を Chrome DevTools MCP で操作して一つずつ確かめ、すべて満たしている。
- Chrome DevTools MCP のスクリーンショットで、画面全体の見た目が崩れていないことを確かめてある。
- `pnpm dlx modern-web-guidance@latest legacy-scan src --json` の `totalFindings` が 0 である。検出があれば、そのガイドを `retrieve` で読んで直してある。直さない検出は、誤検知と判断した理由を報告してある。

## 最終確認

完成した画面を `ng serve` で開き、次をすべて確かめる。問題が見つかれば直し、直した後にもう一度確かめる。

- アクセシビリティ: `chrome-devtools-mcp:a11y-debugging` スキルの手順で、Light と Dark の両方について、Lighthouse の accessibility 監査、ラベル、キーボード操作とフォーカス、コントラストを確かめてある。axe MCP で画面を検査し、違反が 0 件である。
- パフォーマンス: `chrome-devtools-mcp:debug-optimize-lcp` スキルの手順で performance trace を取り、LCP が 2.5 秒以下、CLS が 0.1 以下である。Member を外す操作と Show all で、INP が 200 ミリ秒以下である。
- メモリ: `chrome-devtools-mcp:memory-leak-debugging` スキルの手順で、Member を外して戻す操作を繰り返した前後の heap snapshot を比べ、メモリが増え続けていない。
- コンソール: error と warning が 0 件で、`list_console_messages` の issue (ブラウザが検出した問題) も 0 件である。
- 状態の変化: `click-path-audit` スキルの手順で、画面のすべての操作 (Member の追加、削除、included の切り替え、空き時間の入力、Local と UTC の切り替え、duration と dates の変更、候補の選択、Show all、Reset、テーマの切り替え) について、どの signal を読み書きするかをたどり、後の処理が前の処理の結果を打ち消していないことを確かめてある。特に、再計算で選んでいた候補がなくなったときの選択の解除と、同じ候補が戻っても選択を復元しないことを、PRD のとおりに確かめてある。
