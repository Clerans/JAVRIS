# Reported baseline / 23 December 2026
Windows 11 Pro x64, Windows PowerShell 5.1. Ryzen 5 3400G, 4 cores / 8 threads. Windows reports 21.92 GB RAM. Radeon RX Vega 11, driver 31.0.21925.1001.
Reported CLI versions: Node 24.23.0, npm 11.21.3, pnpm 12.29.0, Git 2.45.2.windows.1, OpenCode 1.19.6, Ollama 0.40.7.

Start with one active task and sequential review. Treat CPU inference as the baseline. Do not assume GPU acceleration or dedicated VRAM. Inspect ollama ps during a local request. Try a small installed local model on synthetic input before downloading anything. Record elapsed time, available RAM before and during generation, processor split, tool correctness and failures over three runs. Use a smaller model or context if paging occurs. Keep paid usage disabled. No cloud request for confidential code.
