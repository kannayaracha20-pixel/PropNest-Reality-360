public interface IPricingRule {
    Decimal apply(Decimal currentPrice, PricingContext ctx);
    String getRuleName();
}