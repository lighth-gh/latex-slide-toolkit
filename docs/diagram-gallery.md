# Diagram gallery

Include any diagram with `\diagram{name}` (static) or `\diagram*{name}`
(progressive: elements tagged `reveal=n` appear on slide *n*). All are sized
for a 16:9 frame with a title (≤ 13.6 × 6.2 cm) and use only semantic colours.
Images below are rendered from `examples/showcase` with the `uit-blue` scheme.

| Name | Shows | Steps | Source to cite |
|---|---|---|---|
| `transformer` | encoder–decoder Transformer with residuals, cross-attention, output head, legend | 4 | Vaswani et al. 2017 |
| `self-attention` | X → Q, K, V → attention matrix → Z = AV | 4 | Vaswani et al. 2017 |
| `encoder-decoder` | seq2seq with context vector and autoregressive feedback (EN→VI example) | 3 | Sutskever et al. 2014 |
| `neural-network` | MLP 3-5-5-2 with neuron zoom-in formula | 4 | — |
| `cnn` | 3-D feature maps, receptive field, conv/pool stack, FC + softmax | 3 | VGG-like (Simonyan & Zisserman 2015) |
| `rag` | offline indexing lane + online query lane, retrieval, augmented prompt | 4 | Lewis et al. 2020 |
| `ai-agent` | LLM core, planning, memory, tools, environment loop | 4 | Weng 2023; Yao et al. 2023 |
| `agent-memory` | working memory slots + episodic/semantic/procedural stores, read/write/reflect | 4 | Sumers et al. 2024 |
| `multi-agent` | three debating agents, rounds, aggregation | 4 | Du et al. 2024 |
| `lora` | frozen W₀ + trainable A, B; parameter arithmetic | 3 | Hu et al. 2022 |
| `contrastive-learning` | SimCLR two-view pipeline + embedding sphere + InfoNCE loss | 3 | Chen et al. 2020 |
| `embedding-space` | clusters, analogy vectors, cosine similarity | 3 | Mikolov et al. 2013 |
| `training-pipeline` | training loop with backprop vs. inference path | 3 | — |
| `decision-tree` | depth-2 classification tree (Iris-like splits) | 3 | Breiman et al. 1984 |
| `flowchart` | start / process / decision / loop / end | 3 | — |
| `pipeline` | 5-stage chevron pipeline (edit the `\stages` list) | 5 | — |

<!-- IMAGES:START -->
| `transformer` | `self-attention` |
|---|---|
| ![transformer](images/diagram-transformer.png) | ![self-attention](images/diagram-self-attention.png) |

| `encoder-decoder` | `neural-network` |
|---|---|
| ![encoder-decoder](images/diagram-encoder-decoder.png) | ![neural-network](images/diagram-neural-network.png) |

| `cnn` | `rag` |
|---|---|
| ![cnn](images/diagram-cnn.png) | ![rag](images/diagram-rag.png) |

| `ai-agent` | `agent-memory` |
|---|---|
| ![ai-agent](images/diagram-ai-agent.png) | ![agent-memory](images/diagram-agent-memory.png) |

| `multi-agent` | `lora` |
|---|---|
| ![multi-agent](images/diagram-multi-agent.png) | ![lora](images/diagram-lora.png) |

| `contrastive-learning` | `embedding-space` |
|---|---|
| ![contrastive-learning](images/diagram-contrastive-learning.png) | ![embedding-space](images/diagram-embedding-space.png) |

| `training-pipeline` | `decision-tree` |
|---|---|
| ![training-pipeline](images/diagram-training-pipeline.png) | ![decision-tree](images/diagram-decision-tree.png) |

| `flowchart` | `pipeline` |
|---|---|
| ![flowchart](images/diagram-flowchart.png) | ![pipeline](images/diagram-pipeline.png) |

<!-- IMAGES:END -->

## Style vocabulary (`core/tikz-styles.tex`)

| Category | Styles / macros |
|---|---|
| Boxes | `box=<colour>`, `module=<colour>`, `filled=<colour>`, `process`, `muted`, `highlighted`, `ghost`, `wide=<len>`, `tall=<len>` |
| Semantic roles | `input`, `output`, `encoder`, `decoder`, `attention`, `embedding`, `memory`, `trainable`, `frozen`, `success`, `warning`, `error` |
| ML elements | `neuron=<colour>`, `layer=<colour>`, `token=<colour>`, `cell`, `database=<colour>`, `sum`, `prod`, `agent=<colour>`, `decision`, `terminal` |
| Tensors | `\tkcuboid{at=, w=, h=, d=, color=, name=, label=, top=}`, `\tkmatrix[colour]{name}{x,y}{rows}{cols}[cell][seed]`, `\tkvector[colour]{name}{x,y}{n}[cell]` |
| Grouping | `group=<colour>` (dashed module outline), `panel`, `group label=<colour>`, `note`, `math label` |
| Arrows | `flow`, `flow strong`, `flow dashed`, `flow color=<colour>`, `bidir`, `residual`, `feedback`, `gradient`, `link`, `brace` |
| Overlays | `reveal=<n>`, `focus=<n>` (active in `\diagram*`), `show on=<spec>`, `highlight on=<spec>` (always active) |

## Writing a new diagram

1. Copy the closest diagram to `diagrams/<new-name>.tex`; keep the header
   comment (purpose, source, size, steps).
2. Use only the styles above; colours only via semantic names.
3. Keep labels ≥ `\scriptsize`; leave ≥ 0.3 cm between nodes; route arrows
   around nodes (`|-`, `-|`) rather than through them.
4. Wrap stages in `\begin{scope}[reveal=n]`.
5. Add it to `examples/showcase/main.tex`, build with `-Render`, inspect in
   **both** a light scheme and `-Theme dark-research`.
