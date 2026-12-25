package com.example.backend.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

@Getter
@AllArgsConstructor
public class HealthRecordResponse {
    private String message;
    private boolean guardianAlertRequested; // 보호자 메일 발송을 요청했는지 여부 (전달 성공을 뜻하지는 않음)
}
