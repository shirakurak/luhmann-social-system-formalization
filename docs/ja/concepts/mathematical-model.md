# 現行モデルの数学的定義

この文書は、[`luhmann_core.tla`](../../../specs/luhmann_core.tla) の状態空間と遷移関係を、集合とタプルで厳密に記述する補足資料である。ルーマン理論全体の数学的再現ではなく、現行の有限モデルの定義である。

## 記法

この文書では、タプルとレコードの記法と、集合 `S` から新しい集合を作る二つの記法を用いる。

### タプル `<<…>>`

`<<a, b, c>>` は、TLA+ でタプル（順序のついた組）を表す。数学の `(a, b, c)` に相当する。

TLA+ では、タプルは列と同じものであり、定義域が `1..n` の関数である。

```text
<<a, b, c>> : {1, 2, 3} → 値
<<a, b, c>>[1] = a
<<a, b, c>>[2] = b
<<a, b, c>>[3] = c
```

添字は `1` から始まる。`0` は定義域に含まれないため、`<<a, b, c>>[0]` の値は定まらない。要素が一つもないタプルは空列 `<<>>` である。

この文書では、タプルを次の箇所で用いる。

- 状態変数の組 `vars = <<history, boundary, disturbance>>`。`vars[2]` は `boundary` である
- 状態 `s = <<h, b, d>>`
- 履歴の値。例えば `<< [id ↦ 2, …], [id ↦ 1, …] >>`

`vars` は三つの状態変数を一つの値にまとめる。これにより、`vars' = vars` という一つの式で三つの状態変数がすべて変わらないことを表せる。`[][Next]_vars` は、各ステップが `Next` を満たすか、`vars` を変えない（スタッタリング）ことを表す。

### レコード `[…]`

レコードは、フィールド名ごとに値を持つ値である。TLA+ では、レコード一つを `↦` で書き、レコードの集合を `:` で書く。

```text
[id ↦ 2, predecessor ↦ 0, understood ↦ TRUE]
[id: COMMIDS, predecessor: COMMIDS ∪ {0}, understood: BOOLEAN]
```

一つ目はレコード一つであり、各フィールドに値を一つ書く。二つ目はレコードの集合であり、各フィールドに値の候補となる集合を書く。この集合は、各フィールドの候補から値を一つずつ選んで作れるレコードすべてからなる。`BOOLEAN` は `{TRUE, FALSE}` である。

二つ目の式は、集合の内包表記で次のように書ける。

```text
[id: COMMIDS, predecessor: COMMIDS ∪ {0}, understood: BOOLEAN]
  = { [id ↦ i, predecessor ↦ p, understood ↦ u] |
        i ∈ COMMIDS, p ∈ COMMIDS ∪ {0}, u ∈ BOOLEAN }
```

フィールドの値は `.` で取り出す。

```text
r = [id ↦ 2, predecessor ↦ 0, understood ↦ TRUE]
r.id = 2
r.predecessor = 0
r.understood = TRUE
```

TLA+ では、レコードも関数であり、その定義域はフィールド名の集合である。`↦` は、数学の `x ↦ x^2` と同じく「対応させる」を表す。例えば、上の `r` は、フィールド名の集合 `{"id", "predecessor", "understood"}` を定義域とする次の関数である。

```text
r : {"id", "predecessor", "understood"} → 値
r["id"]          = 2
r["predecessor"] = 0
r["understood"]  = TRUE
```

つまり、`r` は、`"id"` に `2` を、`"predecessor"` に `0` を、`"understood"` に `TRUE` を対応させるレコード一つである。`r.id` は `r["id"]` と同じである。

この文書では、`COMM` を、レコードの集合を表す `:` の書き方で定義する。一方、履歴の要素は、レコード一つを表す `↦` の書き方で書く。したがって、履歴の各要素は `COMM` の要素であり、次が成り立つ。

```text
[id ↦ 2, predecessor ↦ 0, understood ↦ TRUE] ∈ COMM
```

プログラミング言語では、Ruby の `Data`（Ruby 3.2 以降）や Java の `record`（Java 16 以降）がレコード一つに近い。いずれも、フィールドの組が宣言で決まり、値を変更できず、等しさを中身で比べる。

```ruby
Comm = Data.define(:id, :predecessor, :understood)
c = Comm.new(id: 2, predecessor: 0, understood: true)
c.id  # => 2
```

```java
record Comm(int id, int predecessor, boolean understood) {}
var c = new Comm(2, 0, true);
c.id();  // => 2
```

ただし、次の点が異なる。

