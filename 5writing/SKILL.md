---
name: 5writing
description: "数学建模竞赛论文撰写阶段，支持 Typst 和 LaTeX 双引擎。根据 ANALYSIS_MODELING_REPORT.md、RESULTS_REPORT.md 和 figures/*.pdf 选择比赛模板、排版引擎、组织章节，在正文中插入并交叉引用图表与参考文献，并单独交付论文实际使用的自绘图件。"
allowed-tools: Bash(*), Read, Write, Edit, Grep, Glob, Agent, WebSearch, WebFetch
---

# 竞赛论文撰写（Typst / LaTeX）

本 skill 承接 `3coding-visual` 和 `4drawio`。前序阶段只提供真实数据、图表 PDF 和记录文件；本阶段负责选择比赛模板和排版引擎、组织论文结构，并决定每张图表放入哪个章节。

**Typst 引擎**下可调用 typst-author skill 学习 typst 写法；**LaTeX 引擎**参考本文件末尾的"LaTeX 写作要点"小节。

## 数学建模规范参考

如需领域判断，读取 `../_references/math_modeling_norms.md` 中的“论文写作”“图表与可视化”和“非数据图工具选择”小节。该文件只作为规范知识库，论文结构仍按比赛模板和当前赛题内容决定。

## 中文论文默认样式基准（金地杯 Word 样例）

生成或修订中文数学建模论文时，必须先读取 `style_profiles/jindibei-word.md`，把其中的样式集、页面、页眉和页脚定义写入所选模板，然后才能撰写正文。不得复制模板后直接写正文，也不得仅靠逐段直接格式模拟样式。

格式优先级为：用户本轮明确指定的格式或官方强制模板 > `plan.md` 已确认的格式 > 本样式基准。发生冲突时，必须记录被覆盖的项目及理由；没有冲突时采用本基准。用户明确要求与金地杯样例相同时，本基准为硬性要求，模板内旧的宋体正文、16pt 题名、15pt 一级标题、2.5cm 四边页距等定义必须被覆盖。

本基准的核心要求如下，完整参数、Typst/LaTeX 落地方法及验收表见样式文件：

- 页面：A4 纵向；上、下 2.54cm，左、右 3.175cm；页眉距边界 1.501cm，页脚距边界 1.75cm。
- 页眉页脚：页眉为空；不区分首页和奇偶页；每页页脚底部居中显示连续阿拉伯页码，约 9pt。禁止用窄浮动文本框承载页码，必须确认 10、20、49 等两位数页码完整显示。
- 题名：楷体 22pt 加粗、居中、1.5 倍行距，段前 12pt、段后 3pt。
- 一级标题：黑体 18pt 加粗、居中、1.5 倍行距，并与下段同页。
- 二级标题：黑体 14pt，西文 Arial，左对齐、1.5 倍行距。
- 三级标题：宋体 12pt、加粗斜体、左对齐、1.5 倍行距。
- “摘要”标题：微软雅黑 10.5pt 加粗、居中；摘要正文按正文格式。
- 关键词：整行黑体 12pt 加粗、两端对齐，关键词间使用中文分号,并且全篇论文中的关键词都需要加粗。
- 正文：中文楷体 12pt；英文和数字优先 Times New Roman 12pt；两端对齐、首行缩进 2 个汉字、1.5 倍行距、段前段后 0。
- 参考文献标题使用一级标题；条目中文楷体、英文 Times New Roman、12pt、左对齐、无首行缩进、1.5 倍行距，按 `[1]`、`[2]` 连续编号。
- 公式、图片、三线表和附录仍遵守本 skill 后续规则；若其文字样式未单独指定，继承正文样式。

生成或修订 **Word** 论文中的三线表、正文行内数学、符号说明、行间公式与公式编号时，必须先读取 `references/word-three-line-table-and-equations.md`。正文、符号说明和公式中的同一数学对象必须复用相同的 Word 原生 `OMath` 线性代码，不得用普通文本或图片替代。优先复用 `scripts/word_table_equation_example.py` 与 `scripts/word_equations_finalize.ps1`；每次修改后必须用 Microsoft Word 导出 PDF 并逐页检查。

样例中存在“样式定义与直接格式不一致”以及两位数页码被裁切的问题。本 skill 只复现其正确的视觉规范：首行缩进统一写入正文样式，页码使用原生页脚域/计数器完整显示，不复制造成故障的直接格式或浮动文本框。
## 模板族

