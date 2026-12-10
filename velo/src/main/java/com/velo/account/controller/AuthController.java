package com.velo.account.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.velo.account.domain.User;
import com.velo.account.dto.LoginRequest;
import com.velo.account.dto.LoginResponse;
import com.velo.account.dto.RefreshRequest;
import com.velo.account.dto.RegisterRequest;
import com.velo.account.service.LoginService;
import com.velo.account.service.RefreshService;
import com.velo.account.service.RefreshTokenService;
import com.velo.account.service.RegisterService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private final RegisterService registerService;
    private final LoginService loginService;
    private final RefreshService refreshService;
    private final RefreshTokenService refreshTokenService;

    public AuthController(
        RegisterService registerService,
        LoginService loginService,
        RefreshService refreshService,
        RefreshTokenService refreshTokenService
    ){
        this.registerService = registerService;
        this.loginService = loginService;
        this.refreshService = refreshService;
        this.refreshTokenService = refreshTokenService;
    }

    @PostMapping("/register")
    public ResponseEntity<Void> register(@Valid @RequestBody RegisterRequest request){
        registerService.register(request);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .build();
    }

    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(@Valid  @RequestBody  LoginRequest request){
        LoginResponse response = loginService.login(request);

        return ResponseEntity.ok(response);
    }

    @PostMapping("/refresh")
    public ResponseEntity<LoginResponse> refresh(@Valid @RequestBody RefreshRequest request){
        return ResponseEntity.ok(
            refreshService.refresh(request.refreshToken())
        );
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout(
        @Valid @RequestBody RefreshRequest request,
        @AuthenticationPrincipal User user
    ){
        refreshTokenService.revoke(
            request.refreshToken(),
            user.getId()
        );

        return ResponseEntity.noContent().build();
    }
}
