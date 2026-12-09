-- Review before applying. Existing progress, submissions, and lesson publication
-- are deliberately untouched. Missing rows mean no teacher override.
create table if not exists public.session_access (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  session_number integer not null check (session_number between 1 and 8),
  is_locked boolean not null default false,
  updated_by uuid not null references public.profiles(id),
  updated_at timestamptz not null default now(),
  revision bigint not null default 1 check (revision > 0),
  unique (class_id, session_number)
);
create index if not exists session_access_class_idx
  on public.session_access(class_id, session_number);
alter table public.session_access enable row level security;
revoke all on public.session_access from anon, authenticated;
grant select on public.session_access to authenticated;
drop policy if exists session_access_member_read on public.session_access;
create policy session_access_member_read on public.session_access for select
  to authenticated using (
    public.is_teacher_of_class(class_id) or public.is_student_of_class(class_id)
  );

-- Each outbox UUID is processed at most once. Revision comparison prevents an
-- old offline edit from overwriting a newer authorized edit.
create or replace function public.apply_teacher_session_access_operation(
  p_operation_id uuid,
  p_class_id uuid,
  p_session_number integer,
  p_is_locked boolean,
  p_expected_revision bigint
) returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_teacher uuid := auth.uid();
  v_current bigint;
  v_new bigint;
begin
  if v_teacher is null or not exists (
    select 1 from public.profiles
    where id = v_teacher and role = 'teacher'
  ) then
    raise exception 'Teacher account required' using errcode = '42501';
  end if;
  if not public.is_teacher_of_class(p_class_id) then
    raise exception 'Teacher is not assigned to this class' using errcode = '42501';
  end if;
  if p_session_number not between 1 and 8 or p_expected_revision < 0
     or p_expected_revision is null or p_is_locked is null then
    raise exception 'Invalid session access operation';
  end if;
  if exists (
    select 1 from public.sync_operations
    where operation_id = p_operation_id and user_id = v_teacher
  ) then
    return jsonb_build_object('status', 'duplicate');
  end if;

  -- Serialize updates to a class/session pair, including its first insert.
  perform pg_advisory_xact_lock(hashtextextended(
    p_class_id::text || ':' || p_session_number::text, 0));
  select revision into v_current
  from public.session_access
  where class_id = p_class_id and session_number = p_session_number
  for update;
  if coalesce(v_current, 0) <> p_expected_revision then
    return jsonb_build_object(
      'status', 'server_newer',
      'revision', coalesce(v_current, 0)
    );
  end if;
  if v_current is null then
    insert into public.session_access
      (class_id, session_number, is_locked, updated_by, revision)
    values (p_class_id, p_session_number, p_is_locked, v_teacher, 1)
    returning revision into v_new;
  else
    update public.session_access
    set is_locked = p_is_locked,
        updated_by = v_teacher,
        updated_at = now(),
        revision = revision + 1
    where class_id = p_class_id and session_number = p_session_number
    returning revision into v_new;
  end if;
  insert into public.sync_operations
    (operation_id, user_id, entity_type, entity_id, operation,
     client_updated_at, applied_at)
  values (p_operation_id, v_teacher, 'session_access',
          p_class_id::text || ':' || p_session_number::text,
          'upsert', now(), now());
  return jsonb_build_object('status', 'applied', 'revision', v_new);
end;
$$;
revoke all on function public.apply_teacher_session_access_operation(uuid,uuid,integer,boolean,bigint) from public;
grant execute on function public.apply_teacher_session_access_operation(uuid,uuid,integer,boolean,bigint) to authenticated;

-- A Lock All/Unlock All upload checks every revision before changing any row.
-- Calling this function is one PostgreSQL transaction.
create or replace function public.apply_teacher_session_access_batch_operation(
  p_items jsonb
) returns jsonb
language plpgsql security definer set search_path = public
as $$
declare
  v_item jsonb;
  v_class uuid;
  v_number integer;
  v_expected bigint;
  v_current bigint;
  v_seen integer[] := '{}';
  v_applied integer := 0;
  v_result jsonb;
begin
  if jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) not between 1 and 8 then
    raise exception 'Expected 1–8 session access operations';
  end if;
  if auth.uid() is null or not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'teacher'
  ) then
    raise exception 'Teacher account required' using errcode = '42501';
  end if;
  v_class := (p_items->0->>'class_id')::uuid;
  if not public.is_teacher_of_class(v_class) then
    raise exception 'Teacher is not assigned to this class'
      using errcode = '42501';
  end if;
  -- Lock all pairs in ascending session order, then validate the whole batch.
  for v_item in select value from jsonb_array_elements(p_items) value
    order by (value->>'session_number')::integer
  loop
    v_number := (v_item->>'session_number')::integer;
    if (v_item->>'class_id')::uuid is distinct from v_class
       or v_number not between 1 and 8
       or v_number is null
       or v_number = any(v_seen)
       or (v_item->>'is_locked')::boolean is null
       or (v_item->>'operation_id')::uuid is null then
      raise exception 'Batch must contain distinct sessions from one class';
    end if;
    v_seen := array_append(v_seen, v_number);
    perform pg_advisory_xact_lock(hashtextextended(
      v_class::text || ':' || v_number::text, 0));
  end loop;
  for v_item in select value from jsonb_array_elements(p_items) value loop
    if exists (
      select 1 from public.sync_operations
      where operation_id = (v_item->>'operation_id')::uuid
        and user_id = auth.uid()
    ) then
      continue;
    end if;
    v_number := (v_item->>'session_number')::integer;
    v_expected := (v_item->>'expected_revision')::bigint;
    select revision into v_current from public.session_access
      where class_id = v_class and session_number = v_number;
    if v_expected is null or coalesce(v_current, 0) <> v_expected then
      return jsonb_build_object('status','server_newer',
        'session_number',v_number,'revision',coalesce(v_current,0));
    end if;
  end loop;
  for v_item in select value from jsonb_array_elements(p_items) value loop
    v_result := public.apply_teacher_session_access_operation(
      (v_item->>'operation_id')::uuid,
      v_class,
      (v_item->>'session_number')::integer,
      (v_item->>'is_locked')::boolean,
      (v_item->>'expected_revision')::bigint
    );
    if v_result->>'status' = 'applied' then
      v_applied := v_applied + 1;
    elsif v_result->>'status' <> 'duplicate' then
      raise exception 'Unexpected batch conflict';
    end if;
  end loop;
  return jsonb_build_object('status',
    case when v_applied > 0 then 'applied' else 'duplicate' end,
    'applied',v_applied);
