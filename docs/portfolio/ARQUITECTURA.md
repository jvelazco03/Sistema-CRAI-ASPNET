# Arquitectura técnica
## Componentes
```mermaid
flowchart LR
  U[Admin / Alumno] --> V[Razor y Bootstrap]
  V --> C[Controladores MVC]
  C --> A[CraiAuthorize / CraiAdmin / CSRF]
  C --> L[LibroRules y CartRules]
  C --> E[ExcelCatalog]
  C --> T[LoginThrottle]
  C --> F[FlashMessage]
  C --> R[DAO_Implement]
  R --> S[(SQL Server)]
  A --> R
```
La aplicación conserva cuatro proyectos: Gestion de biblotecas vFinal (MVC), Dominio.Dominio (entidades y reglas), Dominio.Repositorio (contratos existentes) y DAO_Implement (ADO.NET). Los controladores aún instancian DAO; no se presume inversión total de dependencias. La sesión y el limitador son locales al proceso.

## Modelo relacional (esquema observado)
```mermaid
erDiagram
    ROL ||--o{ USUARIO : asigna
    EDITORIAL |o--o{ LIBRO : publica
    USUARIO ||--o{ VENTA_CABECERA : registra
    VENTA_CABECERA ||--o{ VENTA_DETALLE : contiene
    LIBRO ||--o{ VENTA_DETALLE : referencia
    ROL {
      int IdRol PK
      string Nombre
    }
    USUARIO {
      int IdUsuario PK
      string NombreUsuario
      int IdRol FK
    }
    EDITORIAL {
      int CodigoEditorial PK
      string Nombre
    }
    LIBRO {
      string CodigoLibro PK
      int CodigoEditorial FK
      decimal Precio
      int Stock
    }
    VENTA_CABECERA {
      int IdVenta PK
      int IdUsuario FK
      decimal Total
    }
    VENTA_DETALLE {
      int IdVenta PK, FK
      string CodigoLibro PK, FK
      int Cantidad
      decimal PrecioUnitario
    }
```
Representación conceptual de seis tablas, no DDL exhaustivo. La referencia editorial admite NULL en el esquema; el detalle tiene clave primaria compuesta.

## Flujo de circulación interno
```mermaid
sequenceDiagram
    actor U as Alumno o Admin
    participant C as MVC
    participant D as VentaDAO
    participant S as SQL Server
    U->>C: Selecciona libro y cantidad
    C->>D: Procesar carrito interno autenticado
    D->>S: Inicia transacción
    D->>S: Descuenta stock condicionado y obtiene precio
    alt Stock y datos válidos
      D->>S: Inserta cabecera y detalle
      D->>S: Commit
      D-->>C: Confirmación
    else Stock insuficiente o error
      D->>S: Rollback
      D-->>C: Resultado controlado
    end
    C-->>U: Actualiza interfaz
```
Sin pasarela de pago. Evidencias: [F4](../../.brain/EVIDENCIAS_FASE4.md) y [F5](../../.brain/EVIDENCIAS_FASE5.md).
