# Accounts and logins

Which account to use for which system. **No passwords, keys or tokens are kept in this repository.** The values that were in the old notes (`.env`, `Credentials/ITMagent Details`, `Credentials/Onsite_Framework_Account_Instruction.md` and a few working notes) stay out of git; keep them in a password manager.

Merged from those two credential files plus `Daily Agenda/Kofax Details` (Sep to Dec 2026).

## IT Magnet

| System | Account | Note |
|---|---|---|
| IT Magnet shared mailbox / ChatGPT | `itmagnet@itmagnet.com.au` | |
| Cursor | `itadmin@itmagnet.com.au` | |
| Oxylabs (IT Magnet) | `itmagnet@itmagnet.com.au` | A second login, "IT_Magnet_2", also exists. |
| ClickUp (`https://app.clickup.com/`) | your own IT Magnet login | |
| SQL Server, IT Magnet SQL user | `itmagnet` | Was in `.env` as `ITMAGNET_SQL_USER` / `ITMAGNET_SQL_PASSWORD`. Mehdi was asked (Oct 2026) to give it proper permissions instead of `db_owner`. |

## Onsite

| System | Account | Note |
|---|---|---|
| Citrix (`https://citrixapps.onsite.com.au/Citrix/MyAppsWeb/`) | `itmagnet@onsite.com.au` | The password has rotated several times. |
| Onsite second IT Magnet account | `itmagnet2@onsite.com.au` | |
| Purchase Requisition / POCO test users | `P2PADU1@onsite.com.au` (requester), `P2PADM1@onsite.com.au`, `P2PADM2@onsite.com.au` (managers) | Shared test password. |
| UAT operations roles | `uatOpsuser@`, `uatOpssupervisor@`, `uatOpsDirector@`, `uatopsmanager@onsite.com.au` | Shared test password. |
| OnStock test | `onstock_test@onsite.com.au` | |
| Builder.io | `onsitesupport@onsite.com.au` ("Onsite Support") | |
| ApplyEasy / CreditorWatch API | `svcapplyeasyapi@onsite.com.au` | App setting `ApplyEasyConfig` (`ApiBaseUrl` = `https://api.creditorwatch.com.au`, `Username`, `Password`). |
| Ontrak (dev) | `dev2`, `accessdev2` | Prod: `itmdev2`. |
| Customer API SQL login | `svcAPI_Customer` | |
| myCheckRite | Dalton Beattie's Onsite login | |
| SafetyCulture (`https://app.au.safetyculture.com/home`) | Anthony Martyn's Onsite login | |
| JLG and Genie parts sign-in | `partslookup@onsite.com.au` | Used by the compliance operator-manual agents. |
| BlueDiamond API | `onsiteapi@onsiteapi.com.au` | |
| Oxylabs (Onsite compliance, NSW vehicle registration) | user `OnsiteComplianceVehRegNSW` | Proxy `pr.oxylabs.io:7777`; test with `curl -x pr.oxylabs.io:7777 -U "customer-<user>-cc-US:<password>" https://ip.oxylabs.io/location`. |
| CAC Azure AD app | client secret | Setting only; value in the password manager or Key Vault. |
| UAT Python agent VNC | `VNC_PASSWORD` on the `onsite-agents` deployment | |
| Production DB scripts | `azontraksvc` | Prompted at run time, see [../processes/azure-deployments.md](../processes/azure-deployments.md). |

## Kofax

| System | Account | Note |
|---|---|---|
| Kofax TotalAgility AR, development | `http://kofaxdev.onsite.com.au/TotalAgility/forms/XAR/ARLogon.form` | |
| Kofax TotalAgility AR, live | `http://kofax.onsite.com.au/TotalAgility/forms/XAR/ARLogon.form` | |
| Temporary Kofax login | Jade Davis (`jade.davis@onsite.com.au`) | Temporary access given in Nov 2026. |

Kofax mailboxes are in [kofax-mailboxes.md](kofax-mailboxes.md).
