create or replace function public.teacher_list_students()
returns table (
  id uuid,
  display_name text,
  age integer,
  grade_level text,
  section text,
  gender text,
  registered_at timestamptz,
  class_id uuid,
  class_name text,
  completion integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1 from public.profiles
    where profiles.id = auth.uid() and profiles.role = 'teacher'
  ) then
    raise exception 'Teacher account required';
  end if;

  return query
  select
    p.id,
    p.display_name,
    p.age,
    p.grade_level,
    p.section,
    p.gender,
    p.updated_at as registered_at,
    enrollment.class_id,
    enrollment.class_name,
    coalesce(progress.completion, 0)::integer
  from public.profiles p
  left join lateral (
    select ce.class_id, c.name as class_name
    from public.class_enrollments ce
    join public.classes c on c.id = ce.class_id
    where ce.student_id = p.id
    order by ce.enrolled_at desc
    limit 1
  ) enrollment on true
  left join lateral (
    select round(avg(sp.completion_percent))::integer as completion
    from public.student_progress sp
    where sp.student_id = p.id
  ) progress on true
  where p.role = 'student'
    and trim(p.display_name) <> ''
  order by lower(p.display_name), p.id;
end;
$$;

revoke all on function public.teacher_list_students() from public;
grant execute on function public.teacher_list_students() to authenticated;

comment on function public.teacher_list_students() is
  'Returns registered BEACON learners to an authenticated teacher, including offline-cache fields.';
