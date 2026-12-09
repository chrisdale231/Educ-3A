-- Scope the teacher directory to learners enrolled in a class assigned to
-- the authenticated teacher. This replaces the earlier global student listing.
create or replace function public.teacher_list_students()
returns table (
  id uuid, display_name text, age integer, grade_level text, section text,
  gender text, registered_at timestamptz, class_id uuid, class_name text,
  completion integer
)
language plpgsql stable security definer set search_path = public
as $$
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'teacher'
  ) then
    raise exception 'Teacher account required';
  end if;

  return query
  with authorized as (
    select distinct on (p.id)
      p.id, p.display_name, p.age, p.grade_level, p.section, p.gender,
      p.updated_at as registered_at, c.id as class_id, c.name as class_name,
      coalesce((select round(avg(sp.completion_percent))::integer
        from public.student_progress sp where sp.student_id = p.id), 0) as completion
    from public.class_teachers ct
    join public.classes c on c.id = ct.class_id
    join public.class_enrollments ce on ce.class_id = c.id
    join public.profiles p on p.id = ce.student_id
    where ct.teacher_id = auth.uid() and p.role = 'student'
      and trim(p.display_name) <> ''
    order by p.id, ce.enrolled_at desc, c.id
  )
  select a.id, a.display_name, a.age, a.grade_level, a.section,
    a.gender, a.registered_at, a.class_id, a.class_name, a.completion
  from authorized a
  order by lower(a.display_name), a.id;
end;
$$;

revoke all on function public.teacher_list_students() from public;
grant execute on function public.teacher_list_students() to authenticated;
comment on function public.teacher_list_students() is
  'Returns only students enrolled in the authenticated teacher assigned classes.';
