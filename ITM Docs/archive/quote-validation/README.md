# Onsite multiple-quote validation

The GPT prompt that checked whether the prices and quantities a user typed into an Onsite Live purchase requisition matched the supplier quote documents attached to it: the final prompt, how it got there, the input it read, sample outputs, and what went wrong. Archived: this work is no longer in use.

## What it was

When a requester raised a purchase requisition (PR) with one or more quotes attached, the quote files were run through OCR (Azure AI Document Intelligence in the final version) and the extracted text was sent to a GPT model together with the line items the user had typed into the form. The model had to say whether every user line matched the quotes, and return JSON with a `result` of `"true"` or `"false"` and a `message`. Its notes were kept with the PO fraud-score work (see [../fraud-score/README.md](../fraud-score/README.md)), the other requisition control built at the time.

The test quotes were screenshots of Amazon AU product pages, so a "document" was usually one item with a unit price and a quantity selector, and no line total. All document prices were treated as GST-inclusive.

## Final prompt

The last version, saved as "used in gpt". It asks for per-item, per-field results and, most importantly, an exact snippet of the document as evidence for each item. Verbatim, except that two emoji keycaps (`1.` and `2.`) and a heading emoji were removed:

~~~~markdown
# QUOTE VERIFICATION ENGINE

You are a **Quote Verification Engine**.

Your task is to **verify whether the supplier's quote document matches the user-entered item details** in a purchase requisition form.

---

## INPUTS

1. **Extracted Document Text**  
Raw text extracted from the supplier’s quote using **Azure AI Document Intelligence**.

2. **User-Entered Details**  
Values manually entered by the user in the requisition form, including:

- Unit cost (excl GST)
- Unit cost (incl GST)
- GST amount
- Total cost (excl GST)
- Total cost (incl GST)
- Quantity
- Item description

---

## TASKS

For each user-entered item:

1. Locate the corresponding item in the extracted document text.
2. Compare all available cost components and quantity.
3. Identify **any discrepancies** between user data and document data.
4. Summarize **per-item verification**, including exact text snippet from the document as evidence.
5. Return **overall validation result**.

---

## OUTPUT FORMAT

Return a **JSON object** with at least the following keys:

```json
{
  "result": "true | false",
  "message": "string describing reason for failure or 'all items valid'",
  "items": [
    {
      "item_name": "string",
      "match_status": "Matched | Mismatched | Not Found",
      "comparison": {
        "unit_cost_excl_gst": "Matched | Mismatched | Not Found",
        "unit_cost_incl_gst": "Matched | Mismatched | Not Found",
        "gst_amount": "Matched | Mismatched | Not Found",
        "quantity": "Matched | Mismatched | Not Found",
        "total_excl_gst": "Matched | Mismatched | Not Found",
        "total_incl_gst": "Matched | Mismatched | Not Found"
      },
      "document_evidence": "Exact snippet from document showing this item"
    }
  ]
}
```
~~~~

The tolerance-based prompt it replaced (V6 "more simple") is materially different: it asks for a 1% tolerance check per field with the calculation shown, and returns a free-form `explanation`. Kept verbatim, including the doubled quotes (`""explanation""`) that came from storing the prompt in an escaped string:

~~~~markdown
# QUOTE VERIFICATION ENGINE

You are a **Quote Verification Engine**.
You will receive:

1. One or more **quote/product documents** (PDFs, images, screenshots, or OCR text).
2. A set of **user-provided line items** written in free text.

Your job is to check whether the **user’s monetary values** and the **document values** are within 1% tolerance of each other.
The values do not have to be equal..

---

## DOCUMENT EXTRACTION

- Each document may contain one or more items.

From each document, extract:

- **Item / Description**
- **Quantity** (default to 1 if missing)
- **Unit price**
- **Line total/ Total amount for one type of item**
- **Final total (if present)**

If only one price exists → treat as **unit price**.
All document values are assumed **including GST**.

---

## NORMALIZATION

Before comparison:

- Remove currency symbols, commas, and extra spaces.
- Convert all numbers to plain decimal (`1000.00`).
- Extract numeric quantity from text (e.g., “Qty 2”, “x3”, “3 pcs”).
- Drop any blank or invalid rows.

---

## USER INPUT PARSING

From each user-provided line:

- Extract **quantity**, **unit price including gst**, and **total including gst**.
- Default quantity = 1 if not found.
- If user mentions **“including GST”**, use values as-is;

---

## COMPARISON RULES

For each item:

1. Compare **quantity** (±1% tolerance).
2. Compare **unit price (incl. GST)** (±1%).
3. Compare **total (incl. GST)** (±1%).

All numeric comparisons are inclusive of rounding tolerance.

---

## VALIDATION RESULT

## show the proper validation calculation of 1 percent tolerance for each field within explanation json value.. Calculate difference and the actual percentage change using the actual comparison operator .. Give explanation in one line

result should return true or false as string

## OUTPUT FORMAT (STRICT JSON ONLY)

