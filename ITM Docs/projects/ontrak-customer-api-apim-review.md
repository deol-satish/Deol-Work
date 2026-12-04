# Ontrak Customer API: reply to the APIM security review (Nov 2026)

The reply sent after the security review of the Customer API behind Azure API Management. From `Daily Agenda/Kofax Need to do` (where it had been pasted).

**1. Backend key: fixed.** The policy now reads the key from a Key Vault-backed named value, and the key was replaced on 10 Nov 2026.

```
x-api-key -> {{customer-api-backend-key}} (Key Vault: kv-onsite-tls, created 2026-11-10)
```

**2. Public origin: fixed.** The public DNS record and the public ingress are gone. APIM reaches the API only over a private IP, and the API still rejects requests without the key.

```
APIM backend: customer-api-internal.ontrak.onsite.com.au -> 10.1.0.200 (private, VNet only)
customer-api-origin.ontrak.onsite.com.au -> does not resolve
```

**3. WAF: open.** Plan: put the Customer API behind Front Door Premium with managed rules, in Detection mode first, then Prevention.

```
WAF covers: CDN + link domains only | Managed rules: 0 | Rule: Allow AU, BD
customer-api -> CNAME straight to APIM (not Front Door)
```

**4. Tier and certificate: decision needed.** APIM is on the Developer tier (no SLA), and the production tier isn't decided. Key Vault sync works. Renewing the certificate into Key Vault is still manual, so it must be refreshed before 27 Dec 2026. Moving the API behind Front Door with a managed certificate would remove that step.

```
SKU: Developer | Cert: *.ontrak.onsite.com.au, expires 2026-12-27 | APIM role: Key Vault Secrets User
```

Once the WAF and Front Door exist, the API moves behind them, so APIM can stay on the Developer tier; until then the certificate is updated by hand.

The original API design notes (endpoints, APIM policies) are archived in [../archive/ontrak-customer-api/](../archive/ontrak-customer-api/).
