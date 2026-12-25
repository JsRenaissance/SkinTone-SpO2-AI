package com.example.backend.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class HealthRecordRequest {

    @NotNull @Min(50) @Max(100)
    private Integer spo2;

    @NotNull @Min(30) @Max(220)
    private Integer bpm;

    @NotNull @Min(1) @Max(3)
    private Integer skinTier; // 1: Fair, 2: Medium, 3: Dark

    @NotBlank
    private String profileName;
}
