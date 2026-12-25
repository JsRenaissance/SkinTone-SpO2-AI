package com.example.backend;

import com.example.backend.repository.HealthDataRepository;
import com.example.backend.repository.ProfileSettingRepository;
import com.example.backend.repository.UserRepository;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.mail.MailSendException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

// 메모리 DB(H2)와 가짜 메일 발송기로 API 전체 흐름을 확인한다. MySQL이나 메일 계정이 필요 없다.
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ApiIntegrationTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired UserRepository users;
    @Autowired HealthDataRepository records;
    @Autowired ProfileSettingRepository settings;
    @MockBean JavaMailSender mailSender;

    String token;

    @BeforeEach
    void setUp() throws Exception {
        users.deleteAll();
        post("/api/user/signup", null, Map.of("email", "a@test.com", "password", "pw1234", "nickname", "a"))
                .andExpect(status().isOk());
        String body = post("/api/user/login", null, Map.of("email", "a@test.com", "password", "pw1234"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        token = json.readTree(body).get("token").asText();
    }

    ResultActions post(String url, String token, Object body) throws Exception {
        var request = org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post(url)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body));
        if (token != null) request.header("Authorization", "Bearer " + token);
        return mvc.perform(request);
    }

    Map<String, Object> record(int spo2, int skinTier) {
        return Map.of("spo2", spo2, "bpm", 72, "skinTier", skinTier, "profileName", "me");
    }

    void registerGuardian() throws Exception {
        post("/api/profile/guardian", token, Map.of("profileName", "me", "guardianEmail", "g@test.com"))
                .andExpect(status().isOk());
    }

    @Test
    void rejectsMissingOrInvalidToken() throws Exception {
        post("/api/health/record", null, record(97, 2)).andExpect(status().isUnauthorized());
        post("/api/health/record", "not-a-token", record(97, 2)).andExpect(status().isUnauthorized());
        assertThat(records.count()).isZero();
    }

    @Test
    void rejectsWrongPasswordAndUnknownEmail() throws Exception {
        post("/api/user/login", null, Map.of("email", "a@test.com", "password", "wrong"))
                .andExpect(status().isUnauthorized());
        post("/api/user/login", null, Map.of("email", "none@test.com", "password", "pw1234"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void savesAndReturnsSkinTier() throws Exception {
        post("/api/health/record", token, record(97, 3)).andExpect(status().isOk())
                .andExpect(jsonPath("$.guardianAlertRequested").value(false));
        mvc.perform(get("/api/health/recent").param("profileName", "me").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].spo2").value(97))
                .andExpect(jsonPath("$[0].skinTier").value(3));
    }

    @Test
    void rejectsOutOfRangeValues() throws Exception {
        post("/api/health/record", token, record(150, 2)).andExpect(status().isBadRequest());
        post("/api/health/record", token, record(97, 9)).andExpect(status().isBadRequest());
        assertThat(records.count()).isZero();
    }

    @Test
    void lowSpo2SendsMailOnlyWhenGuardianIsRegistered() throws Exception {
        post("/api/health/record", token, record(85, 2)).andExpect(status().isOk())
                .andExpect(jsonPath("$.guardianAlertRequested").value(false));
        registerGuardian();
        post("/api/health/record", token, record(85, 2)).andExpect(status().isOk())
                .andExpect(jsonPath("$.guardianAlertRequested").value(true));
        verify(mailSender, timeout(2000).times(1)).send(any(SimpleMailMessage.class));
    }

    @Test
    void mailFailureDoesNotBreakSaving() throws Exception {
        doThrow(new MailSendException("down")).when(mailSender).send(any(SimpleMailMessage.class));
        registerGuardian();
        post("/api/health/record", token, record(85, 2)).andExpect(status().isOk());
        assertThat(records.count()).isEqualTo(1);
        verify(mailSender, timeout(2000)).send(any(SimpleMailMessage.class));
    }

    @Test
    void withdrawDeletesRecordsAndGuardianSettings() throws Exception {
        registerGuardian();
        post("/api/health/record", token, record(97, 1)).andExpect(status().isOk());
        mvc.perform(delete("/api/user/withdraw").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk());
        assertThat(users.count()).isZero();
        assertThat(records.count()).isZero();
        assertThat(settings.count()).isZero();
    }
}
