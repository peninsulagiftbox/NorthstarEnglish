package local.northstar.catalog;
import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import local.northstar.teaching.TeachingPlan;
import tools.jackson.databind.node.ObjectNode;
@EnabledIfEnvironmentVariable(named="NORTHSTAR_TEACHING_SAMPLES",matches=".+")
class TeachingContractTest {
 @Test void originalConfigurationsAndFourBookFixtures() throws Exception {
  for(String name:List.of("a","b")) {
   var bundle=CoreContent.load(Path.of(System.getenv("NORTHSTAR_TEACHING_SAMPLES")).resolve(name));
   assertEquals(List.of(),new CoreContent().validate(bundle),name);
   var c=(ObjectNode)bundle.content().deepCopy();var p=(ObjectNode)c.path("learningPlan");var first=(ObjectNode)p.path("steps").get(0);
   first.putArray("prerequisiteStepIds").add("practice");assertTrue(TeachingPlan.validate(c).contains("DEPENDENCY_CYCLE"));
   first.putArray("prerequisiteStepIds");first.putArray("objectiveIds").add("unknown");assertTrue(TeachingPlan.validate(c).contains("OBJECTIVE_REFERENCE"));
   first.putArray("objectiveIds").add("goal-"+name);((ObjectNode)p.path("steps").get(3)).put("policyVersion","made-up");assertTrue(TeachingPlan.validate(c).contains("DELAYED_POLICY"));
  }
  for(int i=1;i<=4;i++)assertEquals(List.of(),TeachingPlan.validate(CoreContent.JSON.readTree(Files.readString(Path.of("../../content/teaching-v1/fixtures/book-"+i+".json")))));
 }
}
