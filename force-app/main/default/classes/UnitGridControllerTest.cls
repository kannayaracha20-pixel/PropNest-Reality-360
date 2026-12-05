@IsTest
private class UnitGridControllerTest {
    @TestSetup
    static void setupData() {
        Project__c proj = TestDataFactory.createProject('PropNest Heights', 'RERA-UG-01', 'Under Construction', true);

        Unit__c u1 = TestDataFactory.createUnit(proj.Id, 'A-101', 'Garden', 1100, false);
        u1.Tower__c = 'Tower A';
        u1.Floor__c = 1;
        u1.Configuration__c = '2BHK';

        Unit__c u2 = TestDataFactory.createUnit(proj.Id, 'A-502', 'Lake', 1650, false);
        u2.Tower__c = 'Tower A';
        u2.Floor__c = 5;
        u2.Configuration__c = '3BHK';

        insert new List<Unit__c>{ u1, u2 };

        Account acc = new Account(Name = 'Grid Buyer');
        insert acc;

        insert new List<Opportunity>{
            new Opportunity(Name = 'Grid Opp 1', AccountId = acc.Id, Project__c = proj.Id, StageName = 'Site Visit', CloseDate = Date.today().addDays(30)),
            new Opportunity(Name = 'Grid Opp 2', AccountId = acc.Id, Project__c = proj.Id, StageName = 'Negotiation', CloseDate = Date.today().addDays(30))
        };
    }

    @IsTest
    static void testGetUnitsGroupingAndHoldUnit() {
        Project__c proj = [SELECT Id FROM Project__c WHERE Name = 'PropNest Heights' LIMIT 1];
        Unit__c topUnit = [SELECT Id FROM Unit__c WHERE Unit_Code__c = 'A-502' LIMIT 1];
        List<Opportunity> opps = UnitGridController.getOpenOpportunities(proj.Id);

        Assert.areEqual(2, opps.size(), 'Should return 2 open opportunities owned by current user');
        Assert.areEqual(0, UnitGridController.getUnits(null).size(), 'Null projectId must return empty list');
        Assert.areEqual(0, UnitGridController.getOpenOpportunities(null).size(), 'Null projectId must return empty opps');

        List<UnitGridController.TowerWrapper> towers = UnitGridController.getUnits(proj.Id);
        Assert.areEqual(1, towers.size(), 'Should group into 1 tower');
        Assert.areEqual('Tower A', towers[0].towerName);
        Assert.areEqual(2, towers[0].floors.size(), 'Should group into 2 floors');
        Assert.areEqual(5, towers[0].floors[0].floorNumber, 'Top floor (Floor 5) must be rendered first');
        Assert.areEqual(1, towers[0].floors[1].floorNumber, 'Lower floor (Floor 1) must be second');

        Test.startTest();
        UnitGridController.holdUnitForOpportunity(topUnit.Id, opps[0].Id);
        Test.stopTest();

        Unit__c updatedUnit = [SELECT Status__c FROM Unit__c WHERE Id = :topUnit.Id];
        Assert.areEqual('Blocked', updatedUnit.Status__c, 'Holding unit for open opportunity must mark unit Blocked');

        Boolean errorThrown = false;
        try {
            UnitGridController.holdUnitForOpportunity(topUnit.Id, opps[1].Id);
        } catch (AuraHandledException ahe) {
            errorThrown = true;
        }
        Assert.isTrue(errorThrown, 'Double-booking blocked unit must throw AuraHandledException for error toast');

        Boolean nullError = false;
        try {
            UnitGridController.holdUnitForOpportunity(null, null);
        } catch (AuraHandledException ahe) {
            nullError = true;
        }
        Assert.isTrue(nullError, 'Null arguments must throw AuraHandledException');
    }
}