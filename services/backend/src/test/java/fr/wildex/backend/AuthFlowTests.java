package fr.wildex.backend;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Import(TestcontainersConfiguration.class)
@SpringBootTest
@AutoConfigureMockMvc
class AuthFlowTests {

	@Autowired
	MockMvc mvc;

	@Test
	void inscriptionConnexionPuisProfil() throws Exception {
		var register = """
				{"fullName":"Axel Test","username":"axel_t","email":"Axel@Test.fr","password":"motdepasse"}""";
		mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(register))
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.token", notNullValue()))
				.andExpect(jsonPath("$.user.username").value("axel_t"));

		// même email (casse différente) -> refusé
		mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
						.content(register.replace("axel_t", "autre")))
				.andExpect(status().isConflict());

		mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
						.content("{\"email\":\"axel@test.fr\",\"password\":\"mauvais\"}"))
				.andExpect(status().isUnauthorized());

		var body = mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
						.content("{\"email\":\"axel@test.fr\",\"password\":\"motdepasse\"}"))
				.andExpect(status().isOk())
				.andReturn().getResponse().getContentAsString();
		var token = body.replaceAll(".*\"token\":\"([^\"]+)\".*", "$1");

		mvc.perform(get("/api/me").header("Authorization", "Bearer " + token))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.fullName").value("Axel Test"))
				.andExpect(jsonPath("$.speciesCount").value(0));

		mvc.perform(get("/api/me")).andExpect(status().isUnauthorized());
	}
}
