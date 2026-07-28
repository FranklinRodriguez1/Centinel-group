"use client";

import { useState } from "react";

type Result =
  | { kind: "idle" }
  | { kind: "loading" }
  | { kind: "ok"; body: unknown }
  | { kind: "error"; status: number; body: unknown };

export function DocumentUpload() {
  const [result, setResult] = useState<Result>({ kind: "idle" });

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const data = new FormData(form);

    setResult({ kind: "loading" });
    try {
      const res = await fetch("/api/documents", { method: "POST", body: data });
      const body = await res.json();
      setResult(res.ok ? { kind: "ok", body } : { kind: "error", status: res.status, body });
    } catch (error) {
      setResult({ kind: "error", status: 0, body: String(error) });
    }
  }

  return (
    <div className="flex flex-col gap-3">
      <form onSubmit={handleSubmit} className="flex flex-col gap-3">
        <label className="flex flex-col gap-1 text-xs text-zinc-600">
          Caso
          <input
            name="caseId"
            required
            defaultValue="case-001"
            className="rounded-md border border-zinc-300 px-2 py-1.5 text-sm text-zinc-900"
          />
        </label>
        <label className="flex flex-col gap-1 text-xs text-zinc-600">
          Documento (PDF, JPG o PNG, máx. 5 MB)
          <input
            name="file"
            type="file"
            required
            accept=".pdf,.jpg,.jpeg,.png"
            className="rounded-md border border-zinc-300 px-2 py-1.5 text-sm text-zinc-900"
          />
        </label>
        <button
          type="submit"
          className="self-start rounded-md bg-zinc-900 px-4 py-2 text-sm font-medium text-white hover:bg-zinc-700"
        >
          Cargar documento
        </button>
      </form>
      {result.kind === "loading" && <p className="text-sm text-zinc-500">Cargando…</p>}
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
