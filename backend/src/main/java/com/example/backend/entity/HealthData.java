package com.example.backend.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "health_data")
public class HealthData {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private int spo2; // 기기에서 보정한 산소포화도 (%)
    private int bpm;

    @Column(name = "skin_tier")
    private Integer skinTier; // 1: Fair, 2: Medium, 3: Dark

    @Column(name = "measured_at")
    private LocalDateTime measuredAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Column(nullable = false)
    private String profileName;
}
