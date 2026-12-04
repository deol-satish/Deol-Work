# AI Across Data Models - 9 April 2026

Notes from the 9 April 2026 meeting on an AI-driven asset utilisation optimisation tool. Merged from the Brief and Detailed summaries in `Misc/9th April 2026/` (the on-disk versions win over the copies in `filesAI.zip`; the only difference is the platform name, which the later edit gives as **OnIntelligent**).

**Attendees:** Anthony Bolack, Belal Bhuiyan, Hasin Eshayat, Mehdi Raouf, Parminder Singh, Deol (IT Magnet)

## Summary

- **Problem** - Parminder is building an AI-driven asset utilisation optimisation tool. With ~60,000 assets managed manually, the goal is to identify redeployment opportunities automatically (for example move compressors from a low-utilisation site to a high-utilisation one) and surface them as a weekly or monthly opportunity list for operations, with estimated value and freight cost.
- **Data** - Most required data (utilisation rates, ROIs, asset class, site codes) already exists in SQL and is calculated monthly. One consolidated flat table is needed; Mehdi confirmed this is straightforward.
- **Architecture agreed** - An Azure AI Foundry agent receives a curated JSON payload (never raw data) via an Azure Function, returns a structured JSON opportunity list, which an ITM-provided API writes to a SQL "Opportunity Insights" table, surfaced in Power BI. Frequency weekly or monthly, not daily.
- **Granularity** - Asset class level for now. Parminder to confirm with the business whether individual asset level is needed later.
- **Reusability** - Built as a reusable pattern. This is the first agent; future agents (hire data, pricing, purchase orders) follow the same structure, all under the **OnIntelligent** platform brand. Agents to be MCP-compatible.

## Actions

| Action | Owner | When |
|---|---|---|
| Prepare architecture proposal for the AI agent pipeline | Hasin | Before Tuesday follow-up |
| Confirm consolidated SQL table fields and feasibility | Mehdi | Before Tuesday follow-up |
| Confirm asset class vs individual asset output with the business | Parminder | Before Tuesday follow-up |
| Prepare SOW to track the work | Hasin / ITM | Soon |
| Send invite for follow-up architecture review | Parminder | Tuesday ~4:00 PM |
| Ensure Power BI workspaces and publishing guidelines are in place | Mehdi | Ongoing |

## Detail

### 1. Context

Anthony explained that Parminder (Power BI lead across several entities) had been working with senior stakeholders (Casey and Scott) on an AI use case without the ITM development team being involved in the technical direction. The meeting was to hear the requirements directly, align on architecture and agree how the dev team supports it.

### 2. Business problem - asset utilisation optimisation

The business manages **~60,000 assets** and the asset team identifies redeployment opportunities **manually**, which does not scale.

Example:

- Compressors at Site A run at 37% utilisation.
- The same asset class at Site B runs at 85%.
- AI flags the gap: "Move X units from Site A to Site B - estimated opportunity value $20,000."
- Operations then factor in freight, standard-deviation buffers (for peak coverage) and decide whether to act.

The asset team agreed to pilot the model over **6 months of utilisation data** to judge the quality of the list.

### 3. Existing data and what is needed

Already in SQL: utilisation rates (calculated and stored monthly) and KPIs (consolidation, site, category, asset class, ROIs).

Missing: one consolidated flat table bringing the fields together. Mehdi confirmed monthly utilisation is stored month-by-month and the table is straightforward.

Fields envisaged for the input table: region, asset class, from-site (site code), to-site, number of units, standard-deviation-adjusted utilisation, average utilisation at source and destination, ROI at each site, opportunity value ($), estimated freight cost.

Sample JSON row shown in the meeting (from `assets/2026-04-09-ai-across-data-models-json-response.png`, with freight cost still to be added):

```json
{
  "Region": "North",
  "AssetClass": "Compressor",
  "FromSite": "Site A",
  "ToSite": "Site B",
  "Units": 2,
  "AvgUtilSource": 34,
  "AvgUtilTarget": 87,
  "ROI": 15,
  "OpportunityValue": 25000
}
```

### 4. Proposed flow (Parminder's diagram)

![Sample architecture](assets/2026-04-09-ai-across-data-models-sample-architecture.png)

1. **SQL source** - consolidated utilisation table ("Opportunity Leads", ~6,000 rows; not raw data).
2. **Integration layer** - Azure Function (Power Automate was the first idea) sends a controlled JSON payload to the model. Raw data never leaves; only curated JSON.
3. **Model** - processes the JSON against controlled criteria and returns summary, rationale, checks and actions.
4. **Output** - structured JSON written back to a SQL "Opportunity Insights" table.
5. **Power BI** - connects to the output table for operations review and decision.

Frequency: weekly or monthly, aligned with the monthly utilisation calculation.

### 5. Architecture recommendations

Hasin described how the **Intelligent** platform handles a similar flow: user prompt, intent extraction, security layer (company/user access check), SQL or Cosmos query generation, result summary, response. It uses multiple agents: one generates SQL with full schema awareness, another interprets output and writes the reply.

For this use case Hasin recommended:

- **Azure AI Foundry agents** rather than Power Automate, so different models can be tested for cost (not locked to OpenAI).
- An **Azure Function** as the tool-calling layer that queries the consolidated table and passes data to the agent.
- The agent returns **structured JSON** matching Parminder's output schema.
- An **ITM-provided API** writes that JSON to the SQL "Opportunity Insights" table.
- Power BI connects to that table.

**Access and security:** the SQL databases are inside a VNET, so direct external connections are not possible. Production access goes through the Function/API layer.

**Granularity:** asset class level is the current business preference, giving operations a manageable list. Parminder will confirm whether individual asset drill-down is needed later.

### 6. Reusable architecture vision

- This utilisation case becomes the first (fleet/asset optimisation) agent.
- The same pattern applies to hire data analysis, pricing optimisation, purchase order analysis and more.
- Agents should plug into the broader Intelligent platform (via MCP or equivalent).
- Anthony confirmed "Intelligent" is the umbrella brand for all multi-agent, multimodal AI capabilities.
- Belal raised **automated notifications** when data updates as a later enhancement.
- Mehdi was reminded to publish Power BI reports into the correct workspaces and follow publishing guidelines.

### 7. Follow-up

Tuesday of the following week at 4:00 PM. Hasin presents a proposed architecture for review before implementation.