本技能内捆绑的模板位于：

```text
templates/zh/<竞赛>/main.typ         # Typst 模板
templates/zh/<竞赛>-latex/main.tex   # LaTeX 模板
templates/en/<竞赛>/main.typ         # Typst 模板
templates/en/<竞赛>-latex/main.tex   # LaTeX 模板
```

保留每个比赛的入口、封面、Logo、章节结构和其他专属资产。公共中文样式只允许存在于 `templates/zh/_shared/jindibei-style.typ` 与 `templates/zh/_shared/jindibei-style.tex`；它们分别是 Typst 与 LaTeX 的唯一权威源。各比赛源模板不得保存第二份公共样式。必须用 `scripts/init_paper_template.ps1` 初始化论文目录，由脚本先复制完整比赛模板，再把对应权威样式注入论文副本，使 `main.typ`/`main.tex` 仍加载论文目录中的本地样式且不产生运行时跨目录依赖。

**LaTeX 模板覆盖范围**：所有中文模板和英文模板均已提供 LaTeX 版本（`-latex` 后缀），使用 xelatex 编译。

支持的中文模板（Typst + LaTeX 双版本）：

```text
apmcm, changsanjiao, cumcm, default, diangongbei, dongsansheng,
huashubei, huaweibei, huazhongbei, mathorcup, mcm, shuweibei, stats, wuyibei
```

华为杯、华中杯、五一杯统一使用 `huaweibei`、`huazhongbei`、`wuyibei` 作为模板。

支持的英文模板（Typst + LaTeX 双版本）：

```text
apmcm, default, mcm
```

论文中的所有数值图表结论必须来自 `reports/RESULTS_REPORT.md` 或 `figures/*`。不得编造、估算或使用不同的四舍五入方式。


## 工作流

### 步骤 0：确定排版引擎

**撰写论文前必须让用户选择排版引擎。** 引擎决定后续所有步骤（模板路径、章节文件扩展名、图片插入语法、编译命令），选错会导致整篇论文格式错误。

使用 AskUserQuestion 工具向用户询问："撰写论文使用哪种排版引擎？"

- 选项 1：LaTeX（xelatex 编译，数学建模竞赛主流，模板已全部就绪）— 推荐选项放第一位
- 选项 2：Typst（typst 编译，调用 typst-author skill 辅助写作）

询问前先读取 `plan.md` 的"用户偏好 → 排版引擎"字段作为预选项：
- 若 plan.md 已记录引擎选择，向用户确认："检测到之前选择的引擎是 <LaTeX/Typst>，是否沿用？"
- 若 plan.md 不存在或未记录引擎选择，直接询问用户选择。
- 若用户未明确指定或跳过，**默认使用 LaTeX**。

根据确定的引擎选择对应模板族：

- **Typst 引擎**：使用 `templates/<lang>/<竞赛>/main.typ`，调用 typst-author skill。编译命令 `typst compile main.typ`。
- **LaTeX 引擎**：使用 `templates/<lang>/<竞赛>-latex/main.tex`，xelatex 编译（中文和英文均需跑两遍解决交叉引用）。编译命令 `xelatex -interaction=nonstopmode main.tex`（执行两次）。

**后续步骤中的所有代码示例、文件扩展名、图片插入语法都必须按所选引擎选择对应版本，不要混用。**

### 步骤 1：选择语言和模板


除非用户明确要求中文，否则 MCM/ICM/COMAP 一律使用英文。所有中文竞赛名称使用中文。

模板键示例（Typst 引擎）：

```text
长三角 -> zh/changsanjiao
APMCM 英文版 -> en/apmcm
全国赛/国赛/CUMCM -> zh/cumcm
统计建模 -> zh/stats
MCM/ICM/COMAP -> en/mcm
```

模板键示例（LaTeX 引擎）：

```text
全国赛/国赛/CUMCM -> zh/cumcm-latex
MCM/ICM/COMAP -> en/mcm-latex
```

### 步骤 2：准备模板

使用 PowerShell 7 运行确定性初始化脚本（`SKILL_DIR` 为本 skill 所在目录）：

```powershell
pwsh -File "$SKILL_DIR/scripts/init_paper_template.ps1" `
  -TemplateKey "zh/cumcm-latex" `
  -Destination "$PROJECT_ROOT/paper"
```