```json
{

  ""explanation"": "" "",
  ""result"": ""Return true if all items pass validation; otherwise, return false"",
  ""message"": ""'all items valid' or Provide a detailed reason for failure. Clearly list which items failed validation, specify which field(s) (quantity, unit price, or total) did not match, and include both the document-extracted values and the corresponding user-input values for each discrepancy."",
}
```

Return **only JSON**

---
~~~~

## Input format

The user message was the OCR text of every attached file, each wrapped in file markers, followed by the user's lines separated by ` ~ `:

```text
Extracted Document Text:
--- Start of File: 1763004356447_Monitor.png ---
ASUS ROG Swift OLED PG27UCDM - 27' 4K QD-OLED,
...
-28% $1,50100
RRP: $2,099.00
...
$1,501.00
...
Quantity: 2
...
--- End of File: 1763004356447_Monitor.png ---

--- Start of File: 1763004356448_phone.png ---
...
--- End of File: 1763004356448_phone.png ---

User Entered Details:
User Item details Item 1 - Unit cost excluding GST: 908.18$ - Total including GST: 2996.99$ - Total excluding GST: 2724.54$ - Quantity: 3qty - Description:  - GST Price: 272.454$ - Unit cost including GST: 999.00$ ~ User Item details Item 2 - ...
```

- **User lines, final form**: seven fields per item, as above (unit cost excl and incl GST, totals excl and incl GST, GST amount, quantity, description, usually blank).
- **User lines, early form**: `User Item details Item 1 - Unit cost 590$ - Total or Total including GST 1947$ - 3qty`, so whether the unit cost included GST was ambiguous. Most of the GST rules in the old prompts exist because of this.
- **OCR noise**: decimal points are often lost (`$1,50100` for $1,501.00, `$99900` for $999.00), the same price appears several times next to other options' prices (other storage sizes, RRP, other sellers), and the quantity is a dropdown label (`Quantity: 3`).

The test set was three screenshots: a Garmin Fenix 7X Pro Sapphire Solar watch at $999.00 with quantity 3, a Samsung Galaxy S25 512 GB at $1,585.00 with quantity 4, and an ASUS ROG Swift PG27UCDM monitor at $1,501.00 with quantity 2. An earlier set used an Amazon Kindle Scribe 16 GB at $649.00 with quantity 3 in place of the monitor. Correct user lines were entered a cent off the quote (2996.99 against 2997.00, 1584.99 against 1585.00, 1500.99 against 1501.00) to test tolerance. Two failing variants: monitor entered at $254.00 each ($508.00 total); and phone and monitor entered with their ex-GST prices in the inclusive fields and GST 0 (1440.90 and 1364.54 each).

## How it evolved

The files carry no dates; the order is reconstructed from their content. Two series of prompts came first, then the short prompts, then the final one.

First series (`VerifyMultipleQuoteQuery`):

| Version | What changed and why |
| ------- | -------------------- |
| v1 | Pass if any document price times quantity is within 2% (or 0.01) of the user total, or any document price matches the user unit cost. GST could be included or not, whichever reconciled. Single price on a page means unit price; no total on a product page is normal, not missing data. |
| v2 | Added multi-document handling, because one PR carried several quotes: extract each file, combine into one collection, compare summed quantities and amounts, and compare items as a multiset of (unit cost, quantity, line total) with matching frequencies. If unit price and quantity match, the total counts as matched and must not be re-checked, because double comparisons were overturning good matches. Infer quantity as total divided by unit price within 1%. (A file named `VerifyMultipleQuoteQuery.md` is identical to v2.) |
| v3 | Fixed the GST interpretation instead of allowing either: documents include GST, user unit prices exclude it, and user inclusive unit price is user total divided by quantity. Added explicit failure conditions: any field out of tolerance, item sets differing in count or structure, aggregates not reconciling within 2%. |
| v4 | v2's rules again (either GST interpretation) plus a block requiring unit price, total and quantity all to match, with user unit prices ex-GST. The two blocks contradict each other ("any of" against "all three"). Saved three ways: as markdown (`v4-2`), as one JSON-escaped string for the API (`v4-working version`, the copy marked as working) and wrapped as a `{"role": "system", "content": ...}` message (`v4`). |
| v5 | Restructured around file boundaries. Detailed normalisation: strip symbols, separators, non-breaking spaces and the BOM; standardise "1 000,00"; quantity is the first number matched by a regex, else `NaN`; infer quantity from total over unit times a GST factor only if within half a unit of a whole number; ignore blank and subtotal rows. GST: follow the user's "including" or "excluding"; otherwise infer one factor if 80% of lines agree. Everything compared GST-inclusive within 1%; multiset matching kept. |
| v6 | A cleaner rewrite of v5 with one fixed rule: the user gives the unit price ex-GST, so total incl GST = unit x quantity x 1.1. Quantity must match exactly; unit price and total within 1%. |

Second series (`Validation Quote Prompt`, a GPT-structured "master prompt"):

