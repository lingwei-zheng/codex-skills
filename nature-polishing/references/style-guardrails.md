# Style Guardrails

Use these checks after the main rewrite. For claim strength and qualifiers, use
[claim, evidence, boundary](writing-strategy.md#claim-evidence-boundary).

## Academic style

- avoid contractions
- avoid rhetorical questions in polished manuscript prose
- define abbreviations on first use
- use British spelling by default if the target is Nature-style prose
- keep figure legends concise; if aiming for Nature style, `<= 300` words is a good upper bound
- if aiming for Nature style, keep titles at `<= 75` characters including spaces

## Articles

Common checks:

- first mention of a singular count noun: `a` or `an`
- later mention of the same item: `the`
- generic plural: usually no article
- unique entity: often `the`
- abstract nouns used generally: often no article

Typical repair:

- bad: `The hypoxia induces ...`
- better: `Hypoxia induces ...`

## Numbers and units

- use numerals for measurements
- leave a space between the value and the unit: `25 cm`, `3.2 s`
- keep statistical symbols and mathematical notation consistent
- use true minus signs (−, U+2212) rather than hyphens for negative values and subtraction in prose, tables, and equations
- use en dashes for ranges where appropriate

Do not rewrite numbers into words unless the surrounding house style demands it.

## Academic register

- avoid spoken fillers and weak evaluative language
- use `we` only when it suits the discipline and document type
- When an abstract noun hides the action or who performed it, use a precise verb.
  “We compared the estimates” makes the action clearer than “A comparison of the
  estimates was performed.” Keep nouns that name scientific concepts, such as
  measurement error or exposure misclassification.
- keep the prose impersonal where appropriate, but do not force lifelessness

## Sentence and paragraph checks

- each sentence should express one main proposition
- dependent clauses must stay attached to a main clause
- do not join two independent clauses with only a comma
- each paragraph needs a controlling idea and supporting material
- avoid common structure errors such as sentence fragments introduced by `although` or `whereas`

## Integrity rules

- do not invent references
- tie each citation to the finding it supports: state what the cited study found, and where or in whom when that bounds the claim. When several sources share a sentence, confirm that each supports the whole statement; otherwise split the sentence so each clause carries its own source. Remove a source that supports none of the specific claims.
- do not alter quantitative values unless correcting an obvious typo requested by the user
- do not upgrade association to causation
- do not weaken accurate association language merely to advertise that it is
  non-causal
- do not imply broader generalisability than the study supports
- do not foreground speculative weaknesses unless they are needed for correct interpretation in that section
- do not omit an adverse result that overturns or materially narrows the central
  claim, and do not choose a post hoc metric merely to manufacture an advantage

## AI boundary

Use AI for language control, not for scientific fabrication.

Allowed:

- grammar and clarity
- restructuring and hedging
- translation with terminology checking

Not allowed:

- fabricated citations or datasets
- invented mechanisms presented as fact
- unsupported claims of novelty
