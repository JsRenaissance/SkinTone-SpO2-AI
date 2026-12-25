package com.example.backend.repository;

import com.example.backend.entity.ProfileSetting;
import com.example.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ProfileSettingRepository extends JpaRepository<ProfileSetting, Long> {

    Optional<ProfileSetting> findByUserAndProfileName(User user, String profileName);
}
