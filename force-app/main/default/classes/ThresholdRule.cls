public abstract class ThresholdRule implements IEligibilityRule {
    public abstract EligibilityResult evaluate(EligibilityContext ctx, Decimal threshold);

    protected EligibilityResult checkMinimum(Decimal actual, Decimal threshold, String label) {
        EligibilityResult res = new EligibilityResult();
        if (actual == null || (threshold != null && actual < threshold)) {
            res.addFailure(label + ' (' + actual + ') is below minimum (' + threshold + ').');
        }
        return res;
    }

    protected EligibilityResult checkMaximum(Decimal actual, Decimal threshold, String label) {
        EligibilityResult res = new EligibilityResult();
        if (actual != null && threshold != null && actual > threshold) {
            res.addFailure(label + ' (' + actual + ') exceeds maximum (' + threshold + ').');
        }
        return res;
    }
}