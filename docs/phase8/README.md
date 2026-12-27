# CRAI | Modernización visual F8
Implementación real ASP.NET MVC, comprobada con datos sintéticos en Windows 2025/Edge. No es maqueta ni sitio desplegado. [Regresión aprobada](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52179556351) · [Evidencias técnicas](../../.brain/EVIDENCIAS_FASE8.md).

## Catálogo y panel de indicadores
![Catálogo administrador con indicadores, filtros y acciones](screenshots/catalog.jpg)
Los resultados reflejan el filtro; el stock bajo y agotados se limitan a la página visible.

## Acceso
![Acceso CRAI renovado, campos vacíos](screenshots/login.jpg)

## Bandeja
![Bandeja con reserva ficticia y total](screenshots/cart.jpg)

## Vista móvil
![Catálogo lector a 390 px](screenshots/mobile.jpg)

## Prueba local (Windows de desarrollo)
Clonar la rama en una carpeta nueva. Verificar Git, MSBuild, NuGet, .NET Framework 4.8, IIS Express, SQL LocalDB, Node.js, npm y Edge. Desde la raíz de la copia desechable:
```powershell
powershell.exe -NoProfile -File ".\scripts\phase3\Invoke-Regression.ps1"
```
No ejecutar sobre una instalación productiva ni datos reales. Asegurar puerto 54821 libre y cerrar cualquier demo anterior. El arnés inicia y cierra una instancia temporal. El resultado esperado es RESULT=REGRESSION_PASS. No es un servidor persistente. Validación interactiva por el propietario pendiente.
