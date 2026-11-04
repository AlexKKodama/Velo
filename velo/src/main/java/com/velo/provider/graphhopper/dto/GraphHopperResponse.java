package com.velo.provider.graphhopper.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;

public record GraphHopperResponse(
    List<Path> paths

) {
    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Path(
        double distance,
        long time,
        double ascend,
        double descend,
        @JsonProperty("points")
        String polyline,
        List<Double> bbox,
        List<Instruction> instructions

    ) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Instruction(
        Double distance,
        Double heading,
        Integer sign,
        List<Integer> interval,
        String text,
        Long time,
        @JsonProperty("street_name")
        String streetName,
        @JsonProperty("exit_number")
        Integer exitNumber,
        @JsonProperty("turn_angle")
        Double turnAngle

    ) {}
}
