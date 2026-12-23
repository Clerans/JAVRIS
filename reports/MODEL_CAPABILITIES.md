# Model capabilities

| Path | Evidence | Status |
| --- | --- | --- |
| qwen2.5-coder:7b, Ollama native chat | Local synthetic request returned a response envelope | Pass for envelope only |
| qwen2.5-coder:7b, compatible chat | Local synthetic request returned a response envelope | Pass for envelope only |
| qwen2.5-coder:7b, native streaming | Three events and a completion marker observed | Pass for this run |
| qwen2.5-coder:7b, native structured tool call | No validated structured call observed | Fail for this run |
| Compatible structured tool call; OpenCode end-to-end | Not tested | Not run |

Ordinary model text is never interpreted as executable tool calls by this harness. No model output is executed.
