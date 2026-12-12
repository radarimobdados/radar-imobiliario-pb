drop policy if exists notifications_own_read on public.notifications;
create policy notifications_own_read on public.notifications
for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists notifications_own_update on public.notifications;
create policy notifications_own_update on public.notifications
for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists profiles_read_self_or_admin on public.profiles;
create policy profiles_read_self_or_admin on public.profiles
for select to authenticated using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists favorites_own_all on public.user_favorites;
create policy favorites_own_all on public.user_favorites
for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
