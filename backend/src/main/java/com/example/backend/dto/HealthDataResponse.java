package com.example.backend.dto;

import com.example.backend.entity.HealthData;
import lombok.AllArgsConstructor;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@AllArgsConstructor
public class HealthDataResponse {
    private int spo2;
    private int bpm;
    private Integer skinTier; // 이 항목이 추가되기 전 기록은 null
    private LocalDateTime measuredAt;
    private String profileName;

    public static HealthDataResponse from(HealthData data) {
        return new HealthDataResponse(data.getSpo2(), data.getBpm(), data.getSkinTier(),
                data.getMeasuredAt(), data.getProfileName());
    }
}