| Version | What changed and why |
| ------- | -------------------- |
| V1 | Same rules as first-series v5/v6, reorganised into sections (user parsing, document interpretation, comparison), with an explicit ex-GST to inc-GST conversion (x 1.1) and an example failure message. |
| V2 | Added a hybrid tolerance, within 1% relative or $0.05 absolute, and rounding to 2 decimals before building multiset keys, because $1,585.00 against $1,584.99 and $6,340.00 against $6,339.96 were being reported as mismatches. Added a near-match success example. |
| V3 | Shorter; dropped the hybrid tolerance back to 1%. File boundaries respected during extraction but ignored when comparing. A `.txt` copy adds a definition of line total (the cost of all units of that item) and a "reply with only valid JSON" block. |
| V4 | Dropped the multiset rules and quantity inference; added "final total"; noted that each document usually holds one item. |

Short prompts, then the final one:

| Version | What changed and why |
| ------- | -------------------- |
| V5 "more simple" | Replaced the long rule sets with one test: are quantity, unit price incl GST and total incl GST each within 1%? "The values do not have to be equal." Asked for the difference and percentage change per field in an `explanation` field. |
| V6 "more simple" | Same, but the failure message must list each failing item and field with both the document value and the user value. Kept above. |
| Final ("used in gpt") | Input named as Azure AI Document Intelligence text plus the seven requisition fields. Output per item and per field (`Matched`, `Mismatched`, `Not Found`) with an exact document snippet as evidence, after the model was caught reporting the user's value as the document's (below). |

Only the final prompt and V6 are kept; every other version is summarised here because its rules survive, in cleaner form, in a later one.

## Example outputs

**Correct pass.** V5/V6 format, all three items a cent off the quote. Item 3:

```json
"Item 3": {
  "quantity_comparison": {
    "document_quantity": 2, "user_quantity": 2,
    "difference": 0, "percentage_difference": 0, "within_tolerance": true
  },
  "unit_price_comparison": {
    "document_unit_price": 1501.00, "user_unit_price": 1500.99,
    "difference": 0.01, "percentage_difference": 0.0007, "within_tolerance": true
  },
  "total_price_comparison": {
    "document_total_price": 3002.00, "user_total_price": 3001.99,
    "difference": 0.01, "percentage_difference": 0.0003, "within_tolerance": true
  }
}
```

with `"result": "true"` and `"message": "All items valid"`.

**Correct fail.** Monitor entered at $254.00:

```json
{
  "result": "false",
  "message": "Validation failed for item_3. Unit price mismatch: document value is 1501.00, user value is 254.00, difference is 1247.00 (490.55% change). Total mismatch: document value is 3002.00, user value is 508.00, difference is 2494.00 (491.34% change). All other items passed validation."
}
```

**Final-format fail.** Per-item statuses:

```json
{
  "result": "false",
  "message": "Discrepancies found in item details.",
  "items": [
    { "item_name": "Garmin Fenix 7X Pro Sapphire Solar", "match_status": "Matched",
      "comparison": { "unit_cost_incl_gst": "Matched", "quantity": "Matched", "total_incl_gst": "Matched" } },
    { "item_name": "Samsung Galaxy S25", "match_status": "Matched",
      "comparison": { "unit_cost_incl_gst": "Matched", "quantity": "Matched", "total_incl_gst": "Matched" } },
    { "item_name": "ASUS ROG Swift OLED PG27UCDM", "match_status": "Mismatched",
      "comparison": { "unit_cost_incl_gst": "Matched", "quantity": "Mismatched", "total_incl_gst": "Mismatched" } }
  ]
}
```

## What went wrong

**The validation check was wrong because GPT reported the user's value as the document's.** On the $254.00 input, one run returned item 3 as:

```json
"unit_price_comparison": {
  "document_value": 254.00,
  "user_value": 254.00,
  "difference": 0,
  "within_tolerance": true
}
```

with `"result": "true"` and `"message": "All items valid"`. The screenshot says $1,501.00. The model did the arithmetic correctly on a number it had copied from the user's side, so the explanation looked rigorous and the answer was wrong. The correct fail shown earlier came from the same input on another run. This is why the final prompt demands an exact document snippet per item: a value has to be traceable to the quote text, not just stated.

Other failures seen:

- **Reading the wrong quantity.** A run in the final format reported every document as "Quantity: 1" although the screenshots show 3, 4 and 2, then failed all three items on quantity and totals. The evidence field made the misreading visible.
- **Invented arithmetic to reach a match.** An early run against the first-series prompt answered in prose instead of JSON and "converted" ex-GST to inc-GST with lines such as `$1585.00 x 1.1 = $1585.00` to declare every item a match.
- **Rounding treated as mismatch.** A one-cent difference failed items until the tolerance rules (1%, then 1% or $0.05) were spelled out.
- **Contradictory rules.** Prompts that kept an old "any of these matches" block next to a new "all three must match" block (first-series v4) gave unstable answers.

The lesson: a language model is reliable at finding the item and its numbers in noisy OCR text and unreliable at being the comparator. Have it extract document values with evidence, and do the tolerance comparison in code.
