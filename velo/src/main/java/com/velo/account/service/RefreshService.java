package com.velo.account.service;

import org.springframework.stereotype.Service;

import com.velo.account.dto.LoginResponse;
import com.velo.account.dto.RotatedRefreshToken;

import jakarta.transaction.Transactional;

@Service
public class RefreshService {
    private final RefreshTokenService refreshTokenService;
    private final JwtService jwtService;

    public RefreshService(
        RefreshTokenService refreshTokenService,
        JwtService jwtService
    ){
        this.refreshTokenService = refreshTokenService;
        this.jwtService = jwtService;
    }

    @Transactional
    public LoginResponse refresh(String rawRefreshToken){
        RotatedRefreshToken rotated =
            refreshTokenService.rotate(rawRefreshToken);

        String accessToken = jwtService.generateToken(
            rotated.user()
        );

        return new LoginResponse(
            accessToken,
            rotated.refreshToken()
        );
    }
}
