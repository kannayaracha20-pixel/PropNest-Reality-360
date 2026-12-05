public abstract class PercentagePricingRule implements IPricingRule {
    protected Price_Rule__mdt ruleConfig;

    public PercentagePricingRule(Price_Rule__mdt ruleConfig) {
        this.ruleConfig = ruleConfig;
    }

    public String getRuleName() {
        return this.ruleConfig != null ? this.ruleConfig.MasterLabel : 'Percentage Rule';
    }

    public Decimal apply(Decimal currentPrice, PricingContext ctx) {
        if (currentPrice == null || this.ruleConfig == null || !isApplicable(ctx)) {
            return currentPrice;
        }
        Decimal pct = getEffectivePercentage(ctx);
        if (pct == null || pct == 0) {
            return currentPrice;
        }
        Decimal adjustment = (currentPrice * pct) / 100;
        return (currentPrice + adjustment).setScale(2, RoundingMode.HALF_UP);
    }

    protected virtual Decimal getEffectivePercentage(PricingContext ctx) {
        return this.ruleConfig.Percentage__c;
    }

    protected abstract Boolean isApplicable(PricingContext ctx);
}