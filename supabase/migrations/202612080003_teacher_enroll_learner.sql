-- A teacher may enroll a learner only into a class assigned to that teacher.
-- The learner shares their Auth ID from the student app's Sync Data screen.
create or replace function public.teacher_enroll_learner(
  p_student_id uuid, p_class_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text;
begin
  if auth.uid() is null or not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'teacher'
  ) then
    raise exception 'Teacher sign-in required';
  end if;

  if not exists (
    select 1 from public.class_teachers ct
    where ct.teacher_id = auth.uid() and ct.class_id = p_class_id
  ) then
    raise exception 'Class is not assigned to this teacher';
  end if;

  select p.display_name into v_name
  from public.profiles p
  where p.id = p_student_id and p.role = 'student'
    and trim(p.display_name) <> '';
  if v_name is null then
    raise exception 'Learner ID not found or profile has not synced yet';
  end if;

  insert into public.class_enrollments(class_id, student_id)
  values (p_class_id, p_student_id)
  on conflict (class_id, student_id) do nothing;

  return jsonb_build_object('name', v_name, 'class_id', p_class_id);
end;
$$;

revoke all on function public.teacher_enroll_learner(uuid, uuid) from public;
grant execute on function public.teacher_enroll_learner(uuid, uuid) to authenticated;
