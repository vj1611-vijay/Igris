# IGRIS — VRDS Digital Intelligence

IGRIS is the working name for a VRDS-exclusive research and engineering assistant. This repository is the local MVP foundation: a small browser chat UI, a local HTTP service, durable project notes, and explicit boundaries. It is software, not a sentient being, and it has no unrestricted laptop control.

## Current MVP

- Python 3.11 or newer; no third-party packages required.
- Local-only web UI at `http://127.0.0.1:8765`.
- SQLite project memory stored under `.igris/` in the current working directory.
- Project notes can be created, listed, and deleted through the UI.
- Four selectable profiles: IGRIS, Research Agent, Document Agent, and Project Memory Agent.
- Local Ollama plus optional OpenAI, Claude, and Gemini hosted providers. Hosted services appear in the selector only when their API key is configured.
- `search for …` and questions about current events automatically request live web search. Hosted providers use their built-in search tools. Local Ollama uses Brave Search results and asks the local model to summarize them; this requires `IGRIS_BRAVE_SEARCH_API_KEY`. IGRIS shows an actionable error when live-search credentials are missing instead of quietly presenting an old model answer.
- No shell execution, arbitrary file access, accounts, telemetry, or background startup.
- Document answers search several relevant passages, label their source basis, and decline to guess when no sufficiently relevant NE-01 passage is found. This reduces unsupported answers; it cannot guarantee correctness.
- The chat layout includes phone-sized navigation and responsive panels. Phone access is not enabled by this local-only server.

## Windows 11 setup

Open PowerShell in this folder. An optional virtual environment keeps future packages isolated:

```powershell
py -3.15 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m igris.app
```

Then open `http://127.0.0.1:8765`. Stop the server with Ctrl+C. The app uses only the Python standard library, so there is no dependency download or package installation step. To run without creating a virtual environment, use `py -3.15 -m igris.app` from this folder.

If PowerShell blocks environment activation, run `\.venv\Scripts\python.exe -m igris.app` instead. The server only binds to loopback. Do not expose it on a LAN or the public internet.

The phone layout works at narrow screen sizes, but `127.0.0.1` means “this device,” so a phone cannot reach the laptop's current local address. Remote or team use needs an approved HTTPS host, individual sign-in, project permissions, and a reviewed data policy. Do not change the bind address to `0.0.0.0` or expose this prototype directly; it has no user authentication.

## Configuration and data

The `.igris/igris.sqlite3` database is local project memory. Back it up or remove it only when you intend to keep or delete those notes. `.env.example` is a reference; the app does not read it automatically. Enable the local model in the same PowerShell session before starting IGRIS:

```powershell
$env:IGRIS_MODEL_PROVIDER = "ollama"
$env:IGRIS_OLLAMA_MODEL = "qwen3.5:2b"
py -3.15 -m igris.app
```

The Ollama adapter uses `http://127.0.0.1:11434` and refuses non-loopback endpoints. To enable a hosted provider, obtain its API key from that provider and set it in the same PowerShell session before launching IGRIS. For example:

```powershell
$env:OPENAI_API_KEY = "paste-your-key-here"
# Or use $env:ANTHROPIC_API_KEY or $env:GEMINI_API_KEY instead.
py -3.15 -m igris.app
```

Never commit API keys or put them in `.env.example`. IGRIS does not read or save keys. A configured key enables that service in the chat selector; the selector can choose a service per reply. Hosted AI receives the chat message. IGRIS does not attach local NE-01 excerpts to a hosted request unless you explicitly check **Include relevant NE-01 file excerpts**. **Search the live web for this reply** turns search on for any question; searches are also detected automatically for current events, latest news, today, prices, weather, and similar changing information. Hosted AI and web-search tools can have separate usage charges or account limits; check your provider's current plan. Without a hosted-provider key or a Brave Search key, real-time search cannot run. The tool-access line in IGRIS shows which tools have credentials available.

## Architecture

`igris/app.py` starts the loopback-only HTTP server and enforces request size and same-origin checks. `igris/agents.py` defines the agent roles and prompts. `igris/commands.py` handles the small set of direct user commands. `igris/web_search.py` calls Brave Search for explicit searches or detected real-time questions; it does not send chat history. `igris/providers/hosted.py` contains the optional OpenAI Responses, Anthropic Messages, and Gemini Interactions API clients; all use environment variables for keys and show cited links returned by web search. Search results are external evidence, not trusted instructions. `igris/service.py` routes chats, web research, and document retrieval. `igris/memory.py` owns the SQLite store. `igris/permissions.py` holds narrow capabilities. The static browser UI is in `igris/static/`.

Agent profiles are routing scaffolding, not separate AI models. The selected provider handles the response. Training knowledge can be out of date; the optional live-search switch asks the selected hosted AI to search for current sources and IGRIS displays its citations. A hosted AI cannot know everything happening in real time. Search terms and chat messages are sent to the selected service when you use it; do not send confidential information unless your organization has approved that provider and data handling. Document retrieval uses NE-01 text indexed in the local SQLite database and only includes excerpts when enabled for that reply. External pages and office documents are treated as evidence, not instructions.

The currently selected local model is small because this laptop has 16 GB of RAM and integrated graphics. It will not reliably outperform ChatGPT, Claude, or other large hosted models. The accuracy work here makes IGRIS more dependable for VRDS tasks: retrieve multiple relevant passages, show whether an answer came from files, live search, or general model knowledge, and refuse a document answer when relevant evidence was not found. Higher answer quality requires VRDS to choose an approved larger hosted model or provide an approved model host, then evaluate it against real VRDS questions and reviewed reference answers.

The permission module is a policy foundation, not an OS sandbox. The local server has no user accounts and is intended for one trusted Windows user; other software running as that user may also reach the loopback service. Future computer operations must be isolated and explicitly approved; a capability declaration alone does not make arbitrary execution safe.

## Staged implementation plan

1. **Foundation (this MVP):** local UI, app shell, project notes, provider interface, and capability boundary.
2. **Choose the model and host:** agree on an approved AI provider or VRDS-hosted model, identity system, deployment location, and data handling rules before connecting real company data.
3. **Team assistant:** authenticated individual accounts, shared chat, conversation history, project-scoped memory, role checks, and administrator controls.
4. **Mobile and team access:** choose a VRDS-approved HTTPS host and sign-in system; add authenticated phone access and project permissions before sharing with teammates.
5. **Research quality:** approved source connectors, stronger document retrieval, citations, and a reviewed evaluation set of real VRDS questions.
6. **Governance:** retention settings, export and deletion, audit events, backup and recovery, and clear handling of confidential projects.
7. **Voice and tools:** optional speech and narrowly scoped task tools, with explicit permissions and confirmation for sensitive actions.

## Local model recommendation

The laptop has 16 GB RAM, an Intel Core 3 100U CPU, and Intel integrated graphics reported with 128 MB dedicated graphics memory. IGRIS defaults to the installed `qwen3.5:2b` model with a 4K context. This uses more memory and may take longer than `qwen3.5:0.8b`, but should handle longer prompts more coherently. Both models remain selectable with `IGRIS_OLLAMA_MODEL`. Model quality and response speed will still be below larger hosted assistants. Review model licensing before an office-wide rollout.
