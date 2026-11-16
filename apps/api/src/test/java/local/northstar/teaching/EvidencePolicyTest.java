package local.northstar.teaching;
import static org.junit.jupiter.api.Assertions.*;
import java.time.*;
import java.util.*;
import org.junit.jupiter.api.Test;
class EvidencePolicyTest {
 private static final Instant BASE=Instant.parse("2026-11-01T00:00:00Z");
 private EvidencePolicy.Sample sample(long seconds,String purpose,String exposure,boolean first,boolean text,String context,String scenario,boolean same){return new EvidencePolicy.Sample("a",false,purpose,exposure,text,false,false,first,context,scenario,BASE.plusSeconds(seconds),BASE,"room","repair",same);}
 @Test void serverWindowBoundaries(){
  assertEquals("not_due",EvidencePolicy.evaluate(sample(23*3600,"delayed","confirmed",true,false,"room","repair",true)).exclusion());
  for(long seconds:List.of(86400L,72*3600L))assertEquals("24_72h",EvidencePolicy.evaluate(sample(seconds,"delayed","confirmed",true,false,"room","repair",true)).window());
  for(long seconds:List.of(5*86400L,7*86400L,9*86400L))assertEquals("day7",EvidencePolicy.evaluate(sample(seconds,"delayed","confirmed",true,false,"room","repair",true)).window());
  assertFalse(EvidencePolicy.evaluate(sample(5*86400-1,"delayed","confirmed",true,false,"room","repair",true)).eligible());
  assertEquals("late",EvidencePolicy.evaluate(sample(9*86400+1,"delayed","confirmed",true,false,"room","repair",true)).exclusion());
 }
 @Test void exposureRepetitionAndContextMustBeIndependent(){
  assertFalse(EvidencePolicy.evaluate(sample(86400,"delayed","unknown",true,false,"room","repair",true)).eligible());
  assertFalse(EvidencePolicy.evaluate(sample(86400,"delayed","confirmed",true,true,"room","repair",true)).eligible());
  assertFalse(EvidencePolicy.evaluate(sample(86400,"delayed","confirmed",false,false,"room","repair",true)).eligible());
  assertFalse(EvidencePolicy.evaluate(sample(86400,"transfer","confirmed",true,false,"new","repair",true)).eligible());
  assertFalse(EvidencePolicy.evaluate(sample(86400,"transfer","confirmed",true,false,"new","other",false)).eligible());
  assertTrue(EvidencePolicy.evaluate(sample(86400,"transfer","confirmed",true,false,"new","other",true)).eligible());
 }
 @Test void weightedAggregateUsesUniqueSourcesAndNeverAveragesPercentages(){
  var rows=new ArrayList<EvidencePolicy.Sample>();for(int i=0;i<8;i++)rows.add(new EvidencePolicy.Sample("a"+i,i==0||i>=4,"immediate","confirmed",false,false,false,true,"room","repair",BASE,null,null,null,false));
  rows.add(rows.getFirst());var result=EvidencePolicy.aggregate(rows,"immediate",BASE);assertEquals(5L,result.get("numerator"));assertEquals(8,result.get("denominator"));
  assertEquals("未验证",EvidencePolicy.aggregate(List.of(),"immediate",BASE).get("status"));
 }
}
