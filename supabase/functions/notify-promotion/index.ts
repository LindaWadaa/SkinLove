import { createClient } from 'npm:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
}

const escapeHtml = (value: string) => value.replace(/[&<>"']/g, (char) => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
}[char] || char))

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
  if (request.method !== 'POST') return new Response('Method not allowed', { status: 405, headers: corsHeaders })

  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY')
  const resendApiKey = Deno.env.get('RESEND_API_KEY')
  const fromEmail = Deno.env.get('PROMOTION_FROM_EMAIL')
  const authorization = request.headers.get('Authorization')

  if (!supabaseUrl || !anonKey || !resendApiKey || !fromEmail || !authorization) {
    return Response.json({ error: 'The promotion email function is not fully configured.' }, { status: 500, headers: corsHeaders })
  }

  try {
    const userClient = createClient(supabaseUrl, anonKey, { global: { headers: { Authorization: authorization } } })
    const { data: { user }, error: userError } = await userClient.auth.getUser()
    if (userError || !user) return Response.json({ error: 'Authentication required.' }, { status: 401, headers: corsHeaders })

    const { data: isAdmin, error: adminCheckError } = await userClient.rpc('is_admin')
    if (adminCheckError || !isAdmin) return Response.json({ error: 'Administrator access required.' }, { status: 403, headers: corsHeaders })

    const body = await request.json()
    const promotionId = body?.promotion_id
    if (typeof promotionId !== 'string') return Response.json({ error: 'A promotion ID is required.' }, { status: 400, headers: corsHeaders })

    const { data: promotion, error: promotionError } = await userClient
      .from('promotion_announcements')
      .select('id, title, message, is_published')
      .eq('id', promotionId)
      .single()
    if (promotionError || !promotion?.is_published) return Response.json({ error: 'Published promotion not found.' }, { status: 404, headers: corsHeaders })

    const { data: recipients, error: recipientsError } = await userClient.rpc('promotion_recipients', { p_promotion_id: promotionId })
    if (recipientsError) throw recipientsError
    if (!recipients?.length) return Response.json({ sent: 0, message: 'No verified subscribers have opted in.' }, { headers: corsHeaders })

    const title = escapeHtml(promotion.title)
    const messageText = promotion.message
    const messageHtml = escapeHtml(messageText).replace(/\n/g, '<br>')
    let sent = 0
    let failed = 0
    for (let index = 0; index < recipients.length; index += 5) {
      const batch = recipients.slice(index, index + 5)
      const results = await Promise.all(batch.map(async (recipient) => {
        const response = await fetch('https://api.resend.com/emails', {
          method: 'POST',
          headers: { Authorization: `Bearer ${resendApiKey}`, 'Content-Type': 'application/json' },
          body: JSON.stringify({
            from: fromEmail,
            to: [recipient.email],
            subject: `SkinLove — ${promotion.title}`,
            text: `${promotion.title}\n\n${messageText}\n\nVous recevez cet e-mail car vous avez choisi de recevoir les offres SkinLove. Vous pouvez modifier ce choix depuis votre compte.`,
            html: `<main style="font-family:Arial,sans-serif;max-width:620px;margin:32px auto;padding:24px;color:#222"><h1>${title}</h1><p style="line-height:1.7">${messageHtml}</p><hr><p style="font-size:13px;color:#666">Vous recevez cet e-mail car vous avez choisi de recevoir les offres SkinLove. Vous pouvez modifier ce choix depuis votre compte.</p></main>`,
          }),
        })
        return response.ok
      }))
      sent += results.filter(Boolean).length
      failed += results.length - results.filter(Boolean).length
    }

    return Response.json({ sent, failed }, { headers: corsHeaders })
  } catch (error) {
    console.error('notify-promotion failed', error)
    return Response.json({ error: 'The promotion notification could not be sent.' }, { status: 500, headers: corsHeaders })
  }
})
