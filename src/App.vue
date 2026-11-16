<script setup>
import { computed, nextTick, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import logo from './assets/logo.png'

const cfg = {
  intro: 'Soins visage, corps & cheveux',
  about:
    'SkinLove Cosmetic réunit des soins simples et efficaces pour une peau saine et lumineuse. Prendre soin de soi, chaque jour, sans compromis.',
  address: 'Votre adresse, Tunisie',
  phone: '+216 00 000 000',
  whatsapp: '21600000000',
  instagram: 'https://www.instagram.com/skinlove_cosmetic/',
  facebook: 'https://www.facebook.com/',
  tiktok: 'https://www.tiktok.com/',
  heroVideo: '/header.mp4',
}

const cats = ref([
  {
    id: 'nouveautes', title: 'Nouveautés', tag: 'NEW',
    items: [
      { id: 2, name: 'Baume lèvres repulpant', price: 18, desc: 'Hydrate et repulpe les lèvres, effet gloss.' },
      { id: 3, name: 'Duo masques', price: 52, off: 16, desc: 'Deux masques pour une peau détoxifiée et apaisée.' },
      { id: 4, name: 'Brume visage', price: 24, desc: 'Fraîcheur instantanée et hydratation légère.' },
      { id: 16, name: 'Shampooing brillance', price: 38, desc: 'Shampooing pour cheveux normaux à secs. Apporte une brillance miroir et aide à purifier les cheveux.', img: '/11.png' },
      { id: 17, name: 'Spray anti-chute', price: 35, desc: 'Soin fortifiant pour des cheveux plus forts et plus sains.', img: '/44.png' },
      { id: 18, name: 'Masque brillance', price: 40, desc: 'Masque nourrissant pour cheveux secs et abîmés. Aide à hydrater et à apporter de la brillance.', img: '/33.png' },
      { id: 19, name: 'Sérum brillance', price: 38, desc: 'Sérum pour cheveux secs, ternes et frisottés. Apporte douceur et brillance.', img: '/22.png' },
    ],
  },
  {
    id: 'routine-coup-eclat', title: 'Routine coup d’éclat',
    items: [
      { id: 5, name: 'Nova Pamplemousse — Mousse nettoyante visage', price: 28, desc: 'Nettoie en douceur sans dessécher.', img: '/img1.png' },
      { id: 1, name: 'Nova Glow — Sérum anti-taches', price: 45, desc: 'Sérum concentré pour un teint lumineux et unifié.', img: '/img4.png' },
      { id: 6, name: 'Nova Radiance — Crème correctrice anti-taches', price: 36, desc: 'Hydratation fraîche pour peaux mixtes.', img: '/img3.png' },
      { id: 8, name: 'Écran solaire anti-taches SPF 50+', price: 42, desc: 'Haute protection, fini invisible.', img: '/img2.png' },
    ],
  },
  { id: 'packs', title: 'Packs', tag: '-20%', items: [
    { id: 10, name: 'Routine coup d’éclat', price: 95, off: 20, desc: 'Nettoyant, sérum et crème pour illuminer.' },
    { id: 11, name: 'Routine anti-imperfections', price: 92, off: 19, desc: 'Une routine ciblée pour une peau nette.' },
    { id: 12, name: 'Pack summer essentials', price: 110, off: 21, desc: 'Protection et fraîcheur pour l’été.', img: '/55.png' },
  ] },
  { id: 'routine-brillance', title: 'Routine brillance', productIds: [16, 18, 19] },
  { id: 'soin-anti-chute', title: 'Soin anti-chute', productIds: [17] },
  { id: 'promotions', title: 'Promotions' },
])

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
  { label: 'Cheveux', href: '#routine-brillance', categoryIds: ['packs', 'routine-brillance', 'soin-anti-chute'] },
]
const tick = 'SKINLOVE — GLOW — SKINCARE — LIVRAISON EN TUNISIE — '
const promotionEndsAt = new Date('2026-11-30T23:59:00+01:00').getTime()
const cart = ref([])
const clockNow = ref(Date.now())
const productQty = ref(1)
const cartOpen = ref(false)
const searchOpen = ref(false)
const mob = ref(false)
const sel = ref(null)
const q = ref('')
const hidden = ref(false)
const tracks = reactive({})
const year = new Date().getFullYear()

