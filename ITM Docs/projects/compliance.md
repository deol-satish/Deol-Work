# Compliance automation: documents and working notes

What documents a compliance pack needs and where each comes from, plus the open Compliance items from the daily agendas. Merged from `Onsite/Compliance_Documents_To_Gather.md` (Jun 2026), `Daily Agenda/Old/Things Remaining` and `Daily Agenda/Old/02102026` (Oct to Nov 2026). The decisions of record live in the Onsite Live repo's `.brain/`.

## Documents to gather, by source

**From Baseplan**
- Service job inspection checklist: annual, quarterly and 500-hour inspections
- Vessel inspection report (PRV, internal, external; job codes `EPVI` / `PRVI`)
- Test and tag (electrical) certificate (job code `TT`)
- Service history listing (single-page PDF: statutories and PM)
- Pre-hire equipment photos (document viewer library; source is the BMA mobility app)

**From SharePoint**
- Insurance certificate / certificate of currency (Finance and Administration)
- Risk assessment (generic library by asset type, with an auto-filled cover page)

**From OEM websites (serial-number lookup)**
- Operator manual (Genie / Terex SmartParts, JLG, JCB, etc.)
- Design registration, where not held in Baseplan or Onsite Live

**From government registries (NSW, QLD, WA)**
- Registration status / roadworthy certificate

**From customer templates (generated, not collected)**
- Customer-specific forms (BHP FRC, Stanmore SMR-ENG-FRM-000003, Thiess TGH-AST-CHK-023, etc.)

**Source not yet confirmed**
- Weed hygiene declaration (currently a manual fill-in form, not stored as a document)

## Open items

- Ask Anthony whether users should always be able to see their own packs.
- Service history: a nil result is reported as "no service records in the last N months" rather than left blank.
- Remove the Lapsed status from the pack list; it does nothing useful now that Archive exists.
- Activity Log available to all users scoped to their branch; admins see all packs and branches.
- Update the instructions for JLG design registration (`https://onlineexpress.jlg.com/service/design-registration-number`).
- JLG lighting towers have no operator manuals; the model number can still find them.
- Use separate model deployments for Compliance and ESG.
- Waiting on Onsite branch relationships: C10, scope pack visibility and edit rights.
- Unclear scope: E4 workflow administration versioning; G2 keep document version history; E3 expose agent configuration rather than embedding it in code (mostly SharePoint; too much configuration is not good, so remove some).
- Tell John that model names mismatch even when they are the same machine (e.g. Genie Z34/22 N).

### Older list (Oct 2026)

- Download per asset from the Compliance library drawer.
- Filter the Compliance library by document type.
- Remove some configuration from Settings; it is too much.
- Branch relationships work is left.
- Bugs reported by Rony.
- Rename permissions to Branch, Asset and Admin.
- Add list / grid titles.
- DevOps: ported items don't match the library grid; Design Registration cards don't match; an unclear icon; mapping not behaving; alignment in the pack builder detail.

## Test identifiers noted

Asset/serial and record numbers jotted down while testing (Oct to Nov 2026): `GS6811-53277`, `Z452511A-41542`, `TZ5010-215`, `B300004917`, `B200048232`; branch `compliance/agent-token-usage`.