`TemplateKey` 直接使用步骤 1 选定的模板键，例如 `zh/cumcm`、`zh/cumcm-latex` 或 `en/mcm-latex`。脚本必须在目标不存在时运行，并完成以下不可拆分操作：复制比赛专属入口及全部格式资产；中文模板从 `_shared` 注入唯一权威样式；核对入口、源资产和样式哈希。禁止手工复制样式或在比赛模板中维护样式副本。

若模板或权威样式缺失，停止并报告 skill 安装不完整；存在匹配模板时绝不从零重建，也不得用其他比赛模板替代。

### 步骤 2A：写作前定义并验证样式集（强制闸门）

本步骤必须发生在任何摘要、正文、图题、表题或参考文献内容写入之前。读取 `style_profiles/jindibei-word.md`，并完成以下事项：

1. 确认初始化脚本已把 `_shared` 权威源复制为论文副本中的 `jindibei-style.typ` 或 `jindibei-style.tex`，且入口已加载它；再比较模板与样式基准，列出页面、题名、三级标题、摘要、关键词、正文、参考文献、页眉和页脚的所有差异。
2. 在 `paper/FORMAT_SPEC.md` 固化最终参数和优先级依据。该文件是格式验收的唯一口径；不得一边写正文一边临时改变样式。
3. 需要调整格式时优先修改本地 `jindibei-style.typ` 或 `jindibei-style.tex`，并删除 `main.typ`/`main.tex` 中冲突的旧定义；再创建最小格式探针。章节文件只写语义内容，不重复硬编码字体、字号、缩进或页眉页脚。
4. 编译并渲染格式探针，核对字体是否真实加载、标题层级是否正确、正文首行缩进与行距是否一致、页脚是否居中。
5. 格式探针不通过时停止正文撰写，修正全局样式后重新编译；通过后在 `FORMAT_SPEC.md` 标记“样式闸门：PASS”。

如果内容不足 10 页，格式探针应临时生成足够页数以检查两位数页码，验证完成后删除测试内容。严禁把样例中页码浮动文本框的裁切缺陷带入最终论文。


### 步骤 3：构建图表规划

在写正文各节之前，根据 `figures/*.pdf`、`reports/RESULTS_REPORT.md`，以及 `reports/DRAWIO_REPORT.md`（如果存在）构建图表规划：

```text
图表规划
fig_roadmap.pdf -> 引言/问题重述
fig_flow_q1.pdf -> 问题一模型构建
fig_flow_q2.pdf -> 问题二模型构建
fig_pipeline.pdf -> 数据预处理/方法节
结果图 -> 对应的结果节
```

图片路径相对于写入该图片的文件：写在 `paper/main.typ` 或 `paper/main.tex` 中通常用 `../figures/xxx.pdf`，写在 `paper/sections/*.typ` 或 `paper/sections/*.tex` 中通常用 `../../figures/xxx.pdf`。

**Typst 引擎**图片插入：

```typst
#figure(
  image("../../figures/fig_q1_error_dist.pdf", width: 85%),
  caption: [问题一预测误差分布],
)
```

**LaTeX 引擎**图片插入：

```latex
\begin{figure}[H]
  \centering
  \includegraphics[width=0.85\textwidth]{../../figures/fig_q1_error_dist.pdf}
  \caption{问题一预测误差分布}
  \label{fig:q1_error}
\end{figure}
```

英文论文使用英文图注。

#### 图件交叉引用与交付硬闸门

- 每幅进入论文的图必须同时具有图题、唯一标签和正文引用；Typst 使用 `<fig-key>` 与 `@fig-key`，LaTeX 使用 `\label{fig:key}` 与 `\ref{fig:key}`。禁止只插图不在正文解释，也禁止正文引用不存在的图。
- 只把论文实际讨论的图放入正文；逐一核对图文件存在、标签唯一、引用可解析，并在图后用学术段落解释其结论。
- 最终交付时除论文 PDF 外，必须把论文实际使用的自绘图单独交给用户：优先同时提供 PDF/SVG 矢量文件和 PNG 预览，并在最终回复中按论文图号列出可点击文件链接；不得只说“图片在论文里”。

### 步骤 4：撰写各节

**以下章节文件名按所选引擎使用 `.typ`（Typst）或 `.tex`（LaTeX）扩展名。** 例如 Typst 引擎用 `1_restatement.typ`，LaTeX 引擎用 `1_restatement.tex`。文件名主体保持一致。

