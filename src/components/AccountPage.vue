<script setup>
import { computed, onBeforeUnmount, onMounted, reactive, ref } from 'vue'

const props = defineProps({
  supabase: { type: Object, default: null },
  categories: { type: Array, default: () => [] },
  productContent: { type: Object, default: () => ({}) },
  productRatings: { type: Object, default: () => ({}) },
  catalogSeed: { type: Array, default: () => [] },
  imageOverrides: { type: Object, default: () => ({}) },
  composantsFix: { type: Array, default: () => [] },
  deletedProductIds: { type: Object, default: null },
})
const emit = defineEmits(['home', 'catalog-changed'])

const verificationUrl = () => `${window.location.origin}/account/verified/`
const resetUrl = () => `${window.location.origin}/account/reset/`
const initialRoute = () => {
  if (window.location.pathname.startsWith('/account/verified')) return 'verify'
  if (window.location.pathname.startsWith('/account/reset')) return 'reset'
  return 'login'
}
const initialRouteMode = initialRoute()
const initialParams = new URLSearchParams(window.location.search)
let verificationRedirect = initialRouteMode === 'verify'

const busy = ref(false)
const message = ref('')
const error = ref('')
const authMode = ref(initialRouteMode)
const session = ref(null)
const profile = ref(null)
const orders = ref([])
const adminProducts = ref([])
const promotions = ref([])
const productEditorOpen = ref(false)
let authSubscription

const authForm = reactive({ fullName: '', email: '', password: '', marketingOptIn: false })
const verificationForm = reactive({ email: initialParams.get('email') || '', code: initialParams.get('token') || '' })
const recoveryForm = reactive({ email: initialParams.get('email') || '', code: initialParams.get('token') || '', password: '' })
const pendingEmail = ref('')
const pendingUserId = ref(null)
const pendingCode = ref('')
let pendingPoll
const productForm = reactive({ id: null, name: '', slug: '', indications: '', directions: '', composants: '', inci: '', precautions: '', price: '', compareAt: '', imageUrl: '', gallery: '', categoryIds: ['nouveautes'], freeShipping: false, active: true })
const promotionForm = reactive({ id: null, title: '', message: '' })
const selectedCategory = computed({
  get: () => productForm.categoryIds[0] || '',
  set: (value) => { productForm.categoryIds = value ? [value] : [] },
})
const isAdmin = computed(() => profile.value?.role === 'admin')
const isVerified = computed(() => Boolean(session.value?.user?.email_confirmed_at))
const formatAdminPrice = (value) => `${new Intl.NumberFormat('fr-TN', { minimumFractionDigits: 3, maximumFractionDigits: 3 }).format(Number(value) || 0)} DT`
const starsFor = (rating) => {
  const value = Math.max(0, Math.min(5, Math.round(Number(rating) || 0)))
  return '★'.repeat(value) + '☆'.repeat(5 - value)
}
const productRating = (product) => props.productRatings[product.id]?.average_rating || 4
const categoryTitles = (product) => (product.category_ids || []).map((id) => props.categories.find((category) => category.id === id)?.title).filter(Boolean).join(', ')

const resetProductForm = () => {
  Object.assign(productForm, { id: null, name: '', slug: '', indications: '', directions: '', composants: '', inci: '', precautions: '', price: '', compareAt: '', imageUrl: '', gallery: '', categoryIds: ['nouveautes'], freeShipping: false, active: true })
  productEditorOpen.value = true
}

const loadProfile = async () => {
  if (!props.supabase || !session.value?.user) return
  const { data, error: queryError } = await props.supabase.from('profiles').select('*').eq('id', session.value.user.id).maybeSingle()
  if (queryError) { error.value = queryError.message; return }
  profile.value = data
  if (data) authForm.marketingOptIn = data.marketing_opt_in
  if (data?.role === 'admin') await loadAdminData()
  else await loadOrders()
}

const loadOrders = async () => {
  if (!props.supabase || !session.value?.user) return
  const { data, error: queryError } = await props.supabase
    .from('orders')
    .select('*, order_items(*)')
    .order('created_at', { ascending: false })
  if (queryError) error.value = queryError.message
  else orders.value = data || []
}

