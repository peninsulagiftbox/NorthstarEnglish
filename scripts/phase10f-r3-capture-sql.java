package local.northstar.teaching;

import java.lang.reflect.*;
import java.nio.file.*;
import java.sql.*;
import java.time.*;
import java.util.*;
import local.northstar.config.TestAccount;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.jdbc.core.PreparedStatementCreator;
import tools.jackson.databind.json.JsonMapper;

class CaptureReportSql {
    private static class Captured extends RuntimeException {}

    public static void main(String[] args) throws Exception {
        var template = new LinkedHashMap<String,Object>();
        var parameters = new TreeMap<Integer,String>();
        var statement = (PreparedStatement)Proxy.newProxyInstance(CaptureReportSql.class.getClassLoader(),
            new Class<?>[]{PreparedStatement.class},(proxy,method,values) -> {
                if (method.getName().equals("setFetchSize")) template.put("fetchSize",values[0]);
                else if (method.getName().startsWith("set") && values.length>=2)
                    parameters.put((Integer)values[0],values[1]==null ? "NULL" : values[1].getClass().getName());
                return null;
            });
        var connection = (Connection)Proxy.newProxyInstance(CaptureReportSql.class.getClassLoader(),
            new Class<?>[]{Connection.class},(proxy,method,values) -> {
                if (!method.getName().equals("prepareStatement")) throw new UnsupportedOperationException(method.getName());
                template.put("sql",values[0]);return statement;
            });
        var db = (JdbcOperations)Proxy.newProxyInstance(CaptureReportSql.class.getClassLoader(),
            new Class<?>[]{JdbcOperations.class},(proxy,method,values) -> {
                if (!method.getName().equals("query") || !(values[0] instanceof PreparedStatementCreator creator))
                    throw new UnsupportedOperationException(method.getName());
                creator.createPreparedStatement(connection);throw new Captured();
            });
        TestAccount.legacy();
        Class<?> controller = Class.forName(args[0]);
        Object instance = controller.getConstructor(JdbcOperations.class,Clock.class).newInstance(db,
            Clock.fixed(Instant.parse("2026-11-14T00:00:00Z"),ZoneOffset.UTC));
        try { controller.getMethod("report",String.class,String.class).invoke(instance,null,null); }
        catch (InvocationTargetException error) { if (!(error.getCause() instanceof Captured)) throw error; }
        TestAccount.clear();template.put("parameterTypes",parameters);
        Files.writeString(Path.of(args[1]),JsonMapper.builder().build().writeValueAsString(template));
    }
}