中文数学建模通用模板各节文件（`changsanjiao`、`diangongbei`、`huashubei`、`mathorcup`、`wuyibei`）：

```text
1_restatement.typ  - 问题重述与分析
2_analysis.typ     - 数据理解与总体思路
3_assumptions.typ  - 模型假设
4_symbols.typ      - 符号说明
5_problem1.typ     - 问题一建模与求解
6_problem2.typ     - 问题二建模与求解
7_problem3.typ     - 问题三建模与求解
...         - 根据题目调整问题数量  
8_evaluation.typ   - 灵敏度分析、模型评价与推广
A_code.typ         - 附录代码
```

国赛/华中杯/华为杯（`cumcm`、`huazhongbei`、`huaweibei`）按以下章节结构：

```text
1_restatement.typ
2_analysis.typ
3_assumptions.typ
4_symbols.typ
5_problem1.typ
6_problem2.typ
7_problem3.typ
...        - 根据题目调整问题数量
8_sensitivity.typ
9_evaluation.typ
A_code.typ
```

东三省模板（`dongsansheng`）额外使用单独摘要文件：

```text
abstract.typ
1_restatement.typ
2_analysis.typ
3_assumptions.typ
4_symbols.typ
5_problem1.typ
6_problem2.typ
7_problem3.typ
...       - 根据题目调整问题数量
8_evaluation.typ
A_code.typ
```

数维杯模板（`shuweibei`）保留原 LaTeX 的示例入口命名：

```text
Abstract.typ
Introduction.typ
2_analysis.typ
3_assumptions.typ
4_symbols.typ
5_problem1.typ
6_problem2.typ
7_problem3.typ
...      - 根据题目调整问题数量
8_evaluation.typ
Appendices1.typ
A_code.typ
```

中文默认模板（`default`）：

```text
1_restatement.typ
2_assumptions.typ
3_symbols.typ
4_problem1.typ
5_problem2.typ
6_problem3.typ
...      - 根据题目调整问题数量
7_sensitivity.typ
8_evaluation.typ
A_code.typ
```

中文统计建模各节文件：

```text
1_introduction.typ
2_method.typ
3_data.typ
4_analysis.typ
5_results.typ
6_conclusion.typ
A_code.typ
```

英文 MCM/APMCM 各节文件（`en/mcm`、`en/apmcm`、`zh/mcm`、`zh/apmcm`）：

```text
1_introduction.typ
2_assumptions.typ
3_model_design.typ
4_solution.typ
5_sensitivity.typ
6_strengths_weaknesses.typ
7_conclusions.typ
A_code.typ
```

**LaTeX 模板章节文件**（对应 `-latex` 后缀模板，结构与 Typst 版本一一对应）：

国赛 LaTeX 模板（`zh/cumcm-latex`，对应 `cumcm` Typst 版本）：

```text
1_restatement.tex
2_analysis.tex
3_assumptions.tex
4_symbols.tex
5_problem1.tex
6_problem2.tex
7_problem3.tex
8_sensitivity.tex
9_evaluation.tex
A_code.tex
```

MCM/ICM LaTeX 模板（`en/mcm-latex`）：

```text
1_introduction.tex
2_assumptions.tex
3_model_design.tex
4_solution.tex
5_sensitivity.tex
6_strengths_weaknesses.tex
7_conclusions.tex
A_code.tex
```

其余 LaTeX 模板（`changsanjiao-latex`、`default-latex`、`huashubei-latex`、`mathorcup-latex`、`wuyibei-latex`、`huazhongbei-latex`、`huaweibei-latex`、`diangongbei-latex`、`dongsansheng-latex`、`shuweibei-latex`、`stats-latex`、`apmcm-latex`、`mcm-latex`、`en/apmcm-latex`、`en/default-latex`）的章节文件命名与上述结构类似，以 `main.tex` 中 `\input{}` 引用的文件名为准。

英文默认模板（`en/default`）：

```text
1_introduction.typ
2_assumptions.typ
3_notations.typ
4_model.typ
5_sensitivity.typ
6_evaluation.typ
7_conclusions.typ
A_code.typ
```

**正文写作应使用连贯的学术段落。避免在最终论文中出现工作流内部名称，如 `reports/`、`figures/` 或 `CLAUDE.md`。**

#### 模型选择与三条组合链的正文说明

每个经过候选模型比较的核心子问题，必须在正文的“模型建立与求解”或“结果分析”部分设置连贯的模型选择说明，不得只在附录列出代码或指标。说明必须基于 `ANALYSIS_MODELING_REPORT.md` 和 `RESULTS_REPORT.md` 的真实证据，至少包括：

