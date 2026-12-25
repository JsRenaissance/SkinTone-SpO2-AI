package com.example.backend.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class OnboardingRequest {
    private int age;
    private String gender;
    private int baseSkinTier; // 1: Fair, 2: Medium, 3: Dark
}