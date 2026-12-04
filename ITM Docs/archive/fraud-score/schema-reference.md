# Fraud score: table reference

Column reference for the tables and table-valued input the fraud-score procedures read. Archived: the fraud-score work is no longer in use. The column layout was recorded from ORGOUATRepl in 2025 and may have changed since.

## Table: `@NewLines`

| Column Name           | Data Type       | Nullable | Default         | Description                                             |
| --------------------- | --------------- | -------- | --------------- | ------------------------------------------------------- |
| **Id**                | `int`           | No       | `IDENTITY(1,1)` | Unique identifier for the item record                   |
| **GlCode**            | `nvarchar(50)`  | Yes      | `NULL`          | General Ledger code for the item                        |
| **SupplierCode**      | `nvarchar(50)`  | Yes      | `NULL`          | Code identifying the supplier                           |
| **CreatedByUserName** | `nvarchar(100)` | Yes      | `NULL`          | Username of the person who created the purchase request |
| **Quantity**          | `int`           | Yes      | `0`             | Quantity of the item requested                          |
| **TotalAmount**       | `decimal(18,2)` | Yes      | `0.00`          | Total monetary value for the item line                  |

### Example Insert

```sql
INSERT INTO @NewLines
(LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES
(882364149, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 49500);
```

---

## Table: `dbo.v_PO_Risk_Baseline`

| Column Name      | Data Type       | Description                       | Example Value       |
| ---------------- | --------------- | --------------------------------- | ------------------- |
| **GL_Code**      | `nvarchar(35)`  | General Ledger Code               | `100.1431.60408.00` |
| **Supplier**     | `nvarchar(50)`  | Supplier Code                     | `1800B001`          |
| **AvgLineTotal** | `decimal(18,6)` | Average Line Total                | `49500.000000`      |
| **StdevLine**    | `decimal(18,6)` | Standard Deviation of Line Totals | `1561.249499`       |
| **Total**        | `int`           | Total Transactions                | `9`                 |
| **TxnLast30d**   | `decimal(18,2)` | Transactions in Last 30 Days      | `47000.00`          |
| **MinLineTotal** | `decimal(18,2)` | Minimum Line Total                | `47000.00`          |
| **MaxLineTotal** | `decimal(18,2)` | Maximum Line Total                | `52000.00`          |

---

## Table: `ORGOUATRepl.dbo.PO_Orders`

