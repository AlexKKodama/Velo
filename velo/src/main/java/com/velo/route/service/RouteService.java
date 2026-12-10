package com.velo.route.service;

import org.springframework.stereotype.Service;

import com.velo.route.domain.Coordinate;
import com.velo.route.domain.Route;

@Service
public class RouteService {
    private final RouteProvider routeProvider;

    public RouteService(RouteProvider routeProvider){
        this.routeProvider = routeProvider;
    }

    public Route getRoute(Coordinate from, Coordinate to){
        return routeProvider.calculateRoute(from, to);
    }
}
