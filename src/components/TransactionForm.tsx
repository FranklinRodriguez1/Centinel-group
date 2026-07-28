"use client";

import { useState } from "react";
import { randomId } from "@/components/random-id";

function defaultOccurredAt(): string {
  // Unos minutos atrás para evitar rechazos por "occurredAt en el futuro"
  // debido a pequeñas diferencias de reloj entre el navegador y el servidor.
  const d = new Date(Date.now() - 5 * 60 * 1000);
  d.setSeconds(0, 0);
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

type Result =
  | { kind: "idle" }
  | { kind: "loading" }
  | { kind: "ok"; body: unknown }
  | { kind: "error"; status: number; body: unknown };

export function TransactionForm() {
  const [result, setResult] = useState<Result>({ kind: "idle" });

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);

    const payload = {
      id: String(form.get("id")),
      accountId: String(form.get("accountId")),
      amountMinor: Number(form.get("amountMinor")),
      currency: String(form.get("currency")).toUpperCase(),
      occurredAt: new Date(String(form.get("occurredAt"))).toISOString(),
      location: {
        latitude: Number(form.get("latitude")),
        longitude: Number(form.get("longitude")),
      },
      merchantId: String(form.get("merchantId")),
    };

    setResult({ kind: "loading" });
    try {
      const res = await fetch("/api/transactions", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const body = await res.json();
      setResult(res.ok ? { kind: "ok", body } : { kind: "error", status: res.status, body });
    } catch (error) {
      setResult({ kind: "error", status: 0, body: String(error) });
    }
  }

  return (
    <div className="flex flex-col gap-4">
      <form onSubmit={handleSubmit} className="grid grid-cols-2 gap-3">
        <Field name="id" label="ID transacción" defaultValue={randomId()} />
        <Field name="accountId" label="Cuenta origen" defaultValue="acc-001" />
        <Field name="amountMinor" label="Monto (centavos)" type="number" defaultValue="1500" />
        <Field name="currency" label="Moneda (ISO 4217)" defaultValue="USD" maxLength={3} />
        <Field name="occurredAt" label="Instante" type="datetime-local" defaultValue={defaultOccurredAt()} required />
        <Field name="merchantId" label="Comercio" defaultValue="merchant-01" />
        <Field name="latitude" label="Latitud" type="number" step="any" defaultValue="4.711" />
        <Field name="longitude" label="Longitud" type="number" step="any" defaultValue="-74.0721" />
        <button
          type="submit"
          className="col-span-2 mt-1 rounded-md bg-zinc-900 px-4 py-2 text-sm font-medium text-white hover:bg-zinc-700"
        >
          Enviar transacción
        </button>
      </form>
      <ResultPanel result={result} />
    </div>
  );
}

function Field(props: {
  name: string;
  label: string;
  type?: string;
  defaultValue?: string;
  required?: boolean;
  maxLength?: number;
  step?: string;
}) {
  return (
    <label className="flex flex-col gap-1 text-xs text-zinc-600">
      {props.label}
      <input
        name={props.name}
        type={props.type ?? "text"}
        defaultValue={props.defaultValue}
        required={props.required ?? true}
        maxLength={props.maxLength}
        step={props.step}
        className="rounded-md border border-zinc-300 px-2 py-1.5 text-sm text-zinc-900"
      />
    </label>
  );
}

function ResultPanel({ result }: { result: Result }) {
  if (result.kind === "idle") return null;
  if (result.kind === "loading") {
    return <p className="text-sm text-zinc-500">Enviando…</p>;
  }
  const ok = result.kind === "ok";
  return (
    <pre
      className={`overflow-x-auto rounded-md p-3 text-xs ${
        ok ? "bg-emerald-50 text-emerald-900" : "bg-red-50 text-red-900"
      }`}
    >
      {ok
        ? JSON.stringify(result.body, null, 2)
        : `HTTP ${result.status}\n${JSON.stringify(result.body, null, 2)}`}
    </pre>
  );
}
