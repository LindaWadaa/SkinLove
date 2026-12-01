-- Current visible SkinLove catalog. Run after schema.sql.
-- Images stay in the Vite public folder, so the root-relative paths remain valid.
insert into public.products
  (id, slug, name, description, price_tnd, compare_at_tnd, image_url, gallery_urls, category_ids, free_shipping, is_active)
values
  (16, 'shampooing-brillance', 'Shampooing brillance', 'Nettoie délicatement les cheveux et le cuir chevelu tout en aidant à maintenir leur hydratation.', 20, null, '/11.png', '{}', array['nouveautes','routine-brillance'], false, true),
  (17, 'lotion-anti-chute', 'Lotion anti-chute', 'Aide à renforcer les cheveux et à réduire leur chute, tout en contribuant à maintenir un cuir chevelu sain.', 45, null, '/44.png', '{}', array['nouveautes','routine-brillance'], false, true),
  (18, 'masque-brillance', 'Masque brillance', 'Masque hydratant et nourrissant qui aide à adoucir les cheveux, faciliter le démêlage et améliorer leur souplesse et leur brillance.', 26, null, '/33.png', '{}', array['nouveautes','routine-brillance'], false, true),
  (19, 'serum-brillance', 'Sérum brillance', 'Lisse les cheveux, aide à réduire les frisottis et apporte douceur et brillance.', 30, null, '/22.png', '{}', array['nouveautes','routine-brillance'], false, true),
  (5, 'nova-pamplemousse-mousse-nettoyante-visage', 'Nova Pamplemousse — Mousse nettoyante visage', 'Nettoie en douceur sans dessécher.', 38, null, '/img1.png', '{}', array['routine-coup-eclat'], false, true),
  (1, 'nova-glow-serum-anti-taches', 'Nova Glow — Sérum anti-taches', 'Sérum concentré pour un teint lumineux et unifié.', 64, null, '/img4.png', '{}', array['routine-coup-eclat'], false, true),
  (6, 'nova-radiance-creme-correctrice-anti-taches', 'Nova Radiance — Crème correctrice anti-taches', 'Aide à améliorer l’apparence des taches pigmentaires et à unifier et illuminer le teint.', 53, null, '/img3.png', '{}', array['routine-coup-eclat'], false, true),
  (8, 'ecran-solaire-anti-taches-spf-50', 'Écran solaire anti-taches SPF 50+', 'Haute protection SPF 50+ UVA/UVB, texture légère et fini invisible.', 60, null, '/img2.png', '{}', array['routine-coup-eclat'], false, true),
  (10, 'pack-skincare', 'Pack Skincare', 'Pack skincare à moitié prix, avec livraison gratuite.', 108, 216, '/nouv.png', array['/nouv.png','/skincare1.png'], array['packs'], true, true),
  (12, 'pack-hair-care-4-produits', 'Pack Hair care — 4 produits', '4 soins capillaires avec un chouchou et un dermaroller offerts. Livraison gratuite.', 84.7, 121, '/55.png', array['/55.png','/1.png'], array['packs','nouveautes'], true, true),
  (13, 'pack-routine-cheveux-essentiel-3-produits', 'Pack routine cheveux essentiel — 3 produits', 'Shampooing brillance, masque brillance et sérum brillance pour nettoyer, nourrir et faire briller les cheveux.', 60.8, 76, '/image.png', array['/image.png','/Gemini_Generated_Image_vh1z25vh1z25vh1z.jpg'], array['packs','nouveautes'], false, true),
  (20, 'pack-routine-eclaircissante', 'Pack routine éclaircissante', 'Pack combinant Nova Glow — Sérum anti-taches, Nova Pamplemousse — Mousse nettoyante visage et Nova Radiance — Crème correctrice anti-taches.', 155, null, '/skincare.png', '{}', array['packs'], false, true),
  (22, 'pack-glow', 'Pack Glow', 'Une routine complète conçue pour nettoyer la peau, améliorer l’apparence des taches pigmentaires, unifier le teint et apporter hydratation et éclat à la peau.', 146.7, 163, '/pack3.png', array['/pack3.png'], array['packs','promotions'], false, true),
  (21, 'skinlove-lait-corps-illuminateur', 'SKINLOVE – LAIT CORPS ILLUMINATEUR', 'Hydratant • Unifiant • Au collagène — lait corps pour une peau douce, souple et lumineuse.', 35, null, '/laiitt.png', '{}', array['routine-coup-eclat'], false, true),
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

update public.products
set details = jsonb_set(coalesce(details, '{}'::jsonb), '{composants}', jsonb_build_array(
  'Acide Hyaluronique:',
  '  Hydrate intensément la peau.',
  '  Maintient l’hydratation.',
  '  Aide à repulper la peau.',
  'Collagène:',
  '  Aide à améliorer l’élasticité de la peau.',
  '  Contribue à maintenir une peau souple et douce.',
  'Panthénol (Vitamine B5):',
  '  Apaise la peau.',
  '  Aide à renforcer la barrière cutanée.',
  '  Maintient l’hydratation.',
  'Vitamine E (Tocopheryl Acetate):',
  '  Antioxydant.'
), true)
where id = 8;

update public.products
set details = jsonb_build_object(
  'indications', 'Hydratant • Unifiant • Au collagène : le lait corps Skinlove hydrate la peau et lui apporte douceur, souplesse et éclat au quotidien.',
  'directions', 'Appliquer quotidiennement sur une peau propre et sèche, de préférence après la douche. Masser délicatement jusqu’à absorption complète. Insister sur les zones sèches.',
  'composants', jsonb_build_array(
    'Collagène : aide à maintenir l’hydratation de la peau.',
    'Contribue à préserver la souplesse cutanée.',
    'Forme un film protecteur qui aide à limiter la perte en eau.',
    'Laisse la peau douce et lisse au toucher.'
  )
)
where id = 21;

update public.products
set details = jsonb_build_object(
  'indications', 'Une routine complète conçue pour nettoyer la peau, améliorer l’apparence des taches pigmentaires, unifier le teint et apporter hydratation et éclat à la peau.',
  'directions', E'Mousse nettoyante : Appliquer sur le visage humide, masser délicatement puis rincer à l’eau.\nSérum Booster : Appliquer quelques gouttes sur le visage propre et sec, matin et/ou soir.\nÉcran solaire anti-taches SPF50+ : Appliquer généreusement chaque matin en dernière étape de la routine. Renouveler l’application toutes les deux heures en cas d’exposition au soleil.'
)
where id = 22;

update public.products
set sale_ends_at = '2027-01-01 23:59:00+01'
where id in (10, 12, 13, 22);

select setval(pg_get_serial_sequence('public.order_items', 'id'),
  coalesce((select max(id) from public.order_items), 0) + 1, false);
