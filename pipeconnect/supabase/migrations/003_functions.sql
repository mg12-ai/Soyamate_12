-- place_order(items) : items = [{"product_id":"...","qty":10}]
create function place_order(items jsonb) returns uuid language plpgsql security definer as $$
declare oid uuid; it jsonb; p products; total bigint := 0; unit bigint;
begin
  if not is_active_vendor() then raise exception 'vendor not approved'; end if;
  if not exists (select 1 from profiles where id = auth.uid() and face_verified) then raise exception 'face verification pending'; end if;
  insert into orders (vendor_id, total_paise) values (auth.uid(), 0) returning id into oid;
  for it in select * from jsonb_array_elements(items) loop
    select * into p from products where id = (it->>'product_id')::uuid and active;
    if not found then raise exception 'unknown product'; end if;
    unit := round(p.mrp_paise * (1 - p.discount_percent/100) * (1 + p.gst_percent/100));
    insert into order_items (order_id, product_id, qty, unit_price_paise) values (oid, p.id, (it->>'qty')::int, unit);
    total := total + unit * (it->>'qty')::int;
  end loop;
  update orders set total_paise = total where id = oid;
  insert into order_events (order_id, actor, event) values (oid, auth.uid(), 'placed');
  return oid;
end $$;

-- set_order_status: admin only. Reserves stock on confirm, returns it on cancel after confirm.
create function set_order_status(oid uuid, new_status text) returns void language plpgsql security definer as $$
declare cur text; r record;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  select status into cur from orders where id = oid for update;
  if not ((cur='placed' and new_status in ('confirmed','cancelled')) or (cur='confirmed' and new_status in ('dispatched','cancelled')) or (cur='dispatched' and new_status='delivered')) then
    raise exception 'invalid transition % -> %', cur, new_status; end if;
  if new_status = 'confirmed' then
    for r in select oi.product_id, oi.qty from order_items oi where oi.order_id = oid loop
      update products set stock = stock - r.qty where id = r.product_id and stock >= r.qty;
      if not found then raise exception 'insufficient stock'; end if;
    end loop;
  elsif new_status = 'cancelled' and cur = 'confirmed' then
    update products p set stock = p.stock + oi.qty from order_items oi where oi.order_id = oid and p.id = oi.product_id;
  end if;
  update orders set status = new_status where id = oid;
  insert into order_events (order_id, actor, event) values (oid, auth.uid(), new_status);
end $$;

-- submit_payment: vendor enters UPI reference; confirm_payment: admin confirms
create function submit_payment(oid uuid, ref text) returns void language plpgsql security definer as $$
declare o orders;
begin
  select * into o from orders where id = oid and vendor_id = auth.uid();
  if not found then raise exception 'order not found'; end if;
  insert into payments (order_id, vendor_id, amount_paise, upi_reference) values (oid, o.vendor_id, o.total_paise, ref);
  update orders set payment_status = 'submitted' where id = oid;
end $$;

create function confirm_payment(pid uuid) returns void language plpgsql security definer as $$
declare pay payments;
begin
  if not is_admin() then raise exception 'admin only'; end if;
  update payments set status = 'confirmed' where id = pid returning * into pay;
  update orders set payment_status = 'paid' where id = pay.order_id;
end $$;
