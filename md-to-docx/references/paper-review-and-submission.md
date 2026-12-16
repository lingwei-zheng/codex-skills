# 论文主稿、Word 审阅与投稿

以 `paper/manuscript.md` 和 `paper/supplement.md` 分别维护正文和补充材料的英文主稿，沿用项目的资源路径及 `paper/references.bib` 配置。默认交付英文 Word 文件。仅在用户明确要求时生成中文 Markdown 译稿或 `.zh-CN.docx`。

## 生成审阅稿

从同一版本的两份主稿分别导出可编辑、可添加批注的 `manuscript.en.docx` 和 `supplement.en.docx`。将文件保存到 `paper/review/rounds/YYYY-MM-DD_<purpose>/`。使用[渲染脚本](../scripts/build_md_to_docx.ps1)时，分别指定 `-WorkspaceRoot`、`-SourcePath` 和 `-OutputPath`，核对正文、补充材料、图表、公式和引文。局部修订时更新受影响的文件和关联内容。

核验后，将当前英文 Word 阅读副本直接同步到 `paper/`。如有 PDF 导出，同时同步 `manuscript.en.pdf` 和 `supplement.en.pdf`。各轮带批注和修订的原件留在对应的审阅目录中。

## 将采纳的意见写回主稿

按审阅轮次、文件、章节和所选文字定位 Word 批注、修订和直接编辑。按 [Word 文档结构](../../docx/references/ooxml-map.md)使用文件内的批注 ID 匹配所选范围，检查修订标记，并与该轮审阅的基准稿比对直接编辑。

将采纳的内容和措辞写回对应的 `paper/manuscript.md` 或 `paper/supplement.md`，同步受影响的摘要、图表说明和交叉引用。意见冲突或无法定位时，列出相关原句和待决事项，继续处理已确定的修改。

重新导出后核对主稿和交付件，确认残留批注与修订标记均为零。检查负值和减法中的真实减号 `−`（U+2212）。若 Word 重新保存时将其转换为 `-`，在主稿中恢复 `−` 并重新导出核验。

## 正式投稿

作者明确确认当前版本用于投稿后，按期刊要求从英文主稿导出正文和补充材料，将投稿材料或经确认的 R1/R2 回复包保存到 `paper/submission/YYYY-MM-DD_<journal>_<stage>/`。

匿名投稿时，另交独立的 `Title Page`，集中列出作者与单位、可识别的基金项目、致谢和伦理审批机构等信息。正文的 `Declarations` 按期刊要求保留匿名声明。按期刊要求提供 `Highlights` 和 `Cover Letter`。有 `Highlights` 要求时，通常写 3–5 条，每条不超过 85 个字符（含空格），以期刊规定为准。

交付前核对投稿文件与已确认主稿一致，检查图表、公式、引文和匿名要求，并确认批注及修订标记均为零。

## 按需标红规则（仅在用户明确要求标红时启用）

- 默认导出使用正常文字颜色。仅在用户明确要求标红时，以实际发送给审阅人或导师的基准 `.docx` 为对照，按用户指定的实质性修订范围标注。
- 排除引文后，按有效词元计算变化数量及比例。单处仅涉及 1 个或更少有效词元的微调不标红，用户指定术语或符号时按要求标注。
- 句内至少有 2 个有效词元发生变化，且变动占比达到 40% 时，将整句可标注文字设为红色（`FF0000`）。
- 段内变动占比达到 45%，或段落至少含 2 句且至少 50% 的句子各有 2 个及以上有效词元发生变化时，将整段可标注文字设为红色（`FF0000`）。其余达到标注条件的改动仅标改动处。
- 保留文内引文、`References`、表格、图片轮廓与边框、图注、表题、图表注和作者指定排除的文字的格式。`Title Page`、`Highlights` 和 `Cover Letter` 不参与标红。超链接保持蓝色（`0000FF`）。
- 对纳入本轮交付的正文或补充材料分别输出成对文件，命名为 `manuscript.en_marked.docx` 和 `manuscript.en_unmarked.docx`，或 `supplement.en_marked.docx` 和 `supplement.en_unmarked.docx`。核对每对文件的文本一致，修订标记为零。
