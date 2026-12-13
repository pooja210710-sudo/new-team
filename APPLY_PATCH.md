# Apply this patch to your GitHub repository

The GitHub connection in this chat can read the repository but its write request was rejected with HTTP 403. This ZIP is therefore **not already committed**.

## Windows PowerShell

1. Download and extract `your-team-mvp-patch.zip`.
2. Clone your repository if you have not already:

   ```powershell
   git clone https://github.com/soraysharma7-stack/your-team-.git
   ```

3. Copy the extracted patch contents into the `your-team-` folder. Choose **Replace** when Windows asks. Keep the repository's existing `NOTICE`, `LICENSE`, `.gitignore`, and other files not included in this patch.
4. In PowerShell, run these commands from inside the repository folder:

   ```powershell
   git add .
   git commit -m "Add runnable Your Team MVP"
   git push origin main
   ```

5. After GitHub Actions finishes, configure your local model provider:

   ```powershell
   Copy-Item .env.your-team.example .env
   notepad .env
   node server/dev-server.mjs
   ```

6. Open http://127.0.0.1:8799. Do not commit `.env` or share your provider key.

## Important

This patch provides a working browser-first MVP: Manager planning, 1–4 specialist calls, and Manager synthesis using an OpenAI-compatible API. It does **not** restore the 12,194-path upstream desktop application, computer control, shell/file tools, cloud features, or multi-user collaboration. The existing `pnpm-lock.yaml`, TypeScript config files, and some audit documents are legacy material and are not used by this Node-only MVP.
