USE NexoraDB;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    -- Check Starter Plan
    IF NOT EXISTS (
        SELECT 1 FROM PricingPlans
        WHERE Id = 5 AND PlanName = 'Starter Plan'
    )
        THROW 50002, 'Starter Plan with ID 5 not found.', 1;

    -- Check whether ID 1 is available
    IF EXISTS (
        SELECT 1 FROM PricingPlans WHERE Id = 1
    )
        THROW 50001, 'ID 1 already exists. Cannot continue.', 1;

    -- Insert Starter Plan with ID 1
    SET IDENTITY_INSERT PricingPlans ON;

    INSERT INTO PricingPlans
    (
        Id, PlanName, Description, Price,
        BillingCycle, Features, IsPopular,
        IsActive, CreatedAt
    )
    SELECT
        1, PlanName, Description, Price,
        BillingCycle, Features, IsPopular,
        IsActive, CreatedAt
    FROM PricingPlans
    WHERE Id = 5;

    SET IDENTITY_INSERT PricingPlans OFF;

    -- Delete old ID 5
    DELETE FROM PricingPlans
    WHERE Id = 5;

    COMMIT TRANSACTION;

    -- Verify final IDs
    SELECT Id, PlanName, Price
    FROM PricingPlans
    ORDER BY Id;

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    BEGIN TRY
        SET IDENTITY_INSERT PricingPlans OFF;
    END TRY
    BEGIN CATCH
    END CATCH;

    THROW;
END CATCH;
GO