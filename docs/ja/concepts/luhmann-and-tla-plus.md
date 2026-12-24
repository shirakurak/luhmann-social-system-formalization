# ルーマン社会システム論と TLA+ モデルの関係

この文書では、ルーマンの社会システム論の概念が、現在の TLA+ モデルでどう表されているか、また何が表されていないかを説明する。

ルーマンの概念そのものは [`luhmann-social-systems.md`](luhmann-social-systems.md) と [`general-and-social-systems-theory.md`](general-and-social-systems-theory.md)、TLA+ と TLC の基本は [`tla-plus.md`](tla-plus.md) で説明している。プロジェクトの研究の問い、暫定的な中心主張、モデル、限界は [`../formalization.md`](../formalization.md) を参照。

## 一般システム理論と TLA+ モデル

TLA+ による形式化は、状態と遷移という、特定の分野によらない一般的な枠組みでシステムを記述する。その意味で、モデルの形式そのものは一般システム理論の水準に近い。

モデルが「社会システム」のモデルになるのは、状態や遷移をコミュニケーションの連鎖として解釈するときである。たとえば `history` をコミュニケーションの列として読むことは、一般的な状態遷移の形式に、社会システム固有の作動を対応づける選択である。

「状態」と「遷移」は状態遷移系の言葉であり、ルーマンの社会システム論の基本用語ではない。ルーマンが理論の基礎に置くのは、状態ではなく、作動としてのコミュニケーションである。

この対応づけは、式の中には書かれていない。[`../../../specs/luhmann_core.tla`](../../../specs/luhmann_core.tla) の `SystemAction` を例にとると、同じ 1 回の遷移が次の二通りに読める。

- 形式として: `id`、`predecessor`、`understood` を持つレコードが 1 個、`history` の末尾に加わる。
- 解釈として: 新しいコミュニケーションが、直前のコミュニケーションに続いて起きる。

TLA+ と TLC が扱うのは前者だけである。`history` を `orders` に、`understood` を `paid` に書き換えても、TLC の検査結果は変わらない。「コミュニケーション」という意味は、変数名、フィールド名、コメントを読む人が与えている。

したがって、TLC が保証するのは形式の側の性質に限られる。たとえば `CommunicationChain` が成り立つことは、各レコードの `predecessor` が直前のレコードの `id` に等しいことを示す。それがルーマンの言うコミュニケーションの連鎖を適切に捉えているかどうかは解釈の側の問いであり、TLC では確かめられない。

## TLA+ の基本構文との対応

[`../../../specs/luhmann_core.tla`](../../../specs/luhmann_core.tla)では、
次の対応関係になる。

- `history`, `boundary`, `disturbance`: 状態変数
- `Init`: 初期状態
- `EnvEvent`, `SystemAction`: 行動
- `Next`: 許される遷移
- `BoundaryConsistent` など: 不変条件
- `EventuallyReproduces`: 時相的性質
- `WF_vars(SystemAction)`: システム遷移の弱公平性

読むときは、各式を [`tla-plus.md`](tla-plus.md) の実行例の `n`、`Increment`、`InBounds` と対応付けるとよい。

## コミュニケーションの三つの選択と `understood`

現在の TLA+ モデルでは、各コミュニケーションの `understood` を真偽値で表し、理解されたコミュニケーションだけが `history` に加わるとしている。これは、理解によってコミュニケーションが完結するという考え方を単純化したものである。一方で、情報と伝達の区別や、理解と受け入れ／拒否の違いはモデルに含まれていない。
