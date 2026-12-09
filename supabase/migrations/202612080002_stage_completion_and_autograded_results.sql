-- Keep completion separate from assessment accuracy. The Flutter client sends
-- one concept_progress event for each achieved stage, plus reset markers.
create or replace function public.apply_student_sync_operation(
  p_operation_id uuid, p_entity_type text, p_entity_id text, p_operation text,
  p_payload jsonb, p_client_updated_at timestamptz)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_user uuid := auth.uid();
  v_class uuid;
  v_session uuid;
  v_quiz uuid;
  v_stage text;
  v_reset_at timestamptz;
  v_completed integer;
begin
  if v_user is null then raise exception 'Authentication required'; end if;
  if not exists(select 1 from public.profiles where id=v_user and role='student') then
    raise exception 'Student account required';
  end if;
  if exists(select 1 from public.sync_operations
            where operation_id=p_operation_id and user_id=v_user) then
    return jsonb_build_object('status','duplicate','operation_id',p_operation_id);
  end if;

  if p_entity_type='learner_profile' then
    update public.profiles set
      display_name=coalesce(p_payload->>'name',display_name),
      age=coalesce(nullif(p_payload->>'age','')::integer,age),
      grade_level=coalesce(p_payload->>'grade_level',grade_level),
      section=coalesce(p_payload->>'section',section),
      gender=coalesce(p_payload->>'gender',gender),
      updated_at=p_client_updated_at
    where id=v_user and (updated_at <= p_client_updated_at or display_name = '');
    insert into public.sync_operations values(
      p_operation_id,v_user,p_entity_type,p_entity_id,p_operation,p_client_updated_at,now());
    return jsonb_build_object('status','applied','operation_id',p_operation_id);
  end if;

  select class_id into v_class from public.class_enrollments
  where student_id=v_user order by enrolled_at limit 1;
  if v_class is null then raise exception 'Student is not enrolled in a class'; end if;
  if p_entity_type not in ('quiz_attempt','game_attempt','simulation_attempt','concept_progress') then
    raise exception 'Unsupported entity type: %', p_entity_type;
  end if;
  select id into v_session from public.sessions where class_id=v_class
    and session_number=coalesce((p_payload->>'session_number')::integer,
      (p_payload->>'session')::integer,1);
  if v_session is null then raise exception 'The requested class session does not exist'; end if;

  insert into public.activity_events(client_event_id,student_id,class_id,session_id,
    activity_type,score,total,payload,occurred_at)
  values(p_entity_id::uuid,v_user,v_class,v_session,
    case p_entity_type when 'quiz_attempt' then 'quiz'
      when 'game_attempt' then 'game'
      when 'simulation_attempt' then 'simulation' else 'concept' end,
    nullif(p_payload->>'score','')::integer,
    nullif(p_payload->>'total','')::integer,p_payload,
    coalesce((p_payload->>'occurred_at')::timestamptz,
      (p_payload->>'completed_at')::timestamptz,p_client_updated_at))
  on conflict(client_event_id) do nothing;

  if p_entity_type='concept_progress' then
    v_stage := lower(p_payload->>'stage');
    if v_stage in ('begin','evoke','actualize','conquer','own','reset') then
      select max(occurred_at) into v_reset_at from public.activity_events
      where student_id=v_user and session_id=v_session and activity_type='concept'
        and lower(payload->>'stage')='reset';
      select count(distinct lower(payload->>'stage')) into v_completed
      from public.activity_events
      where student_id=v_user and session_id=v_session and activity_type='concept'
        and lower(payload->>'stage') in ('begin','evoke','actualize','conquer','own')
        and (v_reset_at is null or occurred_at > v_reset_at);
      insert into public.student_progress(student_id,session_id,completion_percent,updated_at)
      values(v_user,v_session,v_completed*20,now())
      on conflict(student_id,session_id) do update set
        completion_percent=excluded.completion_percent,
        updated_at=excluded.updated_at;
    end if;
  end if;

  if p_entity_type='quiz_attempt' then
    select q.id into v_quiz from public.quizzes q
    where q.session_id=v_session and q.is_published
    order by q.updated_at desc limit 1;
    if v_quiz is not null then
      insert into public.submissions(client_submission_id,quiz_id,class_id,
        student_id,score,total,status,submitted_at,graded_at)
      values(p_entity_id::uuid,v_quiz,v_class,v_user,
        (p_payload->>'score')::integer,(p_payload->>'total')::integer,'graded',
        coalesce((p_payload->>'occurred_at')::timestamptz,
          (p_payload->>'completed_at')::timestamptz,p_client_updated_at),now())
      on conflict(client_submission_id) do nothing;
    end if;
  end if;
  insert into public.sync_operations values(
    p_operation_id,v_user,p_entity_type,p_entity_id,p_operation,p_client_updated_at,now());
  return jsonb_build_object('status','applied','operation_id',p_operation_id);
end $$;

revoke all on function public.apply_student_sync_operation(uuid,text,text,text,jsonb,timestamptz)
  from public;
grant execute on function public.apply_student_sync_operation(uuid,text,text,text,jsonb,timestamptz)
  to authenticated;

with sessions_with_stage_events as (
  select student_id,session_id,
    max(occurred_at) filter (where lower(payload->>'stage')='reset') as reset_at
  from public.activity_events
  where activity_type='concept' and
    lower(payload->>'stage') in ('begin','evoke','actualize','conquer','own','reset')
  group by student_id,session_id
), stage_counts as (
  select source.student_id,source.session_id,
    count(distinct lower(event.payload->>'stage'))::integer as completed
  from sessions_with_stage_events source
  left join public.activity_events event on event.student_id=source.student_id
    and event.session_id=source.session_id and event.activity_type='concept'
    and lower(event.payload->>'stage') in ('begin','evoke','actualize','conquer','own')
    and (source.reset_at is null or event.occurred_at > source.reset_at)
  group by source.student_id,source.session_id
)
insert into public.student_progress(student_id,session_id,completion_percent,updated_at)
select student_id,session_id,completed*20,now() from stage_counts
on conflict(student_id,session_id) do update set
  completion_percent=excluded.completion_percent,
  updated_at=excluded.updated_at;

-- Only records produced by this auto-scored client path are backfilled.
update public.submissions s set status='graded', graded_at=coalesce(s.graded_at,s.synced_at)
where s.status='submitted' and exists (
  select 1 from public.activity_events e
  where e.client_event_id=s.client_submission_id and e.activity_type='quiz'
    and e.score=s.score and e.total=s.total
);
