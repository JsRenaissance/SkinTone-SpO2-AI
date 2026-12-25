package com.example.backend.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class EmailService {

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username}")
    private String from;

    // 별도 스레드에서 발송한다. 발송에 실패해도 측정값 저장 응답에는 영향을 주지 않는다.
    @Async
    public void sendEmergencyEmail(String guardianEmail, String profileName, int spo2) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(from);
        message.setTo(guardianEmail);
        message.setSubject("[긴급] " + profileName + " 님의 산소포화도 저하 감지");
        message.setText(
                "[" + profileName + "] 님의 산소포화도가 " + spo2 + "%로 측정되었습니다.\n\n" +
                "보호 대상자의 상태를 확인해 주시기 바랍니다.\n\n" +
                "본 알림은 웰니스 목적의 프로토타입에서 발송되었으며 의료 진단이 아닙니다."
        );
        try {
            mailSender.send(message);
        } catch (MailException e) {
            log.warn("보호자 알림 메일 발송 실패", e);
        }
    }
}
