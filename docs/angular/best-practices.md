# ベストプラクティス

## signal

- `effect` は、signal の値に応じた副作用 (localStorage への保存、DOM の操作など) を起こすときだけ使う。

## グリッド

- キーボードで操作するグリッドは、Angular Aria の Grid で実装する。

## フォーム

- フォームは Signal Forms で実装する。

### customizable select

- `<selectedcontent>` を入れた select は、`FormValueControl` を実装するコンポーネントで包み、`[formField]` はそのコンポーネントに付ける。
- 選択は、`afterRenderEffect` で `select.value` へ入れる。select に `[value]` を、option に `[selected]` を付けない。
- `appearance: base-select` は、このコンポーネントの CSS に書く。

```ts
@Component({
  selector: 'app-custom-select',
  template: `
    <select #select (change)="value.set(select.value)">
      <button type="button"><selectedcontent></selectedcontent></button>
      @for (option of options(); track option) {
        <option [value]="option">{{ option }}</option>
      }
    </select>
  `,
  styleUrl: './custom-select.css',
})
export class CustomSelect implements FormValueControl<string> {
  readonly value = model('');
  readonly options = input.required<readonly string[]>();
  private readonly select = viewChild.required<ElementRef<HTMLSelectElement>>('select');

  constructor() {
    afterRenderEffect(() => {
      this.select().nativeElement.value = this.value();
    });
  }
}
```

```html
<app-custom-select [formField]="form.choice" [options]="['a', 'b', 'c']" />
```

```css
/* custom-select.css */
select,
::picker(select) {
  appearance: base-select;
}
```

### segmented control

- radio は、`FormValueControl` を実装するコンポーネントで包み、`[formField]` はそのコンポーネントに付ける。
- 選択は `[checked]` で示し、変更は `(change)` で `value` に入れる。
- radio の `name` は、`input('')` で受ける。

```ts
@Component({
  selector: 'app-segmented-control',
  template: `
    <fieldset>
      <legend>{{ label() }}</legend>
      @for (option of options(); track option.value) {
        <label>
          <input
            type="radio"
            [name]="name()"
            [checked]="option.value === value()"
            (change)="value.set(option.value)"
          />
          {{ option.label }}
        </label>
      }
    </fieldset>
  `,
})
export class SegmentedControl<T> implements FormValueControl<T> {
  readonly value = model.required<T>();
  readonly name = input('');
  readonly label = input.required<string>();
  readonly options = input.required<readonly { value: T; label: string }[]>();
}
```

```html
<app-segmented-control label="Size" [formField]="form.size" [options]="sizes" />
```
