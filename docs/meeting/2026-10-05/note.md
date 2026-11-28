# meeting @ 2026-10-05

## 決定事項

### ユーザーストーリー

> フランスの大学の教授とのミーティングに、日本、アメリカ、シンガポール、オーストラリアから参加したいです。でも、それぞれの人たちが出席できる時間帯は異なるので、出席しやすい時間帯を指定したら、重複する時間帯を選択して、その時間帯にイベントをスケジュールできるようなシステムを構築します。

### 情報設計

#### Member

- name
- avatar (select)
- timezone

#### Event

- name
- description
- duration (30min, 1h)
- dates

#### MemberAvailability

- member
- date
- availableSlots (30分単位、1日あたり48スロット)

#### Outcome

Event と MemberAvailability から、アルゴリズムで次の候補の一覧を求める。

- start / end
- availableMembers

並び順:

1. availableMembers の人数の降順
2. start の昇順

### ラフスケッチ

![ラフスケッチ](./rough-sketch.jpg)
