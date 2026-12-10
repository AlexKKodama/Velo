package com.velo.account.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.velo.account.domain.RefreshToken;

public interface RefreshTokenRepository extends JpaRepository<RefreshToken, Long>{
    Optional<RefreshToken> findByTokenHash(String tokenHash);
}
