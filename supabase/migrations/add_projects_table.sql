-- Crear tabla de proyectos
create table if not exists projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  color_start int, -- Guardamos el valor entero del color (0xFF...)
  color_end int,
  icon_codepoint int, -- Guardamos el codepoint del icono
  created_at timestamptz not null default now()
);

-- Añadir referencia a proyectos en actividades
alter table activities add column if not exists project_id uuid references projects(id) on delete set null;

-- Habilitar RLS en proyectos
alter table projects enable row level security;

-- Política de seguridad para proyectos
create policy projects_owner on projects
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
