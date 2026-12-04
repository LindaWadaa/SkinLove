<script setup>
import { computed, nextTick, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import logo from './assets/logo.png'
import AccountPage from './components/AccountPage.vue'
import { supabase } from './lib/supabase'

const web3FormsAccessKey = import.meta.env.VITE_WEB3FORMS_ACCESS_KEY || '6c168564-e5ee-44b6-9e16-ad8001321ddb'

const heroVideoEl = ref(null)
const heroVideoMount = ref(null)
const heroVideoPlaying = ref(false)
const heroVideoTime = ref(0)
const heroTitles = computed(() => ({
  skin: heroVideoTime.value < 10,
  hair: heroVideoTime.value >= 10,
}))
const updateHeroVideoTime = () => {
  heroVideoTime.value = heroVideoEl.value?.currentTime || 0
}
const resetHeroVideoTime = () => { heroVideoTime.value = 0 }
const onHeroVideoPlaying = () => { heroVideoPlaying.value = true }
const onHeroVideoPause = () => { heroVideoPlaying.value = false }
let heroVideoRetries = 0
let heroVideoRetryTimer = null

const playHeroVideo = () => {
  const video = heroVideoEl.value
  if (!video || !video.paused || document.hidden) return
  video.muted = true
  video.defaultMuted = true
  video.playsInline = true
  const playback = video.play()
  if (playback?.catch) {
    playback.catch(() => {
      if (heroVideoRetries >= 12) return
      heroVideoRetries += 1
      window.clearTimeout(heroVideoRetryTimer)
      heroVideoRetryTimer = window.setTimeout(playHeroVideo, 120)
    })
  }
}

const mountHeroVideo = () => {
  const video = heroVideoEl.value
  if (!video || !heroVideoMount.value || video.parentElement === heroVideoMount.value) return
  heroVideoMount.value.appendChild(video)
  video.style.removeProperty('display')
  video.muted = true
  playHeroVideo()
  if (!video.paused) onHeroVideoPlaying()
}

const parkHeroVideo = () => {
  const video = heroVideoEl.value
  if (!video) return
  document.body.appendChild(video)
  video.style.display = 'none'
}

const cfg = {
  about:
    'SkinLove Cosmetic réunit des soins simples et efficaces pour une peau saine et lumineuse et des cheveux sublimes. Prendre soin de soi, chaque jour, sans compromis.',
  address: 'Votre adresse, Tunisie',
  phone: '+216 26981973',
  whatsapp: '21626981973',
  email: 'skinlove.cosmetic22@gmail.com',
  instagram: 'https://www.instagram.com/skinlove_cosmetic/',
  facebook: 'https://www.facebook.com/profile.php?id=61586202633435',
  tiktok: 'https://www.tiktok.com/',
  heroVideo: '/vd.mp4',
}

const cats = ref([
  {
    id: 'nouveautes', title: 'Nouveautés', tag: 'NEW',
    items: [
      { id: 2, name: 'Baume lèvres repulpant', price: 18, desc: 'Hydrate et repulpe les lèvres, effet gloss.' },
      { id: 3, name: 'Duo masques', price: 52, off: 16, desc: 'Deux masques pour une peau détoxifiée et apaisée.' },
      { id: 4, name: 'Brume visage', price: 24, desc: 'Fraîcheur instantanée et hydratation légère.' },
      { id: 16, name: 'Shampooing brillance', price: 20, desc: 'Nettoie délicatement les cheveux et le cuir chevelu tout en aidant à maintenir leur hydratation.', img: '/11.png' },
      { id: 17, name: 'Lotion anti-chute', price: 45, desc: 'Aide à renforcer les cheveux et à réduire leur chute, tout en contribuant à maintenir un cuir chevelu sain.', img: '/44.png' },
      { id: 18, name: 'Masque brillance', price: 26, desc: 'Masque hydratant et nourrissant qui aide à adoucir les cheveux, faciliter le démêlage et améliorer leur souplesse et leur brillance.', img: '/333.png' },
      { id: 19, name: 'Sérum brillance', price: 30, desc: 'Lisse les cheveux, aide à réduire les frisottis et apporte douceur et brillance.', img: '/22.png' },
    ],
    productIds: [12, 13],
  },
  {
    id: 'routine-coup-eclat', title: 'Routine éclaircissante',
    items: [
      { id: 5, name: 'Nova Pamplemousse — Mousse nettoyante visage', price: 38, desc: 'Nettoie en douceur sans dessécher.', img: '/img1.png' },
      { id: 1, name: 'Nova Glow — Sérum anti-taches', price: 64, desc: 'Sérum concentré pour un teint lumineux et unifié.', img: '/img4.png' },
      { id: 6, name: 'Nova Radiance — Crème correctrice anti-taches', price: 53, desc: 'Aide à améliorer l’apparence des taches pigmentaires et à unifier et illuminer le teint.', img: '/img3.png' },
      { id: 8, name: 'Écran solaire anti-taches SPF 50+', price: 60, desc: 'Haute protection SPF 50+ UVA/UVB, texture légère et fini invisible.', img: '/img2.png' },
      { id: 21, name: 'SKINLOVE – LAIT CORPS ILLUMINATEUR', price: 35, desc: 'Hydratant • Unifiant • Au collagène — lait corps pour une peau douce, souple et lumineuse.', img: '/laiitt.png' },
    ],
  },
  { id: 'packs', title: 'Packs', tag: '-20%', items: [
    { id: 10, name: 'Pack Skincare', price: 108, off: 50, freeShipping: true, desc: 'Pack skincare à moitié prix, avec livraison gratuite.', img: '/nouv.png', gallery: ['/nouv.png', '/skincare1.png'] },
    { id: 11, name: 'Routine anti-imperfections', price: 92, off: 19, desc: 'Une routine ciblée pour une peau nette.' },
    { id: 12, name: 'Pack Hair care — 4 produits', price: 84.7, off: 30, freeShipping: true, desc: '4 soins capillaires avec un chouchou et un dermaroller offerts. Livraison gratuite.', img: '/55.png', gallery: ['/55.png', '/1.png'] },
    { id: 13, name: 'Pack routine cheveux essentiel — 3 produits', price: 60.8, off: 20, desc: 'Shampooing brillance, masque brillance et sérum brillance pour nettoyer, nourrir et faire briller les cheveux.', img: '/image.png', gallery: ['/image.png', '/Gemini_Generated_Image_vh1z25vh1z25vh1z.jpg'] },
    { id: 20, name: 'Pack routine éclaircissante', price: 155, desc: 'Pack combinant Nova Glow — Sérum anti-taches, Nova Pamplemousse — Mousse nettoyante visage et Nova Radiance — Crème correctrice anti-taches.', img: '/skincare.png' },
    { id: 22, name: 'Pack Glow', price: 146.7, off: 10, desc: 'Une routine complète conçue pour nettoyer la peau, améliorer l’apparence des taches pigmentaires, unifier le teint et apporter hydratation et éclat à la peau.', img: '/pack3.png', gallery: ['/pack3.png'] },
  ] },
  { id: 'routine-brillance', title: 'Routine capillaire', productIds: [16, 17, 18, 19] },
  {
    id: 'accessoires', title: 'Accessoires',
    items: [
      { id: 101, name: 'Chouchou', price: 5, desc: 'Chouchou doux pour attacher les cheveux sans les abîmer.', img: '/chouchous.png' },
      { id: 102, name: 'Brosse', price: 10, desc: 'Brosse pour démêler les cheveux et faciliter le coiffage.', img: '/brosse.png' },
      { id: 103, name: 'Dermaroller', price: 15, desc: 'Dermaroller à utiliser sur le cuir chevelu avec la lotion anti-chute.', img: '/dermaroller.png' },
      { id: 104, name: 'Pince', price: 5, desc: 'Pince pour maintenir les cheveux pendant le coiffage.', img: '/pince.png' },
      { id: 105, name: 'Trousse', price: 15, desc: 'Trousse pour ranger et transporter vos soins SkinLove.', img: '/trousse.png' },
    ],
  },
  { id: 'promotions', title: 'Promotions' },
])
const seedProductNames = Object.fromEntries(cats.value.flatMap((category) => (category.items || []).map((item) => [Number(item.id), item.name])))
const isEditedName = (product) => Boolean(product?.name && seedProductNames[Number(product.id)] && seedProductNames[Number(product.id)] !== product.name)

const openCategories = ref(new Set())
const toggleCategory = (categoryId) => {
  const next = new Set(openCategories.value)
  if (next.has(categoryId)) next.delete(categoryId)
  else next.add(categoryId)
  openCategories.value = next
}

const featuredProducts = [
  {
    id: 5,
    name: 'Nova Pamplemousse — Mousse nettoyante visage',
    image: '/img1.png',
    alt: 'Mousse nettoyante visage SkinLove Nova Pamplemousse',
  },
  {
    id: 1,
    name: 'Nova Glow — Sérum anti-taches',
    image: '/img4.png',
    alt: 'Sérum SkinLove Nova Glow',
  },
  {
    id: 6,
    name: 'Nova Radiance — Crème correctrice anti-taches',
    image: '/img3.png',
    alt: 'Pot de crème SkinLove Nova Radiance',
  },
  {
    id: 8,
    name: 'Écran solaire anti-taches SPF 50+',
    image: '/img2.png',
    alt: 'Écran solaire SkinLove SPF 50+',
  },
]

const navItems = [
  { label: 'Nouveautés', href: '#nouveautes', categoryIds: ['nouveautes'] },
  { label: 'Packs', href: '#packs', categoryIds: ['packs'] },
  { label: 'Visage', href: '#routine-coup-eclat', categoryIds: ['routine-coup-eclat'] },
  { label: 'Cheveux', href: '#routine-brillance', categoryIds: ['packs', 'routine-brillance'] },
  { label: 'Accessoires', href: '#accessoires', categoryIds: ['accessoires'] },
]
const navLabel = (label) => {
  const labels = {
    'Nouveautés': { en: 'New', ar: 'جديد' },
    Packs: { en: 'Packs', ar: 'الباقات' },
    Visage: { en: 'Face', ar: 'الوجه' },
    Cheveux: { en: 'Hair', ar: 'الشعر' },
    Accessoires: { en: 'Accessories', ar: 'الإكسسوارات' },
  }
  return siteLanguage.value === 'fr' ? label : labels[label]?.[siteLanguage.value] || label
}
const categoryLabel = (category) => {
  if (!category) return ''
  const labels = {
    nouveautes: { en: 'New arrivals', ar: 'منتجات جديدة' },
    'routine-coup-eclat': { en: 'Brightening routine', ar: 'روتين التفتيح' },
    packs: { en: 'Packs', ar: 'الباقات' },
    'routine-brillance': { en: 'Hair care routine', ar: 'روتين العناية بالشعر' },
    accessoires: { en: 'Accessories', ar: 'الإكسسوارات' },
    promotions: { en: 'Promotions', ar: 'التخفيضات' },
  }
  return siteLanguage.value === 'fr' ? category.title : labels[category.id]?.[siteLanguage.value] || category.title
}
const localizedProductNames = {
  en: {
    1: 'Nova Glow — Anti-Dark Spot Serum', 2: 'Plumping Lip Balm', 3: 'Duo Face Masks', 4: 'Face Mist',
    5: 'Nova Grapefruit — Facial Cleansing Foam', 6: 'Nova Radiance — Corrective Anti-Dark Spot Cream', 8: 'Anti-Dark Spot Sunscreen SPF 50+',
    10: 'Skincare Pack', 11: 'Anti-Blemish Routine', 12: 'Hair Care Pack — 4 Products', 13: 'Essential Hair Care Routine — 3 Products',
    16: 'Shine Shampoo', 17: 'Anti-Hair Loss Lotion', 18: 'Shine Hair Mask', 19: 'Shine Hair Serum',
      20: 'Brightening Routine Pack',
      21: 'SKINLOVE – Illuminating Body Milk',
      22: 'Glow Pack',
      101: 'Scrunchie', 102: 'Hair Brush', 103: 'Derma Roller', 104: 'Hair Clip', 105: 'Toiletry Bag',
   },
  ar: {
    1: 'نوفا غلو — سيروم مضاد للبقع الداكنة', 2: 'بلسم شفاه ممتلئ', 3: 'ثنائي أقنعة الوجه', 4: 'رذاذ الوجه',
    5: 'نوفا جريب فروت — رغوة تنظيف الوجه', 6: 'نوفا راديانس — كريم مصحح للبقع الداكنة', 8: 'واقي شمس مضاد للبقع SPF 50+',
    10: 'باقة العناية بالبشرة', 11: 'روتين مضاد للشوائب', 12: 'باقة العناية بالشعر — 4 منتجات', 13: 'باقة العناية الأساسية بالشعر — 3 منتجات',
    16: 'شامبو اللمعان', 17: 'مستحضر مضاد لتساقط الشعر', 18: 'قناع لمعان الشعر', 19: 'سيروم لمعان الشعر',
      20: 'باقة روتين التفتيح',
      21: 'سكين لوف — حليب الجسم المضيء',
      22: 'باقة الغلو',
      101: 'ربطة شعر', 102: 'فرشاة شعر', 103: 'أسطوانة ديرما', 104: 'مشبك شعر', 105: 'حقيبة أدوات',
   },
}
const productName = (product) => isEditedName(product) ? product.name : localizedProductNames[siteLanguage.value]?.[product.id] || product.name
const localizedDescriptions = {
  en: {
    2: 'Hydrates and plumps the lips with a glossy finish.', 3: 'Two masks for refreshed and soothed skin.', 4: 'Instant freshness and lightweight hydration.',
    8: 'High protection with an invisible finish.', 10: 'Skincare pack at 50% off with free delivery.', 11: 'A targeted routine for clearer-looking skin.',
     20: 'Brightening routine pack combining Nova Glow serum, Nova Pamplemousse cleansing foam and Nova Radiance cream.',
     21: 'Moisturising, evening and collagen-enriched body milk for soft, supple and radiant skin.',
     101: 'Soft scrunchie to tie hair without damaging it.', 102: 'Brush for detangling hair and easier styling.',
      103: 'Derma roller for the scalp, to use with the anti-hair loss lotion.', 104: 'Clip to hold hair in place while styling.', 105: 'Bag to store and carry your SkinLove products.',
   },
  ar: {
    2: 'يرطب الشفاه ويمنحها مظهرًا ممتلئًا ولامعًا.', 3: 'قناعا وجه لبشرة منتعشة وهادئة.', 4: 'انتعاش فوري وترطيب خفيف.',
    8: 'حماية عالية بلمسة غير مرئية.', 10: 'باقة عناية بالبشرة بخصم 50٪ مع توصيل مجاني.', 11: 'روتين مخصص لبشرة أكثر صفاءً.',
     20: 'باقة روتين التفتيح تضم سيروم نوفا غلو ورغوة نوفا جريب فروت وكريم نوفا راديانس.',
     21: 'حليب جسم مرطب وموحّد غني بالكولاجين لبشرة ناعمة ومرنة ومشرقة.',
     101: 'ربطة شعر ناعمة تربط الشعر دون إتلافه.', 102: 'فرشاة لتسريح الشعر وتسهيل تصفيفه.',
      103: 'أسطوانة ديرما لفروة الرأس، تُستخدم مع مستحضر الحد من تساقط الشعر.', 104: 'مشبك لتثبيت الشعر أثناء التصفيف.', 105: 'حقيبة لحفظ مستحضرات سكين لوف ونقلها.',
   },
}
const productDescription = (product) => localizedDescriptions[siteLanguage.value]?.[product.id] || product.desc
const tick = 'SKINLOVE — GLOW — SKINCARE — LIVRAISON EN TUNISIE — '
const promotionEndsAt = new Date('2027-01-01T23:59:00+01:00').getTime()
const loadSavedCart = () => {
  try {
    const saved = JSON.parse(localStorage.getItem('skinlove-cart') || '[]')
    return Array.isArray(saved) ? saved : []
  } catch {
    return []
  }
}
const cart = ref(loadSavedCart())
const catalogProductIds = ref(new Set())
const readDeletedProductIds = () => {
  try { return new Set(JSON.parse(localStorage.getItem('skinlove-deleted-products') || '[]')) } catch { return new Set() }
}
const deletedProductIds = ref(readDeletedProductIds())
const registerDeletedProduct = (id) => {
  deletedProductIds.value = new Set([...deletedProductIds.value, Number(id)])
  localStorage.setItem('skinlove-deleted-products', JSON.stringify([...deletedProductIds.value]))
}
const supportedLanguages = ['fr', 'en', 'ar']
const siteLanguage = ref(supportedLanguages.includes(localStorage.getItem('skinlove-language')) ? localStorage.getItem('skinlove-language') : 'fr')
const tr = (fr, en, ar) => ({ fr, en, ar })[siteLanguage.value]
watch(siteLanguage, (language) => {
  localStorage.setItem('skinlove-language', language)
  document.documentElement.lang = language
  document.documentElement.dir = language === 'ar' ? 'rtl' : 'ltr'
}, { immediate: true })
const clockNow = ref(Date.now())
const productQty = ref(1)
const cartOpen = ref(false)
const productGalleryIndex = ref(0)
const searchOpen = ref(false)
const headerSearchInput = ref(null)
const mob = ref(false)
const sel = ref(null)
const q = ref('')
const hidden = ref(false)
const tracks = reactive({})
const year = new Date().getFullYear()

const all = computed(() => cats.value.flatMap((category) => category.items || []))
const slugify = (value) => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
const productDetails = {
  1: {
    title: 'Sérum anti-taches booster éclat',
    inci: 'Aqua, Propylene Glycol, Niacinamide, Sodium Ascorbyl Phosphate, Hydroxyethylcellulose, Tocopherol, Sodium Hyaluronate, Polysorbate 20, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
    content: {
      fr: {
        title: 'Nova Glow — Sérum anti-taches booster éclat',
        indications: 'Sérum visage destiné aux peaux ternes et au teint irrégulier. Aide à raviver l’éclat, à hydrater la peau et à améliorer l’apparence du teint.',
        directions: 'Appliquer quelques gouttes sur le visage propre et sec, matin et/ou soir. Faire pénétrer délicatement avant d’appliquer la crème hydratante. Le matin, compléter avec une protection solaire SPF 50+.',
        composants: [
          'Vitamine C (Sodium Ascorbyl Phosphate) : aide à illuminer le teint et à protéger la peau contre le stress oxydatif.',
          'Niacinamide (Vitamine B3) : aide à unifier le teint et à améliorer l’apparence de la peau.',
          'Acide Hyaluronique : aide à maintenir l’hydratation et à repulper la peau.',
          'Vitamine E : contribue à protéger la peau contre le stress oxydatif.',
        ],
        precautions: 'Éviter le contact avec les yeux. En cas d’irritation, arrêter l’utilisation. Conserver à l’abri de la lumière et de la chaleur.',
        composition: 'Aqua, Propylene Glycol, Niacinamide, Sodium Ascorbyl Phosphate, Hydroxyethylcellulose, Tocopherol, Sodium Hyaluronate, Polysorbate 20, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
      },
      en: {
        title: 'Nova Glow — Anti-Dark Spot Serum Brightening Booster',
        indications: 'Face serum for dull skin and an uneven complexion. Helps revive radiance, hydrate the skin and improve the appearance of the complexion.',
        directions: 'Apply a few drops to a clean, dry face in the morning and/or evening. Let it absorb gently before applying moisturizer. In the morning, follow with SPF 50+ sunscreen.',
        composants: [
          'Vitamin C (Sodium Ascorbyl Phosphate): helps brighten the complexion and protect the skin against oxidative stress.',
          'Niacinamide (Vitamin B3): helps even out the complexion and improve the appearance of the skin.',
          'Hyaluronic Acid: helps maintain hydration and plump the skin.',
          'Vitamin E: helps protect the skin against oxidative stress.',
        ],
        precautions: 'Avoid contact with eyes. If irritation occurs, discontinue use. Store away from light and heat.',
        composition: 'Aqua, Propylene Glycol, Niacinamide, Sodium Ascorbyl Phosphate, Hydroxyethylcellulose, Tocopherol, Sodium Hyaluronate, Polysorbate 20, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
      },
    },
  },
  5: {
    title: 'Nova Pamplemousse — Mousse nettoyante visage',
    inci: 'Aqua, Citrus Limon Fruit Water, Citrus Grandis Fruit Water, Propylene Glycol, Coco-Glucoside, Cocamidopropyl Betaine, Niacinamide, Glycyrrhiza Glabra Root Extract, Boswellia Serrata Resin Extract, Polysorbate 20, Parfum, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
    content: {
      fr: {
        title: 'Nova Pamplemousse — Mousse nettoyante visage',
        indications: 'Mousse nettoyante pour le visage. Aide à éliminer les impuretés et l’excès de sébum tout en laissant la peau propre et fraîche.',
        directions: 'Appliquer une petite quantité sur le visage humide. Masser délicatement en évitant le contour des yeux, puis rincer abondamment à l’eau. Utiliser matin et/ou soir.',
        composants: [
          'Niacinamide (Vitamine B3) : aide à unifier le teint et à améliorer l’apparence de la peau.',
          'Réglisse : aide à atténuer l’apparence des taches pigmentaires.',
          'Eau de Citron : contribue à apporter de l’éclat à la peau.',
          'Eau de Pamplemousse : aide à rafraîchir la peau.',
          'Boswellia Serrata : contribue à apaiser la peau.',
        ],
        precautions: 'Usage externe uniquement. Éviter le contact avec les yeux. En cas de contact, rincer abondamment à l’eau. Ne pas appliquer sur une peau irritée. En cas d’irritation, cesser l’utilisation.',
        composition: 'Aqua, Citrus Limon Fruit Water, Citrus Grandis Fruit Water, Propylene Glycol, Coco-Glucoside, Cocamidopropyl Betaine, Niacinamide, Glycyrrhiza Glabra Root Extract, Boswellia Serrata Resin Extract, Polysorbate 20, Parfum, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
      },
      en: {
        title: 'Nova Grapefruit — Facial Cleansing Foam',
        indications: 'Facial cleansing foam. Helps remove impurities and excess oil, leaving the skin clean and refreshed.',
        directions: 'Apply a small amount to damp skin. Gently massage, avoiding the eye area, then rinse thoroughly with water. Use morning and/or evening.',
        composants: [
          'Niacinamide (Vitamin B3): helps even out the complexion and improve the appearance of the skin.',
          'Licorice: helps reduce the appearance of pigmentation spots.',
          'Lemon Fruit Water: helps bring radiance to the skin.',
          'Grapefruit Fruit Water: helps refresh the skin.',
          'Boswellia Serrata: helps soothe the skin.',
        ],
        precautions: 'For external use only. Avoid contact with eyes. In case of contact, rinse thoroughly with water. Do not apply to irritated skin. Discontinue use if irritation occurs.',
        composition: 'Aqua, Citrus Limon Fruit Water, Citrus Grandis Fruit Water, Propylene Glycol, Coco-Glucoside, Cocamidopropyl Betaine, Niacinamide, Glycyrrhiza Glabra Root Extract, Boswellia Serrata Resin Extract, Polysorbate 20, Parfum, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.',
      },
    },
  },
  6: {
    title: 'Crème correctrice anti-taches',
    inci: 'Aqua, Boswellia Serrata Water, Propylene Glycol, Prunus Amygdalus Dulcis Oil, Niacinamide, Alpha-Arbutin, Glycyrrhiza Glabra Root Extract, Sodium Polyacrylate, C13-14 Isoparaffin, Laureth-7, Tocopherol, Parfum, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone',
    content: {
      fr: {
        title: 'Nova Radiance — Crème correctrice anti-taches',
        indications: 'Crème visage destinée aux peaux présentant des taches pigmentaires, un teint irrégulier et un manque d’éclat. Aide à atténuer l’apparence des taches et à unifier le teint.',
        directions: 'Appliquer matin et/ou soir sur une peau propre et sèche, sur le visage ou les zones concernées. Le matin, compléter avec une protection solaire SPF 50+.',
        composants: [
          'Alpha-Arbutine (2 %) : aide à réduire l’apparence des taches pigmentaires.',
          'Niacinamide (3 %) : aide à unifier le teint et à améliorer l’apparence de la peau.',
          'Réglisse (0,5 %) : aide à apaiser la peau et à atténuer l’apparence des taches.',
          'Huile d’Amande douce : nourrit et adoucit la peau.',
          'Vitamine E : contribue à protéger la peau contre le stress oxydatif.',
        ],
        precautions: 'Usage externe uniquement. Éviter le contact avec les yeux. En cas de contact, rincer abondamment à l’eau. Ne pas appliquer sur une peau irritée ou lésée. En cas d’irritation, arrêter l’utilisation.',
      },
      en: {
        title: 'Nova Radiance — Corrective Anti-Dark Spot Cream',
        indications: 'Face cream for skin with pigmentation spots, an uneven complexion and a lack of radiance. Helps reduce the appearance of dark spots and even out the complexion.',
        directions: 'Apply morning and/or evening to clean, dry skin, on the face or the affected areas. In the morning, follow with SPF 50+ sunscreen.',
        composants: [
          'Alpha-Arbutin (2%): helps reduce the appearance of pigmentation spots.',
          'Niacinamide (3%): helps even out the complexion and improve the appearance of the skin.',
          'Licorice (0.5%): helps soothe the skin and reduce the appearance of dark spots.',
          'Sweet Almond Oil: nourishes and softens the skin.',
          'Vitamin E: helps protect the skin against oxidative stress.',
        ],
        precautions: 'For external use only. Avoid contact with eyes. In case of contact, rinse thoroughly with water. Do not apply to irritated or damaged skin. Discontinue use if irritation occurs.',
      },
    },
  },
  8: {
    title: 'Écran solaire anti-taches SPF 50+',
    content: {
      fr: {
        title: 'Écran solaire anti-taches SPF 50+',
        indications: 'Émulsion fluide SPF 50+ à large spectre UVA/UVB (PA++++). Hydratante et antioxydante, elle aide à prévenir les taches et le photo-vieillissement. Légère, non grasse et invisible, elle convient même aux peaux sensibles. Flacon de 50 ml.',
        directions: 'Appliquer uniformément sur la peau avant l’exposition au soleil. Renouveler régulièrement l’application, notamment après la baignade, la transpiration ou s’être essuyé. Résistant à l’eau et à la sueur.',
        composants: [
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
          '  Antioxydant.',
        ],
        precautions: 'Usage externe uniquement. Éviter le contact avec les yeux. Ne pas appliquer sur une peau irritée. En cas d’irritation, cesser l’utilisation. Conserver entre 15 et 25 °C, à l’abri de la lumière.',
        composition: 'Aqua, Diethylamino Hydroxybenzoyl Hexyl Benzoate, Ethylhexyl Triazone, Bis-Ethylhexyloxyphenol Methoxyphenyl Triazine, Terephthalylidene Dicamphor Sulfonic Acid, Ethylhexyl Salicylate, Diethylhexyl Butamido Triazone, Glycerin, C12-15 Alkyl Benzoate, Niacinamide, Acrylates/Acrylamide Copolymer, Polysorbate-85, Caprylic/Capric Triglyceride, Prunus Amygdalus Dulcis Oil, Phenylbenzimidazole Sulfonic Acid, Butyl Salicylate, Panthenol, Sodium Hyaluronate, Collagen, Tocopheryl Acetate, Allantoin, Phenoxyethanol, Ethylhexylglycerin, Parfum.',
      },
      en: {
        title: 'Anti-Dark Spot Sunscreen SPF 50+',
        indications: 'Broad-spectrum SPF 50+ UVA/UVB (PA++++) fluid sunscreen. Hydrating and antioxidant, it helps prevent dark spots and photoaging. Lightweight, non-greasy and invisible, it suits even sensitive skin. 50 ml.',
        directions: 'Apply evenly to the skin before sun exposure. Reapply regularly, especially after swimming, sweating or towel drying. Water- and sweat-resistant.',
        composants: [
          'Hyaluronic Acid:',
          '  Intensely hydrates the skin.',
          '  Maintains hydration.',
          '  Helps plump the skin.',
          'Collagen:',
          '  Helps improve skin elasticity.',
          '  Contributes to keeping skin supple and soft.',
          'Panthenol (Vitamin B5):',
          '  Soothes the skin.',
          '  Helps strengthen the skin barrier.',
          '  Maintains hydration.',
          'Vitamin E (Tocopheryl Acetate):',
          '  Antioxidant.',
        ],
        precautions: 'For external use only. Avoid contact with eyes. Do not apply to irritated skin. Discontinue use if irritation occurs. Store between 15 and 25 °C, away from light.',
        composition: 'Aqua, Diethylamino Hydroxybenzoyl Hexyl Benzoate, Ethylhexyl Triazone, Bis-Ethylhexyloxyphenol Methoxyphenyl Triazine, Terephthalylidene Dicamphor Sulfonic Acid, Ethylhexyl Salicylate, Diethylhexyl Butamido Triazone, Glycerin, C12-15 Alkyl Benzoate, Niacinamide, Acrylates/Acrylamide Copolymer, Polysorbate-85, Caprylic/Capric Triglyceride, Prunus Amygdalus Dulcis Oil, Phenylbenzimidazole Sulfonic Acid, Butyl Salicylate, Panthenol, Sodium Hyaluronate, Collagen, Tocopheryl Acetate, Allantoin, Phenoxyethanol, Ethylhexylglycerin, Parfum.',
      },
    },
  },
  21: {
    title: 'SKINLOVE – LAIT CORPS ILLUMINATEUR',
    content: {
      fr: {
        title: 'SKINLOVE – LAIT CORPS ILLUMINATEUR',
        indications: 'Hydratant • Unifiant • Au collagène : le lait corps Skinlove hydrate la peau et lui apporte douceur, souplesse et éclat au quotidien.',
        directions: 'Appliquer quotidiennement sur une peau propre et sèche, de préférence après la douche. Masser délicatement jusqu’à absorption complète. Insister sur les zones sèches.',
        composants: [
          'Collagène : aide à maintenir l’hydratation de la peau.',
          'Contribue à préserver la souplesse cutanée.',
          'Forme un film protecteur qui aide à limiter la perte en eau.',
          'Laisse la peau douce et lisse au toucher.',
        ],
      },
      en: {
        title: 'SKINLOVE – Illuminating Body Milk',
        indications: 'Moisturising • Evening • With collagen: SkinLove body milk hydrates the skin and brings softness, suppleness and radiance every day.',
        directions: 'Apply daily to clean, dry skin, preferably after showering. Massage gently until fully absorbed. Focus on dry areas.',
        composants: [
          'Collagen: helps maintain skin hydration.',
          'Helps preserve skin suppleness.',
          'Forms a protective film that helps limit water loss.',
          'Leaves skin soft and smooth to the touch.',
        ],
      },
    },
  },
  10: {
    title: 'Pack Skincare',
    content: {
      fr: {
        title: 'Pack Skincare',
        indications: 'Pack de soins skincare à 108 DT au lieu de 216 DT, soit 50 % de réduction. Livraison gratuite.',
        directions: 'Utiliser chaque soin selon son mode d’emploi.',
      },
      en: {
        title: 'Skincare Pack',
        indications: 'Skincare pack for 108 DT instead of 216 DT, 50% off. Free delivery.',
        directions: 'Use each product according to its instructions.',
      },
    },
  },
  16: {
    title: 'Shampooing brillance',
    inci: 'Aqua, Cocamidopropyl Betaine, Coco-Glucoside, Betaine, Niacinamide, Panthenol, Prunus Amygdalus Dulcis Seed Extract, Rosmarinus Officinalis Leaf Extract, Polyquaternium-10, Propylene Glycol, Citric Acid, Parfum, Methylchloroisothiazolinone',
    content: {
      fr: {
        title: 'Shampooing brillance',
        indications: 'Shampooing doux conçu pour nettoyer délicatement les cheveux et le cuir chevelu tout en aidant à maintenir leur hydratation. Enrichi en niacinamide, panthénol et bétaïne, il laisse les cheveux propres, doux et faciles à démêler.',
        directions: 'Appliquer sur cheveux mouillés. Masser délicatement le cuir chevelu, faire mousser puis rincer abondamment.',
        composants: [
          'Niacinamide (Vitamine B3) : aide à maintenir un cuir chevelu sain.',
          'Panthénol (Provitamine B5) : aide à hydrater et à adoucir les cheveux.',
          'Bétaïne : contribue à maintenir l’hydratation et à apporter de la douceur.',
          'Extrait d’Amande douce : aide à adoucir les cheveux.',
          'Extrait de Romarin : contribue à revitaliser le cuir chevelu.',
        ],
        composition: 'Aqua, Cocamidopropyl Betaine, Coco-Glucoside, Betaine, Niacinamide, Panthenol, Prunus Amygdalus Dulcis Seed Extract, Rosmarinus Officinalis Leaf Extract, Polyquaternium-10, Propylene Glycol, Citric Acid, Parfum, Methylchloroisothiazolinone.',
      },
      en: {
        title: 'Shine Shampoo',
        indications: 'A gentle shampoo designed to cleanse the hair and scalp while helping maintain hydration. Enriched with niacinamide, panthenol and betaine, it leaves hair clean, soft and easy to detangle.',
        directions: 'Apply to wet hair. Gently massage the scalp, work into a lather, then rinse thoroughly.',
        composants: [
          'Niacinamide (Vitamin B3): helps maintain a healthy scalp.',
          'Panthenol (Provitamin B5): helps hydrate and soften the hair.',
          'Betaine: helps maintain hydration and add softness.',
          'Sweet Almond Extract: helps soften the hair.',
          'Rosemary Extract: helps revitalize the scalp.',
        ],
        composition: 'Aqua, Cocamidopropyl Betaine, Coco-Glucoside, Betaine, Niacinamide, Panthenol, Prunus Amygdalus Dulcis Seed Extract, Rosmarinus Officinalis Leaf Extract, Polyquaternium-10, Propylene Glycol, Citric Acid, Parfum, Methylchloroisothiazolinone.',
      },
    },
  },
  17: {
    title: 'Lotion anti-chute',
    inci: 'Aqua, Propylene Glycol, Niacinamide, Serenoa Serrulata Fruit Extract, Paullinia Cupana Seed Extract, Polysorbate 20, Rosmarinus Officinalis Leaf Oil, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone, Limonene*, Linalool*.',
    content: {
      fr: {
        title: 'Lotion anti-chute',
        indications: 'Aide à renforcer les cheveux et à réduire leur chute. Contribue à maintenir un cuir chevelu sain.',
        directions: 'Appliquer directement sur le cuir chevelu, puis masser délicatement. Ne pas rincer. Utiliser selon les recommandations du fabricant.',
        composants: [
          'Niacinamide (Vitamine B3) : aide à maintenir un cuir chevelu sain.',
          'Serenoa Repens (Saw Palmetto) : aide à limiter les effets des hormones impliquées dans la chute de cheveux d’origine androgénétique.',
          'Guarana : contribue à revitaliser le cuir chevelu.',
          'Romarin : aide à tonifier le cuir chevelu.',
        ],
        precautions: 'Usage externe uniquement. Éviter le contact avec les yeux. Ne pas appliquer sur un cuir chevelu irrité ou lésé. En cas d’irritation, arrêter l’utilisation.',
        composition: 'Aqua, Propylene Glycol, Niacinamide, Serenoa Serrulata Fruit Extract, Paullinia Cupana Seed Extract, Polysorbate 20, Rosmarinus Officinalis Leaf Oil, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone, Limonene, Linalool.',
      },
      en: {
        title: 'Anti-Hair Loss Lotion',
        indications: 'Helps strengthen hair and reduce hair loss. Helps maintain a healthy scalp.',
        directions: 'Apply directly to the scalp and massage gently. Do not rinse. Use as directed by the manufacturer.',
        composants: [
          'Niacinamide (Vitamin B3): helps maintain a healthy scalp.',
          'Serenoa Repens (Saw Palmetto): helps limit the effects of hormones involved in androgenetic hair loss.',
          'Guarana: helps revitalize the scalp.',
          'Rosemary: helps tone the scalp.',
        ],
        precautions: 'For external use only. Avoid contact with eyes. Do not apply to an irritated or damaged scalp. Discontinue use if irritation occurs.',
        composition: 'Aqua, Propylene Glycol, Niacinamide, Serenoa Serrulata Fruit Extract, Paullinia Cupana Seed Extract, Polysorbate 20, Rosmarinus Officinalis Leaf Oil, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone, Limonene, Linalool.',
      },
    },
  },
  18: {
    title: 'Masque brillance',
    inci: 'Aqua, Aloe Barbadensis Leaf Juice, Cetearyl Alcohol, Behentrimonium Methosulfate, Cocos Nucifera Oil, Prunus Amygdalus Dulcis Oil, Glycerin, Avena Sativa Kernel Extract, Prunus Amygdalus Dulcis Seed Extract, Panthenol, Cera Alba, Polyquaternium-10, Parfum, Tocopherol, Methylchloroisothiazolinone, Methylisothiazolinone, Lactic Acid.',
    content: {
      fr: {
        title: 'Masque capillaire hydratant et nourrissant',
        indications: 'Masque capillaire destiné aux cheveux secs, déshydratés et ternes. Aide à nourrir, hydrater et adoucir les cheveux tout en facilitant le démêlage.',
        directions: 'Après le shampooing, appliquer sur les longueurs et les pointes des cheveux humides. Laisser agir 3 à 5 minutes, puis rincer abondamment.',
        composants: [
          'Aloe Vera : hydrate et adoucit.',
          'Huile de Coco : nourrit et limite la sécheresse.',
          'Huile d’Amande douce : apporte douceur et brillance.',
          'Panthénol (Vitamine B5) : aide à maintenir l’hydratation et améliore la souplesse.',
          'Extrait d’Avoine : adoucit et apporte du confort aux cheveux.',
        ],
        composition: 'Aqua, Aloe Barbadensis Leaf Juice, Cetearyl Alcohol, Behentrimonium Methosulfate, Cocos Nucifera Oil, Prunus Amygdalus Dulcis Oil, Glycerin, Avena Sativa Kernel Extract, Prunus Amygdalus Dulcis Seed Extract, Panthenol, Cera Alba, Polyquaternium-10, Parfum, Tocopherol, Methylchloroisothiazolinone, Methylisothiazolinone, Lactic Acid.',
      },
      en: {
        title: 'Hydrating and Nourishing Hair Mask',
        indications: 'Hair mask for dry, dehydrated and dull hair. Helps nourish, hydrate and soften hair while making detangling easier.',
        directions: 'After shampooing, apply to the lengths and ends of damp hair. Leave on for 3 to 5 minutes, then rinse thoroughly.',
        composants: [
          'Aloe Vera: hydrates and softens.',
          'Coconut Oil: nourishes and helps limit dryness.',
          'Sweet Almond Oil: adds softness and shine.',
          'Panthenol (Vitamin B5): helps maintain hydration and improve flexibility.',
          'Oat Extract: softens and adds comfort to the hair.',
        ],
        composition: 'Aqua, Aloe Barbadensis Leaf Juice, Cetearyl Alcohol, Behentrimonium Methosulfate, Cocos Nucifera Oil, Prunus Amygdalus Dulcis Oil, Glycerin, Avena Sativa Kernel Extract, Prunus Amygdalus Dulcis Seed Extract, Panthenol, Cera Alba, Polyquaternium-10, Parfum, Tocopherol, Methylchloroisothiazolinone, Methylisothiazolinone, Lactic Acid.',
      },
    },
  },
  19: {
    title: 'Sérum brillance',
    inci: 'Coco-Caprylate/Caprate, Cyclopentasiloxane, Dimethicone, Argania Spinosa Kernel Oil, Prunus Amygdalus Dulcis Oil, Tocopherol, Parfum.',
    content: {
      fr: {
        title: 'Sérum capillaire brillance',
        indications: 'Lisse les cheveux et réduit les frisottis. Apporte douceur et brillance, facilite le coiffage et aide à protéger les longueurs et les pointes.',
        directions: 'Appliquer quelques gouttes sur les longueurs et les pointes des cheveux secs ou humides. Ne pas rincer.',
        composants: [
          'Huile d’Argan : nourrit les cheveux et leur apporte de la souplesse.',
          'Huile d’Amande douce : adoucit les longueurs et améliore leur douceur.',
          'Vitamine E : contribue à protéger la fibre capillaire contre le stress oxydatif.',
          'Dimethicone : aide à lisser la fibre capillaire, réduire les frisottis et faciliter le coiffage.',
          'Coco-Caprylate/Caprate : apporte un toucher doux et soyeux sans effet gras prononcé.',
        ],
        precautions: 'Usage externe uniquement.',
        composition: 'Coco-Caprylate/Caprate, Cyclopentasiloxane, Dimethicone, Argania Spinosa Kernel Oil, Prunus Amygdalus Dulcis Oil, Tocopherol, Parfum.',
      },
      en: {
        title: 'Shine Hair Serum',
        indications: 'Smooths hair and helps reduce frizz. Adds softness and shine, makes styling easier, and helps protect lengths and ends.',
        directions: 'Apply a few drops to the lengths and ends of dry or damp hair. Do not rinse.',
        composants: [
          'Argan Oil: nourishes the hair and adds flexibility.',
          'Sweet Almond Oil: softens the lengths and improves their softness.',
          'Vitamin E: helps protect the hair fiber against oxidative stress.',
          'Dimethicone: helps smooth the hair fiber, reduce frizz and make styling easier.',
          'Coco-Caprylate/Caprate: provides a soft, silky feel without a pronounced greasy effect.',
        ],
        precautions: 'For external use only.',
        composition: 'Coco-Caprylate/Caprate, Cyclopentasiloxane, Dimethicone, Argania Spinosa Kernel Oil, Prunus Amygdalus Dulcis Oil, Tocopherol, Parfum.',
      },
    },
  },
  12: {
    title: 'Pack Hair care — 4 produits',
    content: {
      fr: {
        title: 'Pack Hair care — 4 produits',
        indications: 'Une routine capillaire complète composée du shampooing brillance, du masque brillance, du sérum brillance et de la lotion anti-chute, à 84,700 DT au lieu de 121 DT (30 % de réduction). Un chouchou et un dermaroller sont offerts. Livraison gratuite.',
        directions: 'Utiliser chaque produit selon son mode d’emploi. Appliquer la lotion anti-chute sur le cuir chevelu, et les soins brillance sur les cheveux selon leurs instructions.',
      },
      en: {
        title: 'Hair Care Pack — 4 Products',
        indications: 'A complete hair care routine including shine shampoo, shine hair mask, shine serum, and anti-hair loss lotion, for 84.700 DT instead of 121 DT (30% off). A scrunchie and derma roller are included as gifts. Free delivery.',
        directions: 'Use each product according to its instructions. Apply the anti-hair loss lotion to the scalp and the shine care products to the hair as directed.',
      },
    },
  },
  13: {
    title: 'Pack routine cheveux essentiel — 3 produits',
    content: {
      fr: {
        title: 'Pack routine cheveux essentiel — 3 produits',
        indications: 'Une routine essentielle composée du shampooing brillance, du masque brillance et du sérum brillance. Offre à 60,800 DT au lieu de 76 DT (20 % de réduction).',
        directions: 'Utiliser chaque produit selon son mode d’emploi. Appliquer le masque après le shampooing, puis le sérum sur les longueurs et les pointes.',
      },
      en: {
        title: 'Essential Hair Care Routine — 3 Products',
        indications: 'An essential hair care routine including shine shampoo, shine hair mask, and shine serum. 60.800 DT instead of 76 DT (20% off).',
        directions: 'Use each product according to its instructions. Apply the mask after shampooing, then use the serum on the lengths and ends.',
      },
    },
  },
  20: {
    title: 'Pack routine éclaircissante',
    content: {
      fr: {
        title: 'Pack routine éclaircissante',
        indications: 'Pack réunissant Nova Glow — Sérum anti-taches, Nova Pamplemousse — Mousse nettoyante visage et Nova Radiance — Crème correctrice anti-taches.',
        directions: 'Nettoyer le visage avec la mousse, appliquer le sérum sur une peau propre et sèche, puis compléter avec la crème correctrice. Le matin, terminer avec une protection solaire SPF 50+.',
      },
      en: {
        title: 'Brightening Routine Pack',
        indications: 'Pack including Nova Glow Anti-Dark Spot Serum, Nova Grapefruit Facial Cleansing Foam and Nova Radiance Corrective Anti-Dark Spot Cream.',
        directions: 'Cleanse the face with the foam, apply the serum to clean, dry skin, then finish with the corrective cream. In the morning, follow with SPF 50+ sunscreen.',
      },
    },
  },
  101: {
    title: 'Chouchou',
    content: {
      fr: {
        title: 'Chouchou',
        indications: 'Accessoire capillaire pour attacher les cheveux sans les serrer ni les abîmer.',
        directions: 'Enrouler le chouchou autour de la queue de cheval ou du chignon.',
      },
      en: {
        title: 'Scrunchie',
        indications: 'Hair accessory for tying hair without pulling or damaging it.',
        directions: 'Wrap the scrunchie around a ponytail or bun.',
      },
    },
  },
  102: {
    title: 'Brosse',
    content: {
      fr: {
        title: 'Brosse',
        indications: 'Brosse pour démêler les cheveux et faciliter le coiffage.',
        directions: 'Brosser les cheveux des longueurs vers les pointes, sur cheveux secs ou humides.',
      },
      en: {
        title: 'Hair Brush',
        indications: 'Brush for detangling hair and making styling easier.',
        directions: 'Brush from the lengths to the ends, on dry or damp hair.',
      },
    },
  },
  103: {
    title: 'Dermaroller',
    content: {
      fr: {
        title: 'Dermaroller',
        indications: 'Accessoire pour le cuir chevelu, à utiliser avec la lotion anti-chute.',
        directions: 'Passer délicatement le dermaroller sur le cuir chevelu, puis appliquer le soin. Nettoyer l’accessoire après chaque utilisation.',
        precautions: 'Ne pas utiliser sur un cuir chevelu irrité ou lésé. Ne pas partager l’accessoire.',
      },
      en: {
        title: 'Derma Roller',
        indications: 'Scalp accessory to use with the anti-hair loss lotion.',
        directions: 'Roll gently over the scalp, then apply the treatment. Clean the accessory after each use.',
        precautions: 'Do not use on irritated or damaged scalp. Do not share the accessory.',
      },
    },
  },
  104: {
    title: 'Pince',
    content: {
      fr: {
        title: 'Pince',
        indications: 'Pince pour maintenir les cheveux pendant le coiffage ou l’application d’un soin.',
        directions: 'Fixer la pince sur la section de cheveux à maintenir, puis la retirer après le coiffage.',
      },
      en: {
        title: 'Hair Clip',
        indications: 'Clip for holding hair in place while styling or applying a treatment.',
        directions: 'Clip the section of hair to hold it in place, then remove after styling.',
      },
    },
  },
  105: {
    title: 'Trousse',
    content: {
      fr: {
        title: 'Trousse',
        indications: 'Trousse pour ranger et transporter vos soins SkinLove.',
        directions: 'Ranger les soins dans la trousse après chaque utilisation.',
      },
      en: {
        title: 'Toiletry Bag',
        indications: 'Bag to store and carry your SkinLove products.',
        directions: 'Store the products in the bag after each use.',
      },
    },
  },
  22: {
    title: 'Pack Glow',
    content: {
      fr: {
        title: 'Pack Glow',
        indications: 'Une routine complète conçue pour nettoyer la peau, améliorer l’apparence des taches pigmentaires, unifier le teint et apporter hydratation et éclat à la peau.',
        directions: 'Mousse nettoyante : Appliquer sur le visage humide, masser délicatement puis rincer à l’eau.\nSérum Booster : Appliquer quelques gouttes sur le visage propre et sec, matin et/ou soir.\nÉcran solaire anti-taches SPF50+ : Appliquer généreusement chaque matin en dernière étape de la routine. Renouveler l’application toutes les deux heures en cas d’exposition au soleil.',
      },
      en: {
        title: 'Glow Pack',
        indications: 'A complete routine designed to cleanse the skin, improve the appearance of pigmentation spots, even out the complexion and bring hydration and radiance to the skin.',
        directions: 'Cleansing foam: Apply to a damp face, massage gently then rinse with water.\nBooster Serum: Apply a few drops to clean, dry skin, morning and/or evening.\nAnti-dark spot sunscreen SPF50+: Apply generously every morning as the last step of the routine. Reapply every two hours when exposed to the sun.',
      },
    },
  },
}
const catalogImageOverrides = {
  10: { img: '/nouv.png', gallery: ['/nouv.png', '/skincare1.png'] },
}
const catalogPromoOverrides = {
  22: { compareAt: 163, categoryIds: ['packs', 'promotions'] },
}
const catalogSeedItems = cats.value.flatMap((category) =>
  (category.items || []).filter((item) => item.img).map((item) => ({
    ...item,
    categoryIds: catalogPromoOverrides[Number(item.id)]?.categoryIds || [category.id],
    compareAt: catalogPromoOverrides[Number(item.id)]?.compareAt ?? item.compareAt,
    details: productDetails[item.id]?.content?.fr || { indications: item.desc },
  })),
)
const arabicProductContent = {
  1: {
    title: 'نوفا غلو — سيروم معزز للإشراقة ومضاد للبقع',
    indications: 'سيروم للوجه مخصص للبشرة الباهتة وغير الموحدة اللون. يساعد على استعادة الإشراقة وترطيب البشرة وتحسين مظهرها.',
    directions: 'توضع بضع قطرات على الوجه نظيف وجاف صباحًا و/أو مساءً. يُترك ليمتص بلطف قبل وضع المرطب. صباحًا، يُتبع بواقي شمس SPF 50+.',
    composants: [
      'فيتامين C (فوسفات أسكوربيل الصوديوم): يساعد على إشراقة البشرة وحمايتها من الإجهاد التأكسدي.',
      'نياسيناميد (فيتامين B3): يساعد على توحيد لون البشرة وتحسين مظهرها.',
      'حمض الهيالورونيك: يساعد على الحفاظ على الترطيب وامتلاء البشرة.',
      'فيتامين E: يساعد على حماية البشرة من الإجهاد التأكسدي.',
    ],
    precautions: 'تجنب ملامسة العينين. أوقف الاستخدام عند حدوث تهيج. يُحفظ بعيدًا عن الضوء والحرارة.',
  },
  5: {
    title: 'نوفا جريب فروت — رغوة تنظيف الوجه',
    indications: 'رغوة لتنظيف الوجه تساعد على إزالة الشوائب والدهون الزائدة، وتترك البشرة نظيفة ومنتعشة.',
    directions: 'توضع كمية صغيرة على بشرة رطبة. يُدلّك الوجه بلطف مع تجنب محيط العينين، ثم يُشطف جيدًا. تُستخدم صباحًا و/أو مساءً.',
    composants: [
      'نياسيناميد (فيتامين B3): يساعد على توحيد لون البشرة وتحسين مظهرها.',
      'عرق السوس: يساعد على تقليل مظهر التصبغات.',
      'ماء الليمون: يساعد على منح البشرة إشراقة.',
      'ماء الجريب فروت: يساعد على انتعاش البشرة.',
      'بوسويلا سيراتا: يساعد على تهدئة البشرة.',
    ],
    precautions: 'للاستعمال الخارجي فقط. تجنب ملامسة العينين. عند التلامس، يُشطف جيدًا بالماء. لا توضع على بشرة متهيجة. أوقف الاستخدام عند حدوث تهيج.',
  },
  6: {
    title: 'نوفا راديانس — كريم مصحح للبقع الداكنة',
    indications: 'كريم للوجه مخصص للبشرة التي تعاني من التصبغات وعدم توحد اللون وفقدان الإشراقة. يساعد على تحسين مظهر البقع وتوحيد لون البشرة.',
    directions: 'يوضع صباحًا و/أو مساءً على بشرة نظيفة وجافة، على الوجه أو المناطق المعنية. صباحًا، يُتبع بواقي شمس SPF 50+.',
    composants: [
      'ألفا أربوتين (2٪): يساعد على تقليل مظهر البقع الداكنة.',
      'نياسيناميد (3٪): يساعد على توحيد لون البشرة وتحسين مظهرها.',
      'عرق السوس (0.5٪): يساعد على تهدئة البشرة وتقليل مظهر البقع.',
      'زيت اللوز الحلو: يغذي البشرة ويجعلها ناعمة.',
      'فيتامين E: يساعد على حماية البشرة من الإجهاد التأكسدي.',
    ],
    precautions: 'للاستعمال الخارجي فقط. تجنب ملامسة العينين. عند التلامس، يُشطف جيدًا بالماء. لا يوضع على بشرة متهيجة أو متضررة. أوقف الاستخدام عند حدوث تهيج.',
  },
  16: {
    title: 'شامبو اللمعان',
    indications: 'شامبو لطيف ينظف الشعر وفروة الرأس مع المساعدة على الحفاظ على ترطيبهما. يترك الشعر نظيفًا وناعمًا وسهل التسريح.',
    directions: 'يوضع على الشعر المبلل، ثم يُدلّك بلطف ويُشطف جيدًا.',
    composants: [
      'نياسيناميد (فيتامين B3): يساعد على الحفاظ على صحة فروة الرأس.',
      'بانثينول (بروفيتامين B5): يساعد على ترطيب الشعر وتنعيمه.',
      'بيتائين: يساعد على الحفاظ على الترطيب ومنح النعومة.',
      'مستخلص اللوز الحلو: يساعد على تنعيم الشعر.',
      'مستخلص إكليل الجبل: يساعد على تنشيط فروة الرأس.',
    ],
  },
  17: {
    title: 'مستحضر مضاد لتساقط الشعر',
    indications: 'يساعد على تقوية الشعر والحد من تساقطه، ويساهم في الحفاظ على صحة فروة الرأس.',
    directions: 'يوضع مباشرة على فروة الرأس ثم تُدلّك بلطف. لا يُشطف. يُستخدم وفق تعليمات الشركة المصنعة.',
    composants: [
      'نياسيناميد (فيتامين B3): يساعد على الحفاظ على صحة فروة الرأس.',
      'سيرينوا ريبنس (النخيل المتناقص): يساعد على الحد من تأثيرات الهرمونات المرتبطة بتساقط الشعر الوراثي.',
      'غوارانا: يساعد على تنشيط فروة الرأس.',
      'إكليل الجبل: يساعد على تقوية فروة الرأس.',
    ],
    precautions: 'للاستعمال الخارجي فقط. تجنب ملامسة العينين. لا يوضع على فروة رأس متهيجة أو متضررة. أوقف الاستخدام عند حدوث تهيج.',
  },
  18: {
    title: 'قناع مرطب ومغذٍ للشعر',
    indications: 'قناع للشعر مخصص للشعر الجاف والمجفف والباهت. يساعد على تغذية الشعر وترطيبه وتنعيمه مع تسهيل فك التشابك.',
    directions: 'بعد غسل الشعر بالشامبو، يوضع على الأطوال والأطراف من الشعر الرطب. يُترك من 3 إلى 5 دقائق ثم يُشطف جيدًا.',
    composants: [
      'الألوة فيرا: ترطب وتنعّم.',
      'زيت جوز الهند: يغذي ويحد من الجفاف.',
      'زيت اللوز الحلو: يمنح النعومة واللمعان.',
      'بانثينول (فيتامين B5): يساعد على الحفاظ على الترطيب وتحسين مرونة الشعر.',
      'مستخلص الشوفان: ينعّم الشعر ويمنحه الراحة.',
    ],
  },
  19: {
    title: 'سيروم لمعان الشعر',
    indications: 'ينعّم الشعر ويساعد على الحد من الهيشان. يمنحه النعومة واللمعان، ويسهّل تصفيفه ويساعد على حماية الأطوال والأطراف.',
    directions: 'توضع بضع قطرات على أطوال الشعر وأطرافه، سواء كان جافًا أو رطبًا. لا يُشطف.',
    composants: [
      'زيت الأرغان: يغذي الشعر ويمنحه مرونة.',
      'زيت اللوز الحلو: ينعّم الأطوال ويحسن نعومتها.',
      'فيتامين E: يساعد على حماية ألياف الشعر من الإجهاد التأكسدي.',
      'دايميثيكون: يساعد على تنعيم ألياف الشعر وتقليل الهيشان وتسهيل التصفيف.',
      'كوكو-كابريلات/كابرات: يمنح ملمسًا ناعمًا وحريريًا دون تأثير دهني واضح.',
    ],
    precautions: 'للاستعمال الخارجي فقط.',
  },
  12: {
    title: 'باقة العناية الكاملة بالشعر — 4 منتجات',
    indications: 'روتين متكامل للشعر يتكوّن من شامبو اللمعان، وقناع اللمعان، وسيروم اللمعان، ومستحضر الحد من تساقط الشعر.',
    directions: 'يُستخدم كل منتج وفق تعليماته. يوضع مستحضر الحد من التساقط على فروة الرأس، وتُستخدم منتجات اللمعان على الشعر حسب الإرشادات.',
  },
  13: {
    title: 'باقة العناية الأساسية بالشعر — 3 منتجات',
    indications: 'روتين أساسي يتكوّن من شامبو اللمعان، وقناع اللمعان، وسيروم اللمعان.',
    directions: 'يُستخدم كل منتج وفق تعليماته. يوضع القناع بعد غسل الشعر بالشامبو، ثم يوضع السيروم على طول الشعر والأطراف.',
  },
  21: {
    title: 'سكين لوف — حليب الجسم المضيء',
    indications: 'مرطب • موحّد • بالكولاجين: حليب الجسم سكين لوف يرطب البشرة ويمنحها نعومة ومرونة وإشراقة يوميًا.',
    directions: 'يُوضع يوميًا على بشرة نظيفة وجافة، ويفضّل بعد الاستحمام. يُدلَّك بلطف حتى الامتصاص الكامل، مع التركيز على المناطق الجافة.',
  },
  101: {
    title: 'ربطة شعر',
    indications: 'إكسسوار لربط الشعر دون شدّه أو إتلافه.',
    directions: 'تُلَفّ ربطة الشعر حول ذيل الحصان أو الكعكة.',
  },
  102: {
    title: 'فرشاة شعر',
    indications: 'فرشاة لتسريح الشعر وتسهيل تصفيفه.',
    directions: 'تُسرّح الأطوال باتجاه الأطراف، على شعر جاف أو رطب.',
  },
  103: {
    title: 'أسطوانة ديرما',
    indications: 'إكسسوار لفروة الرأس، يُستخدم مع مستحضر الحد من تساقط الشعر.',
    directions: 'تُمرَّر الأسطوانة بلطف على فروة الرأس، ثم يُوضع المستحضر. يُنظَّف الإكسسوار بعد كل استخدام.',
    precautions: 'لا تُستخدم على فروة رأس متهيجة أو متضررة. لا تُشارك مع الآخرين.',
  },
  104: {
    title: 'مشبك شعر',
    indications: 'مشبك لتثبيت الشعر أثناء التصفيف أو وضع المستحضر.',
    directions: 'يُثبَّت المشبك على الجزء المطلوب تثبيته، ثم يُزال بعد التصفيف.',
  },
  105: {
    title: 'حقيبة أدوات',
    indications: 'حقيبة لحفظ مستحضرات سكين لوف ونقلها.',
    directions: 'ضع المستحضرات داخل الحقيبة بعد كل استخدام.',
  },
}
const products = computed(() => [...new Map(all.value.filter((product) => product.img || featuredProducts.some((featured) => featured.id === product.id)).map((product) => [product.id, product])).values()].map((product) => {
  const saleExpired = product.off && clockNow.value >= promotionEndsAt
  const current = saleExpired
    ? { ...product, price: Math.round(product.price / (1 - product.off / 100)), off: undefined, compareAt: null }
    : product
  const oldPrice = current.off ? Math.round(current.price / (1 - current.off / 100)) : null
  return { ...current, slug: slugify(product.name), displayName: productName(current), categoryIds: current.categoryIds || [], ...productDetails[current.id], compareAt: current.compareAt ?? oldPrice }
}))
const promotionCountdown = computed(() => {
  const secondsLeft = Math.max(0, Math.floor((promotionEndsAt - clockNow.value) / 1000))
  if (!secondsLeft) return 'PROMOS TERMINÉES'
  const days = Math.floor(secondsLeft / 86400)
  const hours = Math.floor((secondsLeft % 86400) / 3600)
  const minutes = Math.floor((secondsLeft % 3600) / 60)
  const seconds = secondsLeft % 60
  const pad = (value) => String(value).padStart(2, '0')
  return `${days}j ${pad(hours)}:${pad(minutes)}:${pad(seconds)}`
})
const promotionsExpired = computed(() => clockNow.value >= promotionEndsAt)
const categoryProducts = (category) => {
  if (category.id === 'promotions') return products.value.filter((product) => product.off && product.img)
  const source = [
    ...(category.items || []),
    ...(category.productIds || []).map((id) => products.value.find((product) => product.id === id)).filter(Boolean),
  ]
  return [...new Set(source.map((item) => products.value.find((product) => product.id === item.id)).filter(Boolean))]
}
const refreshCatalog = async () => {
  if (!supabase) return
  const { data, error } = await supabase.from('products').select('*').eq('is_active', true).order('id')
  if (error) { console.error('Supabase catalog load failed:', error.message); return }
  if (!data?.length) return
  const dbProducts = data.map((row) => {
    const price = Number(row.price_tnd)
    const promo = catalogPromoOverrides[Number(row.id)]
    const compareAt = promo?.compareAt ?? (row.compare_at_tnd == null ? null : Number(row.compare_at_tnd))
    const categoryIds = [...new Set([
      ...(row.category_ids || []).map((id) => id === 'soin-anti-chute' ? 'routine-brillance' : id),
      ...(promo?.categoryIds || []),
    ])]
    if (Number(row.id) === 17 && !categoryIds.includes('routine-brillance')) categoryIds.push('routine-brillance')
    return {
      id: Number(row.id),
      name: row.name,
      desc: row.description,
      price,
      off: compareAt && compareAt > price ? Math.round((1 - price / compareAt) * 100) : undefined,
      compareAt: compareAt && compareAt > price ? compareAt : null,
      img: catalogImageOverrides[Number(row.id)]?.img || row.image_url,
      gallery: catalogImageOverrides[Number(row.id)]?.gallery || (row.gallery_urls?.length ? row.gallery_urls : null),
      freeShipping: row.free_shipping,
      categoryIds,
      details: row.details || {},
    }
  })
  const loadedProductIds = new Set(dbProducts.map((product) => product.id))
  catalogProductIds.value = loadedProductIds
  cats.value = cats.value.map((category) => ({
    ...category,
    items: [
      ...dbProducts.filter((product) => product.categoryIds.includes(category.id)).map((product) => ({ ...product })),
      ...(category.items || []).filter((item) => item.img && !loadedProductIds.has(item.id) && !deletedProductIds.value.has(item.id)),
    ],
    productIds: [],
  }))
}
const announcements = ref([])
const notificationOpen = ref(false)
const readStoredIds = (key) => {
  try { return new Set(JSON.parse(localStorage.getItem(key) || '[]')) } catch { return new Set() }
}
const persistIds = (key, ids) => localStorage.setItem(key, JSON.stringify([...ids]))
const seenAnnouncementIds = ref(readStoredIds('skinlove:seen-announcements'))
const unseenAnnouncementCount = computed(() => announcements.value.filter((offer) => !seenAnnouncementIds.value.has(offer.id)).length)
const refreshAnnouncements = async () => {
  if (!supabase) return
  const { data, error } = await supabase
    .from('promotion_announcements')
    .select('id, title, message, published_at')
    .eq('is_published', true)
    .order('published_at', { ascending: false })
    .limit(20)
  if (error) { console.error('Supabase announcement load failed:', error.message); return }
  announcements.value = data || []
}
const refreshSiteData = () => { refreshCatalog(); refreshAnnouncements(); loadProductRatings() }
const handleCatalogChanged = (payload) => {
  if (payload?.deletedId != null) registerDeletedProduct(payload.deletedId)
  refreshSiteData()
}
const toggleNotifications = () => {
  notificationOpen.value = !notificationOpen.value
  if (!notificationOpen.value || !announcements.value.length) return
  seenAnnouncementIds.value = new Set([...seenAnnouncementIds.value, ...announcements.value.map((offer) => offer.id)])
  persistIds('skinlove:seen-announcements', seenAnnouncementIds.value)
}
const refreshAuthProfile = async (user) => {
  authUser.value = user || null
  authProfile.value = null
  if (!supabase || !user) return
  const { data, error } = await supabase.from('profiles').select('id, role, full_name, marketing_opt_in').eq('id', user.id).maybeSingle()
  if (error) console.error('Supabase profile load failed:', error.message)
  authProfile.value = data || null
}
const currentSlug = ref(window.location.pathname.split('/').filter(Boolean).pop())
const currentProduct = computed(() => products.value.find((product) => product.slug === currentSlug.value))
const productRatings = reactive({})
const reviewRating = ref(0)
const reviewComment = ref('')
const reviewError = ref('')
const reviewMessage = ref('')
const submittingReview = ref(false)
const starsFor = (rating) => {
  const value = Math.max(0, Math.min(5, Math.round(Number(rating) || 0)))
  return '★'.repeat(value) + '☆'.repeat(5 - value)
}
const productRating = (product) => productRatings[product.id] || { average_rating: 4, rating_count: 0 }
const loadProductRatings = async () => {
  if (!supabase) return
  const { data, error } = await supabase.rpc('get_product_rating_summaries')
  if (error) { console.error('Could not load product ratings:', error.message); return }
  Object.keys(productRatings).forEach((key) => delete productRatings[key])
  for (const row of data || []) productRatings[row.product_id] = row
}
const submitReview = async () => {
  if (!supabase || !authUser.value || !currentProduct.value || submittingReview.value) return
  reviewError.value = ''
  reviewMessage.value = ''
  if (!authUser.value.email_confirmed_at) { reviewError.value = 'Confirmez votre adresse e-mail avant de laisser un avis.'; return }
  if (!reviewRating.value) { reviewError.value = 'Choisissez une note de 1 à 5 étoiles.'; return }
  submittingReview.value = true
  try {
    const { error } = await supabase.rpc('submit_product_review', {
      p_product_id: currentProduct.value.id,
      p_rating: reviewRating.value,
      p_comment: reviewComment.value.trim(),
    })
    if (error) throw error
    reviewMessage.value = 'Merci, votre évaluation a été enregistrée.'
    reviewComment.value = ''
    await loadProductRatings()
  } catch (error) {
    reviewError.value = error.message || 'Impossible d’enregistrer votre évaluation.'
  } finally {
    submittingReview.value = false
  }
}
watch(() => currentProduct.value?.id, () => {
  reviewRating.value = 0
  reviewComment.value = ''
  reviewError.value = ''
  reviewMessage.value = ''
})
const productLanguage = computed(() => siteLanguage.value)
const currentLocalizedContent = computed(() => {
  if (productLanguage.value === 'ar') {
    const frenchContent = currentProduct.value?.content?.fr || {}
    const translatedContent = arabicProductContent[currentProduct.value?.id]
    return translatedContent
      ? { ...frenchContent, ...translatedContent }
      : currentProduct.value?.content?.en
        ? { ...currentProduct.value.content.en, title: localizedProductNames.ar[currentProduct.value.id] || currentProduct.value.content.en.title }
        : null
  }
  return currentProduct.value?.content?.[productLanguage.value]
})
const contentField = (field) => {
  const details = currentProduct.value?.details
  if (details && Object.prototype.hasOwnProperty.call(details, field)) return details[field]
  if (currentProduct.value?.id === 8 && field === 'composants') return productDetails[8].content.fr.composants
  return currentLocalizedContent.value?.[field] || currentProduct.value?.content?.fr?.[field] || currentProduct.value?.[field] || ''
}
const indicationLines = (value) => String(value || '').split('\n').map((line) => line.trim().replace(/^\.\s*/, '').replace(/\.$/, '')).filter(Boolean)
const composantsList = computed(() => {
  const value = contentField('composants') || currentProduct.value?.composition
  const items = Array.isArray(value) ? value : value ? [String(value)] : [tr('La composition détaillée sera bientôt disponible.', 'Detailed ingredients will be available soon.', 'ستتوفر قائمة المكونات التفصيلية قريبًا.')]
  const groups = []
  for (const entry of items) {
    const line = String(entry)
    if (/:\s*$/.test(line)) groups.push({ name: line.replace(/:\s*$/, '').trim(), lines: [] })
    else if (groups.length && /^\s/.test(line)) groups[groups.length - 1].lines.push(line.trim())
    else groups.push({ name: '', lines: [line] })
  }
  return groups
})
const isProductPage = ref(window.location.pathname.startsWith('/product/'))
const isCheckout = ref(window.location.pathname === '/checkout' || window.location.pathname === '/checkout/')
const isAccountRoute = () => /^\/account(\/(verified|reset))?\/?$/.test(window.location.pathname)
const isAccountPage = ref(isAccountRoute())
const authUser = ref(null)
const authProfile = ref(null)
let authSubscription
const checkoutForm = reactive({ firstName: '', lastName: '', address: '', city: '', phone: '', promoCode: '' })
const validPromoCodes = ['Rou10', 'Ghoufran10']
const tunisianCities = ['Ariana', 'Béja', 'Ben Arous', 'Bizerte', 'Gabès', 'Gafsa', 'Jendouba', 'Kairouan', 'Kasserine', 'Kébili', 'Le Kef', 'Mahdia', 'La Manouba', 'Médenine', 'Monastir', 'Nabeul', 'Sfax', 'Sidi Bouzid', 'Siliana', 'Sousse', 'Tataouine', 'Tozeur', 'Tunis', 'Zaghouan']
const cityOpen = ref(false)
const cityError = ref(false)
const promoError = ref(false)
const sendingOrder = ref(false)
const orderSuccess = ref(false)
const orderError = ref('')
const cityMatches = computed(() => {
  const query = checkoutForm.city.trim().normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase()
  return tunisianCities.filter((city) => city.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase().startsWith(query))
})
const selectCity = (city) => { checkoutForm.city = city; cityOpen.value = false; cityError.value = false }
const shipping = computed(() => cart.value.some((item) => item.freeShipping && item.off) ? 0 : 8)
const formatDT = (amount) => `${new Intl.NumberFormat('fr-TN', { minimumFractionDigits: 3, maximumFractionDigits: 3 }).format(amount)} DT`
const detailTab = ref('usage')
const accessoryIds = new Set([101, 102, 103, 104, 105])
const isAccessoryProduct = computed(() => accessoryIds.has(currentProduct.value?.id) || Boolean(currentProduct.value?.categoryIds?.includes('accessoires')))
watch(isAccessoryProduct, (accessory) => { detailTab.value = accessory ? 'precautions' : 'usage' }, { immediate: true })
const packIds = new Set([10, 11, 12, 13, 20, 22])
const isPackProduct = computed(() => packIds.has(currentProduct.value?.id))
watch(isPackProduct, (pack) => { if (pack && detailTab.value === 'composition') detailTab.value = 'usage' })
const productGalleryPhoto = computed(() => currentProduct.value?.gallery?.[productGalleryIndex.value] || currentProduct.value?.gallery?.[0])
const changeProductGalleryPhoto = (direction) => {
  const photos = currentProduct.value?.gallery || []
  if (photos.length > 1) productGalleryIndex.value = (productGalleryIndex.value + direction + photos.length) % photos.length
}
const openProduct = (product) => {
  const slug = product.slug || slugify(product.name)
  history.replaceState({ ...history.state, scrollY: window.scrollY }, '')
  history.pushState({}, '', `/product/${slug}/`)
  currentSlug.value = slug
  productQty.value = 1
  isAccountPage.value = false
  isCheckout.value = false
  isProductPage.value = true
  detailTab.value = isAccessoryProduct.value ? 'precautions' : 'usage'
  productGalleryIndex.value = 0
  sel.value = null
  window.scrollTo(0, 0)
}
const goHome = () => { history.pushState({}, '', '/'); currentSlug.value = ''; isProductPage.value = false; isCheckout.value = false; isAccountPage.value = false; window.scrollTo(0, 0) }
const openAccount = () => {
  history.pushState({ ...history.state, scrollY: window.scrollY }, '', '/account/')
  isProductPage.value = false
  isCheckout.value = false
  isAccountPage.value = true
  cartOpen.value = false
  window.scrollTo(0, 0)
}
const goCheckout = () => {
  cartOpen.value = false
  orderSuccess.value = false
  orderError.value = ''
  history.pushState({}, '', '/checkout/')
  isProductPage.value = false
  isAccountPage.value = false
  isCheckout.value = true
  window.scrollTo(0, 0)
}
const submitCheckout = async () => {
  if (!tunisianCities.includes(checkoutForm.city)) {
    cityOpen.value = true
    cityError.value = true
    return
  }
  if (!cart.value.length || sendingOrder.value) return
  if (checkoutForm.address.trim().length < 3) {
    orderError.value = tr('Veuillez saisir une adresse complète (au moins 3 caractères).', 'Please enter a complete address (at least 3 characters).', 'يرجى إدخال عنوان كامل (3 أحرف على الأقل).')
    return
  }
  const promoCode = checkoutForm.promoCode.trim()
  if (promoCode && !validPromoCodes.some((code) => code.toLowerCase() === promoCode.toLowerCase())) {
    promoError.value = true
    return
  }
  promoError.value = false
  sendingOrder.value = true
  orderError.value = ''
  const templateParams = {
    access_key: web3FormsAccessKey,
    subject: `Nouvelle commande SkinLove - ${checkoutForm.firstName} ${checkoutForm.lastName}`,
    from_name: 'SkinLove Cosmetic',
    name: `${checkoutForm.firstName} ${checkoutForm.lastName}`,
    phone: `+216 ${checkoutForm.phone}`,
    address: `${checkoutForm.address}, ${checkoutForm.city}, Tunisie`,
    order_items: cart.value.map((item) => `${item.name} x${item.qty} — ${formatDT(item.price * item.qty)}`).join('\n'),
    subtotal: formatDT(total.value),
    shipping: formatDT(shipping.value),
    total: formatDT(total.value + shipping.value),
    payment: 'Paiement à la livraison',
    message: [
      'Nouvelle commande SkinLove',
      ...cart.value.map((item) => `${item.name} x${item.qty} — ${formatDT(item.price * item.qty)}`),
      `Sous-total : ${formatDT(total.value)}`,
      `Livraison : ${formatDT(shipping.value)}`,
      `Total : ${formatDT(total.value + shipping.value)}`,
      'Paiement à la livraison',
    ].join('\n'),
  }
  if (authUser.value?.email) templateParams.email = authUser.value.email
  if (promoCode) {
    templateParams.promo_code = promoCode
    templateParams.message += `\nCode promo : ${promoCode}`
  }
  let savedToAccount = false
  try {
    if (supabase && authUser.value && cart.value.every((item) => catalogProductIds.value.has(item.id))) {
      const { error: orderSaveError } = await supabase.rpc('create_customer_order', {
        p_customer_name: `${checkoutForm.firstName} ${checkoutForm.lastName}`.trim(),
        p_phone: checkoutForm.phone,
        p_street_address: checkoutForm.address,
        p_city: checkoutForm.city,
        p_items: cart.value.map((item) => ({ product_id: item.id, quantity: item.qty })),
      })
      if (orderSaveError) throw orderSaveError
      savedToAccount = true
    }
    const response = await fetch('https://api.web3forms.com/submit', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify(templateParams),
    })
    const result = await response.json()
    if (!response.ok || !result.success) throw new Error(result.message || `Erreur HTTP ${response.status}`)
    cart.value = []
    orderSuccess.value = true
  } catch (error) {
    console.error('Web3Forms order submission failed:', error)
    if (savedToAccount) {
      orderError.value = 'Votre commande est enregistrée dans votre compte, mais l’e-mail de notification n’a pas pu être envoyé.'
      cart.value = []
      orderSuccess.value = true
    } else {
      orderError.value = `Erreur : ${error?.message || 'La commande n’a pas pu être envoyée.'}`
    }
  } finally {
    sendingOrder.value = false
  }
}
const openNavCategories = async (item) => {
  if (isProductPage.value || isAccountPage.value || isCheckout.value) {
    goHome()
    await nextTick()
  }
  const targetCategoryId = item.categoryIds.includes('routine-brillance') ? 'routine-brillance' : item.categoryIds[0]
  await nextTick()
  if (!openCategories.value.has(targetCategoryId)) {
    const next = new Set(openCategories.value)
    next.add(targetCategoryId)
    openCategories.value = next
  }
  document.getElementById(targetCategoryId)?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  mob.value = false
}
const syncRoute = (event) => {
  isProductPage.value = window.location.pathname.startsWith('/product/')
  isCheckout.value = window.location.pathname === '/checkout' || window.location.pathname === '/checkout/'
  isAccountPage.value = isAccountRoute()
  currentSlug.value = isProductPage.value ? window.location.pathname.split('/').filter(Boolean).pop() : ''
  sel.value = null
  nextTick(() => {
    observeAnimatedElements()
    window.scrollTo(0, event.state?.scrollY ?? 0)
  })
}
const found = computed(() =>
  q.value ? products.value.filter((product) => productName(product).toLowerCase().includes(q.value.toLowerCase())) : products.value,
)
watch(searchOpen, async (opened) => {
  if (opened) {
    await nextTick()
    headerSearchInput.value?.focus()
  }
})
watch(q, (value, previous) => {
  if (searchOpen.value && value && !previous) {
    if (isProductPage.value || isCheckout.value || isAccountPage.value) goHome()
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }
})
const closeSearch = () => { searchOpen.value = false; q.value = '' }
const count = computed(() => cart.value.reduce((sum, item) => sum + item.qty, 0))
const total = computed(() => cart.value.reduce((sum, item) => sum + item.qty * item.price, 0))

