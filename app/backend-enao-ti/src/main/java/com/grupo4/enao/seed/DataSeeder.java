package com.grupo4.enao.seed;

import com.grupo4.enao.model.Applicant;
import com.grupo4.enao.model.ApplicationData;
import com.grupo4.enao.model.ExamResult;
import com.grupo4.enao.model.Role;
import com.grupo4.enao.model.User;
import com.grupo4.enao.repository.ApplicantRepository;
import com.grupo4.enao.repository.ExamResultRepository;
import com.grupo4.enao.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * Seeding por datos vacios.
 *
 * Este sembrado NO se controla con una variable de entorno porque el criterio
 * de ejecucion ahora es otro: solo inserta si la tabla correspondiente esta
 * vacia. Si la base ya tiene usuarios o postulantes, no hace nada. Eso evita
 * duplicaciones y deja el mismo comportamiento tanto en desarrollo como en el
 * despliegue con contenedores.
 */
@Component
@RequiredArgsConstructor
@Slf4j
@Order(0)
public class DataSeeder implements CommandLineRunner {

    private final ApplicantRepository applicantRepository;
    private final ExamResultRepository examResultRepository;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${enao.seed.admin-password:}")
    private String adminPassword;

    @Value("${enao.seed.maintainer-password:}")
    private String maintainerPassword;

    @Value("${enao.seed.demo-password:}")
    private String demoPassword;

    @Override
    public void run(String... args) {
        seedUsersIfEmpty();
        seedDemoApplicantIfEmpty();
    }

    /** Inserta los dos usuarios del personal solo cuando la tabla users este vacia. */
    private void seedUsersIfEmpty() {
        if (userRepository.count() > 0) {
            log.debug("sembrado de usuarios omitido: la tabla users ya tiene datos");
            return;
        }
        if (!isSet(adminPassword) || !isSet(maintainerPassword)) {
            log.warn("sembrado de usuarios omitido: la tabla users esta vacia pero faltan los passwords");
            return;
        }
        userRepository.save(User.builder()
                .username("admin")
                .passwordHash(passwordEncoder.encode(adminPassword))
                .fullName("Administrador ASPEFO")
                .role(Role.ADMIN)
                .build());

        userRepository.save(User.builder()
                .username("maintainer")
                .passwordHash(passwordEncoder.encode(maintainerPassword))
                .fullName("Mantenedor ENAO")
                .role(Role.MAINTAINER)
                .build());
        log.info("usuarios iniciales creados porque la tabla users estaba vacia");
    }

    /** Inserta el postulante demo y su resultado solo cuando la tabla applicants este vacia. */
    private void seedDemoApplicantIfEmpty() {
        if (applicantRepository.count() > 0) {
            log.debug("sembrado del postulante demo omitido: la tabla applicants ya tiene datos");
            return;
        }
        if (!isSet(demoPassword)) {
            log.warn("sembrado del postulante demo omitido: la tabla applicants esta vacia pero falta el password");
            return;
        }
        Applicant demo = Applicant.builder()
                .fullName("JEAN PIERRE MENDOZA SALAR")
                .docType("DNI")
                .docNumber("72345678")
                .email("j.mendoza@unmsm.edu.pe")
                .phone("987654321")
                .emergencyContact("Maria Salar")
                .emergencyPhone("912345678")
                .address("Av. Universitaria 123, Lima")
                .passwordHash(passwordEncoder.encode(demoPassword))
                .applicationData(ApplicationData.builder()
                        .university("UNMSM - Universidad Nacional Mayor de San Marcos")
                        .internationalUniversity(false)
                        .organization(ApplicationData.SponsoringOrganization.MINSA)
                        .bank("Banco de la Nacion")
                        .receiptCode("OP-98234123")
                        .status(ApplicationData.ApplicationStatus.VALIDATED)
                        .build())
                .build();

        demo = applicantRepository.save(demo);
        examResultRepository.save(ExamResult.builder()
                .applicant(demo)
                .score(85.5)
                .maximumScore(100.0)
                .status(ExamResult.Status.PUBLISHED)
                .build());
        log.info("postulante demo creado porque la tabla applicants estaba vacia");
    }

    private boolean isSet(String value) {
        return value != null && !value.isBlank();
    }
}
