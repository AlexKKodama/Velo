package com.velo.config;

import java.io.IOException;
import java.util.List;
import java.util.Optional;

import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import com.velo.account.domain.User;
import com.velo.account.repository.UserRepository;
import com.velo.account.service.JwtService;

import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class JwtAuthenticationFilter extends OncePerRequestFilter{
    private final JwtService jwtService;
    private final UserRepository userRepository;

    public JwtAuthenticationFilter(
        JwtService jwtService,
        UserRepository userRepository
    ){
        this.jwtService = jwtService;
        this.userRepository = userRepository;
    }

    @Override
    protected void doFilterInternal(
        HttpServletRequest request,
        HttpServletResponse response,
        FilterChain filterChain
    ) throws ServletException, IOException{
        String authHeader = request.getHeader("Authorization");

        if(authHeader == null || !authHeader.startsWith("Bearer ")){
            filterChain.doFilter(request, response);
            return;
        }

        String token = authHeader.substring(7);

        try{
            if(!jwtService.isTokenValid(token)){
                filterChain.doFilter(request, response);
                return;
            }

            Long userId = Long.valueOf(jwtService.extractUserId(token));

            Optional<User> optionalUser = userRepository.findById(userId);

            if(optionalUser.isPresent()
               && SecurityContextHolder.getContext().getAuthentication() == null){

                User user = optionalUser.get();

                UsernamePasswordAuthenticationToken authentication =
                    new UsernamePasswordAuthenticationToken(
                        user,
                        null,
                        List.of()
                    );

                authentication.setDetails(
                    new org.springframework.security.web.authentication
                        .WebAuthenticationDetailsSource()
                        .buildDetails(request)
                );

                SecurityContext context = SecurityContextHolder.createEmptyContext();

                context.setAuthentication(authentication);

                SecurityContextHolder.setContext(context);
            }

        }catch(JwtException | IllegalArgumentException e){

        }

        filterChain.doFilter(request, response);
    }
}
