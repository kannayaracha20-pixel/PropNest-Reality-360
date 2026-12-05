@IsTest
private class OpportunityTriggerHandlerTest {
    @TestSetup
    static void setupData() {
        Project__c proj = TestDataFactory.createProject('Trigger Guard Residency', 'RERA-TG-01', 'Ready to Move', true);
        List<Unit__c> units = new List<Unit__c>();
        for (Integer i = 0; i < 205; i++) {
            units.add(TestDataFactory.createUnit(proj.Id, 'TG-' + String.valueOf(i).leftPad(3, '0'), 'Road', 1000, false));
        }
        insert units;
        insert new Account(Name = 'Trigger Guard Buyer');
    }

    @IsTest
    static void testPositiveBookingAndDoubleBookingGuard() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Unit__c unit = [SELECT Id FROM Unit__c WHERE Unit_Code__c = 'TG-000' LIMIT 1];

        Opportunity opp1 = new Opportunity(Name = 'Booking Deal 1', AccountId = acc.Id, StageName = 'Booking', CloseDate = Date.today().addDays(10), Unit__c = unit.Id);
        insert opp1;

        Opportunity savedOpp1 = [SELECT Final_Price__c FROM Opportunity WHERE Id = :opp1.Id];
        Assert.areEqual(6000000.00, savedOpp1.Final_Price__c, 'Trigger must populate Final_Price__c from PricingEngine');
        OpportunityTriggerHandler.resetRecursionGuard();
        delete opp1;
        OpportunityTriggerHandler.resetRecursionGuard();
        undelete opp1;

        // Same-batch double booking must fail
        Opportunity batchA = new Opportunity(Name = 'Batch A', AccountId = acc.Id, StageName = 'Booking', CloseDate = Date.today().addDays(10), Unit__c = [SELECT Id FROM Unit__c WHERE Unit_Code__c = 'TG-001' LIMIT 1].Id);
        Opportunity batchB = new Opportunity(Name = 'Batch B', AccountId = acc.Id, StageName = 'Agreement', CloseDate = Date.today().addDays(10), Unit__c = batchA.Unit__c);
        Database.SaveResult[] batchResults = Database.insert(new List<Opportunity>{ batchA, batchB }, false);
        Assert.isTrue(batchResults[0].isSuccess(), 'First deal in batch should succeed');
        Assert.isFalse(batchResults[1].isSuccess(), 'Second deal on same unit in same batch must be blocked');
        Assert.isTrue(batchResults[1].getErrors()[0].getMessage().contains('Unit is already booked on'), 'Expected double-booking error message');

        // Cross-transaction double booking must fail
        Test.startTest();
        Opportunity opp2 = new Opportunity(Name = 'Duplicate Deal 2', AccountId = acc.Id, StageName = 'Booking', CloseDate = Date.today().addDays(15), Unit__c = unit.Id);
        Database.SaveResult sr = Database.insert(opp2, false);
        Test.stopTest();
        Assert.isFalse(sr.isSuccess(), 'Second open opportunity at Booking on same unit must fail');
    }
    @IsTest
    static void testBulk200AndBypassAndRunAs() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        List<Unit__c> units = [SELECT Id FROM Unit__c WHERE Unit_Code__c LIKE 'TG-%' ORDER BY Unit_Code__c ASC LIMIT 200];

        List<Opportunity> bulkOpps = new List<Opportunity>();
        for (Integer i = 0; i < 200; i++) {
            bulkOpps.add(new Opportunity(Name = 'Bulk Opp ' + i, AccountId = acc.Id, StageName = 'Qualification', CloseDate = Date.today().addDays(20), Unit__c = units[i].Id));
        }

        Test.startTest();
        insert bulkOpps;
        OpportunityTriggerHandler.resetRecursionGuard();
        for (Opportunity o : bulkOpps) { o.Discount__c = 5; }
        update bulkOpps;
        Test.stopTest();

        List<Opportunity> checked = [SELECT Final_Price__c FROM Opportunity WHERE Id IN :bulkOpps];
        Assert.areEqual(200, checked.size(), 'All 200 bulk Opportunities must insert and update cleanly');
        Assert.areEqual(6000000.00, checked[0].Final_Price__c, 'Bulk pricing calculation must succeed across 200 records');

        // Test Custom Setting bypass switch
        upsert new PropNest_Trigger_Settings__c(SetupOwnerId = UserInfo.getOrganizationId(), Disable_Opportunity_Trigger__c = true);
        Opportunity bypassedOpp = new Opportunity(Name = 'Bypassed Opp', AccountId = acc.Id, StageName = 'Booking', CloseDate = Date.today().addDays(10), Unit__c = units[0].Id);
        insert bypassedOpp;
        Assert.areEqual(null, [SELECT Final_Price__c FROM Opportunity WHERE Id = :bypassedOpp.Id].Final_Price__c, 'Trigger must skip execution when disabled in Custom Setting');

        // Restricted access check with Platform-licensed Coordinator user
        User coord = TestDataFactory.createPlatformTestUser('otcrd');
        System.runAs(coord) {
            Assert.isFalse(Schema.sObjectType.Opportunity.isCreateable(), 'Platform user without CRM license must not have Opportunity create access');
        }
    }
}