watch(promotionsExpired, (expired) => {
  if (expired) {
    cart.value = cart.value.map((item) => item.off
      ? { ...item, price: Math.round(item.price / (1 - item.off / 100)), off: undefined }
      : item)
  }
})

watch(cart, (items) => {
  try {
    localStorage.setItem('skinlove-cart', JSON.stringify(items))
  } catch (error) {
    console.warn('Could not save the cart locally:', error)
  }
}, { deep: true })

const add = (product, quantity = 1) => {
  const foundItem = cart.value.find((item) => item.id === product.id)
  if (foundItem) {
    foundItem.qty += quantity
  } else {
    cart.value.push({ ...product, qty: quantity })
  }
  cartOpen.value = true
}

const dec = (item) => {
  item.qty -= 1
  if (item.qty <= 0) {
    cart.value = cart.value.filter((cartItem) => cartItem.id !== item.id)
  }
}

const removeFromCart = (item) => {
  cart.value = cart.value.filter((cartItem) => cartItem.id !== item.id)
}

const slide = (id, direction) => {
  tracks[id]?.scrollBy({ left: direction * 320, behavior: 'smooth' })
}

const wa = () =>
  `https://wa.me/${cfg.whatsapp}?text=${encodeURIComponent('Bonjour SkinLove, j’aimerais des informations.')}`

