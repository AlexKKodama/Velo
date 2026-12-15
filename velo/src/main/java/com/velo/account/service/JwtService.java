package com.velo.account.service;

import java.nio.charset.StandardCharsets;
import java.util.Date;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.velo.account.domain.User;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

@Service
public class JwtService {
    private static final long ACCESS_TOKEN_EXPIRATION = 15 * 60 * 1000L;

    private final SecretKey key;
    private final String issuer;
    private final String audience;

    public JwtService(
        @Value("${JWT_SECRET}") String secret,
        @Value("${jwt.issuer}") String issuer,
        @Value("${jwt.audience}") String audience
    ){
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.issuer = issuer;
        this.audience = audience;
    }

    public String generateToken(User user){
        Date now = new Date();

        return Jwts.builder()
                .subject(user.getId().toString())
                .issuer(issuer)
                .audience()
                    .add(audience)
                    .and()
                .claim("email", user.getEmail())
                .issuedAt(now)
                .expiration(
                    new Date(now.getTime() + ACCESS_TOKEN_EXPIRATION)
                )
                .signWith(key)
                .compact();
    }

    private Claims extractAllClaims(String token){
        return Jwts.parser()
            .verifyWith(key)
            .build()
            .parseSignedClaims(token)
            .getPayload();
    }

    public String extractUserId(String token){
        return extractAllClaims(token).getSubject();
    }

    public String extractEmail(String token){
        return extractAllClaims(token).get("email", String.class);
    }

    public boolean isTokenValid(String token){
        if(token == null || token.isBlank()){
            return false;
        }

        try{
            Claims claims = extractAllClaims(token);

            return claims.getSubject() != null
                && !claims.getSubject().isBlank()
                && claims.getExpiration() != null
                && issuer.equals(claims.getIssuer())
                && claims.getAudience() != null
                && claims.getAudience().contains(audience);

        } catch(JwtException | IllegalArgumentException e){
            return false;
        }
    }

    public boolean isTokenValid(String token, User user){
        if(!isTokenValid(token)){
            return  false;
        }

        try{
            return extractUserId(token).equals(user.getId().toString());
        } catch(JwtException | IllegalArgumentException e){
            return false;
        }
    }
}
