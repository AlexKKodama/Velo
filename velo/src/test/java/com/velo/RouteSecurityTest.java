package com.velo;

import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.List;

import javax.crypto.SecretKey;

import static org.junit.jupiter.api.Assertions.assertNull;
import org.junit.jupiter.api.Test;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import com.velo.account.domain.User;
import com.velo.account.repository.UserRepository;
import com.velo.account.service.JwtService;
import com.velo.route.domain.Route;
import com.velo.route.service.RouteProvider;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
public class RouteSecurityTest {
    @Container
    @ServiceConnection
    @SuppressWarnings("unused")
    static PostgreSQLContainer<?> postgres =
        new PostgreSQLContainer<>(
            DockerImageName.parse("postgis/postgis:18-3.6")
                .asCompatibleSubstituteFor("postgres")
        );

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtService jwtService;

    @Value("${JWT_SECRET}")
    private String jwtSecret;

    @MockitoBean
    private RouteProvider routeProvider;

    private static final String ROUTE_REQUEST = """
        {
            "from": {
                "lat": -23.5505,
                "lon": -46.6333
            },
            "to": {
                "lat": -23.5615,
                "lon": -46.6560
            }
        }
        """;

    private String generateTokenForUserId(Long userId){
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        return Jwts.builder()
            .subject(userId.toString())
            .issuer("velo-api")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(key)
            .compact();
    }

    @Test
    void shouldAllowAuthenticatedRouteRequest() throws Exception{
        User user = userRepository.save(
            new User(
                "routeuser",
                "routeuser@test.com",
                passwordEncoder.encode("password")
            )
        );

        String accessToken = jwtService.generateToken(user);

        Route expectedRoute = new Route(
            "encoded-polyline",
            1500.0,
            120000,
            List.of()
        );

        when(routeProvider.calculateRoute(
            org.mockito.ArgumentMatchers.any(),
            org.mockito.ArgumentMatchers.any()
        )).thenReturn(expectedRoute);

        mockMvc.perform(
            post("/route")
                .header(
                    "Authorization",
                    "Bearer " + accessToken
                )
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isOk());

        verify(routeProvider).calculateRoute(
            org.mockito.ArgumentMatchers.any(),
            org.mockito.ArgumentMatchers.any()
        );
    }

    @Test
    void shouldRejectUnauthenticatedRouteRequest() throws Exception{
        mockMvc.perform(
            post("/route")
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());

        verifyNoInteractions(routeProvider);
    }

    @Test
    void shouldRejectMalformedBearerHeader() throws Exception{
        mockMvc.perform(
            post("/route")
                .header(
                    "Authorization",
                    "Bearer "
                )
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());

        verifyNoInteractions(routeProvider);
    }

    @Test
    void shouldRejectTokenForNonexistantUser() throws Exception{
        String token = generateTokenForUserId(999999999L);

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());

        verifyNoInteractions(routeProvider);
    }

    @Test
    void shouldRejectExpiredToken() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String expiredToken = Jwts.builder()
            .subject("1")
            .issuer("velo-api")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(new Date(now.getTime() - 120_000))
            .expiration(new Date(now.getTime() - 60_000))
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + expiredToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectTokenWithWrongIssuer() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String token = Jwts.builder()
            .subject("1")
            .issuer("untrusted-issuer")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectTokenWithWrongAudience() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String token = Jwts.builder()
            .subject("1")
            .issuer("velo-api")
            .audience()
                .add("untrusted-client")
                .and()
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectInvalidSignature() throws Exception{
        String wrongSecret = "This-is-an-invalid-secret-for-the-test";
        SecretKey wrongKey = Keys.hmacShaKeyFor(
            wrongSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String token = Jwts.builder()
            .subject("1")
            .issuer("velo-api")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(wrongKey)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectMissingIssuer() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String token = Jwts.builder()
            .subject("1")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectMissingAudience() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        Date now = new Date();

        String token = Jwts.builder()
            .subject("1")
            .issuer("velo-api")
            .issuedAt(now)
            .expiration(new Date(now.getTime() + 60_000))
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());
    }

    @Test
    void shouldRejectTokenWithoutExpiration() throws Exception{
        SecretKey key = Keys.hmacShaKeyFor(
            jwtSecret.getBytes(StandardCharsets.UTF_8)
        );

        String token = Jwts.builder()
            .subject("1")
            .issuer("velo-api")
            .audience()
                .add("velo-client")
                .and()
            .issuedAt(new Date())
            .signWith(key)
            .compact();

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());

        verifyNoInteractions(routeProvider);
    }

    @Test
    void shouldRejectEmptyBearerToken() throws Exception{
        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer ")
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isUnauthorized());

        verifyNoInteractions(routeProvider);
    }

    @Test
    void shouldNotCreateHttpSession() throws Exception{
        User user = userRepository.save(
            new User(
                "statelessuser",
                "stateless@test.com",
                passwordEncoder.encode("password")
            )
        );

        String token = generateTokenForUserId(user.getId());

        when(routeProvider.calculateRoute(
            org.mockito.ArgumentMatchers.any(),
            org.mockito.ArgumentMatchers.any()
        )).thenReturn(
            new Route(
                "encoded-polyline",
                1500.0,
                120000,
                List.of()
            )
        );

        mockMvc.perform(
            post("/route")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(ROUTE_REQUEST)
        )
        .andExpect(status().isOk())
        .andDo(result ->
            assertNull(result.getRequest().getSession(false))
        );

    }
}
