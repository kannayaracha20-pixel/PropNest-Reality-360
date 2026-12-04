public class LeadScoringBatch implements Database.Batchable<SObject>, Database.Stateful {
    public Integer leadsScored = 0;
    public Integer hotLeadsCount = 0;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Budget__c, Preferred_Project__c
            FROM Lead WHERE IsConverted = false
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Lead> scope) {
        Set<Id> leadIds = new Set<Id>();
        Set<Id> projectIds = new Set<Id>();
        for (Lead ld : scope) {
            leadIds.add(ld.Id);
            if (ld.Preferred_Project__c != null) { projectIds.add(ld.Preferred_Project__c); }
        }
        Map<Id, Decimal> minPriceByProject = new Map<Id, Decimal>();
        if (!projectIds.isEmpty()) {
            for (AggregateResult ar : [
                SELECT Project__c projId, MIN(List_Price__c) minPrice
                FROM Unit__c WHERE Project__c IN :projectIds AND Status__c = 'Available' GROUP BY Project__c
            ]) {
                minPriceByProject.put((Id) ar.get('projId'), (Decimal) ar.get('minPrice'));
            }
        }
        Map<Id, Integer> completedTasksByLead = new Map<Id, Integer>();
        if (!leadIds.isEmpty()) {
            for (AggregateResult ar : [
                SELECT WhoId leadId, COUNT(Id) taskCount
                FROM Task WHERE WhoId IN :leadIds AND Status = 'Completed' GROUP BY WhoId
            ]) {
                completedTasksByLead.put((Id) ar.get('leadId'), Integer.valueOf(String.valueOf(ar.get('taskCount'))));
            }
        }
        List<Lead> leadsToUpdate = new List<Lead>();
        for (Lead ld : scope) {
            Integer profilePoints = calculateProfilePoints(ld, minPriceByProject);
            Integer taskCount = completedTasksByLead.containsKey(ld.Id) ? completedTasksByLead.get(ld.Id) : 0;
            Integer totalScore = profilePoints + Math.min(taskCount * 10, 40);
            String newRating = totalScore >= 70 ? 'Hot' : (totalScore >= 40 ? 'Warm' : 'Cold');
            if (newRating == 'Hot') { hotLeadsCount++; }
            leadsToUpdate.add(new Lead(Id = ld.Id, Lead_Score__c = totalScore, Rating = newRating));
            leadsScored++;
        }
        if (!leadsToUpdate.isEmpty()) {
            Database.DMLOptions dml = new Database.DMLOptions();
            dml.DuplicateRuleHeader.allowSave = true;
            dml.optAllOrNone = false;
            Database.SaveResult[] results = Database.update(leadsToUpdate, dml);
            for (Database.SaveResult sr : results) {
                if (!sr.isSuccess()) {
                    System.debug(LoggingLevel.ERROR, 'LeadScoringBatch DML Error: ' + sr.getErrors()[0].getStatusCode() + ' - ' + sr.getErrors()[0].getMessage());
                }
            }
        }
        System.debug(LoggingLevel.INFO, 'LeadScoringBatch | Queries=' + Limits.getQueries() + ' | CPU=' + Limits.getCpuTime());
    }

    private Integer calculateProfilePoints(Lead ld, Map<Id, Decimal> minPriceByProject) {
        if (ld.Budget__c == null || ld.Budget__c <= 0) { return 0; }
        if (ld.Preferred_Project__c == null || !minPriceByProject.containsKey(ld.Preferred_Project__c)) { return 15; }
        Decimal lowest = minPriceByProject.get(ld.Preferred_Project__c);
        if (lowest == null || lowest <= 0) { return 30; }
        if (ld.Budget__c >= lowest) { return 60; }
        if (ld.Budget__c >= (lowest * 0.80)) { return 40; }
        return 20;
    }

    public void finish(Database.BatchableContext bc) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new List<String>{ UserInfo.getUserEmail() });
        mail.setSubject('PropNest Nightly Lead Scoring Summary');
        mail.setPlainTextBody('Leads Scored: ' + leadsScored + ' | Hot Leads: ' + hotLeadsCount);
        if (!Test.isRunningTest()) { Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail }, false); }
    }
}