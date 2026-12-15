package fr.wildex.backend.user;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

	Optional<User> findByEmail(String email);

	boolean existsByEmail(String email);

	boolean existsByUsername(String username);

	@Query(value = "SELECT count(DISTINCT species_id) FROM observation WHERE user_id = :userId", nativeQuery = true)
	long countSpecies(Long userId);

	@Query(value = "SELECT count(*) FROM observation WHERE user_id = :userId", nativeQuery = true)
	long countObservations(Long userId);
}