- `Comm` は型であり、`c` はその型の値である。TLA+ には型がなく、`COMM` は集合であり、`c ∈ COMM` は集合への所属である。
- `Comm` の `id` には任意の整数が入る。`[id: COMMIDS, …]` では `id` が `COMMIDS` の要素に限られるため、`COMM` は 24 個の要素からなる有限集合である。
- Ruby の `Hash` もフィールド名ごとに値を持つが、キーを増減でき、値を書き換えられる点でレコードと異なる。

### 列の集合 `Seq(S)`

TLA+ では、長さ `n` の列を、定義域が `1..n` で値が `S` に属する関数として表す。`Seq(S)` は、`S` の要素からなる有限列すべての集合であり、標準モジュール `Sequences` で次のように定義される。

```text
Seq(S) = ⋃ { [1..n → S] | n ∈ Nat }
```

ここで `[1..n → S]` は、`{1, …, n}` から `S` への関数すべての集合である。`n = 0` のとき `1..0 = {}` であり、定義域が空の関数がただ一つ存在する。これが空列 `<<>>` である。

例えば、`h = <<c1, c2>>` は次の関数である。

```text
h : {1, 2} → S
h[1] = c1
h[2] = c2
Len(h) = 2
```

`Len(h)` は `h` の定義域の要素数である。`Seq(S)` は長さに上限を持たないため、`S` が空でなければ無限集合である。

### 冪集合 `P(S)`

`P(S)` は、`S` の部分集合すべての集合である。

```text
P(S) = {T | T ⊆ S}
```

TLA+ では `SUBSET S` と書く。`T ∈ P(S)` と `T ⊆ S` は同値である。`P(S)` の要素は `S` の要素ではなく、`S` の部分集合である。`S` が有限なら `|P(S)| = 2^|S|` である。

## 定数と状態変数

現行モデルには、次の定数がある。

- `COMMIDS`: コミュニケーション識別子の有限集合
- `DISTURBANCES`: 環境攪乱の有限集合
- `MAXCOMM`: 履歴の最大長

定数は状態に依存せず、検査設定全体で固定される。

現行設定では、次の値を用いる。

```text
COMMIDS = {1, 2, 3}
DISTURBANCES = {"none", "d1", "d2"}
MAXCOMM = 3
```

状態変数は次のとおりである。

- `history`
- `boundary`
- `disturbance`

状態変数は各状態で値を持ち、遷移によって値が変わり得る。定数と状態変数を束ねた式は、次のように表せる。

```text
vars = <<history, boundary, disturbance>>
```

## コミュニケーションの定義

`COMM` は、作成可能なコミュニケーションレコードの集合である。

```text
COMM =
  [id: COMMIDS,
   predecessor: COMMIDS ∪ {0},
   understood: BOOLEAN]
```

この定義は、各要素 `c ∈ COMM` が次のフィールドを持つことを意味する。

```text
c.id ∈ COMMIDS
c.predecessor ∈ COMMIDS ∪ {0}
c.understood ∈ BOOLEAN
```

`c.id` はコミュニケーションを識別する有限値である。`c.predecessor` は直前のコミュニケーション識別子であり、初回には `0` を用いる。`c.understood` は理解済みかを表す二値であるが、合意を表すものではない。

`COMMIDS` は識別子の集合であり、`COMM` は識別子と前駆関係と理解状態を持つレコードの集合である。

現行設定では、`COMM` の要素数は次である。

```text
|COMM| = |COMMIDS| × |COMMIDS ∪ {0}| × |BOOLEAN| = 3 × 4 × 2 = 24
```

## 状態変数の値域

### 1. 履歴

`history` は、受理されたコミュニケーションの有限列である。値域は次である。

```text
HISTORY = {h ∈ Seq(COMM) | Len(h) ≤ MAXCOMM}
```

したがって、状態変数 `history` の値は、各要素が `COMM` に属する列である。`Seq(COMM)` は無限集合であるが、長さを `MAXCOMM` 以下に制限することで `HISTORY` は有限集合になる。

現行設定では、長さ 0 から 3 の列を数えて、要素数は次である。

```text
|HISTORY| = 24^0 + 24^1 + 24^2 + 24^3 = 1 + 24 + 576 + 13,824 = 14,425
```

この数は値域の大きさであり、到達可能な `history` の数ではない。例えば、次の値は `HISTORY` に属するが、`understood` が `FALSE` の要素と重複した識別子を含むため、到達可能ではない。

```text
<< [id ↦ 1, predecessor ↦ 0, understood ↦ FALSE],
   [id ↦ 1, predecessor ↦ 3, understood ↦ TRUE] >>
```

### 2. 境界

`boundary` は、履歴に現れたコミュニケーション識別子の集合である。値域は次である。

```text
BOUNDARY = P(COMMIDS)
```

ここで `P(COMMIDS)` は `COMMIDS` の冪集合である。したがって、`boundary` の値は識別子そのものではなく、識別子の集合である。現行設定では、値域は次の 8 個の集合からなる。

