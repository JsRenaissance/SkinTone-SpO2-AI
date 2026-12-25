package com.example.backend.controller;

import com.example.backend.dto.HealthDataResponse;
import com.example.backend.dto.HealthRecordRequest;
import com.example.backend.dto.HealthRecordResponse;
import com.example.backend.entity.HealthData;
import com.example.backend.entity.User;
import com.example.backend.repository.HealthDataRepository;
import com.example.backend.repository.ProfileSettingRepository;
import com.example.backend.repository.UserRepository;
import com.example.backend.service.EmailService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/health")
@RequiredArgsConstructor
public class HealthController {

    private static final int ALERT_THRESHOLD = 90; // 이 값 미만이면 보호자에게 알림

    private final HealthDataRepository healthDataRepository;
    private final UserRepository userRepository;
    private final ProfileSettingRepository profileSettingRepository;
    private final EmailService emailService;

    // 측정값 저장. 산소포화도가 기준보다 낮으면 보호자 메일 발송을 요청한다.
    @PostMapping("/record")
    public HealthRecordResponse record(@AuthenticationPrincipal String email,
                                       @Valid @RequestBody HealthRecordRequest request) {
        User user = userRepository.requireByEmail(email);

        healthDataRepository.save(HealthData.builder()
                .spo2(request.getSpo2())
                .bpm(request.getBpm())
                .skinTier(request.getSkinTier())
                .measuredAt(LocalDateTime.now())
                .user(user)
                .profileName(request.getProfileName())
                .build());

        boolean alertRequested = request.getSpo2() < ALERT_THRESHOLD && requestGuardianAlert(user, request);
        return new HealthRecordResponse("저장되었습니다.", alertRequested);
    }

    private boolean requestGuardianAlert(User user, HealthRecordRequest request) {
        return profileSettingRepository.findByUserAndProfileName(user, request.getProfileName())
                .filter(s -> s.isSosEnabled() && s.getGuardianEmail() != null && !s.getGuardianEmail().isBlank())
                .map(s -> {
                    emailService.sendEmergencyEmail(s.getGuardianEmail(), request.getProfileName(), request.getSpo2());
                    return true;
                })
                .orElse(false);
    }

    // 전체 기록 (오래된 순)
    @GetMapping("/history")
    public List<HealthDataResponse> history(@AuthenticationPrincipal String email,
                                            @RequestParam String profileName) {
        User user = userRepository.requireByEmail(email);
        return healthDataRepository.findByUserAndProfileNameOrderByMeasuredAtAsc(user, profileName)
                .stream().map(HealthDataResponse::from).toList();
    }

    // 최근 10개 기록 (최신순)
    @GetMapping("/recent")
    public List<HealthDataResponse> recent(@AuthenticationPrincipal String email,
                                           @RequestParam String profileName) {
        User user = userRepository.requireByEmail(email);
        return healthDataRepository.findTop10ByUserAndProfileNameOrderByMeasuredAtDesc(user, profileName)
                .stream().map(HealthDataResponse::from).toList();
    }

    // 가장 오래된 기록 1개 삭제
    @DeleteMapping("/oldest")
    public ResponseEntity<String> deleteOldest(@AuthenticationPrincipal String email,
                                               @RequestParam String profileName) {
        User user = userRepository.requireByEmail(email);
        return healthDataRepository.findFirstByUserAndProfileNameOrderByMeasuredAtAsc(user, profileName)
                .map(oldest -> {
                    healthDataRepository.delete(oldest);
                    return ResponseEntity.ok("삭제되었습니다.");
                })
                .orElseGet(() -> ResponseEntity.badRequest().body("삭제할 데이터가 없습니다."));
    }
}
