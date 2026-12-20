# 現行モデルの数学的定義

この文書は、[`luhmann_core.tla`](../../../specs/luhmann_core.tla) の状態空間と遷移関係を、集合とタプルで厳密に記述する補足資料である。ルーマン理論全体の数学的再現ではなく、現行の有限モデルの定義である。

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

## 状態変数の値域

### 1. 履歴

`history` は、受理されたコミュニケーションの有限列である。値域は次である。

```text
HISTORY = {h ∈ Seq(COMM) | Len(h) ≤ MAXCOMM}
```

したがって、状態変数 `history` の値は、各要素が `COMM` に属する列である。

### 2. 境界

`boundary` は、履歴に現れたコミュニケーション識別子の集合である。値域は次である。

```text
BOUNDARY = P(COMMIDS)
```

ここで `P(COMMIDS)` は `COMMIDS` の冪集合である。到達可能な状態では、境界は履歴から次のように導出される。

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
