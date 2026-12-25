package com.example.backend.controller;

import com.example.backend.config.JwtUtil;
import com.example.backend.dto.LoginRequest;
import com.example.backend.dto.LoginResponse;
import com.example.backend.dto.OnboardingRequest;
import com.example.backend.dto.SignupRequest;
import com.example.backend.entity.User;
import com.example.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/user")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    @PostMapping("/signup")
    public ResponseEntity<String> signup(@RequestBody SignupRequest request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            return ResponseEntity.badRequest().body("이미 존재하는 이메일입니다.");
        }
        userRepository.save(User.builder()
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .nickname(request.getNickname())
                .build());
        return ResponseEntity.ok("회원가입 성공");
    }

    // 가입 여부가 드러나지 않도록 이메일이 없을 때와 비밀번호가 틀릴 때 같은 응답을 준다.
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail()).orElse(null);
        if (user == null || !passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("이메일 또는 비밀번호가 일치하지 않습니다.");
        }
        String token = jwtUtil.generateToken(user.getEmail());
        return ResponseEntity.ok(new LoginResponse(token, user.getEmail(), user.getNickname()));
    }

    @PostMapping("/onboarding")
    public ResponseEntity<String> onboarding(@AuthenticationPrincipal String email,
                                             @RequestBody OnboardingRequest request) {
        User user = userRepository.requireByEmail(email);
        user.updateOnboarding(request.getAge(), request.getGender(), request.getBaseSkinTier());
        userRepository.save(user);
        return ResponseEntity.ok("온보딩 정보 저장 완료");
    }

    // 측정 기록과 보호자 설정도 함께 삭제된다 (User 엔티티의 cascade 설정).
    @DeleteMapping("/withdraw")
    public ResponseEntity<String> withdraw(@AuthenticationPrincipal String email) {
        userRepository.delete(userRepository.requireByEmail(email));
        return ResponseEntity.ok("회원 탈퇴가 완료되었습니다.");
    }
}
