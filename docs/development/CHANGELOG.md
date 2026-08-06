# Changelog

## [Unreleased]

- Estructura inicial de documentación añadida al proyecto.

## SB-022 — Authentication & Authorization (2026-08-03)

- Feature `authentication` tipada: login, logout, sesiones, restauración de
  sesión, forgot password, `AuthController` con estados
  loading/error/empty/success y errores tipados (`AuthFailureType`).
- Feature `authorization`: catálogo de permisos (~36), 8 roles de sistema,
  matriz deny-by-default, `AuthorizationService`, repositorios y datasources
  Memory, contexto de organización activa.
- Guard de rutas centralizado (`auth_redirect.dart`) con rutas públicas,
  exigencia de organización activa y permisos por ruta; `super_admin` como
  bypass.
- Router con `refreshListenable` (`routerRefresh`) y `routerContainer` global
  con `UncontrolledProviderScope`.
- Splash conectado a la restauración de sesión.
- Migración SQL `20260731000002_auth_authorization.sql` (incremental sobre V1).
- Legacy de auth eliminado (usecases, entidades duplicadas, datasource remoto
  obsoleto).
- Tests: 48 nuevos (227 total), analyze 0 errores / 0 warnings.
