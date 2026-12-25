package com.example.backend.entity;

import jakarta.persistence.*;
import lombok.*;

import java.util.ArrayList;
import java.util.List;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(nullable = false)
    private String password;

    private String nickname;

    private int age;
    private String gender;
    private int baseSkinTier;

    // 회원 탈퇴 시 측정 기록과 보호자 설정을 함께 삭제한다.
    @Builder.Default
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<HealthData> healthDataList = new ArrayList<>();

    @Builder.Default
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<ProfileSetting> profileSettings = new ArrayList<>();

    public void updateOnboarding(int age, String gender, int baseSkinTier) {
        this.age = age;
        this.gender = gender;
        this.baseSkinTier = baseSkinTier;
    }
}
