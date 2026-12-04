public class NegotiatedDiscountRule extends PercentagePricingRule {
    public NegotiatedDiscountRule(Price_Rule__mdt ruleConfig) {
        super(ruleConfig);
    }

    protected override Boolean isApplicable(PricingContext ctx) {
        Opportunity opp = ctx != null ? ctx.getOpportunity() : null;
        return opp != null && opp.Discount_Approved__c == true && opp.Discount__c != null && opp.Discount__c > 0;
    }

    protected override Decimal getEffectivePercentage(PricingContext ctx) {
        Opportunity opp = ctx.getOpportunity();
        return -1 * opp.Discount__c;
    }
}