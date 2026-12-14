package com.example.demo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Map;

import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;

class VisitControllerTest {

    @Test
    void visitsReturnsCount() {
        JdbcTemplate jdbcTemplate = mock(JdbcTemplate.class);
        when(jdbcTemplate.queryForObject("select count(*) from visits", Integer.class)).thenReturn(5);

        Map<String, Integer> result = new VisitController(jdbcTemplate).visits();

        assertEquals(5, result.get("visits"));
    }

    @Test
    void visitsAddsRecord() {
        JdbcTemplate jdbcTemplate = mock(JdbcTemplate.class);
        when(jdbcTemplate.queryForObject("select count(*) from visits", Integer.class)).thenReturn(1);

        new VisitController(jdbcTemplate).visits();

        verify(jdbcTemplate).update("insert into visits default values");
    }
}
