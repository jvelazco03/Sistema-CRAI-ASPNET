# ADR 0005 — separación incremental sin reescritura
Fecha: 2026-12-24. Estado: aceptado y verificado en laboratorio (run 51651973197).
Contexto: MVC clásico operativo en laboratorio; existen reglas críticas SQL y dependencias legacy.
Decisión: extraer reglas puras al dominio, formato Excel y limitador a servicios locales, y alertas tipadas a presentación. Mantener transacción y esquema; eliminar lectura duplicada. Conservar sobrecarga de VentaDAO para compatibilidad. No añadir contenedor DI ni plataformas/paquetes.
Alternativas: reescritura .NET moderno o nuevos microservicios (rechazadas en F4 por costo y riesgo), ORM (sin necesidad demostrada), limitador distribuido (condicionado a topología futura).
Consecuencias: cambios acotados, reglas comprobables sin SQL, menos acoplamiento y JavaScript externo; MVC aún crea DAOs y Session es local. Las alertas se muestran en página, no como pop-up. Regresión verificada, despliegue requiere autorización aparte.
