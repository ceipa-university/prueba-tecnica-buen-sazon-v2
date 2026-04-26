# Prueba Técnica — Migración de Sistema Legacy

## Contexto

"El Buen Sazón" es un restaurante familiar que lleva 12 años operando con un sistema interno desarrollado en **ASP.NET WebForms (.NET Framework 4.7.2)** con **SQL Server**.

El sistema funciona — pero tiene todos los problemas típicos del código legacy: lógica de negocio mezclada con la UI en los `code-behind`, queries SQL inline, sin inyección de dependencias, sin separación de capas, sin tests, manejo de errores genérico y código repetido entre pantallas.

El dueño quiere modernizar. **Tu trabajo es migrarlo.**

---

## Lo que hace el sistema actual

El sistema tiene **3 pantallas funcionales**. El proyecto `LegacyRestaurante/` es la especificación viva: léelo, córrelo y úsalo para entender el comportamiento que debes replicar.

### 1. Gestión del Menú (`Menu.aspx`)
- CRUD completo de platos (nombre, descripción, precio, categoría, disponibilidad)
- Filtro por categoría
- Activar / desactivar platos
- Validación de nombre duplicado
- No permite eliminar platos con pedidos asociados

### 2. Pedidos (`Pedidos.aspx`)
- Crear pedidos asociados a una mesa y un mesero
- No permite abrir dos pedidos en la misma mesa
- Agregar platos al pedido con cantidad y notas
- Si se agrega un plato que ya está en el pedido, suma la cantidad
- Solo se pueden agregar platos a pedidos en estado "Abierto"
- Calcular total automáticamente
- Máquina de estados: `Abierto → En Preparación → Listo → Entregado → Cerrado`
- No avanza de "Abierto" a "En Preparación" si el pedido no tiene platos

### 3. Reportes de Ventas (`Reportes.aspx`)
- Filtro por rango de fechas
- Solo cuenta pedidos en estado "Entregado" o "Cerrado" como ventas
- Resumen general: total de ventas, cantidad de pedidos, ticket promedio
- Plato estrella: el más vendido (por cantidad) en el período
- Ventas por categoría con porcentaje del total
- Detalle por plato

---

## Entorno legacy

En este repositorio encuentras el sistema original tal cual está en producción:

- Solución de Visual Studio (`LegacyRestaurante.sln`) con el proyecto WebForms.
- Script de la base de datos original (`setup_sqlserver.sql`) con el schema de SQL Server y datos semilla (24 platos, 18 pedidos, ~61 detalles).

Levantar el legacy y restaurar su base de datos forma parte del ejercicio. Puedes resolverlo como prefieras.

> El código legacy contiene **bugs y malas prácticas — algunos intencionales**. Detectarlos y decidir qué hacer con ellos es parte de la evaluación. Documenta lo que encuentres.

---

## Tu misión

Migrar este sistema a un stack moderno:

- **Backend:** **.NET 10** (obligatorio).
- **Base de datos destino:** **PostgreSQL en Docker**. Entrega el `Dockerfile` (o `docker-compose.yml`) que levanta la base. El schema destino lo diseñas tú a partir del original.
- **Frontend:** el framework que prefieras.
- **API REST** consumible por el frontend.

### Requisitos de entrega

1. Migración funcional completa de las 3 pantallas, respetando las reglas de negocio.
2. Arquitectura de capas moderna, con **justificación técnica** de las decisiones (ADR breve o sección en el README).
3. **Historial de commits coherente** que cuente la historia de la migración.
4. **README** con instrucciones de levantamiento del proyecto.

---

## Entrega

Envía el enlace al **repositorio público de GitHub** con tu solución.

**Plazo:** 5 días calendario desde que recibes la prueba.

---

## Preguntas

Si tienes dudas sobre la lógica de negocio, escríbenos. Preferimos que preguntes a que asumas.