const all = computed(() => cats.value.flatMap((category) => category.items || []))
const slugify = (value) => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
const productDetails = {
  1: { title: 'Sérum anti-taches booster éclat', desc: 'Sérum illuminant et hydratant. Aide à raviver l’éclat du teint, à améliorer l’apparence des taches pigmentaires et à maintenir une peau hydratée et lisse.', usage: 'Appliquer quelques gouttes sur une peau propre et sèche, matin et/ou soir. Masser délicatement jusqu’à absorption complète. Le matin, appliquer une protection solaire SPF 50+.', composition: 'Aqua, Propylene Glycol, Niacinamide, Sodium Ascorbyl Phosphate, Hydroxyethylcellulose, Tocopherol, Sodium Hyaluronate, Polysorbate 20, Citric Acid, Methylchloroisothiazolinone, Methylisothiazolinone.' },
  16: { title: 'Shampooing brillance', usage: 'Mouiller les cheveux, appliquer une noisette de shampooing sur le cuir chevelu et masser délicatement. Rincer abondamment. Répéter si nécessaire.', composition: 'La composition détaillée n’est pas indiquée sur la photo du produit.' },
  17: { title: 'Spray anti-chute', usage: 'Appliquer sur le cuir chevelu selon les indications figurant sur le produit. Éviter le contact avec les yeux.', composition: 'La composition détaillée n’est pas indiquée sur la photo du produit.' },
  18: { title: 'Masque brillance', usage: 'Appliquer sur les longueurs et les pointes après le shampooing. Laisser agir quelques minutes puis rincer abondamment.', composition: 'La composition détaillée n’est pas indiquée sur la photo du produit.' },
  19: { title: 'Sérum brillance', usage: 'Appliquer quelques gouttes sur les longueurs et les pointes, sur cheveux secs ou humides. Ne pas rincer.', composition: 'La composition détaillée n’est pas indiquée sur la photo du produit.' },
}
const products = computed(() => all.value.map((product) => {
  const saleExpired = product.off && clockNow.value >= promotionEndsAt
  const current = saleExpired
    ? { ...product, price: Math.round(product.price / (1 - product.off / 100)), off: undefined }
    : product
  return { ...current, slug: slugify(current.name), ...productDetails[current.id] }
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
  const source = category.items || category.productIds.map((id) => products.value.find((product) => product.id === id)).filter(Boolean)
  return source.map((item) => products.value.find((product) => product.id === item.id)).filter(Boolean)
}
const currentSlug = ref(window.location.pathname.split('/').filter(Boolean).pop())
const currentProduct = computed(() => products.value.find((product) => product.slug === currentSlug.value))
const isProductPage = ref(window.location.pathname.startsWith('/product/'))
const detailTab = ref('usage')
const openProduct = (product) => {
  const slug = product.slug || slugify(product.name)
  history.replaceState({ ...history.state, scrollY: window.scrollY }, '')
  history.pushState({}, '', `/product/${slug}/`)
  currentSlug.value = slug
  productQty.value = 1
  isProductPage.value = true
  detailTab.value = 'usage'
  sel.value = null
  window.scrollTo(0, 0)
}
const goHome = () => { history.pushState({}, '', '/'); currentSlug.value = ''; isProductPage.value = false; window.scrollTo(0, 0) }
const openNavCategories = async (item) => {
  if (isProductPage.value) {
    goHome()
    await nextTick()
  }
  const sections = item.categoryIds.map((id) => document.getElementById(id)).filter(Boolean)
  sections.forEach((section) => {
    const details = section.querySelector('details.hair-routine')
    if (details) details.open = true
  })
  sections[0]?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  mob.value = false
}
const syncRoute = (event) => {
  isProductPage.value = window.location.pathname.startsWith('/product/')
  currentSlug.value = isProductPage.value ? window.location.pathname.split('/').filter(Boolean).pop() : ''
  sel.value = null
  nextTick(() => {
    observeAnimatedElements()
    window.scrollTo(0, event.state?.scrollY ?? 0)
  })
}
const found = computed(() =>
  q.value ? products.value.filter((product) => product.name.toLowerCase().includes(q.value.toLowerCase())) : products.value,
)
const count = computed(() => cart.value.reduce((sum, item) => sum + item.qty, 0))
const total = computed(() => cart.value.reduce((sum, item) => sum + item.qty * item.price, 0))

watch(promotionsExpired, (expired) => {
  if (expired) {
    cart.value = cart.value.map((item) => item.off
      ? { ...item, price: Math.round(item.price / (1 - item.off / 100)), off: undefined }
      : item)
  }
})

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

watch(isProductPage, () => nextTick(observeAnimatedElements))

const onScroll = () => {
  const currentScroll = window.scrollY
  hidden.value = currentScroll > lastScroll && currentScroll > 200
  lastScroll = currentScroll
}

onMounted(() => {
  promotionClock = window.setInterval(() => { clockNow.value = Date.now() }, 1000)
  window.addEventListener('popstate', syncRoute)
  window.addEventListener('scroll', onScroll, { passive: true })
  intersectionObserver = new IntersectionObserver(
    (entries) => entries.forEach((entry) => entry.isIntersecting && entry.target.classList.add('in')),
    { threshold: 0.12 },
  )

  observeAnimatedElements()
  window.setTimeout(observeAnimatedElements, 300)
})

onBeforeUnmount(() => {
  window.clearInterval(promotionClock)
  window.removeEventListener('popstate', syncRoute)
  window.removeEventListener('scroll', onScroll)
  intersectionObserver?.disconnect()
})
</script>

<template>
  <header :class="{ hide: hidden }">
    <div class="bar">
      <button class="burger" aria-label="Menu" @click="mob = true">☰</button>
      <nav class="menu up">
        <a v-for="item in navItems" :key="`${item.label}-${item.href}`" :href="item.href" @click.prevent="openNavCategories(item)">{{ item.label }}</a>
      </nav>
      <a class="logo" href="/" aria-label="SkinLove" @click.prevent="goHome">
        <img :src="logo" alt="SkinLove" />
      </a>
      <div class="right up">
        <a class="promo-link" href="#promotions" @click.prevent="openNavCategories({ categoryIds: ['promotions'] })">Promotions</a>
        <button class="icon-button" aria-label="Rechercher" title="Rechercher" @click="searchOpen = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5" /><path d="m16 16 5 5" /></svg>
        </button>
        <button class="icon-button cart-button" aria-label="Ouvrir le panier" title="Panier" @click="cartOpen = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.2 11.2a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 1.9-1.4L21 8H6" /><circle cx="9" cy="20" r="1" /><circle cx="18" cy="20" r="1" /></svg>
          <span v-if="count" class="cart-count">{{ count }}</span>
        </button>
      </div>
    </div>
  </header>

  <Transition name="f">
    <div v-if="mob" class="mob" @click="mob = false">
      <button class="mob-close" aria-label="Fermer le menu" @click.stop="mob = false">×</button>
      <a v-for="item in navItems" :key="`${item.label}-${item.href}`" :href="item.href" @click.prevent="openNavCategories(item)">{{ item.label }}</a>
      <a href="#promotions" @click.prevent="openNavCategories({ categoryIds: ['promotions'] })">Promotions</a>
      <a href="#contact">Contact</a>
    </div>
  </Transition>

  <main v-if="!isProductPage">
  <section id="top" class="hero">
    <video v-if="cfg.heroVideo" :src="cfg.heroVideo" autoplay muted loop playsinline />
    <div class="hin">
      <h1><span><i>Love your</i></span><span><i>skin</i></span></h1>
      <p class="up">{{ cfg.intro }}</p>
      <a class="cta up" href="#routine-coup-eclat">Découvrir</a>
    </div>
  </section>

  <div class="mq up"><div>{{ tick }}{{ tick }}</div></div>

  <section v-for="category in cats" :id="category.id" :key="category.id" class="cat">
    <div class="hair-accordion">
      <details class="hair-routine">
        <summary class="hair-routine-toggle">
          <span class="hair-chevron" aria-hidden="true"></span>
          <span class="hair-routine-heading">
            <span class="hair-routine-title">{{ category.title }}</span>
            <span v-if="category.id === 'nouveautes'" class="new-badge"><span aria-hidden="true">•</span> NEW</span>
          </span>
          <span class="hair-routine-actions">
            <span v-if="category.id === 'promotions'" class="promo-countdown" aria-live="off">{{ promotionCountdown }}</span>
            <span class="hair-routine-symbol" aria-hidden="true"><span class="routine-open">+</span><span class="routine-close">×</span></span>
          </span>
        </summary>
        <div class="hair-routine-content">

          <article v-for="product in categoryProducts(category).filter((item) => item.img)" :key="product.id" class="card in" @click="openProduct(products.find((item) => item.id === product.id))">
            <div class="img">
              <img :src="product.img" :alt="product.name" loading="lazy" />
              <span v-if="product.off" class="badge up">-{{ product.off }}%</span>
            </div>
            <div class="nm up">{{ product.name }}</div>
            <div class="pr">{{ product.price }} DT<s v-if="product.off">{{ Math.round(product.price / (1 - product.off / 100)) }} DT</s></div>
          </article>
        </div>
      </details>
    </div>
  </section>
  </main>

  <main v-if="isProductPage && currentProduct" class="product-page">
    <a class="back-link" href="/" @click.prevent="goHome">← Tous les produits</a>
    <section class="product-hero">
      <div class="product-photo">
        <img v-if="currentProduct.img || featuredProducts.find((item) => item.id === currentProduct.id)" :src="currentProduct.img || featuredProducts.find((item) => item.id === currentProduct.id).image" :alt="currentProduct.name" />
        <div v-else class="bt up">SKINLOVE</div>
      </div>
      <div class="product-info">
        <span class="up">SkinLove Cosmetic</span>
        <h1>{{ currentProduct.title || currentProduct.name }}</h1>
        <p class="product-description">{{ currentProduct.desc }}</p>
        <strong class="product-price">{{ currentProduct.price }} DT</strong>
        <div class="product-buy-controls">
          <div class="quantity-control" aria-label="Quantité">
            <button aria-label="Diminuer la quantité" :disabled="productQty <= 1" @click="productQty = Math.max(1, productQty - 1)">−</button>
            <span>{{ productQty }}</span>
            <button aria-label="Augmenter la quantité" @click="productQty++">+</button>
          </div>
          <button class="btn up" @click="add(currentProduct, productQty)">Ajouter au panier</button>
        </div>
        <p class="category-label">CATÉGORIE : {{ cats.find((category) => category.items.some((item) => item.id === currentProduct.id))?.title }}</p>
      </div>
    </section>
    <section class="product-details">
      <nav class="detail-tabs" aria-label="Détails du produit">
        <button :class="{ active: detailTab === 'usage' }" @click="detailTab = 'usage'">UTILISATION</button>
        <button :class="{ active: detailTab === 'composition' }" @click="detailTab = 'composition'">COMPOSITION</button>
      </nav>
      <div class="detail-content" role="tabpanel">
        <p v-if="detailTab === 'usage'">{{ currentProduct.usage || `Utiliser ${currentProduct.name.toLowerCase()} selon votre routine de soin habituelle.` }}</p>
        <p v-else>{{ currentProduct.composition || 'La composition détaillée sera bientôt disponible.' }}</p>
      </div>
    </section>
    <section class="similar-products"><h2>PRODUITS SIMILAIRES</h2><div class="similar-grid"><button v-for="product in products.filter((item) => item.id !== currentProduct.id).slice(0, 4)" :key="product.id" @click="openProduct(product)">{{ product.name }} <span>{{ product.price }} DT</span></button></div></section>
  </main>

  <section v-if="!isProductPage" id="apropos" class="about">
    <div class="rv"><span class="up">À propos</span><p>{{ cfg.about }}</p></div>
  </section>

  <footer v-if="!isProductPage" id="contact">
    <div class="fg">
      <div class="rv"><div class="fl">SKINLOVE</div><p class="up footer-cosmetic">Cosmetic</p></div>
      <div class="rv">
        <h4 class="up">Contactez-nous</h4>
        <p>{{ cfg.address }}</p>
        <a :href="`tel:${cfg.phone.replace(/\s/g, '')}`">Tél : {{ cfg.phone }}</a>
        <p>@SKINLOVE_COSMETIC</p>
      </div>
      <div class="rv">
        <h4 class="up">Suivez-nous</h4>
        <a :href="cfg.instagram" target="_blank" rel="noopener">Instagram</a>
        <a :href="cfg.facebook" target="_blank" rel="noopener">Facebook</a>
        <a :href="cfg.tiktok" target="_blank" rel="noopener">TikTok</a>
        <a :href="wa()" target="_blank" rel="noopener">WhatsApp</a>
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
          <div>{{ sel.price }} DT</div>
          <p class="description">{{ sel.desc }}</p>
          <button class="btn up" @click="add(sel); sel = null">Ajouter au panier</button>
        </div>
      </div>
    </div>
  </Transition>

  <Transition name="f">
    <div v-if="cartOpen || searchOpen" class="ov" @click="cartOpen = false; searchOpen = false" />
  </Transition>

  <Transition name="s">
    <aside v-if="cartOpen" class="dr cart-drawer">
      <div class="dh"><span class="up">Panier ({{ count }})</span><button class="x" @click="cartOpen = false">×</button></div>
      <div class="its">
        <p v-if="!cart.length" class="empty-cart">Votre panier est vide.</p>
        <div v-for="item in cart" :key="item.id" class="it">
          <div><span class="up">{{ item.name }}</span><br /><small>{{ item.price }} DT</small></div>
          <button @click="dec(item)">−</button>{{ item.qty }}<button @click="item.qty++">+</button>
          <button class="remove-item" :aria-label="`Supprimer ${item.name} du panier`" title="Supprimer" @click="removeFromCart(item)">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h16M10 11v6m4-6v6M5 7l1 14h12l1-14M9 7V4h6v3" /></svg>
          </button>
        </div>
      </div>
      <p class="up total">Total : {{ total }} DT</p>
      <a v-if="cart.length" class="btn up" :href="order()" target="_blank" rel="noopener">Commander</a>
    </aside>
  </Transition>

  <Transition name="s">
    <aside v-if="searchOpen" class="dr">
      <div class="dh"><span class="up">Rechercher</span><button class="x" @click="searchOpen = false">×</button></div>
      <input v-model="q" class="si" placeholder="Un produit…" autofocus />
      <div class="its">
        <div v-for="product in found" :key="product.id" class="it search-result" @click="openProduct(product); searchOpen = false">
          <div><span class="up">{{ product.name }}</span><br /><small>{{ product.price }} DT</small></div>
        </div>
      </div>
    </aside>
  </Transition>
</template>
