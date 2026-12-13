insert into public.poi_categories(category,subcategory,name)
select v.category,v.subcategory,v.name from (values
('education','daycare','Creches e educação infantil'),
('education','library','Bibliotecas'),
('health','dentist','Dentistas e odontologia'),
('health','veterinary','Clínicas veterinárias'),
('safety','fire_station','Corpo de bombeiros'),
('transport','bus_stop','Pontos de ônibus'),
('transport','parking','Estacionamentos'),
('transport','train_station','Estações ferroviárias'),
('leisure','cafe','Cafés'),
('leisure','attraction','Atrações e museus'),
('shopping','retail','Lojas e comércio especializado'),
('services','post_office','Correios e serviços postais'),
('lodging','hotel','Hotéis e hospedagem')
) v(category,subcategory,name)
where not exists(select 1 from public.poi_categories p where p.category=v.category and p.subcategory=v.subcategory);

update public.points_of_interest p set category_id=c.id
from public.poi_categories c, public.poi_categories old
where c.category='transport' and c.subcategory='bus_stop'
and old.category='transport' and old.subcategory='bus_station'
and p.category_id=old.id and (p.attributes->>'public_transport' in ('platform','stop_position') or p.attributes->>'highway'='bus_stop');