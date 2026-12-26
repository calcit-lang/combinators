# Toy Combinators

在线浏览源码：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/combinators" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>。

SKI 与 BCKW 组合子实验，使用 Calcit **0.70.0** 原生运行。

## 对使用者的影响

本模块现在提供两套零 `Dynamic` 的精确类型化入口，用于将“高阶函数组合”与“符号表达式规约”两个原本耦合在动态反射上的用途清晰拆分：

- **类型化函数组合子**（`combinators.core/s-fn`、`b-fn`、`c-fn`、`w-fn`、`y-fn`，配合既有 `I`、`K`）：全部使用闭合泛型函数签名，不依赖 `fn?` 或 `Dynamic`。
- **闭合符号 AST 与有界规约器**（`combinators.core/Term`、`apply-terms`、`step-term`、`reduce-term`、`format-term`）：使用 `defenum Term` 表示符号变量、组合子与应用节点，通过 `apply-terms` 替代变参宏、通过 `reduce-term` 按步数上限规约、通过 `format-term` 格式化，完全不引入 `Dynamic`。

原有动态反射入口（`Ap`、`S`、`B`、`C`、`W`、`Y`、`display-name` 及 `combinators.main` 的 Church 演示与定律）完整保留以维持向后兼容；其中 13 处既有 `(:open :reflect)` 边界与 `config/weak-types-budget.json` 预算不放宽。
项目没有 npm runtime、JS 构建或前端，不引入 `package.json`、COS 或部署步骤。

升级后使用 Calcit 0.70.0 运行下方命令。官方 `edit format` 检查 Snapshot 的规范写法。
CI 使用 `analyze weak-types` 和 `config/weak-types-budget.json` 检查逐定义覆盖率及动态类型上限。
`Ap` 同时处理函数与符号，额外参数仍按原顺序左折叠；符号输入构造嵌套 List，不改写为普通函数调用。 0.52.0 要求此运行时函数判断显式标记为反射边界，因此仍会提示 `W_RUNTIME_TYPE_PREDICATE`；启用 `--deny-migration-warnings` 时该边界会阻断检查。
`display-name` 对非已知组合子保留原值，因此仍是开放返回边界，不伪造 String 返回类型；目前 union 不能直接表达任意输入类型与 Symbol 的联合。已审查剩余高阶/符号边界：`Ap` 的任意函数结果与符号 List 可继续互相应用，无法在保持公开行为的同时穷举为有限 union；既有 I/K 泛型合同保持，不为计数添加最终仍含 Dynamic 的空壳 union。

## 运行与门禁

项目使用 `calcit.cirru` 和 `deps.cirru`，不恢复 `compact.cirru` 或 `package.cirru`。

运行下面的类型预算检查前，请先安装 `jq`。

```sh
caps --ci --strict
calcit calcit.cirru --check-only --all-defs
calcit calcit.cirru fix --workflow strict --verify
bash scripts/check-weak-types.sh
calcit calcit.cirru test --require-match
calcit calcit.cirru
```

保留原完整 strict、原动态反射边界与新增的 10 个零 Dynamic 定义（总计 32 个用户定义）、动态方法零发现检查、16 项定律与回归及五项演示。
本地和 CI 运行同一个逐定义预算检查，`data-dynamic` 的预算为零。`Y` 的覆盖率要求从无标注收紧为部分标注，其余逐定义预算不放宽。
这些指标描述既有边界，不替代严格检查或证明所有高阶组合子完整类型化。

示例：

```cirru
ns demo.main $ :require $ combinators.core :refer (S K I B C W Ap)

defn main! ()
  fn-type $ Fn $ -> Unit
  echo $ I :a
```

## 已有语义边界

`c-succ` 现在将传入的前驱保存在后继对中：`Ap c-right (Ap c-succ x)` 返回 `x`。此前实现忽略了 `x`，还会返回多一层函数；依赖该错误行为的代码需要调整。`c-succ` 的签名同步为接收前驱并返回一层选择器函数，最终结果仍保留开放的 `Dynamic` 边界。

`S` 现在通过 `Ap` 应用第二个参数，因此 `Ap S 'f 'g 'x` 能构造符号表达式 `[] ([] 'f 'x) ([] 'g 'x)`；此前会把符号 `g` 当函数调用并报错。

`Y` 现在延迟展开，支持严格求值下的一元递归函数：`Y f` 接收一个参数后才展开 `f (Y f)`。此前仅仅读取 `Y` 就会耗尽栈；修复后可以构造并调用它。对符号仍使用 `Ap` 构造应用表达式；由于 `Ap` 同时接受符号和函数，最终结果仍是开放类型。

此前 [issue #17](https://github.com/calcit-lang/combinators/issues/17) 修正了 B 的函数复合：`B f g x = f (g x)`。
`Ap B inc inc 1` 返回 3，符号形式 `Ap B 'f 'g 'x` 保留为 `[] 'f ([] 'g 'x)`；原附带定律保留。
依赖旧 B 错误行为的实验会改变结果，但这不是本次 CLI patch 的新行为；其他组合子仍需各自验收。

`main!`、`reload!`、`task!` 为打印演示返回 Unit；原五项表达式不变。
`identical?` 的容器身份比较与结构 `=` 不混用，不通过放宽比较或类型合同绕过定律。
CI 仅运行原检查和演示，无部署步骤。

## License

MIT
