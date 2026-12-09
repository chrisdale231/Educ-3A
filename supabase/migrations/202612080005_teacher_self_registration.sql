-- The desktop teacher app offers open email/password registration.
-- Anonymous learner accounts remain students; new email accounts become
-- teachers. Existing profiles and class-scoped RLS policies are preserved.
create or replace function public.create_student_profile_for_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.is_anonymous is true then
    insert into public.profiles(id, role, display_name)
    values (new.id, 'student', '')
    on conflict (id) do nothing;
  elsif new.email is not null then
    insert into public.profiles(id, role, display_name)
    values (
      new.id,
      'teacher',
      left(coalesce(nullif(btrim(new.raw_user_meta_data ->> 'display_name'), ''), ''), 80)
    )
    on conflict (id) do nothing;
  end if;
  return new;
end;
$$;

-- An email account may have been registered before this migration was applied.
-- Create its missing profile without changing any existing profile or role.
insert into public.profiles(id, role, display_name)
select u.id, 'teacher',
  left(coalesce(nullif(btrim(u.raw_user_meta_data ->> 'display_name'), ''), ''), 80)
from auth.users u
where u.is_anonymous is not true and u.email is not null
  and not exists (select 1 from public.profiles p where p.id = u.id)
on conflict (id) do nothing;

-- Let the desktop app verify that the registration trigger is installed
-- before it creates an Auth user.
create or replace function public.teacher_registration_ready()
returns boolean language sql stable set search_path = ''
as $$ select true $$;
revoke all on function public.teacher_registration_ready() from public;
grant execute on function public.teacher_registration_ready() to anon, authenticated;
