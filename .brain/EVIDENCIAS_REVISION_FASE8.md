# Revisión complementaria F8 — cierre técnico en laboratorio
Fecha 2026-12-28 (Lima). Base d483004dfeaf8d82aa651279478f8aad55cf175f; arnés probado 6951097ab711fb72d0c61bcb1173623449e7ad99; rama professionalization/phase-8-abuse-review.
Run https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52318148009, job 161805691071, Windows 2025, success 1/1, RESULT=REGRESSION_PASS, 62 marcadores T PASS distintos (incluyen 9 nuevos T22; T20 captura de F8 no reejecutado). Restore/build y LocalDB al primer intento PASS.
## Diff F8
Comparación 72a45faaa0b6df151738d9be2068dbf294298b3f...d483004dfeaf8d82aa651279478f8aad55cf175f: 27 archivos. Revisados los cambios de aplicación (11 archivos), pruebas, workflow y documentación. En C# solamente nuevo campo/mapeo TotalRegistros; no cambios de DAO, SQL, dominio, autenticación, autorización o configuración. Razor conserva formularios POST y antiforgery, codificación de datos y controles por rol. Indicadores limitados a consulta/página, CSS local. La revisión no sustituye una auditoría integral. Sin regresiones bloqueantes detectadas en alcance.
## T22 (laboratorio sintético)
| Grupo | Resultado |
|---|---|
| T22_ABUSE_PREFLIGHT | PASS — entorno aislado, cuentas y datos generados |
| T22_CROSS_SESSION_CSRF | PASS — rechazo de solicitudes no correspondientes a la sesión |
| T22_ROLE_IDENTITY | PASS — autorización y vinculación de identidad |
| T22_BASKET_ISOLATION | PASS — bandejas independientes |
| T22_RETRY_ADD_BOUNDS | PASS — cantidades acotadas, sin mutación de SQL al agregar |
| T22_RETRY_CHECKOUT | PASS — confirmación repetida de la misma bandeja, una única venta |
| T22_OWNER_BINDING | PASS — titular y precio establecidos por servidor |
| T22_RETRY_AFTER_FAILURE | PASS — rollback, repetición fallida sin cambios y recuperación única |
| T22_LOGIN_RETRY_SESSIONS | PASS — límite de intentos observado incluso entre sesiones nuevas |
## Regresión y rendimiento
T01, autorización/CSRF, catálogo CRUD, Excel, concurrencia, rollback, migración, cuentas, T17/T19/T21: PASS según marcadores del run. LocalDB listo en un intento. Carga: 2000 títulos, 120 GET exitosos, 6 clientes, p95 42 ms, máximo 51 ms, total 675 ms, T19_LOAD_INTEGRITY PASS. No SLA.
## Límites
No se ejecutó en PC del propietario ni contra producción. No se reejecutaron jobs independientes de dependencias o backup/restore, ni T20, y no se simularon múltiples workers. El control de reintentos se acredita en los escenarios ensayados; idempotencia persistente y ciclo de vida de sesión requieren validación adicional antes de producción. Mantener datos confidenciales y diagnósticos privados fuera del repositorio público. Sin cambios funcionales, pagos, despliegue ni merge. Master esperado 300b64ecf422a545f5172c21af33802fe1b3ef52.
