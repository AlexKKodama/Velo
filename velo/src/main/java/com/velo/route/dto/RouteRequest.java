package com.velo.route.dto;

import com.velo.route.domain.Coordinate;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

public record  RouteRequest(
    @NotNull
    @Valid
    Coordinate from,

    @NotNull
    @Valid
    Coordinate to
) {}
