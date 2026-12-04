# Onsite Azure VPN (private peering)

What the Azure VPN Client profile `Onsite_AzurePrivatePeering_VNET.AzureVpnProfile.xml` (May 2026) sets up. The profile file itself is not kept in git because it carries the gateway's server-validation secret; download a fresh copy from the Azure portal (Virtual network gateway > Point-to-site configuration > Download VPN client) and import it into the Azure VPN Client.

| Setting | Value |
|---|---|
| Profile name | `Onsite_AzurePrivatePeering_VNET` |
| Gateway | `azuregateway-2a3f0063-6969-45cf-a2f6-bb0a6aa3f774-bc5482fd9b6b.vpn.azure.com` |
| Transport | TCP (OpenVPN over SSL) |
| Server validation | Certificate |
| Client authentication | Microsoft Entra ID (Onsite tenant `3e1945df-bfc5-4443-bea2-5b3305b889d5`) |
| Audience | `41b23e61-6c1e-4545-b367-cd054e0ed4b4` (Azure VPN client app) |
| High availability | On |

Sign in with your Onsite account when the client prompts.
