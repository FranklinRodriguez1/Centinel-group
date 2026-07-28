"use client";

import { useEffect, useState } from "react";

type HealthState = "checking" | "ok" | "down";

export function HealthStatus() {
  const [state, setState] = useState<HealthState>("checking");

  useEffect(() => {
    let cancelled = false;
    fetch("/api/health")
      .then((res) => (res.ok ? setState("ok") : setState("down")))
      .catch(() => {
        if (!cancelled) setState("down");
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const label =
    state === "checking" ? "verificando" : state === "ok" ? "operativa" : "caída";
  const dot =
    state === "checking"
      ? "bg-zinc-400"
      : state === "ok"
        ? "bg-emerald-500"
        : "bg-red-500";

  return (
    <div className="flex items-center gap-2 text-sm text-zinc-600">
      <span className={`h-2 w-2 rounded-full ${dot}`} />
      API {label}
    </div>
  );
}
