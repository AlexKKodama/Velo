package com.velo.provider.graphhopper.mapper;

import java.util.List;

import org.springframework.stereotype.Component;

import com.velo.provider.graphhopper.dto.GraphHopperResponse;
import com.velo.route.domain.Route;

@Component
public class GraphHopperMapper {
    public Route toDomain(GraphHopperResponse response) {
        if (response == null || response.paths() == null || response.paths().isEmpty()) {
            throw new IllegalArgumentException("No route paths found in GraphHopper response");
        }

        GraphHopperResponse.Path path = response.paths().getFirst();

        List<Route.Instruction> instructions =
            path.instructions() == null
                ? List.of()
                : path.instructions().stream()
                    .map(this::toDomain)
                    .toList();

        return new Route(
            path.polyline(),
            path.distance(),
            path.time(),
            instructions
        );
    }

    public Route.Instruction toDomain(
        GraphHopperResponse.Instruction instruction
    ) {
        return new Route.Instruction(
            instruction.text(),
            instruction.streetName(),
            instruction.distance(),
            instruction.interval(),
            instruction.sign()
        );
    }
}
