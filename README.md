# Your Team

**A local-first, browser-based AI team workspace.** Give the Manager an objective, choose specialist agents, and receive one combined deliverable.

> **Project status:** this repository contains a working browser-first MVP, not the full desktop workforce product described by some legacy project documents. The MVP is deliberately limited and does not claim to have computer control, shell execution, file-system access, web browsing, cloud hosting, multi-user collaboration, or autonomous background agents.

## What works in this MVP

- A Manager creates a plan from the objective you provide.
- Choose 1–4 specialists: Researcher, Developer, Designer, and Tester.
- Selected specialists work in parallel through an OpenAI-compatible Chat Completions endpoint.
- The Manager synthesizes the responses into one final deliverable.
- The browser keeps a short recent-run list in local storage.
- The Node server binds to `127.0.0.1` only. API keys stay in the server environment and are never returned to the browser.
- Request-size limits, a small concurrency limit, same-origin API requests, and basic browser security headers are enabled.

This is model-driven planning and synthesis. The agents do not have external tools and cannot truthfully claim that they edited files, browsed the web, or ran tests.

## Requirements

- Node.js 20 or newer.
- An API key for an HTTPS OpenAI-compatible provider, **or** a local OpenAI-compatible endpoint such as Ollama.
- No npm package installation is required for this MVP; it uses Node.js built-in modules.

## Run locally

1. Copy `.env.your-team.example` to `.env`.
2. Edit `.env` and set `AI_API_KEY` and `AI_MODEL` for your provider. Keep `.env` private and never commit it.
3. Start the server:

   ```bash
   node server/dev-server.mjs
   ```

4. Open [http://127.0.0.1:8799](http://127.0.0.1:8799).

### Example provider settings

OpenAI-compatible remote provider:

```dotenv
AI_BASE_URL=https://api.openai.com/v1
AI_API_KEY=your_key_here
AI_MODEL=gpt-4o-mini
PORT=8799
```

Local Ollama example (replace the model name with one installed on your machine):

```dotenv
AI_BASE_URL=http://127.0.0.1:11434/v1
AI_API_KEY=
AI_MODEL=your-local-model-name
PORT=8799
```

Remote providers must use HTTPS. Plain HTTP is accepted only for loopback addresses (`localhost`, `127.0.0.1`, or `::1`).

## Commands

```bash
npm start       # run the app
npm run dev     # restart the server when server files change
npm run check   # syntax-check server and browser JavaScript
npm test        # run built-in Node tests
npm run build   # run checks and tests
```

## Windows / macOS / Linux installer

The repository includes `install.ps1` and `install.sh`. They clone or update this repository, create `.env` from the example when needed, and install a `your-team` launcher. The launcher starts the local server; it does not install a desktop application.

Windows PowerShell:

```powershell
irm https://raw.githubusercontent.com/soraysharma7-stack/your-team-/main/install.ps1 | iex
```

macOS / Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/soraysharma7-stack/your-team-/main/install.sh | bash
```

## Privacy and safety boundaries

- The server listens on `127.0.0.1`; do not change it to a public interface or expose the port to the internet.
- Your provider API key is read from `.env` by the local Node process and is not sent to the browser.
- The objective and specialist prompts are sent to the model provider you configure. Review that provider's data-retention and privacy terms before using sensitive information.
- Recent-run metadata is stored in this browser's local storage. It is not a shared server database.
- This MVP does not run shell commands, read local files, control your PC, or call arbitrary tools.
- AI output can be wrong. Review important decisions and verify factual or technical claims independently.

## Tests and CI

Run `npm run build` locally. GitHub Actions is configured in `.github/workflows/ci.yml` to syntax-check and run the test suite on pushes to `main` and pull requests.

## License and attribution

This project is distributed under Apache-2.0. The existing `NOTICE` file is retained for attribution of third-party material already present in the repository. Some audit/design documents and the old lockfile were inherited from an earlier OpenMausBot-based project and may not describe the current browser MVP. Do not remove required third-party notices when redistributing inherited material.