| Column Name                        | Data Type        | Nullable | Description                    |
| ---------------------------------- | ---------------- | -------- | ------------------------------ |
| **PO_Number**                      | `int`            | No       | Purchase Order Number          |
| **Supplier**                       | `nvarchar(50)`   | No       | Supplier Name or Code          |
| **Faxdir**                         | `int`            | No       | Fax Direction                  |
| **Status**                         | `nvarchar(50)`   | No       | Purchase Order Status          |
| **PO_Date**                        | `nvarchar(50)`   | No       | Purchase Order Date            |
| **PO_ETA**                         | `nvarchar(50)`   | No       | Estimated Time of Arrival      |
| **fld_Count**                      | `int`            | No       | Field Count                    |
| **Memo**                           | `nvarchar(1150)` | No       | Additional Notes               |
| **Delivery_Address**               | `nvarchar(150)`  | No       | Delivery Address               |
| **Ordered_By**                     | `nvarchar(50)`   | No       | Ordered By (User)              |
| **Order_Ref**                      | `nvarchar(50)`   | No       | Order Reference                |
| **BranchCode**                     | `int`            | No       | Branch Code                    |
| **Authorized_By**                  | `nvarchar(50)`   | No       | Authorized By                  |
| **Authorized_To**                  | `float`          | No       | Authorized To (Limit)          |
| **Login_by**                       | `nvarchar(50)`   | No       | Logged By                      |
| **Limit_To**                       | `nvarchar(50)`   | No       | Limit To (User/Role)           |
| **PeriodNo**                       | `nvarchar(50)`   | No       | Period Number                  |
| **RequestBy**                      | `nvarchar(50)`   | No       | Requested By                   |
| **Printed**                        | `int`            | No       | Print Status                   |
| **Warehouse**                      | `int`            | No       | Warehouse ID                   |
| **POType**                         | `nvarchar(50)`   | No       | Purchase Order Type            |
| **DateConfirmed**                  | `nvarchar(50)`   | No       | Date Confirmed                 |
| **UserConfirmed**                  | `nvarchar(50)`   | No       | User Who Confirmed             |
| **DateCancelled**                  | `nvarchar(50)`   | No       | Date Cancelled                 |
| **UserCancelled**                  | `nvarchar(50)`   | No       | User Who Cancelled             |
| **DateCompleted**                  | `nvarchar(50)`   | No       | Date Completed                 |
| **UserCompleted**                  | `nvarchar(50)`   | No       | User Who Completed             |
| **UserCreated**                    | `nvarchar(50)`   | No       | User Who Created               |
| **DateCreated**                    | `nvarchar(50)`   | No       | Date Created                   |
| **SuppName**                       | `nvarchar(100)`  | No       | Supplier Name                  |
| **AccountNo**                      | `nvarchar(50)`   | No       | Account Number                 |
| **RFQ_IDLink**                     | `nvarchar(50)`   | No       | Request for Quote Link         |
| **OverseasPO**                     | `int`            | No       | Overseas Purchase Order Flag   |
| **Vessel**                         | `nvarchar(50)`   | No       | Vessel Name                    |
| **Dock_Date**                      | `nvarchar(50)`   | No       | Dock Date                      |
| **Bill_of_Lading**                 | `nvarchar(50)`   | No       | Bill of Lading Number          |
| **Container**                      | `nvarchar(50)`   | No       | Container Number               |
| **Shipment_Ref**                   | `nvarchar(50)`   | No       | Shipment Reference             |
| **Delivery_Method**                | `nvarchar(50)`   | No       | Delivery Method                |
| **Fully_Received**                 | `int`            | No       | Fully Received Flag            |
| **Fully_Invoiced**                 | `int`            | No       | Fully Invoiced Flag            |
| **Manually_Completed**             | `int`            | No       | Manually Completed Flag        |
| **SupplierReference**              | `nvarchar(50)`   | No       | Supplier Reference             |
| **SupplierPromisedDate**           | `nvarchar(50)`   | No       | Promised Delivery Date         |
| **SupplierActualDeliveryDate**     | `nvarchar(50)`   | No       | Actual Delivery Date           |
| **Template**                       | `int`            | No       | Template Flag                  |
| **ID**                             | `int`            | No       | Primary Key                    |
| **Row_Version**                    | `nvarchar(50)`   | No       | Row Version                    |
| **CRD_Master_ID**                  | `int`            | No       | Credit Master ID               |
| **Ordered_By_User_ID**             | `int`            | No       | Ordered By User ID             |
| **Confirmed_By_User_ID**           | `nvarchar(50)`   | No       | Confirmed By User ID           |
| **Cancelled_By_User_ID**           | `nvarchar(50)`   | No       | Cancelled By User ID           |
| **Completed_By_User_ID**           | `nvarchar(50)`   | No       | Completed By User ID           |
| **Created_By_User_ID**             | `int`            | No       | Created By User ID             |
| **FLEET_Branch_ID**                | `int`            | No       | Fleet Branch ID                |
| **STK_WHOUSE_ID**                  | `int`            | No       | Stock Warehouse ID             |
| **PO_OrderTypes_ID**               | `int`            | No       | PO Order Type ID               |
| **PO_StatusTypes_ID**              | `int`            | No       | PO Status Type ID              |
| **CRD_Payment_Term_ID**            | `nvarchar(50)`   | No       | Payment Term ID                |
| **Sys_Data_Sources_ID**            | `int`            | No       | Data Source ID                 |
| **CRD_Master_Purchase_Point_ID**   | `nvarchar(50)`   | No       | Purchase Point ID              |
| **Contact_ID**                     | `nvarchar(50)`   | No       | Contact ID                     |
| **Exchange_Rate**                  | `int`            | No       | Exchange Rate                  |
| **Settlement_CRD_Payment_Term_ID** | `nvarchar(50)`   | No       | Settlement Payment Term ID     |
| **Settlement_Discount_Pct**        | `nvarchar(50)`   | No       | Settlement Discount Percentage |
| **Internal_Notes**                 | `nvarchar(250)`  | No       | Internal Notes                 |
| **ConfirmRequested**               | `int`            | No       | Confirmation Requested Flag    |

