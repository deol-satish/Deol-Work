# Local development: setup and everyday commands

Commands used daily to run, stop and inspect the Onsite Live, Onsite Finance (Kofax replacement) and Ontrak apps on this machine. Merged from `Everyday Commands.md`, `Start Terminals.bat`, `start-kofax-dev.ps1` and the setup part of `Credentials/Onsite_Framework_Account_Instruction.md` (last updated 2 Dec 2026).

## First-time setup (Onsite Live)

1. Clone Onsite Live: `https://dev.azure.com/ITMagnetPtyLtd/OntrackV2/_git/Onsitelive`
2. Check out the `UAT` branch.
3. Build and run the `https` profile of `OnsiteLiveV2.Web.Api` in Visual Studio (or `dotnet watch run`, below).
4. In `Web/fuse-angular`: `npm install`, then `npm start`.

Main framework entities to know: `Audit`, `AuditlogEntity`, `AuditlogChangeEntity`, `PermissionEntity`, `RoleEntity`, `RolePermissionMapperEntity`.

## Run the backends

```powershell
# Onsite Live API (pick the checkout you are working in)
dotnet watch run --project "C:\Users\ITM-DEOL-PC\source\Github\Onsitelive\OnsiteLiveV2\OnsiteLiveV2.Web.Api" --launch-profile https
dotnet watch run --project "C:\Users\ITM-DEOL-PC\source\Github\Kofax\OnsiteLiveV2\OnsiteLiveV2.Web.Api" --launch-profile https
dotnet watch run --project "C:\Users\ITM-DEOL-PC\source\Github\UI-Update\OnsiteLiveV2\OnsiteLiveV2.Web.Api" --launch-profile https

# Onsite Finance API (Kofax desk)
dotnet watch run --project "C:\Users\ITM-DEOL-PC\source\Github\Kofax\OnsiteFinance\OnsiteFinance.Api" --launch-profile OnsiteFinance.Api

# Ontrak invoice report API (Crystal Reports)
dotnet watch run --project "C:\Users\ITM-DEOL-PC\source\Github\OntrackV2\CrystalReport\Itm.InvoiceReportApi" --launch-profile http
```

Ontrak runs in Docker: `docker compose up --build`.

CAC runs in Docker with the override file:

```powershell
docker compose -f docker-compose.yml -f docker-compose.override.yml up --build
```

### One-click starters

- [`../scripts/start-kofax-dev.ps1`](../scripts/start-kofax-dev.ps1) — put it in the root of a Kofax checkout; opens one Windows Terminal window with three panes: Onsite Live API, Finance API and the Angular web (`npm start`).
- [`../scripts/start-terminals.bat`](../scripts/start-terminals.bat) — opens Cursor on the docs and Onsite Live folders, plus Postman, Spotify and GitHub Desktop. The Angular and API lines are commented out.

## Stop things

```powershell
# Onsite Live and Finance APIs
Get-Process OnsiteLiveV2.Web.Api, OnsiteFinance.Api -ErrorAction SilentlyContinue | Stop-Process -Force

# Every dotnet watch plus both APIs (use when a build says the DLL is locked)
Get-CimInstance Win32_Process -Filter "Name='dotnet.exe'" | Where-Object { $_.CommandLine -match 'watch' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }; Get-Process OnsiteLiveV2.Web.Api, OnsiteFinance.Api -ErrorAction SilentlyContinue | Stop-Process -Force

# All Node processes
Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force
# or, from cmd
taskkill /F /IM node.exe
```

## Azure and Kubernetes

```powershell
# Sign in (works for accounts with no subscription)
az login --allow-no-subscriptions

# Follow the Python agent logs on UAT
kubectl -n onsitelive-uat logs -f deploy/onsite-agents

# Open the Python agent's browser over VNC on UAT, then browse to http://localhost:6080
kubectl -n onsitelive-uat port-forward deploy/onsite-agents 6080:6080
```

The VNC password is the `VNC_PASSWORD` value of the UAT `onsite-agents` deployment; it is not stored here.

For deployments see [azure-deployments.md](azure-deployments.md); for reusable Claude prompts (UAT and production releases) see [claude-prompts.md](claude-prompts.md).
