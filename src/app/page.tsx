export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-screen max-w-2xl flex-col justify-center gap-4 px-6">
      <p className="text-sm uppercase tracking-[0.2em] text-zinc-500">
        Centinela
      </p>
      <h1 className="text-3xl font-semibold tracking-tight text-zinc-900">
        API de ingesta
      </h1>
      <p className="text-zinc-600">
        Semana 1: recibir, validar y persistir transacciones. Sin lógica de
        fraude.
      </p>
      <ul className="list-disc space-y-1 pl-5 text-sm text-zinc-700">
        <li>
          <code>GET /api/health</code>
        </li>
        <li>
          <code>POST /api/transactions</code>
        </li>
        <li>
          <code>GET /api/transactions/[id]</code>
        </li>
        <li>
          <code>POST /api/documents</code>
        </li>
      </ul>
    </main>
  );
}
