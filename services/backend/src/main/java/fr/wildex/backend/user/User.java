package fr.wildex.backend.user;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "app_user")
public class User {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;
	private String fullName;
	private String username;
	private String email;
	private String passwordHash;
	private String bio;
	private String avatarUrl;
	private Instant createdAt = Instant.now();

	protected User() {
	}

	public User(String fullName, String username, String email, String passwordHash) {
		this.fullName = fullName;
		this.username = username;
		this.email = email;
		this.passwordHash = passwordHash;
	}

	public Long getId() { return id; }
	public String getFullName() { return fullName; }
	public String getUsername() { return username; }
	public String getEmail() { return email; }
	public String getPasswordHash() { return passwordHash; }
	public String getBio() { return bio; }
	public String getAvatarUrl() { return avatarUrl; }
	public Instant getCreatedAt() { return createdAt; }
}
