create or replace function public.log_lead_activity()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_event text;
  v_payload jsonb := '{}'::jsonb;
begin
  if tg_op = 'INSERT' then
    v_event := 'lead_created';
    v_payload := jsonb_build_object('status', new.status, 'source_channel', new.source_channel);
    insert into public.lead_activity_events(lead_id, actor_user_id, event_type, payload)
    values (new.id, auth.uid(), v_event, v_payload);
    return new;
  end if;
  if new.status is distinct from old.status then
    insert into public.lead_activity_events(lead_id, actor_user_id, event_type, payload)
    values (new.id, auth.uid(), 'lead_status_changed', jsonb_build_object('from', old.status, 'to', new.status));
  end if;
  if new.assigned_to is distinct from old.assigned_to then
    insert into public.lead_activity_events(lead_id, actor_user_id, event_type, payload)
    values (new.id, auth.uid(), 'lead_assignment_changed', jsonb_build_object('from', old.assigned_to, 'to', new.assigned_to));
  end if;
  return new;
end;
$$;

drop trigger if exists lead_inquiries_activity_log on public.lead_inquiries;
create trigger lead_inquiries_activity_log after insert or update of status, assigned_to
on public.lead_inquiries for each row execute function public.log_lead_activity();

revoke all on function public.log_lead_activity() from public, anon, authenticated;
