-- Let an authenticated teacher create a class they own. Session rows are
-- required for student progress and attempts to join to a session number.
create or replace function public.teacher_create_class(
  p_name text, p_grade_level text, p_school_year text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_class_id uuid;
begin
  if auth.uid() is null or not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'teacher'
  ) then
    raise exception 'Teacher sign-in required';
  end if;

  if length(trim(coalesce(p_name, ''))) not between 3 and 100
     or length(trim(coalesce(p_grade_level, ''))) not between 1 and 20
     or coalesce(p_school_year, '') !~ '^[0-9]{4}-[0-9]{4}$' then
    raise exception 'Enter a class name, grade, and school year (YYYY-YYYY)';
  end if;

  insert into public.classes(name, grade_level, school_year)
  values (trim(p_name), trim(p_grade_level), p_school_year)
  returning id into v_class_id;

  insert into public.class_teachers(class_id, teacher_id)
  values (v_class_id, auth.uid());

  insert into public.sessions(class_id, session_number, title, is_published)
  select v_class_id, n, 'Session ' || n, true
  from generate_series(1, 8) as n;

  return v_class_id;
end;
$$;

revoke all on function public.teacher_create_class(text, text, text) from public;
grant execute on function public.teacher_create_class(text, text, text) to authenticated;
