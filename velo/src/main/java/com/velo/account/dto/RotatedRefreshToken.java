package com.velo.account.dto;

import com.velo.account.domain.User;

public record  RotatedRefreshToken(
    User user,
    String refreshToken
) {}