const order = () =>
  `https://wa.me/${cfg.whatsapp}?text=${encodeURIComponent(
    `Bonjour, je souhaite commander :\n${cart.value.map((item) => `• ${item.name} x${item.qty}`).join('\n')}\nTotal : ${total.value} DT`,
  )}`

let intersectionObserver
let lastScroll = 0
let promotionClock
const observeAnimatedElements = () =>
  document.querySelectorAll('.card, .rv, .featured-card').forEach((element) => intersectionObserver?.observe(element))

watch([isProductPage, isCheckout, isAccountPage], () => {
  notificationOpen.value = false
  if (isProductPage.value || isCheckout.value || isAccountPage.value) parkHeroVideo()
  else nextTick(() => { mountHeroVideo(); observeAnimatedElements() })
})

const onScroll = () => {
  const currentScroll = window.scrollY
  hidden.value = currentScroll > lastScroll && currentScroll > 200
  lastScroll = currentScroll
}

onMounted(() => {
  const video = document.getElementById('hero-video')
  if (video) {
    heroVideoEl.value = video
    video.addEventListener('loadeddata', playHeroVideo)
    video.addEventListener('canplay', playHeroVideo)
    video.addEventListener('timeupdate', updateHeroVideoTime)
    video.addEventListener('seeked', updateHeroVideoTime)
    video.addEventListener('ended', resetHeroVideoTime)
    video.addEventListener('playing', onHeroVideoPlaying)
    video.addEventListener('pause', onHeroVideoPause)
    mountHeroVideo()
  }
  window.addEventListener('touchstart', playHeroVideo, { passive: true })
  window.addEventListener('click', playHeroVideo)
  document.addEventListener('visibilitychange', playHeroVideo)
  promotionClock = window.setInterval(() => { clockNow.value = Date.now() }, 1000)
  window.addEventListener('popstate', syncRoute)
  window.addEventListener('scroll', onScroll, { passive: true })
  intersectionObserver = new IntersectionObserver(
    (entries) => entries.forEach((entry) => entry.isIntersecting && entry.target.classList.add('in')),
    { threshold: 0.12 },
  )

  observeAnimatedElements()
  window.setTimeout(observeAnimatedElements, 300)
  if (supabase) {
    refreshSiteData()
    supabase.auth.getSession().then(({ data, error }) => {
      if (error) console.error('Supabase session restore failed:', error.message)
      return refreshAuthProfile(data.session?.user || null)
    })
    const { data } = supabase.auth.onAuthStateChange((_event, session) => {
      window.setTimeout(() => refreshAuthProfile(session?.user || null), 0)
    })
    authSubscription = data.subscription
  }
})

