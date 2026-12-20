public interface IEligibilityRule {
    EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold);
}