---

## Table: `ORGOUATRepl.dbo.PO_OrderDetails`

| Column Name                        | Data Type       | Nullable | Description                    |
| ---------------------------------- | --------------- | -------- | ------------------------------ |
| **PO_Number**                      | `int`           | No       | Purchase Order Number          |
| **PO_Line**                        | `smallint`      | No       | Line Number within the PO      |
| **Line_Type**                      | `varchar(1)`    | Yes      | Line Type Indicator            |
| **Item_GL_Code**                   | `varchar(25)`   | Yes      | Item GL Code                   |
| **Sup_Item**                       | `varchar(50)`   | Yes      | Supplier Item Code             |
| **Description**                    | `varchar(255)`  | Yes      | Line Description               |
| **Qty_Ord**                        | `float`         | Yes      | Quantity Ordered               |
| **Unit**                           | `varchar(25)`   | Yes      | Unit of Measurement            |
| **Unit_Cost**                      | `money`         | Yes      | Cost per Unit                  |
| **Line_Status**                    | `varchar(10)`   | Yes      | Line Status                    |
| **Qty_Received**                   | `float`         | Yes      | Quantity Received              |
| **Qty_Invoiced**                   | `float`         | Yes      | Quantity Invoiced              |
| **Tax\_**                          | `real`          | Yes      | Tax Percentage                 |
| **Disc\_**                         | `real`          | Yes      | Discount Percentage            |
| **Major_Code**                     | `varchar(3)`    | Yes      | Major Account Code             |
| **Minor_Code**                     | `varchar(4)`    | Yes      | Minor Account Code             |
| **Account_Code**                   | `varchar(8)`    | Yes      | Account Code                   |
| **SubAccount_Code**                | `varchar(20)`   | Yes      | Subaccount Code                |
| **GL_Code**                        | `varchar(35)`   | Yes      | General Ledger Code            |
| **JobNo**                          | `varchar(21)`   | Yes      | Job Number                     |
| **Selected**                       | `bit`           | No       | Selection Flag                 |
| **GST_code**                       | `varchar(10)`   | Yes      | GST Code                       |
| **GST_value**                      | `money`         | Yes      | GST Value                      |
| **Line_Total**                     | `money`         | Yes      | Line Total                     |
| **PriceIncl**                      | `money`         | Yes      | Price Inclusive                |
| **Serial_No**                      | `varchar(40)`   | Yes      | Serial Number                  |
| **PO_ETA**                         | `datetime`      | Yes      | Expected Arrival               |
| **CapexType**                      | `varchar(20)`   | Yes      | Capex Type                     |
| **EquipmentType**                  | `varchar(20)`   | Yes      | Equipment Type                 |
| **CapexBranch**                    | `varchar(20)`   | Yes      | Capex Branch                   |
| **Account_Description**            | `nvarchar(100)` | Yes      | Account Description            |
| **RFQ_IDLink**                     | `int`           | Yes      | RFQ ID Link                    |
| **RFQLine_NoLink**                 | `smallint`      | Yes      | RFQ Line Link                  |
| **Foreign_Currency**               | `money`         | Yes      | Foreign Currency Amount        |
| **Line_Total_Foreign_Currency**    | `money`         | Yes      | Line Total in Foreign Currency |
| **PDID**                           | `int`           | Yes      | PD Identifier                  |
| **SQ_QuoteID**                     | `int`           | Yes      | SQ Quote ID                    |
| **SQ_RevisionNo**                  | `int`           | Yes      | SQ Revision Number             |
| **SQ_Line_No**                     | `int`           | Yes      | SQ Line Number                 |
| **Order_No**                       | `int`           | Yes      | Order Number                   |
| **Line_No**                        | `int`           | Yes      | Line Number                    |
| **PartsIssueNo**                   | `int`           | Yes      | Parts Issue Number             |
| **Fleet_No**                       | `varchar(50)`   | Yes      | Fleet Number                   |
| **JobCostNo**                      | `int`           | Yes      | Job Cost Number                |
| **Quote_Line_No**                  | `int`           | Yes      | Quote Line Number              |
| **HireNo**                         | `int`           | Yes      | Hire Number                    |
| **HireLineNo**                     | `smallint`      | Yes      | Hire Line Number               |
| **SublineType**                    | `varchar(10)`   | Yes      | Subline Type                   |
| **Property_ID**                    | `int`           | Yes      | Property ID                    |
| **Outgoings_ID**                   | `varchar(50)`   | Yes      | Outgoings ID                   |
| **CapexNumber**                    | `varchar(25)`   | Yes      | Capex Number                   |
| **UOM_Code**                       | `varchar(15)`   | Yes      | Unit of Measure Code           |
| **Factor**                         | `int`           | Yes      | Conversion Factor              |
| **Qty_Selected**                   | `numeric(12,2)` | Yes      | Selected Quantity              |
| **SXSurchargePercen**              | `real`          | Yes      | Surcharge Percentage           |
| **Qty_temp**                       | `int`           | Yes      | Temporary Quantity             |
| **ManufactureDate**                | `datetime`      | Yes      | Manufacture Date               |
| **ID**                             | `int`           | No       | Primary Key                    |
| **Row_Version**                    | `timestamp`     | No       | Row Version                    |
| **STK_UOM_ID**                     | `int`           | Yes      | Stock UOM ID                   |
| **FLEET_FleetMaster_ID**           | `int`           | Yes      | Fleet Master ID                |
| **STK_Tax_ID**                     | `int`           | Yes      | Tax ID                         |
| **PO_Order_ID**                    | `int`           | No       | Related PO Order ID            |
| **PO_LineTypeValue_ID**            | `int`           | Yes      | Line Type Value ID             |
| **RFQ_Detail_ID**                  | `int`           | Yes      | RFQ Detail ID                  |
| **HIRE_HireDet_ID**                | `int`           | Yes      | Hire Detail ID                 |
| **GL_Major_ID**                    | `int`           | Yes      | GL Major ID                    |
| **GL_Minor_ID**                    | `int`           | Yes      | GL Minor ID                    |
| **GL_Chart_ID**                    | `int`           | Yes      | GL Chart ID                    |
| **GL_SubChart_ID**                 | `int`           | Yes      | GL Subchart ID                 |
| **RFQ_Allocation_ID**              | `int`           | Yes      | RFQ Allocation ID              |
| **Revised_Line_Total**             | `money`         | Yes      | Revised Line Total             |
| **Fleet_Job_JobMaster_ID**         | `int`           | Yes      | Fleet Job Master ID            |
| **Revised_Line_Total_Exclusive**   | `money`         | Yes      | Revised Line Total (Exclusive) |
| **Foreign_Currency_Tax_Amount**    | `money`         | Yes      | Tax Amount in Foreign Currency |
| **PO_Processing_Sequence_Type_ID** | `int`           | Yes      | PO Processing Sequence Type    |
| **Apply_Settlement_Discount**      | `bit`           | No       | Settlement Discount Flag       |
