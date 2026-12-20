-- Row-Level Security: the database enforces who sees what.
create function is_admin() returns boolean language sql stable security definer as
$$ select exists (select 1 from profiles where id = auth.uid() and role = 'admin') $$;
create function is_active_vendor() returns boolean language sql stable security definer as
$$ select exists (select 1 from profiles where id = auth.uid() and role = 'vendor' and approved) $$;

alter table profiles enable row level security;   alter table shop_settings enable row level security;
alter table products enable row level security;   alter table orders enable row level security;
alter table order_items enable row level security; alter table order_events enable row level security;
alter table payments enable row level security;   alter table stock_requests enable row level security;
alter table notices enable row level security;    alter table messages enable row level security;
alter table agent_log enable row level security;

create policy p_profiles_read on profiles for select using (id = auth.uid() or is_admin());
create policy p_profiles_admin on profiles for all using (is_admin()) with check (is_admin());
-- vendors see names and phones of other vendors via this view (contacts screen)
create view contacts as select id, name, phone from profiles where approved or role = 'admin';
grant select on contacts to authenticated;

create policy p_settings_read on shop_settings for select using (auth.uid() is not null);
create policy p_settings_admin on shop_settings for all using (is_admin()) with check (is_admin());
create policy p_products_read on products for select using (is_admin() or (is_active_vendor() and active));
create policy p_products_admin on products for all using (is_admin()) with check (is_admin());
create policy p_orders_read on orders for select using (vendor_id = auth.uid() or is_admin());
create policy p_items_read on order_items for select using (exists (select 1 from orders o where o.id = order_id and (o.vendor_id = auth.uid() or is_admin())));
create policy p_events_read on order_events for select using (exists (select 1 from orders o where o.id = order_id and (o.vendor_id = auth.uid() or is_admin())));
create policy p_pay_read on payments for select using (vendor_id = auth.uid() or is_admin());
create policy p_req_read on stock_requests for select using (vendor_id = auth.uid() or is_admin());
create policy p_req_insert on stock_requests for insert with check (vendor_id = auth.uid() and is_active_vendor());
create policy p_req_admin on stock_requests for update using (is_admin());
create policy p_notices_read on notices for select using (auth.uid() is not null);
create policy p_notices_admin on notices for all using (is_admin()) with check (is_admin());
create policy p_msg_read on messages for select using (vendor_id = auth.uid() or is_admin());
create policy p_msg_vendor on messages for insert with check (vendor_id = auth.uid() and sender = 'vendor');
create policy p_msg_admin on messages for insert with check (is_admin() and sender = 'admin');
create policy p_agent_admin on agent_log for select using (is_admin());
-- no insert/update policies on orders, items, events, payments: writes go through the functions in 003.
