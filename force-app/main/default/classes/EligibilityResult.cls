public class EligibilityResult {
    public Boolean passed { get; private set; }
    public List<String> reasons { get; private set; }

    public EligibilityResult() {
        this.passed = true;
        this.reasons = new List<String>();
    }

    public void addFailure(String reason) {
        this.passed = false;
        this.reasons.add(reason);
    }

    public void mergeResult(EligibilityResult other) {
        if (!other.passed) {
            this.passed = false;
            this.reasons.addAll(other.reasons);
        }
    }

    public String getSummary() {
        return passed ? 'Eligible: Passed all checks.' : String.join(reasons, '\n');
    }
}