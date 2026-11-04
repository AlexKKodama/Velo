package com.velo.route.mapper;

import org.springframework.stereotype.Component;

import com.velo.route.domain.Route;
import com.velo.route.dto.RouteResponse;

@Component
public class RouteMapper {
    public RouteResponse toDTO(Route route){
        return new RouteResponse(
            route.polyline(),
            route.distance(),
            route.time(),
            route.instructions().stream()
                .map(this::toDTO)
                .toList()
        );
    }

    public RouteResponse.Instruction toDTO(
        Route.Instruction instruction
    ) {
        return new RouteResponse.Instruction(
            instruction.text(),
            instruction.streetName(),
            instruction.distance(),
            instruction.interval(),
            instruction.sign()
        );
    }
}
