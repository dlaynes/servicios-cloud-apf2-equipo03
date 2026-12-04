package com.grupo4.enao.observability;

import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Counter;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Ingesta de eventos de telemetria del navegador.
 *
 * El frontend envia errores de JavaScript, recursos y llamadas API. Los
 * eventos no se persisten ni guardan datos personales: se recortan, se
 * normalizan y se transforman en contadores Prometheus para Grafana.
 */
@RestController
@RequestMapping("/api/client-logs")
@RequiredArgsConstructor
public class ClientTelemetryController {

    private static final Logger log = LoggerFactory.getLogger(ClientTelemetryController.class);
    private static final int MAX_EVENTS_PER_REQUEST = 20;
    private static final int MAX_TEXT_CHARACTERS = 500;
    private static final Set<String> ALLOWED_LEVELS = Set.of("error", "warning", "info");
    private static final Set<String> ALLOWED_TYPES = Set.of(
            "javascript_error",
            "unhandled_rejection",
            "resource_error",
            "api_network_error",
            "api_http_error",
            "react_error"
    );

    private final MeterRegistry meterRegistry;

    /**
     * Lote de eventos recibidos desde el navegador.
     */
    public record ClientTelemetryEvent(
            String level,
            String type,
            String message,
            String source,
            String route,
            Integer line,
            Integer column,
            String stack
    ) {
    }

    /**
     * Envolvente para poder enviar varios eventos en una sola peticion.
     */
    public record ClientTelemetryBatch(List<ClientTelemetryEvent> events) {
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> ingest(@RequestBody ClientTelemetryBatch batch) {
        List<ClientTelemetryEvent> events = batch == null || batch.events() == null
                ? List.of()
                : batch.events();

        int accepted = 0;
        for (ClientTelemetryEvent event : events) {
            if (event == null || accepted >= MAX_EVENTS_PER_REQUEST) {
                continue;
            }

            String level = normalize(event.level(), "error", ALLOWED_LEVELS);
            String type = normalize(event.type(), "javascript_error", ALLOWED_TYPES);
            String source = clip(event.source(), 120);
            String route = clip(event.route(), 200);
            int line = positiveOrNull(event.line());
            int column = positiveOrNull(event.column());

            Counter.builder("aspefo_client_errors")
                    .description("Errores y warnings capturados desde el navegador")
                    .tag("level", level)
                    .tag("type", type)
                    .register(meterRegistry)
                    .increment();

            log.warn(
                    "Client telemetry level={} type={} source={} route={} line={} column={} message={}",
                    level,
                    type,
                    source,
                    route,
                    line,
                    column,
                    clip(event.message(), MAX_TEXT_CHARACTERS)
            );
            accepted++;
        }

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", "ACCEPTED");
        body.put("received", events.size());
        body.put("accepted", accepted);
        body.put("service", "backend-enao");
        return ResponseEntity.accepted().body(body);
    }

    private String normalize(String value, String fallback, Set<String> allowed) {
        String result = value == null ? null : value.trim().toLowerCase(Locale.ROOT);
        return allowed.contains(result) ? result : fallback;
    }

    private String clip(String value, int maxLength) {
        if (value == null || value.isBlank()) {
            return null;
        }
        String trimmed = value.strip();
        // Elimina tokens JWT o Bearer si el navegador los incluyera por error.
        trimmed = trimmed.replaceAll("(?i)bearer\\s+[A-Za-z0-9._-]+", "[token]");
        return trimmed.length() <= maxLength ? trimmed : trimmed.substring(0, maxLength);
    }

    private int positiveOrNull(Integer value) {
        return value == null || value <= 0 ? 0 : value;
    }
}