onBeforeUnmount(() => {
  window.clearTimeout(heroVideoRetryTimer)
  const video = heroVideoEl.value
  video?.removeEventListener('loadeddata', playHeroVideo)
  video?.removeEventListener('canplay', playHeroVideo)
  video?.removeEventListener('timeupdate', updateHeroVideoTime)
  video?.removeEventListener('seeked', updateHeroVideoTime)
  video?.removeEventListener('ended', resetHeroVideoTime)
  video?.removeEventListener('playing', onHeroVideoPlaying)
  video?.removeEventListener('pause', onHeroVideoPause)
  parkHeroVideo()
  window.removeEventListener('touchstart', playHeroVideo)
  window.removeEventListener('click', playHeroVideo)
  document.removeEventListener('visibilitychange', playHeroVideo)
  window.clearInterval(promotionClock)
  window.removeEventListener('popstate', syncRoute)
  window.removeEventListener('scroll', onScroll)
  intersectionObserver?.disconnect()
  authSubscription?.unsubscribe()
})
</script>

<template>
  <div v-if="notificationOpen" class="notification-backdrop" @click="notificationOpen = false"></div>

  <header :class="{ hide: hidden }">
    <div class="bar">
      <button class="burger" aria-label="Menu" @click="mob = true">☰</button>
      <nav class="menu up">
        <a v-for="item in navItems" :key="`${item.label}-${item.href}`" :href="item.href" @click.prevent="openNavCategories(item)">{{ navLabel(item.label) }}</a>
      </nav>
      <a class="logo" href="/" aria-label="SkinLove" @click.prevent="goHome">
        <img :src="logo" alt="SkinLove" />
      </a>
      <div class="right up">
        <a class="promo-link" href="#promotions" @click.prevent="openNavCategories({ categoryIds: ['promotions'] })">{{ tr('Promotions', 'Promotions', 'التخفيضات') }}</a>
        <div class="notification-wrap">
          <button class="icon-button" type="button" :aria-label="tr('Notifications', 'Notifications', 'الإشعارات')" :title="tr('Notifications', 'Notifications', 'الإشعارات')" @click="toggleNotifications">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9" /><path d="M10 21h4" /></svg>
            <span v-if="unseenAnnouncementCount" class="notification-badge">{{ unseenAnnouncementCount }}</span>
          </button>
          <Transition name="f">
            <div v-if="notificationOpen" class="notification-panel">
              <div class="notification-head">
                <span class="up">{{ tr('Notifications', 'Notifications', 'الإشعارات') }}</span>
                <button class="notification-close" type="button" :aria-label="tr('Fermer', 'Close', 'إغلاق')" @click="notificationOpen = false">×</button>
              </div>
              <template v-if="announcements.length">
                <div v-for="offer in announcements" :key="offer.id" class="notification-item">
                  <strong>{{ offer.title }}</strong>
                  <p>{{ offer.message }}</p>
                </div>
              </template>
              <p v-else class="notification-empty">{{ tr('Aucune nouvelle offre.', 'No new offers.', 'لا توجد عروض جديدة.') }}</p>
            </div>
          </Transition>
        </div>
        <button v-if="!searchOpen" class="icon-button" :aria-label="tr('Rechercher', 'Search', 'بحث')" :title="tr('Rechercher', 'Search', 'بحث')" @click="searchOpen = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5" /><path d="m16 16 5 5" /></svg>
        </button>
        <button v-if="!searchOpen" class="icon-button account-header-button" type="button" :aria-label="tr('Mon compte', 'My account', 'حسابي')" :title="tr('Mon compte', 'My account', 'حسابي')" @click="openAccount">
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="3.5" /><path d="M4.5 20a7.5 7.5 0 0 1 15 0" /></svg>
        </button>
        <select v-model="siteLanguage" class="language-select" :aria-label="tr('Choisir la langue', 'Choose language', 'اختر اللغة')" title="Langue / Language / اللغة">
          <option value="fr">Français</option>
          <option value="en">English</option>
          <option value="ar">العربية</option>
        </select>
        <button class="icon-button cart-button" aria-label="Ouvrir le panier" title="Panier" @click="cartOpen = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.2 11.2a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 1.9-1.4L21 8H6" /><circle cx="9" cy="20" r="1" /><circle cx="18" cy="20" r="1" /></svg>
          <span v-if="count" class="cart-count">{{ count }}</span>
        </button>
      </div>
      <div v-if="searchOpen" class="header-search-popover">
        <input ref="headerSearchInput" v-model.trim="q" class="header-search-input" type="search" :placeholder="tr('Un produit…', 'Search products…', 'ابحث عن منتج…')" @keydown.esc="closeSearch" />
        <button type="button" class="header-search-close" :aria-label="tr('Fermer la recherche', 'Close search', 'إغلاق البحث')" @click="closeSearch">×</button>
      </div>
    </div>
  </header>

  <Transition name="f">
    <div v-if="mob" class="mob-overlay" @click.self="mob = false">
      <nav class="mob" :aria-label="tr('Navigation mobile', 'Mobile navigation', 'Mobile navigation')">
        <button class="mob-close" :aria-label="tr('Fermer le menu', 'Close menu', 'Close menu')" @click="mob = false">&#215;</button>
        <a v-for="item in navItems" :key="`${item.label}-${item.href}`" :href="item.href" @click.prevent="openNavCategories(item)">{{ navLabel(item.label) }}</a>
        <a href="#promotions" @click.prevent="openNavCategories({ categoryIds: ['promotions'] })">{{ tr('Promotions', 'Promotions', 'Promotions') }}</a>
        <a href="#contact" @click="mob = false">{{ tr('Contact', 'Contact', 'Contact') }}</a>
        <a href="/account/" @click.prevent="mob = false; openAccount()">{{ tr('Mon compte', 'My account', 'حسابي') }}</a>
      </nav>
    </div>
  </Transition>

  <main v-if="!isProductPage && !isCheckout && !isAccountPage">
  <section v-if="searchOpen && q.trim()" class="home-search-results">
    <h1>{{ tr('Résultats de recherche', 'Search results', 'نتائج البحث') }}</h1>
    <p v-if="!found.length" class="home-search-empty">{{ tr('Aucun produit trouvé.', 'No products found.', 'لم يتم العثور على منتجات.') }}</p>
    <div v-else class="home-search-grid">
      <article v-for="product in found" :key="product.id" class="home-search-card" @click="closeSearch(); openProduct(product)">
        <img v-if="product.img" :src="product.img" :alt="productName(product)" loading="lazy" />
        <div v-else class="home-search-placeholder">SKINLOVE</div>
        <h2>{{ productName(product) }}</h2>
        <div class="card-rating"><span class="rating-stars" :aria-label="`${Number(productRating(product).average_rating).toFixed(1)} / 5`">{{ starsFor(productRating(product).average_rating) }}</span></div>
        <p>{{ formatDT(product.price) }}</p>
      </article>
    </div>
  </section>
  <div v-else>
  <section id="top" class="hero">
    <div v-if="cfg.heroVideo" ref="heroVideoMount" class="hero-video-mount"></div>
    <div v-if="cfg.heroVideo && !heroVideoPlaying" class="hero-video-cover" @pointerdown="playHeroVideo" @click="playHeroVideo"></div>
    <div class="hin">
      <h1 class="hero-titles">
        <span v-if="heroTitles.skin" key="skin" class="hero-title-group"><span><i>Love</i></span><span><i>your</i></span><span><i>skin</i></span></span>
        <span v-if="heroTitles.hair" key="hair" class="hero-title-group"><span><i>Love</i></span><span><i>your</i></span><span><i>Hair</i></span></span>
      </h1>
      <a class="cta up" href="#routine-coup-eclat" @click.prevent="openNavCategories({ categoryIds: ['routine-coup-eclat'] })">{{ tr('Découvrir', 'Discover', 'اكتشفي') }}</a>
    </div>
  </section>

  <div class="mq up"><div>{{ tick }}{{ tick }}</div></div>

  <div class="lk-nav" role="list">
    <section
      v-for="category in cats"
      :id="category.id"
      :key="category.id"
      class="lk-nav-item"
      :class="{ 'lk-open': openCategories.has(category.id), 'lk-nav-item--new': category.id === 'nouveautes' }"
      role="listitem"
    >
      <button
        type="button"
        class="lk-nav-link"
        :aria-expanded="openCategories.has(category.id)"
        :aria-controls="`panel-${category.id}`"
        @click="toggleCategory(category.id)"
      >
        <span class="lk-header-left">
          <span class="lk-chevron-icon" aria-hidden="true"></span>
          <span class="lk-nav-title" :class="{ 'lk-nav-title--new': category.id === 'nouveautes' }">{{ categoryLabel(category) }}</span>
          <span v-if="category.id === 'nouveautes'" class="lk-new-badge-wrap"><span class="lk-new-badge"><span class="lk-badge-dot"></span>NEW</span></span>
          <span v-if="category.id === 'promotions'" class="promo-countdown" aria-live="off"><svg class="promo-clock" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>{{ promotionCountdown }}</span>
        </span>
        <span class="lk-plus-icon" aria-hidden="true"></span>
      </button>
      <div :id="`panel-${category.id}`" class="lk-panel" role="region">
        <div class="lk-panel-inner">
          <div class="lk-panel-content">
            <div class="woocommerce columns-3">
              <ul class="products columns-3">
                <li v-for="product in categoryProducts(category).filter((item) => item.img)" :key="product.id" class="product">
                  <article class="card in" @click="openProduct(products.find((item) => item.id === product.id))">
                    <div class="img">
                      <img :src="product.img" :alt="productName(product)" loading="lazy" />
                      <span v-if="product.off" class="badge up">-{{ product.off }}%</span>
                    </div>
                    <div class="nm up">{{ productName(product) }}</div>
                    <div class="card-rating"><span class="rating-stars" :aria-label="`${Number(productRating(product).average_rating).toFixed(1)} / 5`">{{ starsFor(productRating(product).average_rating) }}</span></div>
                    <div class="pr">{{ formatDT(product.price) }}<s v-if="product.off">{{ formatDT(Math.round(product.price / (1 - product.off / 100))) }}</s></div>
                    <p v-if="product.freeShipping && product.off" class="promo-free-shipping">{{ tr('Livraison gratuite', 'Free delivery', '????? ?????') }}</p>
                    <p v-if="product.id === 12 && product.off" class="promo-gifts">{{ tr('Chouchou et dermaroller offerts', 'Scrunchie and derma roller included', '????: ???? ??? ??????????') }}</p>
                  </article>
                </li>
              </ul>
            </div>
          </div>
        </div>
      </div>
    </section>
  </div>
  </div>
  </main>

  <main v-if="isCheckout" class="checkout-page">
    <a class="back-link" href="/" @click.prevent="goHome">← {{ tr('Continuer mes achats', 'Continue shopping', 'متابعة التسوق') }}</a>
    <section v-if="orderSuccess" class="checkout-success" role="status">
      <h1>{{ tr('Merci pour votre commande.', 'Thank you for your order.', 'شكرًا لطلبك.') }}</h1>
      <p>{{ tr('Votre commande a été envoyée à SkinLove. Nous vous contacterons pour confirmer la livraison.', 'Your order was sent to SkinLove. We will contact you to confirm delivery.', 'تم إرسال طلبك إلى سكين لوف. سنتواصل معك لتأكيد التوصيل.') }}</p>
      <button class="btn up" type="button" @click="goHome">{{ tr('Continuer mes achats', 'Continue shopping', 'متابعة التسوق') }}</button>
    </section>
    <form v-else class="checkout-layout" @submit.prevent="submitCheckout">
      <section class="billing-panel">
      <h1>{{ tr('Détails de facturation', 'Billing details', 'تفاصيل الفاتورة') }}</h1>
        <div class="checkout-fields">
          <label>{{ tr('Prénom', 'First name', 'الاسم') }} <span>*</span><input v-model.trim="checkoutForm.firstName" required autocomplete="given-name" /></label>
          <label>{{ tr('Nom', 'Last name', 'اللقب') }} <span>*</span><input v-model.trim="checkoutForm.lastName" required autocomplete="family-name" /></label>
          <label class="field-wide">{{ tr('Ville', 'City', 'المدينة') }} <span>*</span>
            <div class="city-picker">
              <input v-model.trim="checkoutForm.city" required role="combobox" aria-autocomplete="list" aria-controls="tunisia-city-options" :aria-expanded="cityOpen" autocomplete="off" @focus="cityOpen = true" @input="cityOpen = true" @keydown.esc="cityOpen = false" />
              <div v-if="cityOpen" id="tunisia-city-options" class="city-options" role="listbox">
                <button v-for="city in cityMatches" :key="city" type="button" role="option" :aria-selected="checkoutForm.city === city" @mousedown.prevent="selectCity(city)">{{ city }}</button>
                <p v-if="!cityMatches.length" class="city-empty">{{ tr('Aucune ville trouvée.', 'No city found.', 'لم يتم العثور على مدينة.') }}</p>
              </div>
              <small v-if="cityError" class="city-error">{{ tr('Choisissez une ville dans la liste.', 'Choose a city from the list.', 'اختر مدينة من القائمة.') }}</small>
            </div>
          </label>
          <label class="field-wide">{{ tr('Adresse', 'Street address', 'رقم واسم الشارع') }} <span>*</span><input v-model.trim="checkoutForm.address" required minlength="3" title="Entrez au moins 3 caractères" autocomplete="address-line1" /></label>
          <label>{{ tr('Téléphone', 'Phone', 'الهاتف') }} <span>*</span>
            <div class="phone-field">
              <span class="phone-prefix">+216</span>
              <input v-model.trim="checkoutForm.phone" required type="tel" inputmode="numeric" pattern="[0-9]{8}" minlength="8" maxlength="8" title="Entrez exactement 8 chiffres" autocomplete="tel-national" />
            </div>
          </label>
          <label>{{ tr('Code promo', 'Promo code', 'رمز الخصم') }} <small>({{ tr('facultatif', 'optional', 'اختياري') }})</small>
            <input v-model.trim="checkoutForm.promoCode" autocomplete="off" @input="promoError = false" />
            <small v-if="promoError" class="promo-error">{{ tr("Ce code promo n'est pas correct.", 'This promo code is not correct.', 'رمز الخصم غير صحيح.') }}</small>
          </label>
        </div>
      </section>
      <aside class="order-panel">
        <h2>{{ tr('Votre commande', 'Your order', 'طلبك') }}</h2>
        <p v-if="!cart.length" class="empty-order-cart" role="alert">{{ tr('Votre panier est vide. Ajoutez des produits avant de commander.', 'Your cart is empty. Add products before checkout.', 'سلتك فارغة. أضف منتجات قبل إتمام الطلب.') }}</p>
        <div class="order-table">
          <div class="order-row order-header"><strong>{{ tr('Produit', 'Product', 'المنتج') }}</strong><strong>{{ tr('Sous-total', 'Subtotal', 'المجموع الفرعي') }}</strong></div>
          <div v-for="item in cart" :key="item.id" class="order-row"><span>{{ productName(item) }} <b>× {{ item.qty }}</b></span><strong>{{ formatDT(item.price * item.qty) }}</strong></div>
          <div class="order-row order-total-row"><strong>{{ tr('Sous-total', 'Subtotal', 'المجموع الفرعي') }}</strong><strong>{{ formatDT(total) }}</strong></div>
          <div class="shipping-row"><strong>{{ tr('Expédition', 'Shipping', 'الشحن') }}</strong><span>{{ tr('Livraison', 'Delivery', 'التوصيل') }} : {{ shipping === 0 ? tr('Gratuite', 'Free', 'مجاني') : formatDT(shipping) }}</span></div>
          <div class="order-row order-grand-total"><strong>{{ tr('Total', 'Total', 'المجموع') }}</strong><strong>{{ formatDT(total + shipping) }}</strong></div>
        </div>
        <div class="payment-choice"><strong>{{ tr('Paiement à la livraison', 'Cash on delivery', 'الدفع عند الاستلام') }}</strong><p>{{ tr('Payer en argent comptant à la livraison.', 'Pay in cash when your order is delivered.', 'الدفع نقدًا عند استلام الطلب.') }}</p></div>
        <p v-if="orderError" class="checkout-error" role="alert">{{ orderError }}</p>
        <button class="btn up checkout-submit" type="submit" :disabled="!cart.length || sendingOrder">{{ sendingOrder ? tr('Envoi en cours...', 'Sending...', 'جارٍ الإرسال...') : tr('Commander', 'Place order', 'تأكيد الطلب') }}</button>
      </aside>
    </form>
  </main>

  <main v-if="isProductPage && currentProduct" class="product-page">
    <a class="back-link" href="/" @click.prevent="goHome">← {{ tr('Tous les produits', 'All products', 'جميع المنتجات') }}</a>
    <section class="product-hero">
      <div class="product-photo">
        <div v-if="currentProduct.gallery" class="product-gallery-wrap">
          <img :src="productGalleryPhoto" :alt="`${currentProduct.name} — photo ${productGalleryIndex + 1}`" />
          <button v-if="currentProduct.gallery.length > 1" class="gallery-arrow gallery-arrow-left" type="button" aria-label="Photo précédente" @click="changeProductGalleryPhoto(-1)">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m15 18-6-6 6-6" /></svg>
          </button>
          <button v-if="currentProduct.gallery.length > 1" class="gallery-arrow gallery-arrow-right" type="button" aria-label="Photo suivante" @click="changeProductGalleryPhoto(1)">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m9 18 6-6-6-6" /></svg>
          </button>
          <span v-if="currentProduct.gallery.length > 1" class="gallery-counter">{{ productGalleryIndex + 1 }} / {{ currentProduct.gallery.length }}</span>
        </div>
        <img v-else-if="currentProduct.img || featuredProducts.find((item) => item.id === currentProduct.id)" :src="currentProduct.img || featuredProducts.find((item) => item.id === currentProduct.id).image" :alt="currentProduct.name" />
        <div v-else class="bt up">SKINLOVE</div>
      </div>
      <div class="product-info">
        <span class="up">SkinLove Cosmetic</span>
        <h1>{{ isEditedName(currentProduct) ? productName(currentProduct) : (currentLocalizedContent?.title || currentProduct.title || productName(currentProduct)) }}</h1>
        <div class="card-rating"><span class="rating-stars" :aria-label="`${Number(productRating(currentProduct).average_rating).toFixed(1)} / 5`">{{ starsFor(productRating(currentProduct).average_rating) }}</span></div>
        <div v-if="contentField('indications')" class="product-description">
          <strong>{{ tr('INDICATIONS', 'INDICATIONS', 'دواعي الاستعمال') }}</strong><br />
          <ul v-if="indicationLines(contentField('indications')).length > 1" class="indications-list">
            <li v-for="(line, index) in indicationLines(contentField('indications'))" :key="index">{{ line }}</li>
          </ul>
          <template v-else>{{ contentField('indications') }}</template>
        </div>
        <p v-else class="product-description">{{ productDescription(currentProduct) }}</p>
        <div class="product-price-row">
          <strong class="product-price">{{ formatDT(currentProduct.price) }}</strong>
          <s v-if="currentProduct.compareAt" class="product-old-price">{{ formatDT(currentProduct.compareAt) }}</s>
        </div>
        <div class="product-buy-controls">
          <div class="quantity-control" aria-label="Quantité">
            <button aria-label="Diminuer la quantité" :disabled="productQty <= 1" @click="productQty = Math.max(1, productQty - 1)">−</button>
            <span>{{ productQty }}</span>
            <button aria-label="Augmenter la quantité" @click="productQty++">+</button>
          </div>
        <button class="btn up" @click="add(currentProduct, productQty)">{{ tr('Ajouter au panier', 'Add to cart', 'أضف إلى السلة') }}</button>
        </div>
        <p class="category-label">{{ tr('CATÉGORIE', 'CATEGORY', 'الفئة') }} : {{ categoryLabel(cats.find((category) => (category.items || []).some((item) => item.id === currentProduct.id) || category.productIds?.includes(currentProduct.id))) }}</p>
      </div>
    </section>
    <section v-if="!isAccessoryProduct || contentField('precautions')" class="product-details">
      <nav class="detail-tabs" :aria-label="tr('Détails du produit', 'Product details', 'تفاصيل المنتج')" role="tablist">
        <button v-if="!isAccessoryProduct" role="tab" :aria-selected="detailTab === 'usage'" :class="{ active: detailTab === 'usage' }" @click="detailTab = 'usage'">{{ tr('MODE D’EMPLOI', 'DIRECTIONS', 'طريقة الاستعمال') }}</button>
        <button v-if="contentField('precautions')" role="tab" :aria-selected="detailTab === 'precautions'" :class="{ active: detailTab === 'precautions' }" @click="detailTab = 'precautions'">{{ tr('PRÉCAUTIONS', 'PRECAUTIONS', 'الاحتياطات') }}</button>
        <button v-if="!isAccessoryProduct && !isPackProduct" role="tab" :aria-selected="detailTab === 'composition'" :class="{ active: detailTab === 'composition' }" @click="detailTab = 'composition'">{{ tr('COMPOSANTS (INCI)', 'INGREDIENTS (INCI)', 'المكونات (INCI)') }}</button>
        <button v-if="!isAccessoryProduct" role="tab" :aria-selected="detailTab === 'avis'" :class="{ active: detailTab === 'avis' }" @click="detailTab = 'avis'">{{ tr('AVIS', 'REVIEWS', 'التقييمات') }}</button>
      </nav>
      <div class="detail-content" role="tabpanel">
        <p v-if="detailTab === 'usage'">{{ contentField('directions') }}</p>
        <p v-else-if="detailTab === 'precautions'">{{ contentField('precautions') }}</p>
        <div v-else-if="detailTab === 'composition'" class="composants-block">
          <h3>{{ tr('ACTIFS & BIENFAITS', 'ACTIVE INGREDIENTS & BENEFITS', 'المكونات الفعالة والفوائد') }}</h3>
          <ul class="composants-list">
            <li v-for="(group, index) in composantsList" :key="index">
              <template v-if="group.name"><strong>{{ group.name }}</strong><span v-for="(line, lineIndex) in group.lines" :key="lineIndex" class="composants-line">{{ line }}</span></template>
              <template v-else>{{ group.lines[0] }}</template>
            </li>
          </ul>
          <template v-if="contentField('inci')">
            <h3 class="inci-title">INCI</h3>
            <p class="inci-list">{{ contentField('inci') }}</p>
          </template>
        </div>
        <div v-else class="reviews-tab">
          <div class="rating-summary">
            <span class="rating-stars" :aria-label="`${Number(productRating(currentProduct).average_rating).toFixed(1)} / 5`">{{ starsFor(productRating(currentProduct).average_rating) }}</span>
            <strong>{{ Number(productRating(currentProduct).average_rating).toFixed(1) }} / 5</strong>
            <span v-if="productRating(currentProduct).rating_count">{{ productRating(currentProduct).rating_count }} {{ tr('avis', 'reviews', 'تقييمات') }}</span>
          </div>
          <form v-if="authUser" class="review-form" @submit.prevent="submitReview">
            <label>{{ tr('Votre note', 'Your rating', 'تقييمك') }}</label>
            <div class="review-stars" role="group" :aria-label="tr('Choisissez une note de 1 à 5', 'Choose a rating from 1 to 5', 'اختر تقييمًا من 1 إلى 5')">
              <button v-for="star in 5" :key="star" type="button" :aria-label="`${star} / 5`" :aria-pressed="reviewRating === star" @click="reviewRating = star">{{ star <= reviewRating ? '★' : '☆' }}</button>
            </div>
            <label>{{ tr('Commentaire (facultatif)', 'Comment (optional)', 'تعليق (اختياري)') }}<textarea v-model="reviewComment" maxlength="2000" rows="3" /></label>
            <p v-if="reviewError" class="review-error" role="alert">{{ reviewError }}</p>
            <p v-if="reviewMessage" class="review-success" role="status">{{ reviewMessage }}</p>
            <button class="btn" type="submit" :disabled="submittingReview || !authUser.email_confirmed_at">{{ submittingReview ? tr('Enregistrement…', 'Saving…', 'جارٍ الحفظ…') : tr('Envoyer mon avis', 'Submit my review', 'إرسال تقييمي') }}</button>
          </form>
          <div v-else class="review-login-prompt">
            <p>{{ tr('Connectez-vous avec une adresse e-mail vérifiée pour évaluer ce produit.', 'Sign in with a verified email to rate this product.', 'سجل الدخول ببريد إلكتروني مؤكد لتقييم هذا المنتج.') }}</p>
            <button class="account-secondary" type="button" @click="openAccount">{{ tr('Se connecter', 'Sign in', 'تسجيل الدخول') }}</button>
          </div>
        </div>
      </div>
    </section>
  </main>

  <AccountPage v-if="isAccountPage" :supabase="supabase" :categories="cats" :product-content="productDetails" :product-ratings="productRatings" :catalog-seed="catalogSeedItems" :image-overrides="catalogImageOverrides" :composants-fix="productDetails[8].content.fr.composants" :deleted-product-ids="deletedProductIds" @home="goHome" @catalog-changed="handleCatalogChanged" />

  <footer v-if="!isProductPage && !isCheckout && !isAccountPage" id="contact">
    <div class="fg">
      <div class="rv">
        <div class="fl">SKINLOVE</div>
        <p class="footer-about">{{ tr(cfg.about, 'SkinLove Cosmetic brings together simple, effective care for healthy, radiant skin and beautiful hair. Take care of yourself every day, without compromise.', 'تجمع سكين لوف مستحضرات عناية بسيطة وفعالة لبشرة صحية ومشرقة وشعر جميل. اعتني بنفسك كل يوم دون تنازل.') }}</p>
      </div>
      <div class="rv">
        <h4 class="up">{{ tr('Contactez-nous', 'Contact us', 'اتصل بنا') }}</h4>
        <p>{{ cfg.address }}</p>
        <a class="social-link" :href="`tel:${cfg.phone.replace(/\s/g, '')}`">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3h3l1.5 4-2 1.5a15 15 0 0 0 6 6l1.5-2 4 1.5v3c0 1.1-.9 2-2 2C11 19 5 13 5 5c0-1.1.9-2 2-2Z" /></svg>
          <span>{{ cfg.phone }}</span>
        </a>
        <a class="social-link" :href="`mailto:${cfg.email}`">
          <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2" /><path d="m4 7 8 6 8-6" /></svg>
          <span>{{ cfg.email }}</span>
        </a>
        <p>@SKINLOVE_COSMETIC</p>
      </div>
      <div class="rv">
        <h4 class="up">{{ tr('Suivez-nous', 'Follow us', 'تابعونا') }}</h4>
        <a class="social-link" :href="cfg.instagram" target="_blank" rel="noopener noreferrer" aria-label="Instagram SkinLove">
          <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5" /><circle cx="12" cy="12" r="4" /><circle class="social-icon-dot" cx="17.5" cy="6.5" r="1" /></svg>
          <span>Instagram</span>
        </a>
        <a class="social-link" :href="cfg.facebook" target="_blank" rel="noopener noreferrer" aria-label="Facebook SkinLove">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path class="facebook-mark" d="M13.5 21v-8h2.7l.4-3.1h-3.1v-2c0-.9.3-1.5 1.6-1.5h1.7V3.6c-.3 0-1.3-.1-2.5-.1-2.5 0-4.2 1.5-4.2 4.3v2.1H7.3V13h2.8v8h3.4z" /></svg>
          <span>Facebook</span>
        </a>
        <a class="social-link" :href="cfg.tiktok" target="_blank" rel="noopener noreferrer" aria-label="TikTok SkinLove">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M19.6 8.2a7.3 7.3 0 0 1-4.4-1.5v8.1a5.8 5.8 0 1 1-5-5.7v3.1a2.7 2.7 0 1 0 1.9 2.6V3h3.1a4.3 4.3 0 0 0 4.4 4.1v1.1Z" /></svg>
          <span>TikTok</span>
        </a>
        <a class="social-link" :href="wa()" target="_blank" rel="noopener noreferrer" aria-label="WhatsApp SkinLove">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20.5 11.7a8.5 8.5 0 0 1-12.6 7.5L3 20.5l1.3-4.7a8.5 8.5 0 1 1 16.2-4.1Z" /><path d="M8.5 8.1c.3-.6.6-.6 1-.6h.4c.2 0 .4 0 .5.4l.7 1.6c.1.3.1.5-.1.7l-.5.6c-.2.2-.2.4-.1.6.5.9 1.2 1.6 2.1 2.1.2.1.4.1.6-.1l.7-.8c.2-.2.4-.3.7-.1l1.6.8c.3.1.4.3.4.5 0 .4-.2 1-.6 1.3-.4.4-1.1.6-1.7.5-1-.2-2.2-.8-3.4-1.8-1-.9-1.8-2.1-2.2-3.1-.4-1-.3-1.9-.1-2.6Z" /></svg>
          <span>WhatsApp</span>
        </a>
      </div>
    </div>
    <div class="cp">Copyright © {{ year }} SKINLOVE COSMETIC.</div>
  </footer>

  <a class="fab" :href="wa()" target="_blank" rel="noopener" aria-label="WhatsApp">
    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2a10 10 0 00-8.600 15L2 22l5.200-1.400A10 10 0 1012 2zm5.100 13.800c-.2.600-1.200 1.200-1.700 1.200-.4.100-1 .1-1.600-.1-1.700-.5-3.300-1.600-4.600-3.300-.8-1-1.300-2.100-1.400-2.900 0-.8.300-1.300.6-1.600.2-.2.500-.2.700-.2h.5c.2 0 .4 0 .5.400l.7 1.700c.1.200 0 .4-.1.500l-.4.500c-.1.100-.2.300-.1.500.4.700 1.200 1.600 2.200 2.100.3.200.5.100.7-.1l.6-.8c.2-.2.400-.2.600-.1l1.600.8c.2.100.4.200.4.300 0 .2 0 .700-.2 1.100z" /></svg>
  </a>

  <Transition name="f">
    <div v-if="sel" class="md">
      <div class="ov" @click="sel = null" />
      <div class="mc">
        <button class="x" @click="sel = null">×</button>
        <div class="img">
          <img v-if="sel.img" :src="sel.img" :alt="sel.name" />
          <div v-else class="bt up">LOVE</div>
        </div>
        <div class="mi">
          <h3 class="up">{{ sel.name }}</h3>
          <div>{{ formatDT(sel.price) }}</div>
          <p class="description">{{ sel.desc }}</p>
          <button class="btn up" @click="add(sel); sel = null">Ajouter au panier</button>
        </div>
      </div>
    </div>
  </Transition>

  <Transition name="f">
    <div v-if="cartOpen" class="ov" @click="cartOpen = false" />
  </Transition>

  <Transition name="s">
    <aside v-if="cartOpen" class="dr cart-drawer">
      <div class="dh"><span class="up">{{ tr('Panier', 'Cart', 'السلة') }} ({{ count }})</span><button class="x" @click="cartOpen = false">×</button></div>
      <div class="its">
        <p v-if="!cart.length" class="empty-cart">{{ tr('Votre panier est vide.', 'Your cart is empty.', 'سلتك فارغة.') }}</p>
        <div v-for="item in cart" :key="item.id" class="it">
          <div><span class="up">{{ productName(item) }}</span><br /><small>{{ formatDT(item.price) }}</small></div>
          <button @click="dec(item)">−</button>{{ item.qty }}<button @click="item.qty++">+</button>
          <button class="remove-item" :aria-label="`Supprimer ${item.name} du panier`" title="Supprimer" @click="removeFromCart(item)">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M10 11v6m4-6v6M5 7l1 14h12l1-14M9 7V4h6v3" /></svg>
          </button>
        </div>
      </div>
      <p class="up total">{{ tr('Total', 'Total', 'المجموع') }} : {{ total }} DT</p>
      <button v-if="cart.length" class="btn up" type="button" @click="goCheckout">{{ tr('Commander', 'Checkout', 'إتمام الطلب') }}</button>
    </aside>
  </Transition>

</template>
