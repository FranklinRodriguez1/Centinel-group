"use client";

import { useState } from "react";

type Result =
  | { kind: "idle" }
  | { kind: "loading" }
  | { kind: "ok"; body: unknown }
  | { kind: "error"; status: number; body: unknown };

export function TransactionLookup() {
  const [id, setId] = useState("");
  const [result, setResult] = useState<Result>({ kind: "idle" });

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!id.trim()) return;
    setResult({ kind: "loading" });
    try {
      const res = await fetch(`/api/transactions/${encodeURIComponent(id)}`);
      const body = await res.json();
      setResult(res.ok ? { kind: "ok", body } : { kind: "error", status: res.status, body });
    } catch (error) {
      setResult({ kind: "error", status: 0, body: String(error) });
    }
  }

  return (
    <div className="flex flex-col gap-3">
      <form onSubmit={handleSubmit} className="flex gap-2">
        <input
          value={id}
          onChange={(e) => setId(e.target.value)}
          placeholder="ID de transacción"
          className="flex-1 rounded-md border border-zinc-300 px-2 py-1.5 text-sm text-zinc-900"
        />
        <button
          type="submit"
          className="rounded-md border border-zinc-300 px-4 py-1.5 text-sm font-medium text-zinc-900 hover:bg-zinc-50"
        >
          Buscar
        </button>
      </form>
      {result.kind === "loading" && <p className="text-sm text-zinc-500">Buscando…</p>}
      {result.kind !== "idle" && result.kind !== "loading" && (
        <pre
          className={`overflow-x-auto rounded-md p-3 text-xs ${
            result.kind === "ok" ? "bg-emerald-50 text-emerald-900" : "bg-red-50 text-red-900"
          }`}
        >
          {result.kind === "ok"
            ? JSON.stringify(result.body, null, 2)
            : `HTTP ${result.status}\n${JSON.stringify(result.body, null, 2)}`}
        </pre>
      )}
    </div>
  );
}
