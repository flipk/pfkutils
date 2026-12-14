
# Reflection Beam 1.0 nvfp4

Reflection and Nebius explicitly warn in their integration docs that
Beam's tool-calling accuracy degrades sharply if the client drops
reasoning_content from prior assistant turns during a multi-step tool
loop. Many OpenAI-compatible agent harnesses strip reasoning traces
when appending tool results to the conversation history. Without its
own prior thought trace, Beam essentially "forgets" why it called a
tool and flails more between steps.

For **Reflection Beam 1.0 (NVFP4)**, set **`temperature` between `0.2` and `0.7`** depending on the type of coding task, pairing it with **`top_p = 0.99`** (Reflection's official evaluation baseline).

Because Beam 1.0 is a reasoning-enabled Mixture-of-Experts (MoE) model (501B total / 23B active parameters), setting `temperature` to `0.0` can occasionally trap its internal reasoning trace in repetitive loops, while going above `0.8` introduces unnecessary syntax drift—especially in 4-bit quantized (`NVFP4`) weights.

### **Recommended Settings by Coding Activity**

| Coding Task | `temperature` | `top_p` | Why |
| :---- | :---- | :---- | :---- |
| **Bug fixing, refactoring & strict diffs** | `0.2 – 0.3` | `0.95 – 0.99` | Keeps edits deterministic and prevents unwanted changes while giving the reasoning trace enough room to avoid loops. |
| **Agentic coding, tool use & SWE tasks** | `0.6 – 0.7` | `0.99` | Matches Reflection's official benchmark configuration (`temp=0.7, top_p=0.99`), where NVFP4 scores 80.7% on SWE-Bench Verified and 88.3% on LiveCodeBench. |
| **Architecture planning & exploration** | `0.7 – 0.8` | `0.99` | Encourages diverse design alternatives and multi-step problem-solving paths before committing to code. |

### **Practical Tips for NVFP4 Inference**

* **Avoid `temperature = 0` on long reasoning traces:** If you notice the model repeating thoughts or stalling during complex debugging, bump `temperature` up to `0.5` or `0.7` so sampling can break out of repetitive token paths.
* **Keep `top_p` high (`0.99`):** Reflection evaluated all Beam 1.0 checkpoints (BF16, FP8, and NVFP4) with `top_p=0.99`. Lowering `top_p` aggressively alongside a low temperature can overly restrict token choices in 4-bit precision.
* **Check your inference engine defaults:** Engines like vLLM, SGLang, or `llama.cpp` often default to `temperature=1.0`, which is too high for reliable code generation—explicitly pass `temperature` in your API payload or CLI flags.

**Sources**

1. [reflection/Beam-1.0-501B-A23B-NVFP4 \- Hugging Face](https://huggingface.co/reflection/Beam-1.0-501B-A23B-NVFP4)
2. [Introducing Reflection Beam: an open-weight model for agentic](https://aws.amazon.com/blogs/machine-learning/introducing-reflection-beam-an-open-weight-model-for-agentic-coding-on-aws/)

### **Why Reflection Beam 1.0 Acts "Over-Eager" with Legacy Nemotron Settings**

If your local \~/.config/opencode/opencode.json still carries the legacy **Nemotron 3 Ultra** sampling overrides (temperature: 1.0, top\_p: 0.95, max\_tokens: 32000), you will likely notice **Reflection Beam 1.0** behaving like an overly eager junior engineer—moving fast, guessing before checking, and adding unrequested changes.

#### **What’s Happening Under the Hood**

Unlike Nemotron 3 Ultra (which was tuned for strict instruction adherence at temperature: 1.0), Beam 1.0 was post-trained with large-scale reinforcement learning inside live coding sandboxes using a length-penalized reward. That gives Beam an **act–test–repair** policy rather than a "measure twice, cut once" policy.

Running Beam at temperature: 1.0 (above its native 0.7 default) amplifies the high-variance tails of that RL policy, leading to four common failure modes in OpenCode:

* **Unprompted Scope Creep:** Beam frequently volunteers extra helper abstractions, defensive edge-case logic, or adjacent refactors you didn't ask for.
* **First-Pass Sloppiness:** Instead of planning diffs carefully upfront, it rushes out plausible code and relies on compiler/test-suite stack traces to iterate its way to a working state.
* **Harness & CLI "Muscle-Memory" Misfires:** Higher temperature increases token-level sampling from its RL training priors—causing it to occasionally invoke non-existent tool names from its training harness (before self-correcting on the OpenCode schema error) or pass inline git \-c user.name=... flags learned in stateless Docker containers.
* **Thinking Truncation (from** max\_tokens: 32000**):** Beam’s max\_tokens budget covers *both* hidden reasoning tokens and visible output. Capping it at 32000 can cause high or xhigh reasoning runs to exhaust their token budget mid-thought before emitting a file edit or tool call.

