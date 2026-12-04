# Open items (as of 4 Dec 2026)

The running to-do list across Onsite projects that are not ESG, Compliance or Kofax (those have their own pages under [../projects/](../projects/)). Merged from `Daily Agenda/Daily Agenda.md` and `Daily Agenda/TP`, which were two versions of the same list; TP (Friday 4 Dec) is the later one.

## Ontrak

- B2B user admin change that does not save sites: deployed to UAT; ask Rony to test, then deploy to production.
- Paul Faave's historical tracking issue (different customer filters at sign-in; log in as him by replacing the hash): fix deployed to Dev; the same issue in other places is being deployed too.
- Kartik is fixing a utilisation report issue.
- The client must confirm whether order requests go to Baseplan.
- Test the Ontrak change request (ask the Onsite team).
- Understand how Ontrak deployment works.
- Half-chain vs full-chain certificate issue for Rony.

## Security and infrastructure

- Finish the security items Shahin left. Full list: `OneDrive\Desktop\Onsite\Onsite Security\All Security Concern List\All Security Concerns.html`.
- **Edge and access:** Anthony will add a WAF and Front Door at the reverse-proxy level. The IP change waits on the migration; allow the Sydney office IP for now; Hasin adds a Tailscale connection. Shahin sends the list of email alerts so Anthony can say who receives each.
- **AKS:** `k8s-onsite-prod` has no CPU headroom. Remove unneeded applications (check usage history, remove aggressively, re-add what breaks). Set up cert-manager to renew the Ontrak domain certificates.
- **Migration:** finalise and run the Onsite Live -> Kubernetes migration (WAF and Front Door go in with it). Move the remaining on-prem workloads to AKS; deploy to production and test on a separate URL first.
- Ask Anthony about the hard-coded password in onsitelivev1.
- Fix the RDP issue so I can log in to the office desktop.

## Azure cost

- Shahin is reducing ITM Azure spend (Spending Hub).
- From Nahid: check Blue Diamond for a historical API for the backfill; remove stopped Azure Functions on the Consumption tier; remove Liontrack and Navman; turn off everything except `cosmos-ontelligent-aueast`; check `telemetry-api` for Baseplan data and `telemetry-postgre` for GPS data. Note: sql01 and sql02 share the same PostgreSQL password.

## Platform and product

- Crystal Reports in a Windows container ran; next, run it in the cloud with Container Apps Jobs. Anthony is looking into it and will hand it over if he can't.
- Fix the Power BI report that isn't working.
- Move each Onsite Foundry model into its own project.
- Learn how on2it, onlinkbp, Ontrak and GPS work inside Onsite Live.
- Use Application Insights to find improvements for Onsite Live, Compliance and ESG.
- Menu UI: per-user permissions for which menus each person sees.
- Test all compliance and reporting systems on a daily schedule.
- Why is the Backend Applications image so large? It can shrink by targeting the Windows Server architecture, though some packages need a specific build for that; LibreOffice (needed to convert documents to PDF) alone is about 500 MB.

## People and admin

- Ask about POCO; ask Hasin whether other people should be able to open the POCO Action Centre link (they could not take action).
- Talk to Anthony about branch manager and assistant branch manager roles; give him the source for employee positions. Get branch relationships from him.
- CAC: get back to Shahin on the first-time user creation issue; ask which branch to use for the production fix, then deploy it.

## Later

- ApplyEasy: make sure it accepts alphanumeric values.
