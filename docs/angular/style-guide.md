# スタイルガイド

## ファイル構造

```
src/app/
├── app.ts                   ルートコンポーネント
├── app.state.ts             アプリの状態
├── shared/                  feature に依存しないもの
│   ├── domain/              ドメインモデル
│   │   └── <model>.ts
│   ├── ui/                  presentational component
│   │   └── <component>.ts
│   └── <concern>/           1つの関心のまとまり
│       └── <concern>.ts
└── <feature>/               画面の領域ごとのまとまり
    ├── <feature>.ts         feature の入口のコンポーネント
    └── <component>.ts       この feature に依存するコンポーネント
```

- 関心が分かれたら、別の feature にする。
- 1ファイルには1つの概念を置く。迷ったら、ファイルが小さくなるほうを選ぶ。
- `shared/domain/` には、アプリが扱う業務の概念と規則を、型と関数で書く。保存の形式や表示のための変換は、ドメインモデルに含めない。
- `<concern>` には関心の名前を付ける。`services` のようなコードの種類の名前は付けない。

## 状態管理

- アプリの状態は、すべて `app.state.ts` の `AppState` に置く。
- `AppState` は `@Service` のクラスにする。状態は書き込みのできる signal のまま公開する。値の型と計算には `shared/domain/` を使う。
- 開閉やホバーのように表示にだけ関わる状態は、presentational component 自身の signal に置く。

```ts
@Service()
export class AppState {
  readonly items = signal<readonly Item[]>(initialItems);
  readonly total = computed(() => totalOf(this.items()));
}
```

## 永続化

- 保存先には localStorage を使う。
- localStorage から読んだ値は、パースして形式を検証してから使う。

## コンポーネント

コンポーネントは、目的によって2つの役割に分ける。

- Feature component: `AppState` を読み書きするコンポーネント。必要な状態を `AppState` から読み、利用者の操作に応じて `AppState` の状態を変更する。

- Feature component は、`AppState` の signal を presentational component の `input()` へ渡す。presentational component は操作を `output()` で通知し、feature component が `AppState` を変更する。
- Presentational component: 与えられたデータを表示し、利用者の操作を親へ通知するためのコンポーネント。`AppState` を読み書きしない。

```ts
@Component({
  selector: 'app-item-list',
  imports: [ItemRow],
  template: `
    @for (item of items(); track item.id) {
      <app-item-row [item]="item" (remove)="remove(item.id)" />
    }
  `,
})
export class ItemList {
  private readonly state = inject(AppState);
  protected readonly items = this.state.items;

  protected remove(id: string): void {
    this.state.items.update((items) => removeItem(items, id));
  }
}

@Component({
  selector: 'app-item-row',
  template: `
    <span>{{ item().name }}</span>
    <button type="button" (click)="remove.emit()">Remove</button>
  `,
})
export class ItemRow {
  readonly item = input.required<Item>();
  readonly remove = output();
}
```
