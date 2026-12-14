-- Edit only classes assigned to the authenticated teacher; existing RLS stays enabled.
create or replace function public.teacher_update_class(
  p_class_id uuid, p_name text, p_grade_level text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role = 'teacher'
  ) or not public.is_teacher_of_class(p_class_id) then
    raise exception 'Teacher is not assigned to this class';
  end if;
  if length(trim(coalesce(p_name, ''))) not between 3 and 100 or
    length(trim(coalesce(p_grade_level, ''))) not between 1 and 20 then
    raise exception 'Enter a class name and grade level';
  end if;
  update public.classes set name = trim(p_name), grade_level = trim(p_grade_level)
  where id = p_class_id;
  if not found then raise exception 'Class not found'; end if;
  return p_class_id;
end;
$$;

revoke all on function public.teacher_update_class(uuid, text, text) from public;
grant execute on function public.teacher_update_class(uuid, text, text) to authenticated;
