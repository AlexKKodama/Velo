package com.velo.route.domain;

import java.util.List;

public record Route(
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