1. 任务类型及判断依据。
2. 三条候选组合链的实际模型构成、核心假设和差异。
3. 公平比较使用的数据划分、约束、指标和计算口径。
4. 误差、稳定性、敏感性和必要的约束检验结果。
5. 最终选择的组合链，以及未选择其余方案的原因。
6. 优劣差异产生的机制，例如假设适用范围、模型偏差与方差、变量或特征表达、约束完整性、样本量、噪声、局部最优或计算成本。
7. 未入选方案可能占优的条件和最终模型的适用边界。

模型选择论证必须逐项回应以下原则：模型与题意匹配；假设合理；变量、目标和约束完整；结果可解释；代码可复现；已经实施误差、稳定性和敏感性检验。违反题意或关键约束的模型应说明为未通过准入，而不是只用一个较差的综合分数带过。

每个核心子问题的候选路线比较在论文中**只能出现一张同口径比较表和紧随其后的一段比较文字**，不得增加第二张比较表、比较图、分路线小节或第二段补充比较。用隐藏注释 `MMA-COMPARISON-TABLE:Qn` 与 `MMA-COMPARISON-PARAGRAPH:Qn` 分别标记这两项，供 `6verity` 计数；Typst 使用 `//`，LaTeX 使用 `%`。表中集中给出三条路线的模型构成、准入结论和统一指标；单段文字集中解释择优依据、未入选原因、差异机制及适用边界。

只有最终入选路线可以在后文展开变量、假设、目标函数、约束、公式推导、算法步骤、参数和结果解释。非入选路线只能在上述一表一段中被概括，禁止出现独立公式、推导、伪代码、算法流程图、参数表或专属结果图。三条路线的完整实现、日志与详细试验证据留在 `RESULTS_REPORT.md` 和可复现代码中，不搬入论文。表中数值必须来自结果记录；正文使用真实模型名称，不出现工作流内部文件名。摘要只写最终采用的方法和关键结果。

### 步骤 5：参考文献

只使用真实存在且支持正文论述的参考文献。每条参考文献都必须在写作时通过互联网检索并核验，不得仅凭模型记忆、模板示例或无法访问的本地条目写入。优先采用 DOI 落地页、期刊或出版社官网、官方机构页面、作者或机构论文库；搜索结果摘要、聚合转载页只能用于发现线索，不能作为唯一核验出处。网络不可用或无法核实时，不得加入该文献，并明确告诉用户尚未完成核验。

为每条正式文献在 `reports/REFERENCE_SOURCES.md` 建立一条来源记录，使用唯一引用键并包含题名、可点击的网络出处、检索日期、该文献支持的正文内容及核验结论：

```markdown
<!-- MMA-REFERENCE-SOURCE:rockafellar2000 -->
- 题名：文献完整题名
- 网络出处：https://doi.org/...
- 检索日期：YYYY-MM-DD
- 支持内容：对应章节、方法或论断；核验结论为 PASS
```

所有文献必须通过相同引用键与正文建立可解析的交叉引用；禁止在正文手写 `[1]`、`[2]`，也禁止参考文献表中存在从未被正文引用的孤立条目。按正文首次引用顺序生成连续编号，并检查每个正文引用都有对应条目。最终向用户交付论文时，必须同时说明参考文献的网络出处：按引用键列出题名和可点击链接，并指出其支持的正文内容，不得只交付论文内的编号列表。

**Typst 引擎**：

```typst
相关方法已用于风险度量 @rockafellar2000。

#bibliography("references.yml", title: [参考文献])
```

使用 Hayagriva `references.yml` 或兼容的 BibLaTeX `.bib` 文件保存文献元数据，以 `@key` 在正文引用；不得用普通枚举和手写上标模拟文献交叉引用。若比赛要求上标或特定编号样式，使用 CSL 样式控制显示，不改变引用键机制。

**LaTeX 引擎**：

```latex
\begin{thebibliography}{99}
  \bibitem{ref1} 作者. 题名[J]. 期刊名, 年份, 卷(期): 页码.
  \bibitem{ref2} Author. "Title." Journal, year.
\end{thebibliography}
```

正文引用用 `\cite{ref1}` 或 `\cite{ref1,ref2}`。

