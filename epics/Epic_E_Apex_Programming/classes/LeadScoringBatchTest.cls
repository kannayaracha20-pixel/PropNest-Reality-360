@IsTest
private class LeadScoringBatchTest {
    @TestSetup
    static void setupData() {
        Project__c proj = TestDataFactory.createProject('Lead Score Residency', 'RERA-LS-01', 'Under Construction', true);
        TestDataFactory.createUnit(proj.Id, 'LS-A101', 'Road', 1000, true); // List_Price__c = 6,000,000

        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            Decimal budget = (i == 0) ? 7000000 : (i == 1 ? 5000000 : 1000000);
            leads.add(new Lead(LastName = 'LeadTest' + i, Company = 'PropNest Buyer ' + i, Email = 'leadtest' + i + '@propnesttest.example.com', Budget__c = budget, Preferred_Project__c = proj.Id, Status = 'Open - Not Contacted'));
        }
        insert leads;

        insert new List<Task>{
            new Task(WhoId = leads[0].Id, Subject = 'Completed Call 1', Status = 'Completed'),
            new Task(WhoId = leads[0].Id, Subject = 'Completed Call 2', Status = 'Completed')
        };
    }

    @IsTest
    static void testBulk200BatchScoring() {
        User coord = TestDataFactory.createPlatformTestUser('lscrd');
        System.runAs(coord) {
            Assert.isFalse(Schema.sObjectType.Lead.isCreateable(), 'Platform user without CRM license must not have Lead create access');
        }

        Test.startTest();
        Database.executeBatch(new LeadScoringBatch(), 2000);
        Test.stopTest();

        Lead hotLead = [SELECT Lead_Score__c, Rating FROM Lead WHERE LastName = 'LeadTest0' LIMIT 1];
        Lead warmLead = [SELECT Lead_Score__c, Rating FROM Lead WHERE LastName = 'LeadTest1' LIMIT 1];
        Lead coldLead = [SELECT Lead_Score__c, Rating FROM Lead WHERE LastName = 'LeadTest2' LIMIT 1];

        Assert.areEqual(80, hotLead.Lead_Score__c, 'High-budget lead with 2 completed tasks should score 80');
        Assert.areEqual('Hot', hotLead.Rating, 'Score >= 70 must set Rating to Hot');
        Assert.areEqual(40, warmLead.Lead_Score__c, '80%+ budget lead should score 40');
        Assert.areEqual('Warm', warmLead.Rating, 'Score 40-69 must set Rating to Warm');
        Assert.areEqual(20, coldLead.Lead_Score__c, 'Low-budget lead with 0 tasks should score 20');
        Assert.areEqual('Cold', coldLead.Rating, 'Score < 40 must set Rating to Cold');
    }

    @IsTest
    static void testNightlySchedulerExecution() {
        for (CronTrigger ct : [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name = :LeadScoringScheduler.JOB_NAME]) {
            System.abortJob(ct.Id);
        }

        Test.startTest();
        String jobId = LeadScoringScheduler.scheduleNightly();
        new LeadScoringScheduler().execute(null);
        Test.stopTest();

        Assert.isNotNull(jobId, 'LeadScoringScheduler.scheduleNightly must return a valid CronTrigger Id');
    }
}