const loadAdminData = async () => {
  if (!props.supabase) return
  let [productResult, promotionResult, orderResult] = await Promise.all([
    props.supabase.from('products').select('*').order('id'),
    props.supabase.from('promotion_announcements').select('*').order('created_at', { ascending: false }),
    props.supabase.from('orders').select('*, order_items(*)').order('created_at', { ascending: false }),
  ])
  const firstError = productResult.error || promotionResult.error || orderResult.error
  if (firstError) { error.value = firstError.message; return }
  const existingIds = new Set((productResult.data || []).map((product) => Number(product.id)))
  const missingProducts = props.catalogSeed.filter((item) => !existingIds.has(Number(item.id)) && !props.deletedProductIds?.has?.(Number(item.id)))
  if (missingProducts.length) {
    const { error: seedError } = await props.supabase.from('products').insert(missingProducts.map((item) => ({
      id: Number(item.id),
      slug: slugify(item.name),
      name: item.name,
      description: item.desc,
      details: item.details || { indications: item.desc },
      price_tnd: Number(item.price),
      compare_at_tnd: item.compareAt ?? null,
      image_url: item.img,
      gallery_urls: [],
      category_ids: item.categoryIds || ['accessoires'],
      free_shipping: false,
      is_active: true,
    })))
    if (seedError) error.value = seedError.message
    else {
      productResult = await props.supabase.from('products').select('*').order('id')
      if (productResult.error) { error.value = productResult.error.message; return }
      emit('catalog-changed')
    }
  }
  const fixKey = 'skinlove:composants-fix-8'
  const spfProduct = (productResult.data || []).find((product) => Number(product.id) === 8)
  if (spfProduct && !localStorage.getItem(fixKey) && props.composantsFix.length) {
    const { error: fixError } = await props.supabase.from('products').update({
      details: { ...(spfProduct.details || {}), composants: props.composantsFix },
    }).eq('id', 8)
    if (fixError) error.value = fixError.message
    else {
      localStorage.setItem(fixKey, '1')
      productResult = await props.supabase.from('products').select('*').order('id')
      if (productResult.error) { error.value = productResult.error.message; return }
      emit('catalog-changed')
    }
  }
  adminProducts.value = (productResult.data || []).map((product) => {
    const override = props.imageOverrides[Number(product.id)]
    return override ? { ...product, image_url: override.img, gallery_urls: override.gallery } : product
  })
  promotions.value = promotionResult.data || []
  orders.value = orderResult.data || []
}

const acceptSession = async (nextSession) => {
  session.value = nextSession
  profile.value = null
  orders.value = []
  adminProducts.value = []
  if (nextSession) await loadProfile()
}

const handleAuth = async () => {
  if (!props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    if (authMode.value === 'signup') {
      const normalizedEmail = authForm.email.trim()
      const { data: accountState, error: accountCheckError } = await props.supabase.rpc('account_status', { p_email: normalizedEmail })
      if (!accountCheckError && accountState?.exists) {
        if (accountState.verified) throw new Error('Un compte vérifié existe déjà avec cette adresse e-mail. Connectez-vous ou utilisez « Mot de passe oublié ? ».')
        pendingEmail.value = normalizedEmail
        pendingUserId.value = accountState.id || null
        pendingCode.value = ''
        if (pendingUserId.value) localStorage.removeItem(`skinlove:verified:${pendingUserId.value}`)
        const { error: resendError } = await props.supabase.auth.resend({ type: 'signup', email: normalizedEmail, options: { emailRedirectTo: verificationUrl() } })
        if (resendError) throw resendError
        authMode.value = 'pending'
        startPendingPoll()
        message.value = 'Un compte existe déjà avec cette adresse mais n’est pas encore vérifié. Un nouveau code de vérification a été envoyé.'
        return
      }
      const { data, error: authError } = await props.supabase.auth.signUp({
        email: normalizedEmail,
        password: authForm.password,
        options: {
          emailRedirectTo: verificationUrl(),
          data: { full_name: authForm.fullName.trim(), marketing_opt_in: authForm.marketingOptIn },
        },
      })
      if (authError) throw authError
      if (data.session) await acceptSession(data.session)
      else {
        pendingEmail.value = authForm.email.trim()
        pendingUserId.value = data.user?.id || null
        pendingCode.value = ''
        if (pendingUserId.value) localStorage.removeItem(`skinlove:verified:${pendingUserId.value}`)
        authMode.value = 'pending'
        startPendingPoll()
        message.value = 'Compte créé. En attente de la confirmation de votre adresse e-mail.'
      }
    } else {
      const { data, error: authError } = await props.supabase.auth.signInWithPassword({ email: authForm.email.trim(), password: authForm.password })
      if (authError) throw authError
      await acceptSession(data.session)
    }
  } catch (authError) {
    error.value = authError.message || 'Connexion impossible. Réessayez.'
  } finally {
    busy.value = false
  }
}

const resendConfirmation = async () => {
  const email = (authMode.value === 'verify' ? verificationForm.email : authMode.value === 'pending' ? pendingEmail.value : authForm.email).trim()
  if (!props.supabase || !email) return
  const { error: authError } = await props.supabase.auth.resend({ type: 'signup', email, options: { emailRedirectTo: verificationUrl() } })
  if (authError) error.value = authError.message
  else message.value = 'Un nouveau code de vérification a été envoyé par e-mail.'
}

const confirmEmailCode = async () => {
  if (!props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const email = verificationForm.email.trim()
    const token = verificationForm.code.trim()
    if (!email || !token) throw new Error('Saisissez votre adresse e-mail et le code reçu.')
    const { data, error: otpError } = await props.supabase.auth.verifyOtp({ email, token, type: 'email' })
    if (otpError) throw otpError
    if (data?.user?.id) localStorage.setItem(`skinlove:verified:${data.user.id}`, String(Date.now()))
    await finishEmailVerification()
  } catch (otpError) {
    error.value = otpError.message || 'Code de vérification invalide.'
  } finally {
    busy.value = false
  }
}

const stopPendingPoll = () => {
  if (pendingPoll) window.clearInterval(pendingPoll)
  pendingPoll = null
}

