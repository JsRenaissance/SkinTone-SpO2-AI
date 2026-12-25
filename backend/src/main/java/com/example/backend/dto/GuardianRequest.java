package com.example.backend.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GuardianRequest {
    private String profileName;   // 예: "어머니"
    private String guardianEmail; // 보호자 이메일
    private String guardianPhone; // 보호자 전화번호
}