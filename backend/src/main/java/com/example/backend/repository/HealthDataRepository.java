package com.example.backend.repository;

import com.example.backend.entity.HealthData;
import com.example.backend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface HealthDataRepository extends JpaRepository<HealthData, Long> {

    List<HealthData> findByUserAndProfileNameOrderByMeasuredAtAsc(User user, String profileName);

    Optional<HealthData> findFirstByUserAndProfileNameOrderByMeasuredAtAsc(User user, String profileName);

    List<HealthData> findTop10ByUserAndProfileNameOrderByMeasuredAtDesc(User user, String profileName);
}
