public class LocationPremiumRule extends PercentagePricingRule {
    public LocationPremiumRule(Price_Rule__mdt ruleConfig) {
        super(ruleConfig);
    }

    protected override Boolean isApplicable(PricingContext ctx) {
        Unit__c u = ctx != null ? ctx.getUnit() : null;
        if (u == null || String.isBlank(u.Facing__c) || this.ruleConfig == null) {
            return false;
        }
        String cond = this.ruleConfig.Condition_Key__c;
        if (cond == 'Lake_Or_Pool') {
            return u.Facing__c == 'Lake' || u.Facing__c == 'Pool';
        }
        return u.Facing__c.equalsIgnoreCase(cond);
    }
}