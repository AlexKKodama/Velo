package com.velo.route.dto;

import java.util.List;

public record RouteResponse(
    String polyline,
    double distance,
    long time,
    List<Instruction> instructions
) {
    public record Instruction(
        String text,
        String streetName,
        double distance,
        List<Integer> interval,
        int sign
    ) {}
}
