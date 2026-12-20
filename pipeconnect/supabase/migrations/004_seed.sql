insert into shop_settings (id, name, phone, upi_id) values (1, 'Soyamate Pipes Wholesale', '9876500000', 'soyamate@upi');
insert into products (name, category, size, mrp_paise, discount_percent, stock, dispatch_info) values
 ('UPVC pipe 25mm','UPVC','25mm',18500,10,500,'within 2 days'),
 ('UPVC pipe 50mm','UPVC','50mm',52000,10,300,'within 2 days'),
 ('CPVC pipe 20mm','CPVC','20mm',24000,8,400,'within 3 days'),
 ('SWR pipe 110mm','SWR','110mm',61000,12,150,'within 4 days'),
 ('Tap fitting elbow','TAP_FITTING','1/2"',4500,5,0,'after restock'),
 ('Agriculture pipe 63mm','AGRICULTURE','63mm',38000,10,250,'within 3 days'),
 ('Electrical conduit 25mm','ELECTRICAL','25mm',9000,10,600,'next day'),
 ('Sink pipe 40mm','SINK','40mm',12000,8,200,'within 2 days');
-- Vendors: create users in Supabase Auth (email = <login_id>@pipeconnect.local), then insert their profiles.
