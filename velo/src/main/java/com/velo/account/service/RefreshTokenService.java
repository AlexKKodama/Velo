package com.velo.account.service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.HexFormat;

import org.springframework.stereotype.Service;

import com.velo.account.domain.RefreshToken;
import com.velo.account.domain.User;
import com.velo.account.dto.RotatedRefreshToken;
import com.velo.account.exception.InvalidRefreshTokenException;
import com.velo.account.repository.RefreshTokenRepository;

import jakarta.transaction.Transactional;

@Service
public class RefreshTokenService {
    private static final Duration REFRESH_TOKEN_EXPIRATION = Duration.ofDays(15);
    private final SecureRandom secureRandom = new SecureRandom();
    private final RefreshTokenRepository refreshTokenRepository;

    public RefreshTokenService(RefreshTokenRepository refreshTokenRepository){
        this.refreshTokenRepository = refreshTokenRepository;
    }

    public String generateToken(){
        byte[] randomBytes = new byte[32];

        secureRandom.nextBytes(randomBytes);

        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(randomBytes);
    }

    @Transactional
    public void create(User user, String refreshToken){
        Instant now = Instant.now();

        RefreshToken token = new RefreshToken(
            user,
            refreshToken,
            now,
            now.plus(REFRESH_TOKEN_EXPIRATION)
        );

        refreshTokenRepository.save(token);
    }

    @Transactional
    public RotatedRefreshToken rotate(String rawToken){
        if(rawToken == null || rawToken.isBlank()){
            throw new InvalidRefreshTokenException();
        }

        RefreshToken existing = refreshTokenRepository
            .findByTokenHash(hashToken(rawToken))
            .orElseThrow(InvalidRefreshTokenException::new);

        if(existing.isRevoked() || !existing.getExpiresAt().isAfter(Instant.now())){
            throw new InvalidRefreshTokenException();
        }

        existing.revoke();

        String newRawToken = generateToken();

        create(existing.getUser(), newRawToken);

        return new RotatedRefreshToken(existing.getUser(), newRawToken);
    }

    @Transactional
    public void revoke(String rawToken, Long userId){
        if(rawToken == null || rawToken.isBlank()){
            return;
        }

        refreshTokenRepository
            .findByTokenHash(hashToken(rawToken))
            .filter(token -> token.getUser().getId().equals(userId))
            .ifPresent(token -> {
                if(!token.isRevoked()){
                    token.revoke();
                }
            });
    }

    private String hashToken(String token){
        try{
            MessageDigest digest = MessageDigest.getInstance("SHA-256");

            byte[] hash = digest.digest(token.getBytes(StandardCharsets.UTF_8));

            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e){
            throw new IllegalStateException("SHA-256 algorithm not available", e);
        }
    }
}