const confirmPendingEmail = async () => {
  if (!props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const token = pendingCode.value.trim()
    if (!token) throw new Error('Saisissez le code à 6 chiffres reçu par e-mail.')
    const { error: otpError } = await props.supabase.auth.verifyOtp({ email: pendingEmail.value, token, type: 'email' })
    if (otpError) throw otpError
    if (pendingUserId.value) localStorage.setItem(`skinlove:verified:${pendingUserId.value}`, String(Date.now()))
    stopPendingPoll()
    await showLogin('Votre adresse e-mail est vérifiée. Connectez-vous pour accéder à votre compte.')
  } catch (otpError) {
    error.value = otpError.message || 'Code de vérification invalide.'
  } finally {
    busy.value = false
  }
}

const startPendingPoll = () => {
  stopPendingPoll()
  pendingPoll = window.setInterval(() => {
    if (authMode.value !== 'pending' || !pendingUserId.value) return
    const key = `skinlove:verified:${pendingUserId.value}`
    if (localStorage.getItem(key)) {
      localStorage.removeItem(key)
      stopPendingPoll()
      authMode.value = 'login'
      message.value = 'Votre adresse e-mail est vérifiée. Connectez-vous pour accéder à votre compte.'
    }
  }, 2000)
}

const openForgotPassword = () => {
  recoveryForm.email = authForm.email.trim()
  recoveryForm.code = ''
  recoveryForm.password = ''
  authMode.value = 'forgot'
  error.value = ''
  message.value = ''
}

const sendResetCode = async () => {
  if (!props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const email = recoveryForm.email.trim()
    if (!email) throw new Error('Saisissez votre adresse e-mail.')
    const { error: resetError } = await props.supabase.auth.resetPasswordForEmail(email, { emailRedirectTo: resetUrl() })
    if (resetError) throw resetError
    authMode.value = 'reset'
    message.value = 'Code envoyé par e-mail. Saisissez le code à 6 chiffres et votre nouveau mot de passe.'
  } catch (resetError) {
    error.value = resetError.message || 'Envoi du code impossible.'
  } finally {
    busy.value = false
  }
}

const resetPassword = async () => {
  if (!props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const email = recoveryForm.email.trim()
    const token = recoveryForm.code.trim()
    if (!email || !token) throw new Error('Saisissez votre adresse e-mail et le code reçu.')
    if (recoveryForm.password.length < 8) throw new Error('Le nouveau mot de passe doit contenir au moins 8 caractères.')
    const { error: otpError } = await props.supabase.auth.verifyOtp({ email, token, type: 'recovery' })
    if (otpError) throw new Error('Code expiré ou invalide. Demandez un nouveau code, puis saisissez-le rapidement.')
    const { error: updateError } = await props.supabase.auth.updateUser({ password: recoveryForm.password })
    if (updateError) throw updateError
    recoveryForm.code = ''
    recoveryForm.password = ''
    await showLogin('Mot de passe réinitialisé. Connectez-vous avec votre nouveau mot de passe.')
  } catch (resetError) {
    error.value = resetError.message || 'Réinitialisation impossible.'
  } finally {
    busy.value = false
  }
}

const saveMarketingPreference = async () => {
  if (!props.supabase || !session.value?.user) return
  error.value = ''
  const { error: updateError } = await props.supabase.from('profiles').update({ marketing_opt_in: authForm.marketingOptIn }).eq('id', session.value.user.id)
  if (updateError) error.value = updateError.message
  else message.value = authForm.marketingOptIn ? 'Vous recevrez les nouveautés et offres SkinLove par e-mail.' : 'Les e-mails promotionnels sont désactivés.'
}

const signOut = async () => {
  if (!props.supabase) return
  await props.supabase.auth.signOut()
  await acceptSession(null)
}

const editProduct = (product) => {
  const details = product.details || {}
  const fallback = props.productContent?.[product.id]?.content?.fr || {}
  const formatComposants = (value) => Array.isArray(value) ? value.join('\n') : value ?? ''
  Object.assign(productForm, {
    id: product.id,
    name: product.name,
    slug: product.slug,
    indications: details.indications ?? fallback.indications ?? product.description ?? '',
    directions: details.directions ?? fallback.directions ?? '',
    composants: formatComposants(details.composants ?? fallback.composants),
    inci: details.inci ?? props.productContent?.[product.id]?.inci ?? '',
    precautions: details.precautions ?? fallback.precautions ?? product.precautions ?? '',
    price: product.price_tnd,
    compareAt: product.compare_at_tnd ?? '',
    imageUrl: product.image_url,
    gallery: (product.gallery_urls || []).join('\n'),
    categoryIds: product.category_ids || [],
    freeShipping: product.free_shipping,
    active: product.is_active,
  })
  productEditorOpen.value = true
}

const slugify = (value) => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')

const readAsDataUrl = (file) => new Promise((resolve, reject) => {
  const reader = new FileReader()
  reader.onload = () => resolve(reader.result)
  reader.onerror = () => reject(new Error('Lecture du fichier impossible.'))
  reader.readAsDataURL(file)
})