```text
BOUNDARY = { {}, {1}, {2}, {3}, {1, 2}, {1, 3}, {2, 3}, {1, 2, 3} }
|BOUNDARY| = 2^3 = 8
```

到達可能な状態では、境界は履歴から次のように導出される。

```text
boundary = {history[k].id | k ∈ 1..Len(history)}
```

### 3. 攪乱

`disturbance` は、環境側から与えられる有限個の攪乱を表す。

```text
DISTURBANCE = DISTURBANCES
```

現行設定では、値域は次である。

```text
DISTURBANCE = {"none", "d1", "d2"}
```

## 状態空間

状態は、三つの状態変数へ一つずつ値を割り当てたタプルである。

```text
s = <<h, b, d>>
```

ただし、次を満たす。

```text
h ∈ HISTORY
b ∈ BOUNDARY
d ∈ DISTURBANCE
```

理論上考えられる全状態集合は、次の直積である。

```text
S_all = HISTORY × BOUNDARY × DISTURBANCE
```

この全状態集合は、状態変数の制約は含んでも、遷移による到達可能性までは含まない。到達可能状態は、初期状態と遷移関係によって定まる。

現行設定では、全状態集合の要素数は次である。

```text
|S_all| = 14,425 × 8 × 3 = 346,200
```

### 状態の例

次は、三つの状態変数すべてに値が入った到達可能状態の例である。

```text
history     = << [id ↦ 2, predecessor ↦ 0, understood ↦ TRUE],
                 [id ↦ 1, predecessor ↦ 2, understood ↦ TRUE] >>
boundary    = {1, 2}
disturbance = "d1"
```

この状態には、例えば初期状態から次の遷移で到達する。

1. `SystemAction` が `id = 2` のコミュニケーションを追加する。先頭なので `predecessor = 0` である。
2. `SystemAction` が `id = 1` のコミュニケーションを追加する。直前の識別子が `2` なので `predecessor = 2` である。
3. `EnvEvent` が `disturbance` を `"d1"` に変える。`history` と `boundary` は変わらない。

`boundary` は `history` に現れる識別子 `2` と `1` の集合と一致する。`history` の長さは 2 であり、`MAXCOMM = 3` 未満なので、この状態からさらにコミュニケーションを一つ追加できる。

## 初期状態

初期状態集合は一つの状態のみを含む。

```text
S0 = { << <<>>, {}, "none" >> }
```

TLA+ では、次の述語で表す。

```tla
Init ==
  /\ history = <<>>
  /\ boundary = {}
  /\ disturbance = "none"
```

## 遷移関係

状態変数の組を `vars = <<history, boundary, disturbance>>` とする。遷移関係 `R` は、現在の状態 `s` と次の状態 `s'` を結ぶ二項関係である。

```text
R ⊆ S × S
(s, s') ∈ R
```

現行モデルでは、次の形で定義する。

```text
R = EnvEvent ∪ SystemAction
```

環境遷移は攪乱だけを更新する。

```text
EnvEvent(s, s') =
  s'.disturbance ∈ DISTURBANCES
  /\ s'.history = s.history
  /\ s'.boundary = s.boundary
```

システム遷移は、理解済みで前駆関係を保つ新しいコミュニケーションを履歴へ追加する。

```text
SystemAction(s, s') =
  Len(s.history) < MAXCOMM
  /\ ∃ c ∈ COMM:
       c.understood
       /\ c.id ∉ s.boundary
       /\ c.predecessor =
            IF Len(s.history) = 0
            THEN 0
            ELSE s.history[Len(s.history)].id
       /\ s'.history = Append(s.history, c)
       /\ s'.boundary = s.boundary ∪ {c.id}
       /\ s'.disturbance = s.disturbance
```

TLA+ の定義では、次のように表す。

```tla
Next == EnvEvent \/ SystemAction

Spec ==
  /\ Init
  /\ [][Next]_vars
```

弱公平性を含める場合は、次の式を加える。

```tla
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(SystemAction)
```

## 到達可能状態

到達可能状態集合 `Reachable` は、`S0` から遷移関係 `R` を有限回適用して到達できる状態を含む集合である。

```text
Reachable =
  {s ∈ S_all |
   ∃ n ∈ Nat,
   ∃ s0, s1, ..., sn:
     s0 ∈ S0
     /\ sn = s
     /\ ∀ k ∈ 0..n-1: (sk, sk+1) ∈ R}
```

したがって、次の関係が成り立つ。

```text
S0 ⊆ Reachable ⊆ S_all
```

現行設定では、定数、最大履歴長、遷移関係により状態の数が有限である。したがって、TLC は到達可能状態集合を網羅して検査できる。
