package com.example.backend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

// 프로필별 보호자 알림 설정
@Entity
@Getter @Setter
public class ProfileSetting {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    private String profileName;
    private String guardianEmail;
    private String guardianPhone;
    private boolean isSosEnabled = false;
}
