package com.focusforge.api.auth;

import com.focusforge.api.user.User;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.UUID;

@Service
public class JwtService {
    private final String issuer;
    private final String secret;
    private final long accessMinutes;

    public JwtService(@Value("${focusforge.jwt.issuer}") String issuer,
                      @Value("${focusforge.jwt.secret}") String secret,
                      @Value("${focusforge.jwt.access-token-minutes}") long accessMinutes) {
        this.issuer = issuer;
        this.secret = secret;
        this.accessMinutes = accessMinutes;
    }

    public String generate(User user) {
        Instant now = Instant.now();
        return Jwts.builder()
                .setIssuer(issuer)
                .setSubject(user.getId().toString())
                .setIssuedAt(Date.from(now))
                .setExpiration(Date.from(now.plusSeconds(accessMinutes * 60)))
                .claim("email", user.getEmail())
                .claim("roles", user.getRoles())
                .claim("plan", "FREE")
                .signWith(Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8)), SignatureAlgorithm.HS256)
                .compact();
    }

    public UUID subject(String token) {
        String subject = Jwts.parserBuilder()
                .setSigningKey(Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8)))
                .requireIssuer(issuer)
                .build()
                .parseClaimsJws(token)
                .getBody()
                .getSubject();
        return UUID.fromString(subject);
    }
}

