package fr.wildex.backend.auth;

import fr.wildex.backend.user.User;
import fr.wildex.backend.user.UserRepository;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.time.Instant;
import java.util.Locale;

@RestController
@RequestMapping("/api")
class AuthController {

	private static final Duration TOKEN_VALIDITY = Duration.ofDays(7);

	private final UserRepository users;
	private final PasswordEncoder passwordEncoder;
	private final JwtEncoder jwtEncoder;

	AuthController(UserRepository users, PasswordEncoder passwordEncoder, JwtEncoder jwtEncoder) {
		this.users = users;
		this.passwordEncoder = passwordEncoder;
		this.jwtEncoder = jwtEncoder;
	}

	record RegisterRequest(
			@NotBlank @Size(max = 100) String fullName,
			@NotBlank @Pattern(regexp = "[A-Za-z0-9_.]{3,30}") String username,
			@NotBlank @Email @Size(max = 255) String email,
			@NotBlank @Size(min = 8, max = 72) String password) {
	}

	record LoginRequest(@NotBlank String email, @NotBlank String password) {
	}

	record Profile(String fullName, String username, String bio, String avatarUrl,
			long speciesCount, long observationsCount, long daysActive) {
	}

	record AuthResponse(String token, Profile user) {
	}

	@PostMapping("/auth/register")
	@ResponseStatus(HttpStatus.CREATED)
	AuthResponse register(@Valid @RequestBody RegisterRequest req) {
		var email = req.email().trim().toLowerCase(Locale.ROOT);
		if (users.existsByEmail(email)) {
			throw new ResponseStatusException(HttpStatus.CONFLICT, "Cet email est déjà utilisé");
		}
		if (users.existsByUsername(req.username())) {
			throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce nom d'utilisateur est déjà pris");
		}
		var user = users.save(new User(req.fullName().trim(), req.username(), email, passwordEncoder.encode(req.password())));
		return new AuthResponse(token(user), profile(user));
	}

	@PostMapping("/auth/login")
	AuthResponse login(@Valid @RequestBody LoginRequest req) {
		var user = users.findByEmail(req.email().trim().toLowerCase(Locale.ROOT))
				.filter(u -> passwordEncoder.matches(req.password(), u.getPasswordHash()))
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect"));
		return new AuthResponse(token(user), profile(user));
	}

	@GetMapping("/me")
	Profile me(@AuthenticationPrincipal Jwt jwt) {
		return users.findById(Long.valueOf(jwt.getSubject()))
				.map(this::profile)
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED));
	}

	private String token(User user) {
		var now = Instant.now();
		var claims = JwtClaimsSet.builder()
				.subject(user.getId().toString())
				.issuedAt(now)
				.expiresAt(now.plus(TOKEN_VALIDITY))
				.build();
		return jwtEncoder.encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims)).getTokenValue();
	}

	private Profile profile(User user) {
		long daysActive = Duration.between(user.getCreatedAt(), Instant.now()).toDays() + 1;
		return new Profile(user.getFullName(), user.getUsername(), user.getBio(), user.getAvatarUrl(),
				users.countSpecies(user.getId()), users.countObservations(user.getId()), daysActive);
	}
}
