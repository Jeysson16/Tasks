## Visión General
- App móvil Android/iOS para planificar, priorizar y reprogramar actividades personales con IA.
- Stack obligatorio: Flutter estable, Clean Architecture feature-based, Bloc/Cubit, Supabase (Auth, PostgreSQL, RLS, Realtime, Edge Functions), Hive (offline-first), Gemini API, notificaciones locales y push.

## Arquitectura de Proyecto (Clean Architecture + Feature-based)
- Capas:
  - core: temas, responsive, router, di, errores, utilidades.
  - data: datasources (remote Supabase, local Hive), mapeadores, DTOs.
  - domain: entidades, repositorios abstractos, casos de uso.
  - application: blocs/cubits, orquestación, validaciones.
  - features: home, calendar, activities, profile, notifications, ai-assistant, settings.
- Estructura por feature:
  - feature_name/
    - domain/ (entities, usecases, repositories)
    - data/ (models, adapters, remote/local datasource)
    - presentation/
      - pages/ (Slivers, NestedScrollView)
      - widgets/
      - bloc/ o cubit/
      - animations/
- State Management:
  - Bloc para flujos complejos (sync, auth, calendario, IA).
  - Cubit para componentes UI simples (filtros, toggles, hojas modales).
- Navegación:
  - GoRouter con rutas protegidas por AuthGuard.
- DI:
  - get_it + injectable para registrar repositorios, casos de uso, clientes Supabase, Hive boxes, servicios de notificaciones y Gemini.

## Modelo de Datos (principal)
- Activity: id, userId, title, description, category, priority, startAt, endAt, status, estimatedMinutes, location?, participants?, recurrence?, createdAt, updatedAt.
- Notification: id, userId, activityId?, type(reminder|warning|suggestion|summary), title, body, scheduledAt, sentAt, readAt, source(system|ai), priority, actionRequired(bool), metadata(jsonb).
- UserSettings: notificationPreferences, quietHours, timezone, aiAggressiveness, calendarSync, devicePushToken.
- Analytics: userId, dayLoadIndex, ignoredRemindersCount, preferredHours, completionRate, focusWindows.

## Esquema Supabase (PostgreSQL)
```sql
create table activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  category text,
  priority int not null default 2,
  start_at timestamptz not null,
  end_at timestamptz not null,
  status text not null default 'scheduled',
  estimated_minutes int,
  recurrence jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_id uuid references activities(id) on delete set null,
  type text not null,
  title text not null,
  body text not null,
  scheduled_at timestamptz,
  sent_at timestamptz,
  read_at timestamptz,
  source text not null default 'system',
  priority int not null default 2,
  action_required boolean not null default false,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create table user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  timezone text not null default 'UTC',
  notification_preferences jsonb not null default '{}',
  quiet_hours jsonb,
  ai_aggressiveness int not null default 2,
  device_push_token text,
  updated_at timestamptz not null default now()
);
```

## RLS (Row Level Security)
```sql
alter table activities enable row level security;
alter table notifications enable row level security;
alter table user_settings enable row level security;

create policy activities_owner on activities
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy notifications_owner on notifications
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy user_settings_owner on user_settings
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
```

## Edge Functions (Supabase)
- Función schedule_push_notifications:
  - Entrada: activity_id, user_id.
  - Lógica: calcula recordatorios push según prioridad, historial y quiet_hours; programa mensajes en FCM/APNs; guarda registros en notifications.
- Función ai_replan_activity:
  - Entrada: actividad y contexto; consulta Gemini; propone nueva ventana; aplica cambios si usuario acepta; emite push "suggestion".
- Función daily_summary:
  - Genera resumen inteligente cada mañana con carga del día y sugerencias.

## Realtime
- Suscripción al canal activities:user_id para reflejar cambios en tiempo real en la vista día/semana.
- Suscripción a notifications:user_id para mostrar banners y hojas modales al recibir nuevas alertas.

## Almacenamiento Local (Hive)
- Boxes: activities, notifications, user_settings, event_queue, analytics.
- Event Queue:
  - Encola acciones (create/update/delete activity, mark read notification).
  - Reintenta y sincroniza al reconectar; resoluciones de conflicto: last-write-wins con merge de campos no críticos; si existe solapamiento de horarios → crea notificación warning.

## Sistema de Notificaciones
- Locales (flutter_local_notifications):
  - Recordatorios previos (T-30/T-10/T-5 según prioridad).
  - Inicio de actividad y aviso de vencimiento.
  - Detección de simultáneas (scan local + cache) con alerta confirmable.
- Push (Supabase + FCM/APNs):
  - Cambios en calendario, reprogramaciones IA, alertas críticas, resúmenes diarios.
- Inteligentes (IA-driven):
  - Basadas en reglas y señales: prioridad, categoría, hora actual, estado usuario (ocupado/libre), historial, decisiones previas.

