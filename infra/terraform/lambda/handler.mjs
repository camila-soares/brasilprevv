export async function handler(event) {
  // HTTP API v2 event shape
  const method = event?.requestContext?.http?.method || "GET";
  const path = event?.rawPath || "/";

  if (method === "GET" && path === "/health") {
    return {
      statusCode: 200,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ ok: true }),
    };
  }

  if (method === "POST" && path === "/stripe/webhook") {
    // Skeleton: in produção, validar assinatura Stripe com o raw body.
    // Eventos obrigatórios: checkout.session.completed, customer.subscription.updated,
    // customer.subscription.deleted, invoice.payment_failed.
    return {
      statusCode: 200,
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ received: true }),
    };
  }

  return {
    statusCode: 404,
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ message: "Not Found" }),
  };
}

