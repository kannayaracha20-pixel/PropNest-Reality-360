public class EarlyBirdDiscountRule extends PercentagePricingRule {
    public EarlyBirdDiscountRule(Price_Rule__mdt ruleConfig) {
        super(ruleConfig);
    }

    protected override Boolean isApplicable(PricingContext ctx) {
        Project__c p = ctx != null ? ctx.getProject() : null;
        if (p == null || String.isBlank(p.Status__c) || this.ruleConfig == null) {
            return false;
        }
        return p.Status__c.equalsIgnoreCase(this.ruleConfig.Condition_Key__c);
    }
}