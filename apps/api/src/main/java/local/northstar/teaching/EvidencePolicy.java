package local.northstar.teaching;

import java.time.*;
import java.util.*;

/** Eligibility is separate from correctness: an incorrect independent answer is still a sample. */
public final class EvidencePolicy {
    public static final String VERSION="local_evidence_v1";
    private EvidencePolicy() {}
    public record Sample(String id,boolean correct,String purpose,String exposure,boolean textObserved,boolean answerObserved,
        boolean hintUsed,boolean firstIndependent,String contextGroup,String scenario,Instant measuredAt,
        Instant baselineAt,String baselineContext,String baselineScenario,boolean sameConcept) {}
    public record Decision(String window,boolean eligible,String exclusion,Long delaySeconds) {}
    public static Decision evaluate(Sample s) {
        if(!"confirmed".equals(s.exposure()))return no("exposure_"+s.exposure(),null);
        if(s.answerObserved() || s.hintUsed() || s.textObserved())return no("exposed_or_prompted",null);
        if(!s.firstIndependent())return no("repeated_exercise",null);
        if(s.purpose().equals("immediate"))return new Decision("immediate",true,null,null);
        if(s.baselineAt()==null || !s.sameConcept())return no("no_qualified_concept_baseline",null);
        long seconds=Duration.between(s.baselineAt(),s.measuredAt()).getSeconds();
        if(seconds<0)return no("invalid_server_interval",seconds);
        if(s.purpose().equals("transfer")) {
            if(Objects.equals(s.contextGroup(),s.baselineContext()) || Objects.equals(s.scenario(),s.baselineScenario()))return no("same_context_or_scenario",seconds);
            return new Decision("transfer",true,null,seconds);
        }
        if(seconds<24*3600)return no("not_due",seconds);
        if(seconds<=72*3600)return new Decision("24_72h",true,null,seconds);
        if(seconds<5*86400)return no("outside_windows",seconds);
        if(seconds<=9*86400)return new Decision("day7",true,null,seconds);
        return no("late",seconds);
    }
    private static Decision no(String reason,Long seconds){return new Decision("excluded",false,reason,seconds);}
    public static Map<String,Object> aggregate(List<Sample> samples,String window,Instant asOf) {
        var seen = new HashSet<String>();
        var counts = new Counts(window);
        for (var sample : samples) {
            if (seen.add(sample.id())) counts.add(sample, evaluate(sample));
        }
        return counts.summary(asOf);
    }

    static final class Counts {
        private static final int SUMMARY_LIMIT = 100;
        private final String window;
        private final List<String> ids = new ArrayList<>();
        private final List<Map<String,Object>> exclusions = new ArrayList<>();
        private long correct;
        private int eligible;
        private int excluded;

        Counts(String window) { this.window = window; }

        void add(Sample sample, Decision decision) {
            if (decision.eligible()) {
                if (decision.window().equals(window)) {
                    eligible++;
                    if (sample.correct()) correct++;
                    if (ids.size() < SUMMARY_LIMIT) ids.add(sample.id());
                }
            } else if (sample.purpose().equals(window) ||
                    sample.purpose().equals("delayed") && (window.equals("24_72h") || window.equals("day7"))) {
                excluded++;
                if (exclusions.size() < SUMMARY_LIMIT) {
                    var exclusion = new LinkedHashMap<String,Object>();
                    exclusion.put("evidenceId", sample.id());
                    exclusion.put("reason", decision.exclusion());
                    exclusion.put("delaySeconds", decision.delaySeconds());
                    exclusions.add(exclusion);
                }
            }
        }

        Map<String,Object> summary(Instant asOf) {
            var result = new LinkedHashMap<String,Object>();
            result.put("numerator", correct);
            result.put("denominator", eligible);
            result.put("sampleSize", eligible);
            result.put("evidenceIds", ids);
            result.put("evidenceCount", eligible);
            result.put("exclusions", exclusions);
            result.put("exclusionCount", excluded);
            result.put("policyVersion", VERSION);
            result.put("asOf", asOf.toString());
            result.put("status", eligible == 0 ? "未验证" : "有合格样本");
            return result;
        }
    }
}