## Reglas de Disparo (resumen operativo)
- Alta prioridad: anticipar con mayor insistencia; duplicar canal si no leído en 10 min.
- Simultáneas: warning con acciones Aceptar/Reprogramar/Posponer.
- Usuario ignora 2 recordatorios: reducir frecuencia y ofrecer resumen.
- Cambio por IA: notificación explicativa con racional y opción deshacer.

## Prompts y Lógica IA (Gemini)
- Prompt base organización:
```
Contexto usuario: {timezone, quiet_hours, preferencias, historial}
Actividades: [{title, start_at, end_at, prioridad, categoría}]
Objetivo: Minimizar solapamientos y sobrecarga, respetar quiet_hours.
Devuelve: plan del día, sugerencias de reprogramación, nivel de insistencia por actividad.
```
- Prompt reprogramación puntual:
```
Actividad: {title, ventana actual}
Conflictos: {lista}
Historial: {ignores, performance por hora}
Devuelve: nueva ventana óptima + justificación breve.
```
- Controles:
  - Guardrails: nunca programar en quiet_hours salvo alerta crítica.
  - Priorización: 3 niveles (1 alta, 2 media, 3 baja) mapeados a tiempos de recordatorio.

## UX y UI (inspirada en el diseño adjunto)
- Home:
  - Header con saludo, avatar, buscador.
  - Sección "My Task" en cards con progreso y avatares.
  - "Latest Project" lista compacta.
  - FAB para nueva actividad.
- Calendario diario:
  - Carrusel de días (chips con selección), SliverAppBar colapsable.
  - Timeline "Today Task" con tarjetas coloreadas por prioridad.
- Perfil:
  - Métricas: Total, Completadas, Pendientes.
- Notificaciones UI:
  - Snackbars controlados para eventos menores.
  - Bottom sheets para warnings/suggestions con acciones rápidas: Posponer, Reprogramar, Completar.
  - Dialogs solo para críticas.
- Animaciones:
  - Hero en navegación, Fade/Slide sutil en tarjetas, ImplicitlyAnimatedList al actualizar.
- Responsividad:
  - LayoutBuilder + breakpoints; tablet con dos paneles (calendario + detalle).

## Flujos Clave
- Crear actividad (voz/texto) → IA analiza carga y conflictos → genera notificaciones locales y programa push en backend → usuario acepta/ajusta/rechaza.
- Realtime: cambios de otro dispositivo reflejados; se vuelven a evaluar triggers IA.
- Offline: locales siguen; eventos a Hive; al reconectar se sincroniza y recalcula.
- Lectura/acción de notificación: actualiza estado local y remoto; IA aprende del comportamiento.

## Seguridad y Configuración
- API Keys por entorno (dev, prod) via Flavor + dotenv y Supabase secrets en Edge Functions.
- Tokens push ligados a usuario autenticado; revocación en logout.
- RLS activo en todas las tablas; validación de payloads en Edge Functions.
- Permisos explícitos: solicitud de notificaciones y micrófono para entrada por voz.

## Rendimiento y Estabilidad
- Cache agresiva con Hive y normalización de entidades.
- Paginación/streaming para listas grandes.
- Debounce en búsqueda y edición.
- Backpressure en Realtime (buffer limitado + "latest wins").

## Entregables Técnicos
- Plantilla Flutter con carpetas, DI y ejemplos de Bloc/Cubit.
- Esquema SQL + políticas RLS.
- Stubs de Edge Functions (schedule_push, ai_replan, daily_summary).
- Servicio de notificaciones locales integrado y demo de push.
- Prompts y servicio Gemini con pruebas en dev.
- Vistas Home/Calendario/Perfil con Slivers y animaciones básicas.

## Mensajes Inteligentes (ejemplos)
- "Estás intentando hacer 3 actividades simultáneas entre 10:00–11:30. ¿Reprogramamos?"
- "Tu rendimiento baja a esta hora. Propongo mover 'Estudio' a las 19:00."
- "'Revisión de proyecto' puede moverse sin afectar tu día. Sugerencia: 16:30–17:00."
- "Resumen: 5 tareas hoy, 2 críticas. Tiempo estimado: 4h 40m."

## Plan de Implementación
1) Base del proyecto, DI, theming, router, autenticación.
2) Esquema Supabase, RLS, Realtime, registro de tokens push.
3) Hive boxes y Event Queue offline-first.
4) Servicio de notificaciones locales + integración push.
5) IA Gemini: servicio, prompts, heurísticas y Edge Functions.
6) Vistas y UX de notificaciones con acciones rápidas.
7) Pruebas: unit de casos de uso, integración de repos, e2e básicos.

¿Confirmas este plan para comenzar la implementación?