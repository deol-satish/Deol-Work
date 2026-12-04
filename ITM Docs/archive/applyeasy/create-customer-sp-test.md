# ApplyEasy Create-Customer Stored Procedure Test

T-SQL used to test `OnFlow.uspApplyEasyCreateCustomer` in the `ORGOBridge` database with one sample application. From `Misc/AE SP/View Test` (undated, around the ApplyEasy integration work). Phone numbers and email in the sample are replaced with placeholders.

The procedure creates a customer from an ApplyEasy (Apply) credit application: billing and delivery address and contacts, ACN, ABN and credit limit. It returns three OUTPUT values: `@errorMessage`, `@ranSuccessful` and `@customerId`.

```sql
USE [ORGOBridge]
GO
DECLARE @billingName        VARCHAR(500)  = 'MELBOURNE WEST LAUNDRY SERVICES PTY LTD',
        @billingStreetNo    VARCHAR(100)  = '',
        @billingStreetName  VARCHAR(500)  = '2/31 patch circuit, laverton north',
        @billingStreetType  VARCHAR(100)  = '',
        @billingSuburb      VARCHAR(200)  = 'melbourne',
        @billingState       VARCHAR(100)  = 'victoria',
        @billingPostcode    VARCHAR(20)   = '3026',
        @billingCountry     VARCHAR(100)  = 'Australia',
        @billingContact     VARCHAR(500)  = '',
        @billingPhoneW      VARCHAR(50)   = '<phone>',
        @billingMobile      VARCHAR(50)   = '<mobile>',
        @billingEmail       VARCHAR(200)  = '<email>',
        @deliveryName       VARCHAR(500)  = 'MELBOURNE WEST LAUNDRY SERVICES PTY LTD',
        @deliveryStreetNo   VARCHAR(100)  = '',
        @deliveryStreetName VARCHAR(500)  = '2/31 patch circuit, laverton north',
        @deliveryStreetType VARCHAR(100)  = '',
        @deliverySuburb     VARCHAR(200)  = 'melbourne',
        @deliveryState      VARCHAR(100)  = 'victoria',
        @deliveryPostcode   VARCHAR(20)   = '3026',
        @deliveryCountry    VARCHAR(100)  = 'Australia',
        @deliveryContact    VARCHAR(500)  = '',
        @deliveryPhone      VARCHAR(50)   = '<mobile>',
        @ACNO               VARCHAR(50)   = '685801183',
        @ABN                VARCHAR(50)   = '69685801183',
        @CreditLimit        DECIMAL(18,2) = 4000.00,
        @errorMessage       NVARCHAR(MAX) = NULL,
        @ranSuccessful      BIT           = NULL,
        @customerId         INT           = NULL;

EXEC OnFlow.uspApplyEasyCreateCustomer
    @billingName, @billingStreetNo, @billingStreetName, @billingStreetType,
    @billingSuburb, @billingState, @billingPostcode, @billingCountry,
    @billingContact, @billingPhoneW, @billingMobile, @billingEmail,
    @deliveryName, @deliveryStreetNo, @deliveryStreetName, @deliveryStreetType,
    @deliverySuburb, @deliveryState, @deliveryPostcode, @deliveryCountry,
    @deliveryContact, @deliveryPhone,
    @ACNO, @ABN, @CreditLimit,
    @errorMessage OUTPUT, @ranSuccessful OUTPUT, @customerId OUTPUT;

SELECT @errorMessage AS errorMessage, @ranSuccessful AS ranSuccessful, @customerId AS customerId;
GO
```

Notes:

- Parameters are positional, so the order must match the procedure signature exactly.
- The sample puts the whole street address in `StreetName` and the city in `Suburb`, as the ApplyEasy form delivers it; the street number and type fields stay empty.
- Running it creates a real customer in the target environment. Run it against a test copy, or inside `BEGIN TRAN ... ROLLBACK`.
