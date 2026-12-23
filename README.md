> The first half of this README is in English, and the second half is in
> Japanese ([jump to the Japanese version](#ルーマン社会システム論のコア形式化)).
>
> この README は、前半が英語、後半が日本語で書かれています（[日本語版へ](#ルーマン社会システム論のコア形式化)）。

# Luhmann social-system core formalization

This directory contains a small TLA+ model for formalizing and verifying a
minimal interpretation of Niklas Luhmann's theory of social systems.

## Purpose and research approach

This project uses formalization as one complementary approach to studying
social systems theory. It makes one interpretation of a theoretical claim
explicit as model assumptions and transitions, then examines the consequences
of those choices. The aim is not to prove that Luhmann's theory is true or to
validate the model against real societies.

The working loop is:

1. Select a theoretical claim.
2. State how its concepts and assumptions are represented in the model.
3. Use TLC to check specified properties and explore counterexamples within a
   finite configuration.
4. Reconsider the interpretation or model, and compare alternatives where
   useful.

This approach complements conceptual and textual analysis, as well as empirical
research. Model checking can reveal consequences and inconsistencies within a
formalized interpretation; it cannot determine whether that interpretation is
sociologically adequate.

The main research document, including the research question, provisional
central claim, method, model, and verification, is
[`docs/en/formalization.md`](docs/en/formalization.md).

## Selected formalism

TLA+ is used because the core claims are state-transition and temporal claims:

- a system changes through communications;
- communications build a closed chain of self-reproduction;
- environmental disturbances are not direct system operations;
- reproduction can eventually continue.

TLA+ is also a more direct fit than a theorem prover for finding counterexamples
and testing liveness. Lean/Coq would be appropriate for formalizing the
mathematical metatheory or logic first, and Alloy would be stronger for
exploring finite relational structures without temporal liveness.

## Core model

The state contains:

- `history`: an ordered sequence of communications;
- `boundary`: identifiers of communications admitted to the system;
- `disturbance`: an exogenous input that can change independently.

The environment can change `disturbance` only. `SystemAction` is the only action
that appends to `history` and changes `boundary`.

A communication record has:

- `id`;
- `predecessor`;
- `understood`.

"Understanding" means successful processing, not agreement. A communication
enters the history only when `understood` is true.

## Meaning of the properties

- `BoundaryConsistent`: the boundary contains exactly the communications in
  history.
- `CommunicationChain`: all admitted communications are understood and each
  communication after the first refers to the preceding communication.
- `EveryCommunicationUnderstood`: no unsuccessful communication is admitted.
- `NoDuplicateCommunication`: no communication is admitted twice.
- `SelfReproducing`: the newest communication has a valid predecessor or the
  initial predecessor marker.
- `EventuallyReproduces`: with weak fairness, the length of the history
  eventually reaches `MAXCOMM` (the reproduction horizon).

## What the model does not establish

This is an axiomatic abstraction, not a complete reconstruction of Luhmann.
It does not formalize meaning, media, double contingency, structural coupling,
power, organizations, or functional subsystems. It also does not encode
the full Luhmannian difference of system/environment or the sociological
interpretation of "understanding." In the current model, environmental
disturbance can change independently but does not affect `SystemAction`.
Accordingly, the model excludes direct insertion of environmental events into
the communication history, but does not model how a system responds to
disturbance or how structural coupling works.

## Run

TLC is written in Java, so running it requires **Java (a JDK)**. The TLA+
tools themselves are included as [`tools/tla2tools.jar`](tools/tla2tools.jar).
On macOS, for example, install Java with Homebrew:

```bash
brew install openjdk
echo 'export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"' >> ~/.bash_profile  # ~/.zshrc for zsh
source ~/.bash_profile
java -version
```

Without Java, TLC prints `Unable to locate a Java Runtime.` The commands below
use a relative path to `tools/tla2tools.jar`, so run them from the stated
directory; otherwise they fail with `ClassNotFoundException: tlc2.TLC`.

For what TLC does, see [What TLC is](docs/en/concepts/tla-plus.md#what-tlc-is).

The model is intended for TLC, for example:

```bash
cd specs
java -cp ../tools/tla2tools.jar tlc2.TLC -config luhmann_core.cfg luhmann_core
```

The [`luhmann_core.cfg`](specs/luhmann_core.cfg) file supplies the finite
configuration (the constant values).

For a repeatable verification run:

```bash
./scripts/run_tlc.sh
```

The main research document is available in Japanese at
[`docs/ja/formalization.md`](docs/ja/formalization.md) and in English at
[`docs/en/formalization.md`](docs/en/formalization.md). It brings together the
research question, provisional central claim, method, model, and verification.
Supporting concept explanations are in [`docs/ja/concepts/`](docs/ja/concepts/)
and [`docs/en/concepts/`](docs/en/concepts/). The verification log is stored in
[`verification/tlc.log`](verification/tlc.log).
Documentation under `docs/ja/` and `docs/en/` follows the same directory structure.

## TLA+ explanation

A minimal example explains TLA+ and temporal properties step by step.

- Explanation (English): [`docs/en/concepts/tla-plus.md`](docs/en/concepts/tla-plus.md)
- Explanation (Japanese): [`docs/ja/concepts/tla-plus.md`](docs/ja/concepts/tla-plus.md)
- Executable counter example: [`specs/learning/counter.tla`](specs/learning/counter.tla)

Run the counter example with:

```bash
cd specs/learning
java -cp ../../tools/tla2tools.jar tlc2.TLC -config counter.cfg counter
```

## Verification result

A TLC run using `tla2tools.jar` found:

- 190 states generated;
- 48 distinct states;
- 0 states left on the queue;
- no invariant or temporal-property violation.

The configured run is finite and complete for `COMMIDS = {1,2,3}`,
`MAXCOMM = 3`, and the two disturbance values.

---

# ルーマン社会システム論のコア形式化

このリポジトリには、ニクラス・ルーマンの社会システム論を最小限に解釈し、形式化・検証するための小規模な TLA+ モデルを収録しています。

## 目的と研究アプローチ

このプロジェクトでは、社会システム理論を研究するための補完的な方法の一つとして形式化を用います。理論上の主張について一つの解釈を選び、それをモデルの前提や遷移として明示したうえで、その選択から何が導かれるかを調べます。ルーマン理論が正しいと証明したり、現実の社会に照らしてモデルの妥当性を確かめたりすることが目的ではありません。

研究の問い、暫定的な中心主張、方法、モデル、検証結果をまとめた主文書は、[形式化レポート](docs/ja/formalization.md)です。

作業は次の循環を基本とします。

1. 理論上の主張を選ぶ。
2. その概念や前提をモデルでどう表すかを明示する。
3. TLC で指定した性質を検査し、有限の設定の範囲で反例を探索する。
4. 解釈やモデルを見直し、必要に応じて別の解釈と比較する。

この方法は、概念・文献の分析や実証研究を補うものです。モデル検査によって、形式化した解釈の帰結や内部の不整合を明らかにできますが、その解釈が社会学的に妥当かどうかは判定できません。

## 形式手法の選択

この形式化の中心的な主張は、状態遷移と時相的な性質として表現できるため、TLA+ を採用しています。

- システムはコミュニケーションによって変化する。
- コミュニケーションは自己再生産の閉じた連鎖を形成する。
- 環境からの攪乱は、システムの操作そのものではない。
- 再生産は最終的に継続可能となる。

反例の探索や活性の検証には、定理証明支援系よりも TLA+ が直接的に適しています。Lean/Coq は数学的なメタ理論や論理そのものを形式化する場合に適しており、Alloy は時相的な活性を扱わない有限の関係構造の探索に向いています。

## コアモデル

状態は次の要素を持ちます。

- `history`: コミュニケーションの順序付き列
- `boundary`: システムに受け入れられたコミュニケーションの識別子
- `disturbance`: 独立して変化しうる外生的な入力

環境が変更できるのは `disturbance` だけです。`history` に要素を追加し、`boundary` を変更できるのは `SystemAction` だけです。

コミュニケーションのレコードは次のフィールドを持ちます。

- `id`
- `predecessor`
- `understood`

ここでの「理解」は、合意ではなく、処理が成功したことを意味します。`understood` が真の場合に限り、コミュニケーションは履歴に追加されます。

## 検証する性質

- `BoundaryConsistent`: 境界に含まれる識別子が履歴中のコミュニケーションと正確に一致する。
- `CommunicationChain`: 受理されたすべてのコミュニケーションが理解済みで、最初のものを除き、それぞれが直前のコミュニケーションを参照する。
- `EveryCommunicationUnderstood`: 理解に失敗したコミュニケーションは受理されない。
- `NoDuplicateCommunication`: 同じコミュニケーションが重複して受理されない。
- `SelfReproducing`: 最新のコミュニケーションが、有効な前駆コミュニケーションまたは初期前駆マーカーを持つ。
- `EventuallyReproduces`: 弱公平性の下で、履歴の長さがいずれ `MAXCOMM`（再生産の到達点）に達する。

## このモデルで示さないこと

これは公理的な抽象モデルであり、ルーマン理論を完全に再構成するものではありません。意味、媒体、二重偶然性、構造的カップリング、権力、組織、機能的部分システムは形式化していません。また、システム／環境のルーマン的な差異や、「理解」の社会学的解釈も表現していません。

現行モデルでは、環境からの攪乱は独立して変化しますが、`SystemAction` には影響しません。したがって、環境の出来事がコミュニケーション履歴に直接追加されないことは表しますが、攪乱に対するシステムの応答や構造的カップリングはモデル化していません。

## 実行方法

TLC は Java で書かれているため、実行には **Java（JDK）** が必要です。TLA+ の
ツール自体は [`tools/tla2tools.jar`](tools/tla2tools.jar) として同梱しています。
macOS では、たとえば Homebrew で次のように Java を用意します。

```bash
brew install openjdk
echo 'export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"' >> ~/.bash_profile  # zsh なら ~/.zshrc
source ~/.bash_profile
java -version
```

Java がない状態で実行すると `Unable to locate a Java Runtime.` と表示されます。
以下のコマンドは `tools/tla2tools.jar` を相対パスで指定しているため、記載されたディレクトリで
実行してください。別の場所で実行すると `ClassNotFoundException: tlc2.TLC` になります。

TLC が何をするかは [TLC とは](docs/ja/concepts/tla-plus.md#tlc-とは) を参照してください。

このモデルは、たとえば次のように TLC で実行できます。

```bash
cd specs
java -cp ../tools/tla2tools.jar tlc2.TLC -config luhmann_core.cfg luhmann_core
```

有限の設定（定数の値）は [`luhmann_core.cfg`](specs/luhmann_core.cfg) で与えます。

再現可能な検証を実行するには、次のコマンドを使います。

```bash
./scripts/run_tlc.sh
```

主文書は、日本語版の [`docs/ja/formalization.md`](docs/ja/formalization.md) と英語版の [`docs/en/formalization.md`](docs/en/formalization.md) です。研究の問い、暫定的な中心主張、方法、現在のモデルと検証結果、限界をまとめています。補助的な概念説明は [`docs/ja/concepts/`](docs/ja/concepts/) と [`docs/en/concepts/`](docs/en/concepts/) に、検証ログは [`verification/tlc.log`](verification/tlc.log) にあります。`docs/ja/` と `docs/en/` は同じディレクトリ構成にします。

## TLA+ の説明

TLA+ と時相的性質を、最小の例で段階的に説明しています。

- 説明（英語）: [`docs/en/concepts/tla-plus.md`](docs/en/concepts/tla-plus.md)
- 説明（日本語）: [`docs/ja/concepts/tla-plus.md`](docs/ja/concepts/tla-plus.md)
- 実行可能なカウンター例: [`specs/learning/counter.tla`](specs/learning/counter.tla)

カウンター例は次のコマンドで実行できます。

```bash
cd specs/learning
java -cp ../../tools/tla2tools.jar tlc2.TLC -config counter.cfg counter
```

## 検証結果

`tla2tools.jar` を使った TLC の実行結果は次のとおりです。

- 生成状態数: 190
- 相異なる状態数: 48
- キューに残った状態数: 0
- 不変条件違反および時相的性質の違反: なし

この検証は、`COMMIDS = {1,2,3}`、`MAXCOMM = 3`、および2種類の攪乱値からなる有限の設定に対して網羅的です。
