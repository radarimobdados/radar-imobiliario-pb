insert into public.poi_categories(category,subcategory,name)
select v.category,v.subcategory,v.name
from (values
('services','public_service','Serviços públicos e equipamentos cívicos'),
('services','professional_service','Serviços profissionais'),
('services','real_estate_agent','Imobiliárias e corretores'),
('services','coworking','Coworkings e escritórios compartilhados'),
('services','personal_care','Cuidados pessoais e serviços locais'),
('transport','ev_charging','Pontos de recarga elétrica'),
('transport','taxi','Pontos de táxi'),
('transport','bicycle_rental','Aluguel de bicicletas'),
('leisure','pool','Piscinas públicas e recreativas')
) v(category,subcategory,name)
where not exists(select 1 from public.poi_categories c where c.category=v.category and c.subcategory=v.subcategory);