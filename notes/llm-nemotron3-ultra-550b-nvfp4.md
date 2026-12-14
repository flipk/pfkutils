
# Nemotron-3-ultra-550b-nvfp4

For **`nemotron-3-ultra-550b-nvfp4`**, set **`temperature = 1.0`** paired with **`top_p = 0.95`** for general coding, debugging, and agentic workflows.

Unlike older non-reasoning LLMs where coding requires low temperatures (`0.0–0.2`), Nemotron 3 Ultra is a reasoning-capable Mixture-of-Experts (MoE) model. NVIDIA explicitly recommends `temperature = 1.0` and `top_p = 0.95` across all modes because lowering the temperature too much can cause reasoning loops, repetitive scratchpad tokens, or degraded multi-step problem-solving.

### **Recommended Configurations by Coding Task**

| Coding Activity | Temp | `top_p` | Reasoning Mode (`enable_thinking` / `reasoning_effort`) | Why |
| :---- | :---- | :---- | :---- | :---- |
| **Agentic coding, debugging, & architecture** (Default) | **`1.0`** | `0.95` | **On** (`high` / `medium`) | Matches NVIDIA's official baseline; gives the model room to explore edge cases and recover from errors during long reasoning chains. |
| **Tool calling & structured outputs** (JSON, diffs, schemas) | **`0.6 – 1.0`** | `0.95` | **On** (`low` / `medium`) | `1.0` remains safe, though dropping slightly to `0.6` can reduce occasional formatting drift in strict tool-use harnesses. |
| **Deterministic autocomplete / FIM** (Reasoning disabled) | **`0.0 – 0.2`** | `0.95` | **Off** (`enable_thinking=False`) | Only lower temperature to near-zero when **reasoning is explicitly turned off** for fast, boilerplate line completion. |

### **Practical Tuning Notes for NVFP4**

* **Do not drop temperature to `0.0` with reasoning enabled:** On 4-bit quantized (`NVFP4`) reasoning models, greedy decoding (`0.0`) frequently triggers repetition traps inside `<think>` blocks. Keep it at `1.0` whenever thinking is active.
* **Adjust `reasoning_effort` instead of `temperature`:** If the model is overthinking simple scripts or burning too many tokens, keep `temperature = 1.0` and lower `reasoning_effort` (or set a lower thinking token budget) rather than lowering the temperature.
* **Use `seed` for reproducibility:** If you need repeatable outputs for automated testing or CI benchmarks, pass a fixed integer `seed` (e.g., `seed=42`) while keeping `temperature=1.0`.

**Sources**

1. [nvidia/NVIDIA-Nemotron-3-Ultra-550B-A55B-NVFP4 \- Hugging Face](https://huggingface.co/nvidia/NVIDIA-Nemotron-3-Ultra-550B-A55B-NVFP4)
2. [Nemotron 3 Ultra Review: Coding & Benchmarks \| CodeRabbit](https://www.coderabbit.ai/blog/nemotron-3-ultra-release)
3. [nemotron-3-ultra-showcase/BLOG.md at main \- GitHub](https://github.com/cobusgreyling/nemotron-3-ultra-showcase/blob/main/BLOG.md)
4. [API Reference \| nemotron-3-ultra-550b-a55b Model by NVIDIA](https://build.nvidia.com/nvidia/nemotron-3-ultra-550b-a55b/apireference)

