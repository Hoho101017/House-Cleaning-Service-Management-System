// Supabase Edge Function: scan-receipt
// App sends OCR text  ->  this function calls Groq  ->  returns clean JSON.
// The Groq key stays here as a secret (NFR-AI-01), never in the Flutter app.
//
// Deploy:
//   supabase secrets set GROQ_API_KEY=your_key_here
//   supabase functions deploy scan-receipt
//
// JWT verification stays ON (default): only signed-in app users can call it.

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

// Match the current Supabase Expense Enum exactly.
const TYPES = [
  "Petrol",
  "Transportation",
  "Rental",
  "Utilities",
  "Staff Welfare",
  "Maintenance & Repair",
  "Office Expenses",
  "Others",
];


// Instructions for Groq to analyse Malaysian business receipts.
const SYSTEM_PROMPT = `You are an AI expense assistant for a Malaysian housekeeping company.

Analyse the OCR text from a business receipt.

Return ONE JSON object only, with exactly these keys:
- "expense_type": one of ${JSON.stringify(TYPES)} or null
- "amount": final total paid as a number, or null
- "date": receipt date in YYYY-MM-DD format, or null
- "receipt_num": receipt or invoice number as a string, or null

Classification:
- Petrol: Company vehicle fuel.
- Transportation: Toll, parking, Grab, taxi and transport.
- Rental: Office or storage rental.
- Utilities: Electricity, water, internet and telephone.
- Staff Welfare: Employee meals and team activities.
- Maintenance & Repair: Company equipment and vehicle repairs.
- Office Expenses: Stationery, printing and administration.
- Others: Other identifiable business expenses.

Rules:
- Never guess.
- Use null when information is unclear.
- Do not classify an unclear receipt as Others automatically.
- Extract the grand total paid, not subtotal or tax.
- Malaysian dates are usually DD/MM/YYYY.
- Return valid JSON only.`;

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return json({ error: "POST only" }, 405);

  try {
    const { text } = await req.json();
    if (typeof text !== "string" || text.trim().length === 0) {
      return json({ error: "Field 'text' is required." }, 400);
    }

    const apiKey = Deno.env.get("GROQ_API_KEY");
    if (!apiKey) return json({ error: "AI not configured." }, 500);

    const groq = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        // Change via: supabase secrets set GROQ_MODEL=...
        model: Deno.env.get("GROQ_MODEL") ?? "llama-3.3-70b-versatile",
        temperature: 0,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: text.slice(0, 6000) },
        ],
      }),
    });

    if (!groq.ok) return json({ error: "AI provider error." }, 502);

    const data = await groq.json();
    const raw = data?.choices?.[0]?.message?.content ?? "{}";
    const parsed = JSON.parse(raw);

    // Validate everything before it reaches the app.
    const amount = Number(parsed.amount);
    const date = typeof parsed.date === "string" &&
        /^\d{4}-\d{2}-\d{2}$/.test(parsed.date)
      ? parsed.date
      : null;

    return json({
      expense_type: TYPES.includes(parsed.expense_type)
        ? parsed.expense_type
        : null,
      amount: Number.isFinite(amount) && amount > 0 ? amount : null,
      date,
      receipt_num: typeof parsed.receipt_num === "string"
        ? parsed.receipt_num
        : null,
    });
  } catch (_e) {
    return json({ error: "Could not process receipt text." }, 500);
  }
});
