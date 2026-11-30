-- Accessories sold like any other product. Safe to run on an existing database.
insert into public.products
  (id, slug, name, description, price_tnd, compare_at_tnd, image_url, gallery_urls, category_ids, free_shipping, is_active)
values
  (101, 'chouchou', 'Chouchou', 'Chouchou doux pour attacher les cheveux sans les abîmer.', 5, null, '/chouchous.png', '{}', array['accessoires'], false, true),
  (102, 'brosse', 'Brosse', 'Brosse pour démêler les cheveux et faciliter le coiffage.', 10, null, '/brosse.png', '{}', array['accessoires'], false, true),
  (103, 'dermaroller', 'Dermaroller', 'Dermaroller à utiliser sur le cuir chevelu avec la lotion anti-chute.', 15, null, '/dermaroller.png', '{}', array['accessoires'], false, true),
  (104, 'pince', 'Pince', 'Pince pour maintenir les cheveux pendant le coiffage.', 5, null, '/pince.png', '{}', array['accessoires'], false, true),
  (105, 'trousse', 'Trousse', 'Trousse pour ranger et transporter vos soins SkinLove.', 15, null, '/trousse.png', '{}', array['accessoires'], false, true)
on conflict (id) do update set
  slug = excluded.slug,
  name = excluded.name,
  description = excluded.description,
  price_tnd = excluded.price_tnd,
  compare_at_tnd = excluded.compare_at_tnd,
  image_url = excluded.image_url,
  gallery_urls = excluded.gallery_urls,
  category_ids = excluded.category_ids,
  free_shipping = excluded.free_shipping,
  is_active = excluded.is_active;
