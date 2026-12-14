-- Only a server-issued invitation can create a teacher profile. The previous
-- registration trigger promoted every new email account to teacher.
create table if not exists public.teacher_invitations (
  email text primary key,
  token_hash text not null,
  expires_at timestamptz not null,
  used_at timestamptz,
  created_at timestamptz not null default now(),
  constraint teacher_invitations_normalized_email check (email = lower(btrim(email)))
);

alter table public.teacher_invitations enable row level security;
revoke all on public.teacher_invitations from public, anon, authenticated;

create or replace function public.create_student_profile_for_auth_user()
returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  v_email text := lower(btrim(coalesce(new.email, '')));
  v_token text := btrim(coalesce(new.raw_user_meta_data ->> 'teacher_invitation', ''));
begin
  if new.is_anonymous is true then
    insert into public.profiles(id, role, display_name)
    values (new.id, 'student', '') on conflict (id) do nothing;
  elsif v_token <> '' then
    if length(v_token) < 16 or length(v_token) > 256 or v_email = '' then
      raise exception 'Invalid teacher invitation';
    end if;
    update public.teacher_invitations
       set used_at = now()
     where email = v_email
       and token_hash = pg_catalog.encode(
         pg_catalog.sha256(pg_catalog.convert_to(v_token, 'UTF8')), 'hex')
       and used_at is null and expires_at > now();
    if not found then
      raise exception 'Invalid or expired teacher invitation';
    end if;
    insert into public.profiles(id, role, display_name)
    values (new.id, 'teacher',
      left(coalesce(nullif(btrim(new.raw_user_meta_data ->> 'display_name'), ''), ''), 80))
    on conflict (id) do nothing;
  else
    insert into public.profiles(id, role, display_name)
    values (new.id, 'student',
      left(coalesce(nullif(btrim(new.raw_user_meta_data ->> 'display_name'), ''), ''), 80))
    on conflict (id) do nothing;
  end if;
  return new;
end;
$$;

comment on table public.teacher_invitations is
  'Provision through a trusted SQL/admin workflow only; clients cannot read invitations.';

create or replace function public.teacher_invitation_ready()
returns boolean language sql stable set search_path = '' as $$ select true $$;
revoke all on function public.teacher_invitation_ready() from public;
grant execute on function public.teacher_invitation_ready() to anon, authenticated;

-- Existing desktop releases use this readiness check before open registration.
-- Return false so they cannot bypass the new invitation form.
create or replace function public.teacher_registration_ready()
returns boolean language sql stable set search_path = '' as $$ select false $$;