end;
$$;
revoke all on function public.apply_teacher_session_access_batch_operation(jsonb) from public;
grant execute on function public.apply_teacher_session_access_batch_operation(jsonb) to authenticated;

-- Lock rules also apply to online content reads; teachers retain their existing
-- access. Bundled offline content is guarded in the Flutter application.
create or replace function public.is_session_open(p_session uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.sessions s
    where s.id = p_session
      and not exists (
        select 1 from public.session_access a
        where a.class_id = s.class_id
          and a.session_number = s.session_number
          and a.is_locked
      )
  )
$$;
revoke all on function public.is_session_open(uuid) from public;
grant execute on function public.is_session_open(uuid) to authenticated;

drop policy if exists sessions_member_read on public.sessions;
create policy sessions_member_read on public.sessions for select using (
  public.is_teacher_of_class(class_id) or
  (public.is_student_of_class(class_id) and is_published and
    public.is_session_open(id))
);
drop policy if exists lessons_member_read on public.lessons;
create policy lessons_member_read on public.lessons for select using (
  exists (select 1 from public.sessions s where s.id = session_id and
    (public.is_teacher_of_class(s.class_id) or
      (public.is_student_of_class(s.class_id) and lessons.is_published
       and public.is_session_open(s.id))))
);
drop policy if exists quizzes_member_read on public.quizzes;
create policy quizzes_member_read on public.quizzes for select using (
  exists (select 1 from public.sessions s where s.id = session_id and
    (public.is_teacher_of_class(s.class_id) or
      (public.is_student_of_class(s.class_id) and quizzes.is_published
       and public.is_session_open(s.id))))
);
drop policy if exists questions_member_read on public.quiz_questions;
create policy questions_member_read on public.quiz_questions for select using (
  exists (select 1 from public.quizzes q
    join public.sessions s on s.id = q.session_id
    where q.id = quiz_id and
      (public.is_teacher_of_class(s.class_id) or
        (public.is_student_of_class(s.class_id) and q.is_published
         and public.is_session_open(s.id))))
);
drop policy if exists options_member_read on public.quiz_options;
create policy options_member_read on public.quiz_options for select using (
  exists (select 1 from public.quiz_questions qq
    join public.quizzes q on q.id = qq.quiz_id
    join public.sessions s on s.id = q.session_id
    where qq.id = question_id and
      (public.is_teacher_of_class(s.class_id) or
        (public.is_student_of_class(s.class_id) and q.is_published
         and public.is_session_open(s.id))))
);

-- Keep the existing append-only student sync implementation, but put an
-- access check in front of its public RPC entry point. Denied offline attempts
-- remain in the student outbox and are not deleted.
alter function public.apply_student_sync_operation(
  uuid,text,text,text,jsonb,timestamptz
) rename to apply_student_sync_operation_unchecked;
revoke all on function public.apply_student_sync_operation_unchecked(
  uuid,text,text,text,jsonb,timestamptz
) from public, anon, authenticated;
create function public.apply_student_sync_operation(
  p_operation_id uuid, p_entity_type text, p_entity_id text, p_operation text,
  p_payload jsonb, p_client_updated_at timestamptz
) returns jsonb language plpgsql security definer set search_path = public
as $$
declare
  v_class uuid;
  v_number integer;
begin
  if p_entity_type <> 'learner_profile' then
    select class_id into v_class from public.class_enrollments
      where student_id = auth.uid()
      order by enrolled_at desc limit 1;
    v_number := coalesce(
      nullif(p_payload->>'session_number','')::integer,
      nullif(p_payload->>'session','')::integer, 1
    );
    if exists (
      select 1 from public.session_access a
      where a.class_id = v_class and a.session_number = v_number
        and a.is_locked
    ) then
      raise exception 'This session is currently locked by your teacher. Please wait until your teacher unlocks it.'
        using errcode = '42501';
    end if;
  end if;
  return public.apply_student_sync_operation_unchecked(
    p_operation_id, p_entity_type, p_entity_id, p_operation,
    p_payload, p_client_updated_at
  );
end;
$$;
revoke all on function public.apply_student_sync_operation(
  uuid,text,text,text,jsonb,timestamptz
) from public;
grant execute on function public.apply_student_sync_operation(
  uuid,text,text,text,jsonb,timestamptz
) to authenticated;
