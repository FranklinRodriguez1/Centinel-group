import { HealthStatus } from "@/components/HealthStatus";
import { TransactionForm } from "@/components/TransactionForm";
import { TransactionLookup } from "@/components/TransactionLookup";
import { DocumentUpload } from "@/components/DocumentUpload";

export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-screen max-w-3xl flex-col gap-10 px-6 py-12">
      <header className="flex flex-col gap-2">
        <div className="flex items-center justify-between">
          <p className="text-sm uppercase tracking-[0.2em] text-zinc-500">
            Centinela
          </p>
          <HealthStatus />
        </div>
        <h1 className="text-3xl font-semibold tracking-tight text-zinc-900">
          API de ingesta
        </h1>
        <p className="text-zinc-600">
          Semana 1: recibir, validar y persistir transacciones. Sin lógica de
          fraude.
        </p>
      </header>

      <Section title="Enviar transacción">
        <TransactionForm />
      </Section>

      <Section title="Consultar transacción por ID">
        <TransactionLookup />
      </Section>

      <Section title="Cargar documento de verificación">
        <DocumentUpload />
      </Section>
    </main>
  );
}

function Section({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <section className="flex flex-col gap-3">
      <h2 className="text-lg font-medium text-zinc-900">{title}</h2>
      {children}
    </section>
  );
}