const uploadProductImage = async (file) => {
  const extension = file.name.split('.').pop()?.toLowerCase() || 'jpg'
  const path = `${Date.now()}-${Math.random().toString(36).slice(2, 10)}.${extension}`
  try {
    const { error: uploadError } = await props.supabase.storage
      .from('product-images')
      .upload(path, file, { contentType: file.type, cacheControl: '3600', upsert: false })
    if (uploadError) throw uploadError
    return props.supabase.storage.from('product-images').getPublicUrl(path).data.publicUrl
  } catch (uploadError) {
    const bucketMissing = uploadError?.statusCode === '404' || /bucket/i.test(uploadError?.message || '')
    if (!bucketMissing) throw uploadError
    if (file.size > 4 * 1024 * 1024) throw new Error('Bucket Supabase absent : rejouez schema.sql ou utilisez une image de moins de 4 Mo.')
    return readAsDataUrl(file)
  }
}

const selectMainImage = async (event) => {
  const file = event.target.files?.[0]
  if (!file || !props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  try {
    productForm.imageUrl = await uploadProductImage(file)
    message.value = productForm.imageUrl.startsWith('data:')
      ? 'Image enregistrée dans la base (bucket absent). Rejouez schema.sql pour activer le stockage.'
      : 'Image principale téléversée.'
  } catch (uploadError) {
    error.value = uploadError.message || 'Impossible de téléverser cette image.'
    event.target.value = ''
  } finally {
    busy.value = false
  }
}

const selectGalleryImages = async (event) => {
  const files = Array.from(event.target.files || [])
  if (!files.length || !props.supabase || busy.value) return
  busy.value = true
  error.value = ''
  try {
    const urls = []
    for (const file of files) urls.push(await uploadProductImage(file))
    const existing = productForm.gallery.split('\n').map((url) => url.trim()).filter(Boolean)
    productForm.gallery = [...existing, ...urls].join('\n')
    message.value = urls.some((url) => url.startsWith('data:'))
      ? `${urls.length} image(s) enregistrée(s) dans la base (bucket absent).`
      : `${urls.length} image(s) supplémentaire(s) téléversée(s).`
    event.target.value = ''
  } catch (uploadError) {
    error.value = uploadError.message || 'Impossible de téléverser ces images.'
    event.target.value = ''
  } finally {
    busy.value = false
  }
}

const saveProduct = async () => {
  if (!props.supabase || !isAdmin.value || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const name = productForm.name.trim()
    const composants = productForm.composants.split('\n').map((line) => line.trimEnd()).filter(Boolean)
    const record = {
      slug: productForm.slug.trim() || slugify(name),
      name,
      description: productForm.indications.trim(),
      details: {
        indications: productForm.indications.trim(),
        directions: productForm.directions.trim(),
        composants,
        inci: productForm.inci.trim(),
        precautions: productForm.precautions.trim(),
      },
      price_tnd: Number(productForm.price),
      compare_at_tnd: productForm.compareAt === '' ? null : Number(productForm.compareAt),
      image_url: productForm.imageUrl.trim(),
      gallery_urls: productForm.gallery.split('\n').map((url) => url.trim()).filter(Boolean),
      category_ids: productForm.categoryIds,
      free_shipping: productForm.freeShipping,
      is_active: productForm.active,
    }
    if (!name || !record.image_url || !Number.isFinite(record.price_tnd)) throw new Error('Le nom, le prix et l’image principale sont obligatoires.')
    let result
    if (productForm.id) {
      result = await props.supabase.from('products').update(record).eq('id', productForm.id)
    } else {
      const { data: lastProducts, error: idError } = await props.supabase
        .from('products')
        .select('id')
        .order('id', { ascending: false })
        .limit(1)
      if (idError) throw idError
      const nextId = (Number(lastProducts?.[0]?.id) || 0) + 1
      result = await props.supabase.from('products').insert({ ...record, id: nextId })
    }
    if (result.error) throw result.error
    productEditorOpen.value = false
    message.value = 'Produit enregistré.'
    await loadAdminData()
    emit('catalog-changed')
  } catch (saveError) {
    error.value = saveError.message || 'Impossible d’enregistrer le produit.'
  } finally {
    busy.value = false
  }
}

const deleteProduct = async (product) => {
  if (!props.supabase || !isAdmin.value || !window.confirm(`Supprimer « ${product.name} » ?`)) return
  const { error: deleteError } = await props.supabase.from('products').delete().eq('id', product.id)
  if (deleteError) error.value = deleteError.message
  else {
    message.value = 'Produit supprimé.'
    await loadAdminData()
    emit('catalog-changed', { deletedId: product.id })
  }
}

const updateOrderStatus = async (order, status) => {
  const { error: updateError } = await props.supabase.from('orders').update({ status }).eq('id', order.id)
  if (updateError) error.value = updateError.message
  else await loadAdminData()
}

const publishPromotion = async () => {
  if (!props.supabase || !isAdmin.value || busy.value) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const editing = Boolean(promotionForm.id)
    const editedPromotion = editing ? promotions.value.find((promotion) => promotion.id === promotionForm.id) : null
    const willBePublished = editing ? Boolean(editedPromotion?.is_published) : true
    const record = {
      title: promotionForm.title.trim(),
      message: promotionForm.message.trim(),
      is_published: willBePublished,
      published_at: willBePublished ? (editedPromotion?.published_at || new Date().toISOString()) : null,
    }
    const result = promotionForm.id
      ? await props.supabase.from('promotion_announcements').update(record).eq('id', promotionForm.id).select('id').single()
      : await props.supabase.from('promotion_announcements').insert({ ...record, created_by: session.value.user.id }).select('id').single()
    if (result.error) throw result.error
    let notifyError = null
    if (willBePublished) notifyError = (await props.supabase.functions.invoke('notify-promotion', { body: { promotion_id: result.data.id } })).error
    await loadAdminData()
    const label = editing ? 'modifiée' : 'publiée'
    if (!willBePublished) message.value = `Offre ${label} et enregistrée comme brouillon.`
    else if (notifyError) message.value = `Offre ${label} et visible sur le site. Envoi des e-mails non configuré : ${notifyError.message}`
    else message.value = `Offre ${label}, visible sur le site et notification demandée aux abonnés vérifiés.`
    promotionForm.id = null
    promotionForm.title = ''
    promotionForm.message = ''
    emit('catalog-changed')
  } catch (publishError) {
    error.value = publishError.message || 'Impossible de publier cette offre.'
  } finally {
    busy.value = false
  }
}

