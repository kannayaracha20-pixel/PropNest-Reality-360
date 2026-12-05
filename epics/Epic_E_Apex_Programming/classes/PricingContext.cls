public class PricingContext {
    private Unit__c unitRecord;
    private Project__c projectRecord;
    private Opportunity opportunityRecord;
    private Price_Rule__mdt ruleMetadata;

    public PricingContext(Unit__c unitRecord, Project__c projectRecord, Opportunity opportunityRecord) {
        this.unitRecord = unitRecord;
        this.projectRecord = projectRecord;
        this.opportunityRecord = opportunityRecord;
    }

    public Unit__c getUnit() {
        return this.unitRecord;
    }

    public Project__c getProject() {
        return this.projectRecord;
    }

    public Opportunity getOpportunity() {
        return this.opportunityRecord;
    }

    public Price_Rule__mdt getRuleMetadata() {
        return this.ruleMetadata;
    }

    public void setRuleMetadata(Price_Rule__mdt ruleMetadata) {
        this.ruleMetadata = ruleMetadata;
    }
}