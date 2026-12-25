package com.example.backend.controller;

import com.example.backend.dto.GuardianRequest;
import com.example.backend.entity.ProfileSetting;
import com.example.backend.entity.User;
import com.example.backend.repository.ProfileSettingRepository;
import com.example.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
public class ProfileController {

    private final ProfileSettingRepository profileSettingRepository;
    private final UserRepository userRepository;

    // 프로필의 보호자 정보를 등록하거나 수정하고 알림을 켠다.
    @PostMapping("/guardian")
    public ResponseEntity<String> updateGuardian(@AuthenticationPrincipal String email,
                                                 @RequestBody GuardianRequest request) {
        User user = userRepository.requireByEmail(email);
        ProfileSetting setting = profileSettingRepository
                .findByUserAndProfileName(user, request.getProfileName())
                .orElseGet(ProfileSetting::new);

        setting.setUser(user);
        setting.setProfileName(request.getProfileName());
        setting.setGuardianEmail(request.getGuardianEmail());
        setting.setGuardianPhone(request.getGuardianPhone());
        setting.setSosEnabled(true);
        profileSettingRepository.save(setting);

        return ResponseEntity.ok("보호자 설정이 저장되었습니다.");
    }
}