const editPromotion = (promotion) => {
  promotionForm.id = promotion.id
  promotionForm.title = promotion.title
  promotionForm.message = promotion.message
  error.value = ''
  message.value = `Modification de l’offre « ${promotion.title} ».`
}

const unpublishPromotion = async (promotion) => {
  if (!props.supabase || !isAdmin.value) return
  const { error: updateError } = await props.supabase
    .from('promotion_announcements')
    .update({ is_published: false })
    .eq('id', promotion.id)
  if (updateError) error.value = updateError.message
  else {
    message.value = 'Offre retirée du site.'
    await loadAdminData()
    emit('catalog-changed')
  }
}

const deletePromotion = async (promotion) => {
  if (!props.supabase || !isAdmin.value || busy.value || !window.confirm(`Supprimer l’offre « ${promotion.title} » ?`)) return
  busy.value = true
  error.value = ''
  message.value = ''
  try {
    const { error: deleteError } = await props.supabase.from('promotion_announcements').delete().eq('id', promotion.id)
    if (deleteError) throw deleteError
    if (promotionForm.id === promotion.id) {
      promotionForm.id = null
      promotionForm.title = ''
      promotionForm.message = ''
    }
    message.value = 'Offre supprimée.'
    await loadAdminData()
    emit('catalog-changed')
  } catch (deleteError) {
    error.value = deleteError.message || 'Impossible de supprimer cette offre.'
  } finally {
    busy.value = false
  }
}

const showLogin = async (text) => {
  const verifiedUserId = session.value?.user?.id
  if (verifiedUserId) localStorage.setItem(`skinlove:verified:${verifiedUserId}`, String(Date.now()))
  stopPendingPoll()
  authMode.value = 'login'
  if (window.location.pathname !== '/account/') window.history.replaceState(window.history.state, '', '/account/')
  message.value = text
  if (session.value) await props.supabase.auth.signOut()
}

const finishEmailVerification = async () => {
  if (!verificationRedirect || !props.supabase) return
  verificationRedirect = false
  await showLogin('Votre adresse e-mail est vérifiée. Connectez-vous pour accéder à votre compte.')
}

onMounted(async () => {
  if (initialParams.toString()) window.history.replaceState(window.history.state, '', window.location.pathname)
  if (!props.supabase) return
  const { data, error: sessionError } = await props.supabase.auth.getSession()
  if (sessionError) error.value = sessionError.message
  if ((initialRouteMode === 'verify' || initialRouteMode === 'reset') && data.session) {
    await props.supabase.auth.signOut()
    await acceptSession(null)
  } else {
    await acceptSession(data.session)
  }
  await finishEmailVerification()
  const { data: authData } = props.supabase.auth.onAuthStateChange((_event, nextSession) => {
    window.setTimeout(async () => {
      if (authMode.value === 'pending' && nextSession?.user?.email_confirmed_at) {
        await showLogin('Votre adresse e-mail est vérifiée. Connectez-vous pour accéder à votre compte.')
        return
      }
      await acceptSession(nextSession)
      await finishEmailVerification()
    }, 0)
  })
  authSubscription = authData.subscription
})

onBeforeUnmount(() => {
  authSubscription?.unsubscribe()
  stopPendingPoll()
})
</script>

