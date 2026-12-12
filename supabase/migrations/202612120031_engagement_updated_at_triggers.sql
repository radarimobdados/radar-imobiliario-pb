create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists saved_searches_touch_updated_at on public.saved_searches;
create trigger saved_searches_touch_updated_at before update on public.saved_searches
for each row execute function public.touch_updated_at();

drop trigger if exists lead_inquiries_touch_updated_at on public.lead_inquiries;
create trigger lead_inquiries_touch_updated_at before update on public.lead_inquiries
for each row execute function public.touch_updated_at();

drop trigger if exists property_visit_requests_touch_updated_at on public.property_visit_requests;
create trigger property_visit_requests_touch_updated_at before update on public.property_visit_requests
for each row execute function public.touch_updated_at();

drop trigger if exists user_notification_preferences_touch_updated_at on public.user_notification_preferences;
create trigger user_notification_preferences_touch_updated_at before update on public.user_notification_preferences
for each row execute function public.touch_updated_at();

revoke all on function public.touch_updated_at() from public, anon, authenticated;
