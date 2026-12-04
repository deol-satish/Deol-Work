USE [onsitelive-db-dev];
GO

/****** Object:  Table [dbo].[PO_Stats_Baseline]    ******/
-- This table stores precomputed statistics from v_TestViewPOStats
-- to improve performance of the fraud detection stored procedure

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

-- Drop table if exists (use with caution in production)
-- IF OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NOT NULL
--     DROP TABLE dbo.PO_Stats_Baseline;
-- GO

-- Create the baseline statistics table
IF OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PO_Stats_Baseline]
    (
        [GL_Code]              NVARCHAR(50) NOT NULL,
        [Supplier]             NVARCHAR(100) NOT NULL,
        [TxnCount]             BIGINT NOT NULL,
        [TotalSpend]           MONEY NULL,
        [AvgLineTotal]         MONEY NULL,
        [Median_LineTotal]     MONEY NULL,
        [MAD_LineTotal]        DECIMAL(19,4) NULL,
        [StdevLineTotal]       DECIMAL(19,4) NULL,
        [LastUpdated]          DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        
        -- Composite primary key
        CONSTRAINT [PK_PO_Stats_Baseline] PRIMARY KEY CLUSTERED 
        (
            [GL_Code] ASC,
            [Supplier] ASC
        )
    );
    
    -- Create non-clustered index for better lookup performance
    CREATE NONCLUSTERED INDEX [IX_PO_Stats_Baseline_GL_Supplier] 
    ON [dbo].[PO_Stats_Baseline] 
    (
        [GL_Code] ASC,
        [Supplier] ASC
    )
    INCLUDE ([AvgLineTotal], [StdevLineTotal], [Median_LineTotal], [MAD_LineTotal]);
    
    PRINT 'Table [dbo].[PO_Stats_Baseline] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [dbo].[PO_Stats_Baseline] already exists.';
END
GO