<template>
  <main class="account-page">
    <a class="back-link" href="/" @click.prevent="emit('home')">← SkinLove</a>
    <template v-if="!props.supabase">
      <section class="account-card">
        <h1>Configurer Supabase</h1>
        <p>Créez votre projet Supabase, ajoutez son URL et sa clé publishable dans le fichier .env.local, puis relancez le site.</p>
      </section>
    </template>
    <template v-else-if="!session">
      <form v-if="authMode === 'login'" class="account-card account-auth" @submit.prevent="handleAuth">
        <h1>Connexion</h1>
        <label>E-mail<input v-model.trim="authForm.email" type="email" autocomplete="email" required /></label>
        <label>Mot de passe<input v-model="authForm.password" type="password" :minlength="8" autocomplete="current-password" required /></label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Se connecter' }}</button>
        <div class="account-login-links">
          <button class="account-link" type="button" @click="authMode = 'signup'; error = ''; message = ''">Créer un compte client</button>
          <button class="account-link" type="button" @click="openForgotPassword">Mot de passe oublié ?</button>
        </div>
      </form>

      <form v-else-if="authMode === 'signup'" class="account-card account-auth" @submit.prevent="handleAuth">
        <h1>Créer un compte client</h1>
        <label>Nom complet<input v-model.trim="authForm.fullName" autocomplete="name" required /></label>
        <label>E-mail<input v-model.trim="authForm.email" type="email" autocomplete="email" required /></label>
        <label>Mot de passe<input v-model="authForm.password" type="password" :minlength="8" autocomplete="new-password" required /></label>
        <label class="account-check"><input v-model="authForm.marketingOptIn" type="checkbox" /> J’accepte de recevoir par e-mail les offres et nouveautés SkinLove. Je pourrai me désabonner depuis mon compte.</label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Créer mon compte' }}</button>
        <button class="account-link" type="button" @click="authMode = 'login'; error = ''; message = ''">J’ai déjà un compte</button>
      </form>

      <form v-else-if="authMode === 'pending'" class="account-card account-auth" @submit.prevent="confirmPendingEmail">
        <h1>En attente de vérification</h1>
        <p>Un e-mail de confirmation a été envoyé à <strong>{{ pendingEmail }}</strong>. Cette page se mettra à jour automatiquement dès que votre adresse sera confirmée.</p>
        <label>Code de vérification à 6 chiffres<input v-model.trim="pendingCode" inputmode="numeric" maxlength="6" autocomplete="one-time-code" placeholder="123456" required /></label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Vérifier mon e-mail' }}</button>
        <button class="account-link" type="button" @click="resendConfirmation">Renvoyer le code</button>
        <button class="account-link" type="button" @click="stopPendingPoll(); authMode = 'login'; error = ''; message = ''">J’ai déjà confirmé, aller à la connexion</button>
      </form>

      <form v-else-if="authMode === 'verify'" class="account-card account-auth" @submit.prevent="confirmEmailCode">
        <h1>Vérifier mon e-mail</h1>
        <p>Saisissez le code à 6 chiffres envoyé par e-mail pour confirmer votre adresse, puis connectez-vous.</p>
        <label>E-mail<input v-model.trim="verificationForm.email" type="email" autocomplete="email" required /></label>
        <label>Code de vérification à 6 chiffres<input v-model.trim="verificationForm.code" inputmode="numeric" maxlength="6" autocomplete="one-time-code" required /></label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Vérifier mon e-mail' }}</button>
        <button v-if="verificationForm.email" class="account-link" type="button" @click="resendConfirmation">Renvoyer un code</button>
        <button class="account-link" type="button" @click="authMode = 'login'; error = ''; message = ''">Retour à la connexion</button>
      </form>

      <form v-else-if="authMode === 'forgot'" class="account-card account-auth" @submit.prevent="sendResetCode">
        <h1>Mot de passe oublié</h1>
        <p>Nous enverrons un code à 6 chiffres à votre adresse e-mail.</p>
        <label>E-mail<input v-model.trim="recoveryForm.email" type="email" autocomplete="email" required /></label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Recevoir le code' }}</button>
        <button class="account-link" type="button" @click="authMode = 'login'; error = ''; message = ''">Retour à la connexion</button>
      </form>

      <form v-else class="account-card account-auth" @submit.prevent="resetPassword">
        <h1>Réinitialiser mon mot de passe</h1>
        <p>Saisissez le code reçu par e-mail et choisissez un nouveau mot de passe.</p>
        <label>E-mail<input v-model.trim="recoveryForm.email" type="email" autocomplete="email" required /></label>
        <label>Code à 6 chiffres<input v-model.trim="recoveryForm.code" inputmode="numeric" maxlength="6" autocomplete="one-time-code" placeholder="123456" required /></label>
        <label>Nouveau mot de passe<input v-model="recoveryForm.password" type="password" :minlength="8" autocomplete="new-password" required /></label>
        <p v-if="error" class="account-error" role="alert">{{ error }}</p>
        <p v-if="message" class="account-message" role="status">{{ message }}</p>
        <button class="btn" type="submit" :disabled="busy">{{ busy ? 'Veuillez patienter…' : 'Réinitialiser mon mot de passe' }}</button>
        <button class="account-link" type="button" @click="sendResetCode">Renvoyer un code</button>
        <button class="account-link" type="button" @click="authMode = 'login'; error = ''; message = ''">Retour à la connexion</button>
      </form>
    </template>
    <template v-else>
      <section class="account-card account-summary">
        <div>
          <h1>{{ isAdmin ? 'Administration SkinLove' : `Bonjour ${profile?.full_name || session.user.email}` }}</h1>
          <p>{{ session.user.email }} · {{ isVerified ? 'E-mail vérifié' : 'E-mail à vérifier' }}</p>
        </div>
        <button class="account-secondary" type="button" @click="signOut">Se déconnecter</button>
      </section>
      <p v-if="error" class="account-error" role="alert">{{ error }}</p>
      <p v-if="message" class="account-message" role="status">{{ message }}</p>

      <section v-if="!isAdmin" class="account-card">
        <h2>Mes préférences</h2>
        <label class="account-check"><input v-model="authForm.marketingOptIn" type="checkbox" /> Recevoir les offres et nouveautés SkinLove par e-mail</label>
        <button class="account-secondary" type="button" @click="saveMarketingPreference">Enregistrer mes préférences</button>
        <h2>Historique de mes commandes</h2>
        <p v-if="!orders.length">Aucune commande enregistrée pour le moment.</p>
        <article v-for="order in orders" :key="order.id" class="account-order">
          <div><strong>Commande du {{ new Date(order.created_at).toLocaleDateString('fr-TN') }}</strong><span>{{ order.status }} · {{ Number(order.total_tnd).toFixed(3) }} DT</span></div>
          <ul><li v-for="line in order.order_items" :key="line.id">{{ line.product_name }} × {{ line.quantity }}</li></ul>
        </article>
      </section>

      <template v-if="isAdmin">
        <section class="account-card">
          <div class="account-section-title"><h2>Produits</h2><button class="account-secondary" type="button" @click="resetProductForm">Ajouter un produit</button></div>
          <form v-if="productEditorOpen" class="account-admin-form" @submit.prevent="saveProduct">
            <label>Nom<input v-model.trim="productForm.name" required /></label>
            <label>INDICATIONS<textarea v-model.trim="productForm.indications" rows="3" /></label>
            <label>MODE D’EMPLOI<textarea v-model.trim="productForm.directions" rows="3" /></label>
            <label>COMPOSANTS<textarea v-model="productForm.composants" rows="5" /></label>
            <label>INCI<textarea v-model.trim="productForm.inci" rows="4" /></label>
            <label>PRÉCAUTIONS<textarea v-model.trim="productForm.precautions" rows="3" /></label>
            <div class="account-form-row"><label>Prix (DT)<input v-model.number="productForm.price" type="number" min="0" step="0.001" required /></label><label>Prix avant remise (facultatif)<input v-model.number="productForm.compareAt" type="number" min="0" step="0.001" /></label></div>
            <label>Image principale<input type="file" accept="image/*" @change="selectMainImage" /></label>
            <img v-if="productForm.imageUrl" :src="productForm.imageUrl" alt="Aperçu de l’image principale" class="account-image-preview" />
            <label>Images supplémentaires (plusieurs fichiers possibles)<input type="file" accept="image/*" multiple @change="selectGalleryImages" /></label>
            <p v-if="productForm.gallery" class="account-hint">{{ productForm.gallery.split('\n').filter(Boolean).length }} image(s) supplémentaire(s) jointe(s).</p>
            <label>Catégorie<select v-model="selectedCategory"><option v-for="category in props.categories" :key="category.id" :value="category.id">{{ category.title }}</option></select></label>
            <label class="account-check"><input v-model="productForm.freeShipping" type="checkbox" /> Livraison gratuite</label>
            <label class="account-check"><input v-model="productForm.active" type="checkbox" /> Produit visible sur le site</label>
            <div class="account-actions"><button class="btn" type="submit" :disabled="busy">Enregistrer</button><button class="account-secondary" type="button" @click="productEditorOpen = false">Annuler</button></div>
          </form>
          <div v-for="product in adminProducts" :key="product.id" class="account-admin-row">
            <img :src="product.image_url" :alt="product.name" />
            <div>
              <strong>{{ product.name }}</strong>
              <span v-if="categoryTitles(product)" class="account-product-category">{{ categoryTitles(product) }}</span>
              <span class="account-product-rating" :aria-label="`${Number(productRating(product)).toFixed(1)} / 5`">{{ starsFor(productRating(product)) }}</span>
              <span>{{ formatAdminPrice(product.price_tnd) }}<s v-if="product.compare_at_tnd && product.compare_at_tnd > product.price_tnd">{{ formatAdminPrice(product.compare_at_tnd) }}</s> · {{ product.is_active ? 'Publié' : 'Masqué' }}</span>
            </div>
            <button class="account-secondary" type="button" @click="editProduct(product)">Modifier</button><button class="account-danger" type="button" @click="deleteProduct(product)">Supprimer</button>
          </div>
        </section>

        <section class="account-card">
          <h2>Publier une offre et avertir les abonnés</h2>
          <form class="account-admin-form" @submit.prevent="publishPromotion">
            <label>Titre de l’offre<input v-model.trim="promotionForm.title" required /></label>
            <label>Détails<textarea v-model.trim="promotionForm.message" rows="4" required /></label>
            <button class="btn" type="submit" :disabled="busy">{{ promotionForm.id ? 'Enregistrer la modification' : 'Publier l’offre' }}</button>
          </form>
          <p class="account-hint">L’offre est affichée sur le site dès sa publication. L’envoi d’e-mails nécessite la fonction Edge « notify-promotion » et les secrets Resend côté serveur ; sans eux, l’offre reste visible sur le site.</p>
          <div v-for="promotion in promotions" :key="promotion.id" class="account-admin-row"><div><strong>{{ promotion.title }}</strong><span>{{ promotion.message }} · {{ promotion.is_published ? 'Publiée' : 'Brouillon' }}</span></div><button class="account-secondary" type="button" @click="editPromotion(promotion)">Modifier</button><button v-if="promotion.is_published" class="account-secondary" type="button" @click="unpublishPromotion(promotion)">Retirer du site</button><button class="account-danger" type="button" :disabled="busy" @click="deletePromotion(promotion)">Supprimer</button></div>
        </section>

        <section class="account-card">
          <h2>Commandes clients</h2>
          <p v-if="!orders.length">Aucune commande pour le moment.</p>
          <article v-for="order in orders" :key="order.id" class="account-order">
            <div><strong>{{ order.customer_name }} · {{ order.customer_email }}</strong><span>+216 {{ order.phone }} · {{ order.city }} · {{ Number(order.total_tnd).toFixed(3) }} DT</span></div>
            <ul><li v-for="line in order.order_items" :key="line.id">{{ line.product_name }} × {{ line.quantity }}</li></ul>
            <label class="account-status">État<select :value="order.status" @change="updateOrderStatus(order, $event.target.value)"><option value="pending">En attente</option><option value="confirmed">Confirmée</option><option value="shipped">Expédiée</option><option value="delivered">Livrée</option><option value="cancelled">Annulée</option></select></label>
          </article>
        </section>
      </template>
    </template>
  </main>
