/// Reloj inyectable para operaciones que dependen de la hora actual.
typedef AuthClock = DateTime Function();

/// Reloj por defecto basado en el sistema.
DateTime systemAuthClock() => DateTime.now();