完成文献表后必须运行交叉引用与来源验收：LaTeX 至少编译两遍，Typst 完整编译一次；扫描编译日志中的 `undefined citation`、`Citation ... undefined`、缺失键和重复键，并运行 `6verity/scripts/writing_check.sh` 核对每个引用键在 `REFERENCE_SOURCES.md` 中都有合法 URL、检索日期和支持内容。静态键审计只扫描论文入口递归载入的正文、参考文献和附录，排除格式探针、模板样例、构建目录和临时渲染文件。任一实际引用未解析、任一正式文献未在正文出现、任一来源记录缺失或编号未稳定时，步骤 5 不得标记完成。

### 步骤 6：最后撰写摘要或总结

在所有章节完成后撰写中文摘要或英文 Summary Sheet。必须包含每个子问题的方法和精确的数值结果。

### 步骤 7：完整编译与格式终验

正文和摘要完成后，必须再次编译整篇论文并对照 `paper/FORMAT_SPEC.md` 与 `style_profiles/jindibei-word.md` 验收。至少检查首页、一个普通正文页、一个同时包含二级和三级标题的页面、参考文献页、第 10 页（若存在）和末页。

终验必须同时包括：

- 机器检查：页面尺寸、页数、字体嵌入、页码连续性、缺失图片、溢出警告、交叉引用和参考文献编号。
- 视觉检查：题名、摘要、关键词、三级标题、正文、参考文献、四边页距、空页眉和居中页脚与样式基准一致。
- 一致性检查：章节文件不存在覆盖全局规范的散落字体/字号/缩进设置；抽查段落没有依赖直接格式。
- 交付一致性检查：只设一个权威 `paper/`、`figures/` 和最终 PDF 来源；若课程要求另建源码包或图件副本，最后统一同步一次并比较哈希，不在写作过程中手工维护多份副本。

任何一项不通过都必须回到全局样式定义修正并重新编译。只有全部通过后，才能将论文交给 `6verity`；在 `FORMAT_SPEC.md` 末尾记录“格式终验：PASS”、编译引擎、检查页码和已采用的字体映射。

## LaTeX 写作要点

以下要点供 **LaTeX 引擎**使用。Typst 引擎请调用 typst-author skill 获取语法帮助。

### 编译命令

```bash
# 中文模板（xelatex，跑两遍解决交叉引用）
xelatex main.tex && xelatex main.tex

# 英文模板（xelatex，同样跑两遍）
xelatex main.tex && xelatex main.tex
```

### 文档结构

```latex
\documentclass[a4paper,12pt]{article}   % 英文
\\documentclass[fontset=windows, a4paper, 12pt]{ctexart}   % 中文，宋体 12pt + Times New Roman

\usepackage{...}   % 宏包加载
\usepackage{graphicx}   % 图片支持
\\usepackage{booktabs}   % 三线表；题注位置以用户/官方模板为准
\usepackage{amsmath,amssymb}   % 数学公式
\usepackage{hyperref}   % 交叉引用（需两遍编译）
```

### 图表插入
中文论文图题在图下方居中 12pt 加粗。Word 默认表题在表格下方居中 12pt 加粗；若官方模板另有强制要求，以官方模板为准。默认使用三线表，不使用竖线。

```latex
\begin{figure}[H]
  \centering
  \includegraphics[width=0.85\textwidth]{../../figures/fig_q1.pdf}
  \caption{图注}
  \label{fig:q1}
\end{figure}

% 三线表
\begin{table}[htbp]
  \centering
  \begin{tabular}{ccc}
    \toprule
    \textbf{列1} & \textbf{列2} & \textbf{列3} \\
    \midrule
    数据 & 数据 & 数据 \\
    \bottomrule
  \end{tabular}
  \caption{表注}
\end{table}
```

### 交叉引用

```latex
如图~\ref{fig:q1}所示，...   % 图片引用
式~(\ref{eq:objective}) 给出...   % 公式引用
见第~\pageref{fig:q1} 页   % 页码引用
```

### 数学公式

```latex
行内公式：$f(x) = \sum_{i=1}^n \theta_i \phi_i(x)$

行间公式：
\begin{equation}
  \mathcal{L}(\theta) = \frac{1}{N}\sum_{i=1}^N (y_i - \hat{y}_i)^2
  \label{eq:objective}
\end{equation}
```

### 章节和强调

```latex
\section{问题重述}
\subsection{问题背景}
\textbf{问题一：} xxx   % 对应 Typst 的 #strong
```
