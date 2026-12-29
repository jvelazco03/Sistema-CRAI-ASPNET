# Brain de persistencia CRAI
Orden de lectura: AGENTS.md, STATE.md, BASELINE.md, ARCHITECTURE.md, BUSINESS_RULES.md, ROADMAP.md, TEST_MATRIX.md, CHANGELOG_STATE.md, DIAGNOSTICO_FASE1.md, RUNBOOK_FASE2.md, EVIDENCIAS_FASE2.md, EVIDENCIAS_FASE3.md, adr/.
Git es fuente de verdad del código y documentación técnica no sensible. Mantener informes privados fuera de Git público. No sincronizar automáticamente Drive sin diseño y autorización. Cada actualización debe indicar fecha, SHA, estado y evidencia no sensible. Si hay conflicto, no sobrescribir: comparar y resolver con propietario.

- [Evidencias F3 complementarias](EVIDENCIAS_FASE3_COMPLEMENTARIAS.md): CRUD, Excel, auditoría y bloqueos de verificación.

- [Revalidación F3 2026-12-24](EVIDENCIAS_FASE3_REVALIDACION.md): tres runs, cuatro jobs por ejecución y límites de alcance.
- [ADR 0003](adr/0003-verificacion-multientorno.md): estrategia de CI aislada y actualización de assets.

- [Cierre técnico F3](EVIDENCIAS_FASE3_CIERRE.md): pruebas de los cuatro pendientes y límites.
- [Runbook recuperación y respaldo](RUNBOOK_FASE3_RECUPERACION.md): procedimiento administrativo sin producción.
- [ADR 0004](adr/0004-cierre-seguridad-laboratorio.md): decisiones de seguridad y alcance.

- [Arquitectura F4](ARQUITECTURA_FASE4.md): alcance, mapa de capas y criterios de salida.
- [ADR 0005](adr/0005-refactor-incremental.md): reglas puras, servicios de aplicación y alertas tipadas.

- [Evidencias F4](EVIDENCIAS_FASE4.md): run 51651973197, cuatro jobs, marcadores y alcance.

- [Plan F5](PLAN_FASE5.md): carga, accesibilidad, observabilidad y CI.
- [ADR 0006](adr/0006-quality-gates.md): criterios de calidad y límites.

- [Evidencias de cierre F5](EVIDENCIAS_FASE5.md): run 51659010519 success 4/4, resolución de bloqueo y métricas.

- [Plan F6](PLAN_FASE6.md): portafolio, capturas y titularidad.
- [ADR 0007](adr/0007-portfolio-evidence.md): evidencias visuales sintéticas y no despliegue.

- [Cierre F6](EVIDENCIAS_FASE6.md): ejecución, capturas y alcance.
- [Portafolio](../docs/portfolio/CASO_DE_ESTUDIO.md) y [galería](../docs/portfolio/CAPTURAS.md).

- [Plan F7](PLAN_FASE7.md) y [evidencias](EVIDENCIAS_FASE7.md).
- [ADR 0008](adr/0008-positioning-private.md): separación pública/privada.
- [Plantilla estática](../docs/portfolio/site/README.md).

- [Validación local](EVIDENCIAS_VALIDACION_LOCAL.md): compilación, regresión y catálogo interactivo documentados a partir de evidencias del propietario (2026-12-27).

- [F8 UX y catálogo](PLAN_FASE8.md), [ADR 0009](adr/0009-ux-catalog-dashboard.md) y [evidencias](EVIDENCIAS_FASE8.md).

- [Revisión complementaria F8](PLAN_REVISION_FASE8.md) y [evidencias](EVIDENCIAS_REVISION_FASE8.md): regresión, autorización y reintentos; revisión diff.

- [Plan F9](PLAN_FASE9.md) y [ADR 0010](adr/0010-operational-idempotency.md): idempotencia y requisitos operativos.

- [Evidencias F9A](EVIDENCIAS_FASE9.md): ejecución y límites.

- [ADR 0011](adr/0011-shared-auth-session.md): rotación y estado compartido F9B/C.

- [Cierre técnico F9](EVIDENCIAS_FASE9_CIERRE.md): ejecución final, 76 T PASS, dos IIS y límites.

- [Plan F10](PLAN_FASE10.md) y [runbook de preproducción](../docs/phase10/PRODUCTION_RUNBOOK.md).

- [Evidencias F10](EVIDENCIAS_FASE10.md): resultados y límites de primera ejecución.

- [Inventario de laboratorio F10B](../scripts/phase10/Get-LabReadiness.ps1): preflight de solo lectura.