</template>

<style scoped>
.account-page { min-height: 80vh; max-width: 1180px; margin: 0 auto; padding: calc(var(--header-height) + 35px) 24px 80px; }
.account-page > .back-link { margin-bottom: 24px; }
.account-card { margin: 0 auto 22px; padding: clamp(20px, 4vw, 36px); border: 1px solid #ddd; background: #fff; }
.account-card h1 { margin: 0 0 14px; font-size: clamp(1.5rem, 3vw, 2.3rem); font-weight: 500; }
.account-card h2 { margin: 25px 0 14px; font-size: 1.15rem; font-weight: 500; }
.account-card h2:first-child { margin-top: 0; }
.account-auth { max-width: 540px; }
.account-auth > label:not(.account-check), .account-admin-form > label, .account-form-row label { display: flex; flex-direction: column; gap: 7px; margin: 16px 0; font-size: .9rem; }
.account-auth input:not([type=checkbox]), .account-admin-form input, .account-admin-form textarea, .account-admin-form select, .account-form-row input, .account-status select { min-height: 44px; padding: 10px 12px; border: 1px solid #ccc; background: #fff; color: #111; font: inherit; }
.account-check { display: flex; align-items: flex-start; gap: 10px; margin: 16px 0; font-size: .9rem; line-height: 1.5; }
.account-check input { margin-top: 4px; }
.account-link { display: block; margin-top: 14px; padding: 0; border: 0; background: none; color: #555; text-decoration: underline; cursor: pointer; }
.account-login-links { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; margin-top: 18px; padding-top: 16px; border-top: 1px solid #eee; }
.account-login-links .account-link { margin-top: 0; color: #000; }
.account-secondary, .account-danger { min-height: 40px; padding: 8px 14px; border: 1px solid #aaa; background: #fff; color: #111; font: inherit; cursor: pointer; }
.account-danger { border-color: #b42318; color: #b42318; }
.account-summary, .account-section-title, .account-admin-row, .account-order > div:first-child { display: flex; align-items: center; justify-content: space-between; gap: 14px; }
.account-summary p, .account-admin-row span, .account-order span { display: block; margin-top: 5px; color: #666; font-size: .9rem; }
.account-admin-row { justify-content: flex-start; padding: 12px 0; border-top: 1px solid #eee; }
.account-admin-row img { width: 56px; height: 56px; object-fit: contain; background: #f8f8f8; }
.account-image-preview { display: block; width: 120px; height: 120px; margin: 10px 0; object-fit: contain; background: #f8f8f8; border: 1px solid #eee; }
.account-admin-row > div { flex: 1; }
.account-product-category { display: block; margin-top: 3px; color: #666; font-size: .8rem; text-transform: uppercase; letter-spacing: .04em; }
.account-product-rating { display: block; margin-top: 3px; color: #a9791c; font-size: .9rem; letter-spacing: .08em; }
.account-admin-row s { margin-left: 8px; color: #999; }
.account-admin-form { max-width: 760px; margin-bottom: 24px; padding: 18px; background: #f8f8f8; }
.account-form-row { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }
.account-actions { display: flex; gap: 12px; align-items: center; }
.account-order { margin: 12px 0; padding: 16px; border: 1px solid #e4e4e4; }
.account-order ul { margin: 10px 0 0; padding-left: 20px; }
.account-status { display: flex; align-items: center; gap: 10px; margin-top: 12px; }
.account-status select { min-height: 36px; }
.account-hint { margin: 12px 0; color: #666; font-size: .86rem; }
.account-error { margin: 12px 0; color: #b42318; }
.account-message { margin: 12px 0; color: #176b36; }
@media (max-width: 640px) {
  .account-page { padding: calc(var(--header-height) + 18px) 14px 60px; }
  .account-card { padding: 18px 14px; }
  .account-admin-row { flex-wrap: wrap; }
  .account-form-row { grid-template-columns: 1fr; }
  .account-summary { align-items: flex-start; flex-direction: column; }
  .account-actions, .account-status, .account-login-links { flex-wrap: wrap; }
  .account-admin-row img { width: 44px; height: 44px; }
  .account-admin-row > div { min-width: 0; flex-basis: calc(100% - 60px); }
  .account-image-preview { width: 100%; max-width: 140px; height: auto; aspect-ratio: 1 / 1; }
  .account-secondary, .account-danger { min-height: 44px; }
}
</style>
