// Crea una preferencia de pago en Mercado Pago (credenciales de PRUEBA).
// El token vive como secreto de Supabase (MP_TEST_TOKEN), no en la app.
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  try {
    const { titulo, monto } = await req.json();
    const r = await fetch('https://api.mercadopago.com/checkout/preferences', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${Deno.env.get('MP_TEST_TOKEN')}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        items: [{ title: titulo, quantity: 1, unit_price: Number(monto), currency_id: 'COP' }],
      }),
    });
    const j = await r.json();
    const url = j.init_point ?? j.sandbox_init_point;
    if (!url) throw new Error(JSON.stringify(j));
    return json({ url });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});